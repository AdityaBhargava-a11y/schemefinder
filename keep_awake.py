import time
import httpx

URL = "https://schemefinder-api.onrender.com/api/health"

print("Starting keep-awake script. Press Ctrl+C to stop.")
while True:
    try:
        r = httpx.get(URL, timeout=15)
        print(f"[{time.strftime('%H:%M:%S')}] Pinged server: {r.status_code}")
    except Exception as e:
        print(f"Ping failed: {e}")
    time.sleep(300) # Wait 5 minutes
