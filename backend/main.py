import asyncio
import os
import re
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import unquote
from uuid import uuid4

from dotenv import load_dotenv
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from starlette.exceptions import HTTPException as StarletteHTTPException

from pipeline import run_search

load_dotenv(Path(__file__).with_name(".env"))

app = FastAPI(title="SchemeFinder API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class SearchRequest(BaseModel):
    age: int
    gender: str
    state: str
    education: str
    income_range: str
    category: str
    occupation: str
    disability: bool
    description: str | None = None
    language: str = "en"


class Scheme(BaseModel):
    id: str
    name: str
    level: str
    category: str
    summary: str
    why_you_qualify: list[str]
    eligibility: list[str]
    benefits: str
    deadline: str | None
    documents_required: list[str]
    official_url: str
    source_domain: str
    last_verified: str
    match_score: int
    how_to_apply: str = ""


class SearchResponse(BaseModel):
    query_id: str
    generated_at: str
    schemes: list[Scheme]
    disclaimer: str


def _safe_error_message(error: object) -> str:
    message = str(error) or "Internal server error"
    for key_name in ("SCRAPINGDOG_API_KEY", "GROQ_API_KEY"):
        api_key = os.getenv(key_name)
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


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(
    request: Request, exc: RequestValidationError
) -> JSONResponse:
    return JSONResponse(status_code=500, content={"error": "Invalid request"})


@app.exception_handler(StarletteHTTPException)
async def http_exception_handler(
    request: Request, exc: StarletteHTTPException
) -> JSONResponse:
    return JSONResponse(
        status_code=500,
        content={"error": _safe_error_message(exc.detail)},
    )


@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception) -> JSONResponse:
    return JSONResponse(
        status_code=500,
        content={"error": _safe_error_message(exc)},
    )


@app.get("/api/health")
async def health_check() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/api/search", response_model=SearchResponse)
async def search_schemes(search: SearchRequest) -> SearchResponse:
    schemes = await asyncio.wait_for(run_search(search.model_dump()), timeout=85)
    return SearchResponse(
        query_id=uuid4().hex[:8],
        generated_at=datetime.now(timezone.utc).isoformat(),
        schemes=schemes,
        disclaimer=(
            "This is general information, not an eligibility decision. Scheme "
            "rules, benefits, documents, and deadlines may change; confirm "
            "details with the official portal or local authority."
        ),
    )
