# ItRemembers Backend

Minimal FastAPI backend for MVP foundation:

- config loading from `.env`
- MongoDB connection and health checks
- token encryption helper
- Google OAuth start/callback routes

## Run

```powershell
cd backend
python -m pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

## Endpoints

- `GET /health`
- `GET /health/db`
- `GET /auth/google/start`
- `GET /auth/google/callback`
