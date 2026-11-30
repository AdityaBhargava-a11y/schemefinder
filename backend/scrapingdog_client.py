import asyncio
import math
import os
import re
from collections.abc import Mapping
from pathlib import Path
from typing import Protocol
from urllib.parse import unquote, urlsplit

import httpx
from dotenv import load_dotenv

load_dotenv(Path(__file__).with_name(".env"))

SCRAPINGDOG_API_URL = "https://api.scrapingdog.com/google/"
EXCLUDED_URL_PATH_WORDS = (
    "login",
    "editstudentprofile",
    "onlineinstitutesearch",
    "actdeptschemelist",
    "dashboard",
    "applicationform",
)


class SearchProfile(Protocol):
    category: str
    occupation: str
    state: str
    education: str


def _profile_value(
    profile: SearchProfile | Mapping[str, str], field: str
) -> str:
    value = profile[field] if isinstance(profile, Mapping) else getattr(profile, field)
    if not isinstance(value, str) or not value.strip():
        raise ValueError(f"Profile field '{field}' must be a non-empty string")
    return value.strip()


def build_queries(profile: SearchProfile | Mapping[str, str]) -> list[str]:
    category = _profile_value(profile, "category")
    occupation = _profile_value(profile, "occupation")
    state = _profile_value(profile, "state")
    education = _profile_value(profile, "education")
    description = _profile_value(profile, "description")

    queries = [
        (
            f"{category} {occupation} scholarship {state} "
            "site:scholarships.gov.in OR site:myscheme.gov.in "
            "OR site:rajasthan.gov.in"
        ),
        (
            f"{category} {education} scholarship {state} "
            "site:scholarships.gov.in OR site:rajasthan.gov.in"
        ),
        f"{occupation} {state} government scheme eligibility site:myscheme.gov.in",
    ]

    # If the user typed a specific goal (like "study abroad"), search for it!
    if description and len(description.strip()) > 2:
        # Remove common filler words to make a better Google search
        filler_words = ["i want", "money", "for", "to", "a", "an", "the", "my", "need", "help"]
        clean_desc = description.lower()
        for word in filler_words:
            clean_desc = clean_desc.replace(word, "")
        
        clean_desc = re.sub(r'\s+', ' ', clean_desc).strip()
        
        queries.append(
            f"{clean_desc} scholarship {state} "
            "site:scholarships.gov.in OR site:myscheme.gov.in"
        )

    return queries



def _displayed_domain(displayed_link: str) -> str:
    domain_text = displayed_link.split("›", maxsplit=1)[0].strip()
    if "://" not in domain_text:
        domain_text = f"https://{domain_text}"
    return (urlsplit(domain_text).hostname or "").lower()


def url_from_displayed_link(displayed_link: str) -> str | None:
    if not isinstance(displayed_link, str):
        return None

    url = displayed_link.replace(" › ", "/").strip()
    if "..." in url or "…" in url or not url.lower().startswith("http"):
        return None
    return url


def _non_home_url(url: str | None) -> str | None:
    if not url:
        return None
    try:
        path = urlsplit(url).path
    except ValueError:
        return None
    return None if path in ("", "/") else url


def filter_official(results: list[dict]) -> list[dict]:
    official_results = []
    seen_links = set()

    for result in results:
        title = result.get("title")
        snippet = result.get("snippet")
        displayed_link = result.get("displayed_link")
        link = result.get("link")
        if not all(
            isinstance(value, str) for value in (title, snippet, displayed_link, link)
        ):
            continue

        domain = _displayed_domain(displayed_link)
        if not (
            domain == "gov.in"
            or domain.endswith(".gov.in")
            or domain == "nic.in"
            or domain.endswith(".nic.in")
        ):
            continue

        path = urlsplit(link).path.casefold()
        if any(word in path for word in EXCLUDED_URL_PATH_WORDS):
            continue

        if path in ("", "/") or link in seen_links:
            continue

        seen_links.add(link)
        if title.casefold().endswith(".pdf"):
            title = snippet[:80]
        official_result: dict[str, object] = {
            "title": title,
            "snippet": snippet,
            "displayed_link": displayed_link,
            "link": link,
        }
        for field in ("google_goto_link", "retry_after_seconds"):
            if field in result:
                official_result[field] = result[field]
        official_results.append(official_result)

    return official_results


def _safe_exception_message(exception: BaseException) -> str:
    message = str(exception)
    api_key = os.getenv("SCRAPINGDOG_API_KEY")
    if api_key:
        message = message.replace(api_key, "[REDACTED]")

    def redact_url(match: re.Match[str]) -> str:
        url = match.group()
        if "api_key" in unquote(url).casefold():
            return "[redacted URL]"
        return url

    message = re.sub(r"https?://[^\s<>\"']+", redact_url, message)
    return re.sub(
        r"(?i)\bapi_key\s*=\s*[^&\s,;]+",
        "api_key=[REDACTED]",
        message,
    )


