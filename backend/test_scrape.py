import asyncio
import os
import re
from pathlib import Path

import httpx
from bs4 import BeautifulSoup
from dotenv import load_dotenv

from scraper import SCRAPINGDOG_SCRAPER_URL

load_dotenv(Path(__file__).with_name(".env"))

MYSCHEME_URL = "https://www.myscheme.gov.in/schemes/cmhess"
JAIPUR_URL = "https://jaipur.rajasthan.gov.in"


async def scrape_text_length(
    client: httpx.AsyncClient,
    api_key: str,
    url: str,
    extra_params: dict[str, str] | None = None,
) -> int:
    params = {"api_key": api_key, "url": url}
    if extra_params:
        params.update(extra_params)

    try:
        response = await client.get(SCRAPINGDOG_SCRAPER_URL, params=params)
    except httpx.HTTPError:
        raise RuntimeError("Scrapingdog request failed") from None

    if response.is_error:
        raise RuntimeError(
            f"Scrapingdog request failed with status {response.status_code}"
        )

    soup = BeautifulSoup(response.text, "html.parser")
    for tag in soup(["script", "style", "nav", "header", "footer", "form"]):
        tag.decompose()
    text = re.sub(r"\s+", " ", soup.get_text(separator=" ", strip=True)).strip()
    return len(text[:6000])


async def run_tests() -> None:
    api_key = os.getenv("SCRAPINGDOG_API_KEY")
    if not api_key:
        raise RuntimeError("SCRAPINGDOG_API_KEY is not set")

    cases = [
        ("A", MYSCHEME_URL, {}),
        ("B", MYSCHEME_URL, {"dynamic": "true"}),
        ("C", MYSCHEME_URL, {"dynamic": "true", "wait": "8000"}),
        ("Jaipur", JAIPUR_URL, {}),
    ]

    async with httpx.AsyncClient(timeout=90) as client:
        for label, url, extra_params in cases:
            length = await scrape_text_length(client, api_key, url, extra_params)
            print(f"{label}: cleaned text length = {length}")


if __name__ == "__main__":
    asyncio.run(run_tests())
