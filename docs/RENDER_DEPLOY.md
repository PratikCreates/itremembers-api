# Render Deploy

## Goal
Deploy the FastAPI backend to Render so Google OAuth can use a stable public HTTPS callback URL.

## Files
- `render.yaml`
- `backend/requirements.txt`

## Render Service
- Service name:
  - `itremembers-api`
- Root directory:
  - `backend`
- Build command:
  - `pip install -r requirements.txt`
- Start command:
  - `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
- Health check path:
  - `/health`

## Required Render Environment Variables
- `APP_JWT_SECRET`
- `TOKEN_ENCRYPTION_KEY`
- `MONGODB_URI`
- `GOOGLE_OAUTH_CLIENT_ID`
- `GOOGLE_OAUTH_CLIENT_SECRET`
- `GOOGLE_OAUTH_REDIRECT_URI`
- `NEBIUS_API_KEY`

## Deploy Steps
1. Push the repo to GitHub.
2. In Render, create a new `Blueprint` or `Web Service` from the repo.
3. Confirm it picks up `render.yaml`.
4. Set all required environment variables in Render.
5. Deploy.
6. Open the deployed `/health` endpoint and verify it returns:
   - `{"status":"ok","service":"itremembers-api"}`

## Google OAuth After Deploy
Assume your Render backend URL is:
- `https://itremembers-api.onrender.com`

Then set:
- `GOOGLE_OAUTH_REDIRECT_URI=https://itremembers-api.onrender.com/auth/google/callback`

Also add this exact URI to the Google OAuth client:
- `https://itremembers-api.onrender.com/auth/google/callback`

## Emulator/App URLs
Once deployed, the Flutter app can keep using the local backend for most dev work, but for Google auth it should call the deployed backend URL for:
- `/auth/google/start`
- `/auth/google/callback`

If needed, set Flutter build defines later for:
- `ITREMEMBERS_GOOGLE_START_URL`
- `ITREMEMBERS_API_URL`

## Notes
- Render free instances can be slow on cold start. That is acceptable for MVP auth testing, but it will add latency to the first request.
- Gmail consent is still required. Deploying the backend only fixes callback reachability and reliability.
