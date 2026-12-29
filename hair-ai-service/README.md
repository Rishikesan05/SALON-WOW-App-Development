# hairstyle--recommendation-ai

FastAPI service for Salon WOW: checks a selfie (face detection, not recognition),
asks Gemini for hairstyle suggestions, and can preview one style.

Flutter -> NestJS (login, credits) -> this service -> Gemini

## Run (Python 3.12)
    python run.py          # Windows: py -3.12 run.py

The first run installs everything and creates `.env`. Add your Gemini key to
`GEMINI_API_KEY`, run it again and open http://localhost:8000. Paste the
`SERVICE_API_KEY` value from `.env` into the page.

Tests: `.venv/bin/python -m pip install -r requirements-dev.txt`, then
`.venv/bin/python -m pytest` (Windows: `.venv\\Scripts\\python`).

## API (send header X-API-Key)
| Route | Input (multipart) |
|---|---|
| GET /health | none, no key |
| POST /validate-face | photo |
| POST /analyze | photo, services (JSON), preference |
| POST /try-on | photo, style |

## Rules
- NestJS takes a credit only after a 200 response.
- The app must get consent and confirm the user is 18+.
- Use the Gemini paid tier before real customers upload photos.
- Never commit .env.
