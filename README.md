# SchemeFinder

Discover Indian government schemes, scholarships and benefits you qualify for.

Users fill in a short profile (age, gender, state, education, income range, category, occupation, disability, language). The backend searches official sources, scrapes the pages, uses an LLM to extract matching schemes and explain why the user qualifies, and returns a ranked list. A curated fallback list is used when the live search returns too little.

## Project structure

    backend/    FastAPI service (search, scraping, LLM extraction)
    frontend/   Flutter app (web, Windows, Linux, Android)

## Tech stack

- Backend: Python, FastAPI, httpx, Scrapingdog (search and scraping), Groq (LLM)
- Frontend: Flutter, Provider, speech_to_text, shared_preferences
- Hosting: Render (backend)

## Run the backend locally

    cd backend
    python3 -m venv .venv
    source .venv/bin/activate
    pip install -r requirements.txt
    cp .env.example .env        # then add your real keys
    uvicorn main:app --reload --port 8000

## Run the frontend

    cd frontend
    flutter pub get
    flutter run -d linux --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=http://localhost:8000

Without the --dart-define flags the app uses the URL in lib/config.dart. Set USE_MOCK=true to use built-in sample data with no backend.

## Build a Windows app (run on Windows)

    cd frontend
    flutter build windows --release

The output is in frontend/build/windows/x64/runner/Release/. Share the whole Release folder.

## API

GET /api/health returns {"status": "ok"}

POST /api/search takes JSON with: age, gender, state, education, income_range, category, occupation, disability, description (optional), language. It returns query_id, generated_at, schemes[] and disclaimer.

## Deployment (Render)

- Root directory: backend
- Build command: pip install -r requirements.txt
- Start command: uvicorn main:app --host 0.0.0.0 --port $PORT
- Environment variables: SCRAPINGDOG_API_KEY, GROQ_API_KEY

## Disclaimer

This app gives general information, not an eligibility decision. Scheme rules, benefits and deadlines change, so always confirm on the official portal.

## License

MIT
