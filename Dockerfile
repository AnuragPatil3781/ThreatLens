FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    DEMO_MODE=true \
    PORTAL_SESSION_SECRET=local-demo-session-secret

# nginx is only used at runtime to emit the JSON access log the collector reads
RUN apt-get update \
    && apt-get install -y --no-install-recommends nginx \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Python dependencies for the demo portal
COPY demo_site/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Demo portal: FastAPI app + Jinja templates + static assets
COPY demo_site/app.py ./
COPY demo_site/templates ./templates
COPY demo_site/static ./static

# Log collector (stdlib only)
COPY collector/collector.py /collector.py

# Runtime files for the bundled demo stack
COPY deploy/demo-stack/nginx.conf /etc/nginx/nginx.conf.template
COPY deploy/demo-stack/start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 8080

CMD ["/start.sh"]
