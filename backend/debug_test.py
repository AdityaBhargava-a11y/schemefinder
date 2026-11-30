import os
import httpx
from dotenv import load_dotenv

load_dotenv()

key = os.getenv("SCRAPINGDOG_API_KEY")
print("Key loaded:", bool(key), "| length:", len(key) if key else 0)

import scrapingdog_client as sc

print("Constants:", [n for n in dir(sc) if n.isupper()])

url = sc.SCRAPINGDOG_API_URL
print("Endpoint:", url)

r = httpx.get(
    url,
    params={
        "api_key": key,
        "query": "student scheme Rajasthan site:myscheme.gov.in",
        "country": "in",
    },
    timeout=60,
)
print("Status:", r.status_code)
print("Body:", r.text[:300].replace(key, "***"))
