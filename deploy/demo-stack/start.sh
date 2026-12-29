#!/bin/sh
set -e

# ---- defaults (override with Render env vars) ----
export DEMO_MODE="${DEMO_MODE:-true}"
export PORTAL_SESSION_SECRET="${PORTAL_SESSION_SECRET:-local-demo-session-secret}"
export THREATLENS_API_URL="${THREATLENS_API_URL:-http://localhost:8002}"
export INGEST_API_KEY="${INGEST_API_KEY:-local-demo-ingest-key}"
export IP_HASH_SECRET="${IP_HASH_SECRET:-local-demo-ip-hash-key}"
export SOURCE_ID="${SOURCE_ID:-demo-portal}"
export SOURCE_NAME="${SOURCE_NAME:-Sentinel demo portal}"
export LOGIN_PATHS="${LOGIN_PATHS:-/login,/demo/auth-attempt}"
export COLLECTOR_LOG_PATH="${COLLECTOR_LOG_PATH:-/var/log/nginx/threatlens.json.log}"
export COLLECTOR_STATE_PATH="${COLLECTOR_STATE_PATH:-/tmp/state}"

# Render gives the service a PORT; nginx must listen on it
PORT="${PORT:-8080}"

# Make sure the access-log directory exists
mkdir -p /var/log/nginx

# Render the nginx config with the real port
sed "s/__PORT__/${PORT}/g" /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

# Start the demo portal (uvicorn) bound to localhost; nginx fronts it publicly
python -m uvicorn app:app --host 127.0.0.1 --port 8080 >/tmp/uvicorn.log 2>&1 &

# Wait for the portal health endpoint
python - <<'PY'
import sys, time, urllib.request
for _ in range(150):
    try:
        urllib.request.urlopen("http://127.0.0.1:8080/health", timeout=1)
        sys.exit(0)
    except Exception:
        time.sleep(0.2)
sys.exit("demo portal failed to start")
PY

# Start the log collector (tails the nginx JSON access log and pushes events to the backend)
python /collector.py >/tmp/collector.log 2>&1 &

# Hand over to nginx (stays in foreground)
exec nginx -g 'daemon off;' -c /etc/nginx/nginx.conf
