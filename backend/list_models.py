import os
import httpx
from dotenv import load_dotenv

load_dotenv()
key = os.getenv("GROQ_API_KEY")
print("Key loaded:", bool(key))

r = httpx.get(
    "https://api.groq.com/openai/v1/models",
    headers={"Authorization": f"Bearer {key}"},
    timeout=30,
)
print("Status:", r.status_code)
if r.status_code == 200:
    for m in sorted(x["id"] for x in r.json()["data"]):
        print(m)
else:
    print(r.text[:200])
