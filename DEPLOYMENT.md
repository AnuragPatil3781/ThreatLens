# Deployment Tracker - Anurag Patil

Goal: get live demo links for all 3 projects, then add them to the resume PDF and the portfolio.

| # | Project | Backend | Frontend | Live URL | Status |
|---|---|---|---|---|---|
| 1 | ThreatLens | Render (FastAPI + Postgres) | Render static site (Vite build) | https://threatlens-api-htd9.onrender.com | COMPLETE |
| 2 | Employee Management System | Render (Spring Boot + H2) | GitHub Pages / Render static | - | IN PROGRESS |
| 3 | AI Resume Analyzer | Streamlit Community Cloud | - | - | TODO |

---

## 1. ThreatLens

Repo: https://github.com/AnuragPatil3781/ThreatLens (full project at repo root: backend/, frontend/, demo_site/, collector/, nginx/, scripts/, plus new deploy/demo-stack/ and a root Dockerfile for the demo stack)

### 1a. Neon Postgres (free)
- [x] Sign up at https://neon.tech (GitHub sign-in or email)
- [x] Create a project (e.g., `threatlens`)
- [x] Create a database (e.g., `neondb`)
- [x] Copy the **connection string** (starts with `postgresql://...`)
- URL: `postgresql://neondb_owner:npg_0KpJivO4HmdZ@ep-floral-butterfly-bomt3kbs-pooler.c-11.us-east-2.aws.neon.tech/neondb?sslmode=require&channel_binding=require`

### 1b. Render Web Service (backend)
- [ ] New + -> Web Service -> connect repo `AnuragPatil3781/ThreatLens` (branch `main`)
- [ ] Name: `threatlens-api` | Region: Singapore | Root Directory: `backend`
- [ ] Runtime: Python 3 | Plan: Free
- [ ] Build Command: `pip install -r requirements.txt`
- [ ] Start Command: `alembic upgrade head && uvicorn app.main:app --host 0.0.0.0 --port $PORT`
- [ ] Environment variables:
  - `DATABASE_URL` = Neon connection string from 1a
  - `PYTHON_VERSION` = `3.12.8`
  - `ENV` = `production`
  - `JWT_SECRET` = (random string)
  - `DB_POOL_SIZE` = `5`
  - `DB_MAX_OVERFLOW` = `5`
  - `CORS_ORIGINS` = (frontend URL from 1c, fill later)
- Backend URL: `https://threatlens-api-htd9.onrender.com`
- [x] Verify: `GET https://threatlens-api-htd9.onrender.com/health` -> `{"status":"ok"}`
- [x] Verify: `GET https://threatlens-api-htd9.onrender.com/docs` loads

### 1c. Render Static Site (frontend)
- [ ] New + -> Static Site -> same repo, branch `main`
- [ ] Name: `threatlens-dashboard` | Root Directory: `frontend`
- [ ] Build Command: `npm install && npm run build`
- [ ] Publish Directory: `dist`
- [ ] Environment variables:
  - `VITE_API_URL` = `<backend URL>`
  - `VITE_WS_URL` = `wss://<backend host>/ws/alerts`
- Frontend URL:
- [ ] Fill backend `CORS_ORIGINS` with frontend URL and let it redeploy

### 1d. Demo stack (nginx + demo portal + collector) - Docker service
The repo root now has a `Dockerfile` that bundles:
- `demo_site/` (FastAPI demo portal: login, profile, admin, Attack Lab)
- `collector/collector.py` (tails the nginx JSON access log and pushes events to the backend)
- `deploy/demo-stack/start.sh` + `deploy/demo-stack/nginx.conf` (nginx fronts the portal; the access log is written to `/var/log/nginx/threatlens.json.log`)

- [ ] New + -> Docker -> connect repo `AnuragPatil3781/ThreatLens`
- [ ] Name: `threatlens-demo` | Region: Singapore | Plan: Free
- [ ] Dockerfile Path: `Dockerfile` (at repo root)
- [ ] Environment variables:
  - `THREATLENS_API_URL` = `<backend URL>`
  - `INGEST_API_KEY` = same value as backend
  - `IP_HASH_SECRET` = same value as backend
  - `PORTAL_SESSION_SECRET` = (random string)
- Notes:
  - `start.sh` renders the nginx config using Render's `$PORT`, starts uvicorn on 127.0.0.1:8080, starts the collector, then execs nginx in the foreground.
  - The portal is reachable at the service URL; sign in as `alice / demo123` or `admin / admin123` (or use "Switch user" in DEMO_MODE).
  - The Attack Lab (in the portal) fires real HTTP requests that flow into the backend as alerts.

### 1e. Populate demo data
- [ ] Run `scripts/generate_logs.py` against backend URL (locally, Python 3.14)
- [ ] Confirm alerts appear on dashboard + alerts API

Notes:
- Free Render web services sleep after ~15 min idle; first load takes ~1 min (cold start).
- Ollama is not available on Render; AI explanation/chat endpoints degrade gracefully (returns None -> no explanation). Detection, scoring, alerts, WebSocket, dashboard all work.
- Neon free tier has no expiry; `DATABASE_URL` points to the Neon connection string.

---

## 2. Employee Management System

Repos:
- Backend: https://github.com/AnuragPatil3781/Employee-Crud-backend (Spring Boot 3.3.5, Java 17, MySQL)
- Frontend: https://github.com/AnuragPatil3781/Employee-CRUD-Frontend (single `index.html`, Bootstrap)

Needed changes before deploy:
- [x] Backend `pom.xml`: add H2 runtime dependency (`com.h2database:h2:2.2.224`)
- [x] Backend `application.properties`: use `spring.datasource.url=jdbc:h2:mem:testdb` and `server.port=${PORT:8082}`
- [ ] Commit/push these changes to GitHub
- [ ] Render Web Service from backend repo: build `./mvnw -B clean package -DskipTests`, start `java -jar target/crud-0.0.1-SNAPSHOT.jar`
- [ ] Update frontend `index.html`: replace 5x `http://localhost:8082/api/employee` with the Render backend URL `<backend URL>`
- [ ] Commit/push frontend; enable GitHub Pages (or Render static site)
- [ ] Verify CRUD works from live frontend

Live URLs:
- Backend:
- Frontend:

---

## 3. AI Resume Analyzer

Repo: https://github.com/AnuragPatil3781/AI-Resume-Analyzer (Python + Streamlit)

Blockers to fix first:
- [ ] `requirements.txt`: modernize from 2022 pins (streamlit 1.12.2, spacy 2.3.5, numpy 1.23.2, pdfminer3, pyresparser 1.0.6) → use streamlit 1.28+, spacy 3.6+, pdfminer.six, streamlit-tags, plotly, pandas, nltk; guard `pyresparser` import
- [ ] `App.py`: replace `pymysql.connect(host='localhost', ...)` with fallback/conditional DB; guard admin section so it doesn't crash without local MySQL `cvv`
- [ ] `en_core_web_sm` spaCy model must be installed (`python -m spacy download en_core_web_sm`); replace `pyresparser` with custom parsing using pdfminer.six + nltk if needed

Plan:
- [ ] Create modernized `requirements.txt` with compatible versions for Streamlit Cloud
- [ ] Fix `App.py` to guard the MySQL-dependent admin section
- [ ] Push to GitHub, connect repo at share.streamlit.io (main file `App.py`)
- [ ] Verify live app

Live URL:
