Project: SchemeFinder backend. Python 3.12, FastAPI, httpx, pydantic v2.
Never hardcode API keys; read them from .env with python-dotenv.
API field names must match the contract exactly: query_id, generated_at,
schemes[id, name, level, category, summary, why_you_qualify, eligibility,
benefits, deadline, documents_required, official_url, source_domain,
last_verified, match_score], disclaimer.
Errors return JSON {"error": "message"}.
Keep code simple, commented, and beginner-friendly.
