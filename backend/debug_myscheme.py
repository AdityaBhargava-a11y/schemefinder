import asyncio
import os

import httpx
from bs4 import BeautifulSoup

import scraper  # loads .env

URL = "https://www.myscheme.gov.in/schemes/cmhess"


async def main():
    params = {
        "api_key": os.getenv("SCRAPINGDOG_API_KEY"),
        "url": URL,
        "dynamic": "true",
        "wait": "8000",
    }
    async with httpx.AsyncClient(timeout=90, follow_redirects=True) as client:
        try:
            r = await client.get(scraper.SCRAPINGDOG_SCRAPER_URL, params=params)
        except Exception as e:
            print("REQUEST FAILED:", type(e).__name__)
            return

    print("status:", r.status_code, "| html length:", len(r.text))
    soup = BeautifulSoup(r.text, "html.parser")
    full = " ".join(soup.get_text(" ", strip=True).split())
    print("text BEFORE removing tags:", len(full))

    for tag in soup(["script", "style", "nav", "header", "footer", "form"]):
        tag.decompose()
    cleaned = " ".join(soup.get_text(" ", strip=True).split())
    print("text AFTER removing tags:", len(cleaned))
    print("--- first 400 chars of full text ---")
    print(full[:400])


asyncio.run(main())
