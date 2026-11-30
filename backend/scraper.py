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


async def scrape_page(client: httpx.AsyncClient, url: str) -> str:
    api_key = os.getenv("SCRAPINGDOG_API_KEY")
    if not api_key:
        return ""

    try:
        response = await client.get(
            SCRAPINGDOG_SCRAPER_URL,
            params={"api_key": api_key, "url": url},
        )
        response.raise_for_status()

        soup = BeautifulSoup(response.text, "html.parser")
        for tag in soup(["script", "style", "nav", "header", "footer", "form"]):
            tag.decompose()

        text = soup.get_text(separator=" ", strip=True)
        return re.sub(r"\s+", " ", text).strip()[:6000]
    except Exception:
        return ""


async def _scrape_result(
    client: httpx.AsyncClient,
    semaphore: asyncio.Semaphore,
    result: Mapping[str, object],
) -> dict[str, str | None] | None:
    title = result.get("title")
    snippet = result.get("snippet")
    if not isinstance(title, str):
        title = ""
    if not isinstance(snippet, str):
        snippet = ""

    try:
        async with semaphore:
            real_url = await get_real_url(result)
            if not real_url:
                url = None
                domain = ""
                text = snippet
            else:
                url = real_url
                parsed_url = urlsplit(real_url)
                domain = parsed_url.netloc
                if "google.com" in domain.casefold():
                    text = snippet
                elif parsed_url.path.casefold().endswith(".pdf"):
                    text = snippet
                    if not text.strip():
                        return None
                else:
                    text = await scrape_page(client, real_url)
                    if "something went wrong" in text.casefold() or len(text) < 200:
                        text = snippet
    except (RuntimeError, ValueError):
        return None

    return {"title": title, "url": url, "domain": domain, "text": text}


async def scrape_many(results: list[dict]) -> list[dict[str, str | None]]:
    if not results:
        return []

    semaphore = asyncio.Semaphore(4)
    async with httpx.AsyncClient(timeout=60, follow_redirects=True) as client:
        scraped_results = await asyncio.gather(
            *(
                _scrape_result(client, semaphore, result)
                for result in results[:5]
                if isinstance(result, Mapping)
            )
        )

    return [result for result in scraped_results if result is not None]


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
