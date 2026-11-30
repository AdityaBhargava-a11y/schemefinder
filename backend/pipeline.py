import copy
import json
import re
import time
import unicodedata
from datetime import date
from hashlib import sha256
from pathlib import Path
from urllib.parse import urlsplit

from llm import extract_schemes
from scraper import scrape_many
from scrapingdog_client import find_schemes

CACHE_TTL_SECONDS = 60 * 60
FALLBACK_FILE = Path(__file__).with_name("fallback_schemes.json")
_search_cache: dict[str, tuple[float, list[dict]]] = {}


def _age_band(age: object) -> str:
    try:
        age_value = int(age)
    except (TypeError, ValueError):
        return "unknown"

    if age_value < 18:
        return "under-18"
    if age_value <= 25:
        return "18-25"
    if age_value <= 35:
        return "26-35"
    if age_value <= 45:
        return "36-45"
    if age_value < 60:
        return "46-59"
    return "60+"


def _cache_key(profile: dict) -> str:
    values = [
        _age_band(profile.get("age")),
        profile.get("state", ""),
        profile.get("education", ""),
        profile.get("income_range", ""),
        profile.get("category", ""),
        profile.get("occupation", ""),
        profile.get("disability", False),
        profile.get("language", "en"),
    ]
    serialized = json.dumps(values, sort_keys=True, default=str)
    return sha256(serialized.encode("utf-8")).hexdigest()


def _string_list(value: object) -> list[str]:
    if not isinstance(value, list):
        return []
    return [item.strip() for item in value if isinstance(item, str) and item.strip()]


def _page_url_for_scheme(scheme: dict, pages: list[dict], index: int) -> str:
    name = scheme.get("name")
    if isinstance(name, str) and name.strip():
        normalized_name = name.casefold().strip()
        for page in pages:
            page_title = page.get("title", "")
            page_text = page.get("text", "")
            searchable_text = " ".join(
                value for value in (page_title, page_text) if isinstance(value, str)
            ).casefold()
            if normalized_name in searchable_text:
                page_url = page.get("url")
                if isinstance(page_url, str) and page_url.strip():
                    return page_url.strip()

    if index < len(pages):
        page_url = pages[index].get("url")
        if isinstance(page_url, str) and page_url.strip():
            return page_url.strip()
    return ""


def _source_domain(official_url: str) -> str:
    try:
        return urlsplit(official_url).hostname or ""
    except ValueError:
        return ""


def _slug(name: str) -> str:
    normalized_name = unicodedata.normalize("NFKC", name).casefold()
    return re.sub(r"[\W_]+", "-", normalized_name, flags=re.UNICODE).strip("-")


def _normalize_scheme(scheme: dict, pages: list[dict], index: int) -> dict | None:
    name = scheme.get("name")
    if not isinstance(name, str) or not name.strip():
        return None
    name = name.strip()

    official_url = scheme.get("url")
    if not isinstance(official_url, str) or not official_url.strip():
        official_url = _page_url_for_scheme(scheme, pages, index)
    else:
        official_url = official_url.strip()

    level = scheme.get("level")
    if isinstance(level, str) and level.strip().casefold() == "state":
        level = "State"
    else:
        level = "Central"

    category = scheme.get("category")
    if not isinstance(category, str) or not category.strip():
        category = "General"

    summary = scheme.get("summary")
    if not isinstance(summary, str):
        summary = ""

    benefits = scheme.get("benefits")
    if isinstance(benefits, list):
        benefits = "; ".join(
            item.strip() for item in benefits if isinstance(item, str) and item.strip()
        )
    elif not isinstance(benefits, str):
        benefits = ""

    deadline = scheme.get("deadline")
    if not isinstance(deadline, str):
        deadline = None

    score = scheme.get("match_score", 0)
    try:
        match_score = int(score) if not isinstance(score, bool) else 0
    except (TypeError, ValueError, OverflowError):
        match_score = 0
    match_score = max(0, min(100, match_score))

    scheme_id = _slug(name)
    if not scheme_id:
        return None

    return {
        "id": scheme_id,
        "name": name,
        "level": level,
        "category": category.strip(),
        "summary": summary,
        "why_you_qualify": _string_list(scheme.get("why_you_qualify")),
        "eligibility": _string_list(scheme.get("eligibility")),
        "benefits": benefits.strip(),
        "deadline": deadline,
        "documents_required": _string_list(scheme.get("documents_required")),
        "official_url": official_url,
        "source_domain": _source_domain(official_url),
        "last_verified": date.today().isoformat(),
        "match_score": match_score,
    }


def _load_fallback_schemes() -> list[dict]:
    with FALLBACK_FILE.open(encoding="utf-8") as fallback_file:
        schemes = json.load(fallback_file)
    if not isinstance(schemes, list) or not all(
        isinstance(scheme, dict) for scheme in schemes
    ):
        raise ValueError("Fallback schemes file must contain a list of schemes")

    today = date.today().isoformat()
    return [
        {**scheme, "last_verified": today, "match_score": 50}
        for scheme in schemes
    ]


def _deduplicate_schemes(schemes: list[dict]) -> list[dict]:
    schemes.sort(key=lambda scheme: scheme["match_score"], reverse=True)
    unique_schemes = []
    seen_urls = set()
    seen_names = set()
    for scheme in schemes:
        if scheme["match_score"] < 30:
            continue

        official_url = scheme["official_url"].rstrip("/").casefold()
        name = scheme["name"].casefold()
        if (official_url and official_url in seen_urls) or name in seen_names:
            continue

        if official_url:
            seen_urls.add(official_url)
        seen_names.add(name)
        unique_schemes.append(scheme)
    return unique_schemes


async def run_search(profile: dict) -> list[dict]:
    key = _cache_key(profile)
    cached_entry = _search_cache.get(key)
    if cached_entry and time.monotonic() - cached_entry[0] < CACHE_TTL_SECONDS:
        return copy.deepcopy(cached_entry[1])
    _search_cache.pop(key, None)

    try:
        results = await find_schemes(profile)
        pages = await scrape_many(results)
        raw_schemes = await extract_schemes(profile, pages)
        normalized_schemes = []
        for index, scheme in enumerate(raw_schemes):
            if not isinstance(scheme, dict):
                continue
            normalized = _normalize_scheme(scheme, pages, index)
            if normalized is not None:
                normalized_schemes.append(normalized)
        schemes = _deduplicate_schemes(normalized_schemes)
    except Exception:
        schemes = []

    if not schemes:
        schemes = _load_fallback_schemes()

    _search_cache[key] = (time.monotonic(), copy.deepcopy(schemes))
    return copy.deepcopy(schemes)
