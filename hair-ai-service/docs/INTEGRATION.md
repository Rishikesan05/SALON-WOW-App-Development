# Salon WOW Hair AI Service Integration

## Architecture

```text
Flutter Mobile App -> NestJS Backend (/api/ai/*) -> FastAPI hair-ai-service -> Gemini
```

## Backend Environment Variables (`backend/.env`)

Add these optional variables to route AI analysis, face checks, and virtual try-on through the FastAPI microservice:

```env
HAIR_AI_SERVICE_URL="http://localhost:8000"
HAIR_AI_SERVICE_API_KEY="<same SERVICE_API_KEY as hair-ai-service/.env>"
```

When omitted, NestJS falls back to direct Gemini calls using `GEMINI_API_KEY`.

## Endpoints

| Backend Route | Microservice Route | Credit Rule |
|---|---|---|
| `POST /api/ai/validate-face` | `POST /validate-face` | Free (0 credits) |
| `POST /api/ai/recommend` | `POST /analyze` | -1 credit only after 200 OK |
| `POST /api/ai/try-on` | `POST /try-on` | No credit deducted on failure |

## Local Startup

```bash
# Terminal 1: FastAPI AI microservice
cd hair-ai-service
python run.py

# Terminal 2: NestJS backend
cd backend
npm run start:dev

# Terminal 3: Flutter app
cd mobile
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```
