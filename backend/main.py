from datetime import date
from uuid import uuid4

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from starlette.exceptions import HTTPException as StarletteHTTPException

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
    why_you_qualify: str
    eligibility: str
    benefits: list[str]
    deadline: str
    documents_required: list[str]
    official_url: str
    source_domain: str
    last_verified: str
    match_score: float


class SearchResponse(BaseModel):
    query_id: str
    generated_at: str
    schemes: list[Scheme]
    disclaimer: str


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(
    request: Request, exc: RequestValidationError
) -> JSONResponse:
    return JSONResponse(status_code=422, content={"error": "Invalid request"})


@app.exception_handler(StarletteHTTPException)
async def http_exception_handler(
    request: Request, exc: StarletteHTTPException
) -> JSONResponse:
    message = str(exc.detail) if exc.detail else "Request failed"
    return JSONResponse(status_code=exc.status_code, content={"error": message})


@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception) -> JSONResponse:
    message = str(exc) or "An unexpected error occurred"
    return JSONResponse(status_code=500, content={"error": message})


@app.get("/api/health")
async def health_check() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/api/search", response_model=SearchResponse)
async def search_schemes(search: SearchRequest) -> SearchResponse:
    today = date.today().isoformat()
    return SearchResponse(
        query_id=str(uuid4()),
        generated_at=today,
        schemes=[
            Scheme(
                id="pm-kisan",
                name="Pradhan Mantri Kisan Samman Nidhi (PM-KISAN)",
                level="Central",
                category="Agriculture",
                summary=(
                    "Provides eligible landholding farmer families with income "
                    "support in three installments each year."
                ),
                why_you_qualify=(
                    "You may qualify if you are part of an eligible landholding "
                    "farmer family and meet the scheme's exclusion criteria."
                ),
                eligibility=(
                    "Landholding farmer families with cultivable land, subject "
                    "to exclusions for specified higher-income and government "
                    "service categories."
                ),
                benefits=[
                    "₹6,000 per year, paid in three equal installments "
                    "subject to eligibility and verification."
                ],
                deadline="No fixed annual application deadline; check the official portal.",
                documents_required=[
                    "Aadhaar",
                    "Bank account details",
                    "Land ownership records",
                ],
                official_url="https://pmkisan.gov.in/",
                source_domain="pmkisan.gov.in",
                last_verified=today,
                match_score=0.91,
            ),
            Scheme(
                id="pmay-g",
                name="Pradhan Mantri Awaas Yojana - Gramin (PMAY-G)",
                level="Central",
                category="Housing",
                summary=(
                    "Supports eligible rural households that are houseless or "
                    "living in inadequate housing to construct a pucca house."
                ),
                why_you_qualify=(
                    "You may qualify if your rural household is identified as "
                    "eligible under the scheme's housing deprivation criteria."
                ),
                eligibility=(
                    "Rural households are selected using the scheme's "
                    "deprivation criteria and verified beneficiary lists."
                ),
                benefits=[
                    "Financial assistance for constructing a pucca house, "
                    "with amounts determined by location and current guidelines."
                ],
                deadline="Selection and application timelines vary by location.",
                documents_required=[
                    "Aadhaar",
                    "Bank account details",
                    "Household and rural residence details",
                ],
                official_url="https://pmayg.nic.in/",
                source_domain="pmayg.nic.in",
                last_verified=today,
                match_score=0.84,
            ),
            Scheme(
                id="nsap-ignoa",
                name="Indira Gandhi National Old Age Pension Scheme (IGNOAPS)",
                level="Central",
                category="Social Security",
                summary=(
                    "Provides pension assistance to eligible older people from "
                    "households identified as living below the poverty line."
                ),
                why_you_qualify=(
                    "You may qualify if you meet the age and household criteria; "
                    "state authorities confirm eligibility and pension amounts."
                ),
                eligibility=(
                    "People aged 60 or above from households identified as "
                    "below the poverty line, subject to applicable rules."
                ),
                benefits=[
                    "Monthly pension assistance; the central contribution and "
                    "any state top-up depend on age and state rules."
                ],
                deadline="No fixed annual application deadline; contact the local authority.",
                documents_required=[
                    "Age proof",
                    "BPL or household eligibility proof",
                    "Bank or post office account details",
                ],
                official_url="https://nsap.nic.in/",
                source_domain="nsap.nic.in",
                last_verified=today,
                match_score=0.78,
            ),
        ],
        disclaimer=(
            "This is general information, not an eligibility decision. Scheme "
            "rules, benefits, documents, and deadlines may change; confirm "
            "details with the official portal or local authority."
        ),
    )
