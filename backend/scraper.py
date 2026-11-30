import asyncio
import os
import re
from collections.abc import Mapping
from pathlib import Path
from urllib.parse import unquote, urlsplit

import httpx
from bs4 import BeautifulSoup
from dotenv import load_dotenv

from scrapingdog_client import find_schemes, get_real_url

load_dotenv(Path(__file__).with_name(".env"))

SCRAPINGDOG_SCRAPER_URL = "https://api.scrapingdog.com/scrape"


async def scrape_page(
    client: httpx.AsyncClient, url: str, stealth_mode: bool = False
) -> str:
    api_key = os.getenv("SCRAPINGDOG_API_KEY")
    if not api_key:
        return ""

    try:
        params = {"api_key": api_key, "url": url}
        host = (urlsplit(url).hostname or "").casefold()
        is_myscheme = "myscheme.gov.in" in host
        if is_myscheme:
            params.update({"dynamic": "true", "wait": "4000"})
        if stealth_mode:
            params["stealth_mode"] = "true"

        for attempt in range(3):
            if attempt == 2:
                params["stealth_mode"] = "true"
            response = await client.get(SCRAPINGDOG_SCRAPER_URL, params=params)
            if response.status_code not in (500, 502) or attempt == 2:
                response.raise_for_status()
                break
            await asyncio.sleep(2)

        soup = BeautifulSoup(response.text, "html.parser")
        for tag in soup(["script", "style", "nav", "header", "footer", "form"]):
            tag.decompose()

        text = soup.get_text(separator=" ", strip=True)
        text = re.sub(r"\s+", " ", text).strip()
        text = text.replace(
            "Something went wrong. Please try again later. Ok "
            "Are you sure you want to sign out? Cancel Sign Out",
            "",
        )
        menu_marker = "Details Benefits"
        if "Details Benefits Eligibility Application Process" in text:
            text = text[text.index(menu_marker) :]
        if is_myscheme:
            tabs = (
                "Details Benefits Eligibility Application Process "
                "Documents Required"
            )
            if tabs in text:
                text = text[text.rindex(tabs) :]
            copyright_marker = "© 2026"
            if copyright_marker in text:
                text = text.split(copyright_marker, maxsplit=1)[0]
            for popup_sentence in (
                "Cancel Ok",
                "Something went wrong. Please try again later.",
                "You need to sign in before applying for schemes",
                "Cancel Sign In",
                "Frequently Asked Questions Sources And References Feedback",
            ):
                text = text.replace(popup_sentence, "")
        return re.sub(r"\s+", " ", text).strip()[:8000]
    except Exception:
        return ""


async def _scrape_result(
    client: httpx.AsyncClient,
    semaphore: asyncio.Semaphore,
    result: Mapping[str, object],
) -> dict[str, object] | None:
    title = result.get("title")
    snippet = result.get("snippet")
    if not isinstance(title, str):
        title = ""
    if not isinstance(snippet, str):
        snippet = ""

    try:
        async with semaphore:
            real_url = await get_real_url(result)
            snippet_only = False
            if not real_url:
                url = None
                domain = ""
                text = snippet
                snippet_only = True
            else:
                url = real_url
                parsed_url = urlsplit(real_url)
                domain = parsed_url.netloc
                if "google.com" in domain.casefold():
                    text = snippet
                    snippet_only = True
                elif parsed_url.path.casefold().endswith(".pdf"):
                    text = snippet
                    if not text.strip():
                        return None
                    snippet_only = True
                else:
                    is_myscheme = "myscheme.gov.in" in (
                        parsed_url.hostname or ""
                    ).casefold()
                    text = await scrape_page(client, real_url)
                    
                    if len(text) < 200:
                        text = snippet
                        snippet_only = True
    except (RuntimeError, ValueError):
        return None

    return {
        "title": title,
        "url": url,
        "domain": domain,
        "text": text,
        "_snippet_only": snippet_only,
    }


async def scrape_many(results: list[dict]) -> list[dict[str, str | None]]:
    if not results:
        return []

    semaphore = asyncio.Semaphore(3)

    async def _safe(client, result):
        try:
            out = await asyncio.wait_for(
                _scrape_result(client, semaphore, result),
                timeout=40,
            )
            if out is not None:
                host = out.get("domain") or ""
                print(f"scraped {host!r} len={len(out['text'])}", flush=True)
            return out
        except asyncio.TimeoutError:
            snippet = (result.get("snippet") or "").strip()
            print(
                f"TIMEOUT {str(result.get('displayed_link'))[:40]!r} "
                f"-> snippet len={len(snippet)}",
                flush=True,
            )
            return {
                "title": result.get("title", ""),
                "url": result.get("link", ""),
                "domain": "",
                "text": snippet,
                "_snippet_only": True,
            }

    async with httpx.AsyncClient(timeout=60, follow_redirects=True) as client:
        scraped_results = await asyncio.gather(
            *(
                _safe(client, result)
                for result in results[:3]
                if isinstance(result, Mapping)
            ),
            return_exceptions=True,
        )

    pages = [r for r in scraped_results if isinstance(r, dict) and r.get("text")]
    pages.sort(key=lambda page: (page.get("_snippet_only", True), -len(page["text"])))
    return pages


def _safe_output_text(text: str) -> str:
    api_key = os.getenv("SCRAPINGDOG_API_KEY")
    if api_key:
        text = text.replace(api_key, "[REDACTED]")

    def redact_url(match: re.Match[str]) -> str:
        url = match.group()
        if "api_key" in unquote(url).casefold():
            return "[redacted URL]"
        return url

    text = re.sub(r"https?://[^\s<>\"']+", redact_url, text)
    return re.sub(
        r"(?i)\bapi_key\s*=\s*[^&\s,;]+",
        "api_key=[REDACTED]",
        text,
    )


if __name__ == "__main__":
    sample_profile = {
        "category": "OBC",
        "occupation": "farmer",
        "state": "Rajasthan",
        "education": "graduate",
    }

    async def run_live_test() -> None:
        schemes = await find_schemes(sample_profile)
        pages = await scrape_many(schemes)
        for page in pages:
            print(
                f"{_safe_output_text(page['title'])} | "
                f"{_safe_output_text(page['domain'])} | "
                f"{_safe_output_text(page['text'][:150])}"
            )

    asyncio.run(run_live_test())
