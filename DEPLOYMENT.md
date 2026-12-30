# Deployment Tracker - Anurag Patil

Goal: get live demo links for ThreatLens, then add it to the resume PDF.

| # | Project | Backend | Frontend | Live URL | Status |
|---|---|---|---|---|---|
| 1 | ThreatLens | Render (FastAPI + Postgres) | Render static site (Vite build) | https://threatlens-api-htd9.onrender.com | COMPLETE |

## 1. ThreatLens

Repo: https://github.com/AnuragPatil3781/ThreatLens

### 1a. Neon Postgres (free)
- [x] Sign up at https://neon.tech
- [x] Create project `threatlens`
- [x] Create database `neondb`
- [x] Connection string: `postgresql+psycopg://neondb_owner:npg_0KpJivO4HmdZ@ep-floral-butterfly-bomt3kbs-pooler.c-11.us-east-2.aws.neon.tech/neondb?sslmode=require`

### 1b. Render Web Service (backend)
- Name: `threatlens-api` | Region: Singapore | Plan: Free
- Build: `pip install -r requirements.txt`
- Start: `alembic upgrade head && uvicorn app.main:app --host 0.0.0.0 --port $PORT`
- DATABASE_URL: Neon connection string
- ✅ Verified: `/health` → `{"status":"ok"}`, `/docs` loads

### 1c. Render Static Site (frontend)
- Name: `threatlens-dashboard` | Root: `frontend`
- Build: `npm install && npm run build` | Publish: `dist`
- Env vars: `VITE_API_URL` = backend URL, `VITE_WS_URL` = `wss://.../ws/alerts`

Notes: Free services spin down after ~15 min idle. Neon no-expiry tier.