async def find_schemes(profile: SearchProfile | Mapping[str, str]) -> list[dict]:
    queries = build_queries(profile)
    query_results = await asyncio.gather(
        *(search_google(query) for query in queries),
        return_exceptions=True,
    )

    merged_results = []
    for results in query_results:
        if isinstance(results, BaseException):
            print(
                f"{type(results).__name__}: {_safe_exception_message(results)}"
            )
            continue
        merged_results.extend(filter_official(results))

    def result_priority(result: dict) -> int:
        domain = _displayed_domain(result["displayed_link"])
        link = result["link"].casefold()
        if domain == "myscheme.gov.in" or domain.endswith(".myscheme.gov.in"):
            return 0
        if "scheme" in link or "yojana" in link:
            return 1
        return 2

    merged_results.sort(key=result_priority)

    unique_results = []
    seen_links = set()
    for result in merged_results:
        link = result["link"]
        if link in seen_links:
            continue
        seen_links.add(link)
        unique_results.append(result)
        if len(unique_results) == 8:
            break

    return unique_results


async def search_google(query: str) -> list[dict]:
    api_key = os.getenv("SCRAPINGDOG_API_KEY")
    if not api_key:
        raise RuntimeError("SCRAPINGDOG_API_KEY is not set")

    params = {"api_key": api_key, "query": query, "country": "in"}
    try:
        async with httpx.AsyncClient(timeout=60, follow_redirects=True) as client:
            response = await client.get(SCRAPINGDOG_API_URL, params=params)
    except httpx.HTTPError:
        raise RuntimeError("ScrapingDog request failed") from None

    if response.is_error:
        raise RuntimeError(
            f"ScrapingDog request failed with status {response.status_code}"
        )

    try:
        data = response.json()
    except ValueError:
        raise RuntimeError("ScrapingDog returned invalid JSON") from None

    organic_results = data.get("organic_results") if isinstance(data, dict) else None
    if not isinstance(organic_results, list) or not all(
        isinstance(result, dict) for result in organic_results
    ):
        raise RuntimeError("ScrapingDog response has no valid organic_results")

    return organic_results


async def get_real_url(result: Mapping[str, object]) -> str | None:
    link = result.get("link")
    if not isinstance(link, str):
        return None
    if not link.startswith("https://www.google.com/url"):
        return _non_home_url(link)

    displayed_url = url_from_displayed_link(result.get("displayed_link"))
    if displayed_url:
        return _non_home_url(displayed_url)

    goto_link = result.get("google_goto_link")
    if not isinstance(goto_link, str) or not goto_link:
        return None

    retry_after = result.get("retry_after_seconds", 2)
    if (
        isinstance(retry_after, bool)
        or not isinstance(retry_after, (int, float))
        or not math.isfinite(retry_after)
        or retry_after < 0
    ):
        return None

    try:
        await asyncio.sleep(min(retry_after, 20))
        async with httpx.AsyncClient(timeout=60, follow_redirects=False) as client:
            response = await client.get(goto_link)
        if response.is_redirect:
            return _non_home_url(response.headers.get("location"))
        if not response.is_error:
            response_text = response.text.strip()
            if response_text.startswith("http"):
                return _non_home_url(response_text)

            try:
                data = response.json()
            except ValueError:
                return None
            if isinstance(data, dict):
                real_url = data.get("real_url", data.get("url"))
                if isinstance(real_url, str) and real_url.startswith("http"):
                    return _non_home_url(real_url)
    except Exception:
        return None

    return None


if __name__ == "__main__":
    profile = {
        "category": "OBC",
        "occupation": "farmer",
        "state": "Rajasthan",
        "education": "graduate",
    }
    queries = build_queries(profile)
    assert len(queries) == 3
    assert all(value in " ".join(queries) for value in profile.values())
    assert queries[2] == (
        "farmer Rajasthan government scheme eligibility "
        "site:myscheme.gov.in"
    )

    official = filter_official(
        [
            {
                "title": "Login details",
                "snippet": "Eligibility and benefits",
                "displayed_link": "https://example.gov.in › details",
                "link": "https://example.gov.in/scheme",
            },
            {
                "title": "Scheme document.pdf",
                "snippet": "A" * 81,
                "displayed_link": "https://example.gov.in › document.pdf",
                "link": "https://example.gov.in/document.pdf",
            },
            {
                "title": "Blocked path",
                "snippet": "Do not include",
                "displayed_link": "https://example.gov.in › login",
                "link": "https://example.gov.in/LOGIN",
            },
            {
                "title": "Home page",
                "snippet": "Official home",
                "displayed_link": "https://example.gov.in",
                "link": "https://example.gov.in/",
            },
            {
                "title": "Lookalike domain",
                "snippet": "Not official",
                "displayed_link": "https://examplegov.in/scheme",
                "link": "https://examplegov.in/scheme",
            },
        ]
    )
    assert len(official) == 2
    assert official[0]["title"] == "Login details"
    assert official[1]["title"] == "A" * 80
    assert asyncio.run(get_real_url({"link": "https://example.gov.in/scheme"})) == (
        "https://example.gov.in/scheme"
    )
    print("ScrapingDog client checks passed")
