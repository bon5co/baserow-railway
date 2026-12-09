# syntax=docker/dockerfile:1
# Wrapper over Baserow's all-in-one image, rolling inside the Baserow 3 line.
# Upstream publishes no `3` tag (only exact `3.0.0`-style tags and `latest`), so the scheduled
# build in .github/workflows/publish.yml resolves the newest stable 3.x.y on Docker Hub every
# week (and on every push), passes it as BASEROW_TAG, and pushes ghcr.io/bon5co/baserow-railway:3.
# The default below is the line, not a tag that exists: build through CI, or pass the arg.
# Adds: admin seeded and public sign-up disabled before the public port opens,
# Caddy bound to Railway's injected $PORT, and X-Forwarded-Proto trusted so the
# links Baserow generates are https.
ARG BASEROW_TAG=3

# upstream: baserow/baserow
FROM baserow/baserow:${BASEROW_TAG}

ARG BASEROW_TAG
LABEL org.opencontainers.image.source="https://github.com/bon5co/baserow-railway" \
      io.bon5co.baserow.upstream-tag="${BASEROW_TAG}"

COPY railway-entrypoint.sh /railway-entrypoint.sh
COPY seed_admin.py /baserow/railway_seed_admin.py
RUN chmod +x /railway-entrypoint.sh && chmod 0644 /baserow/railway_seed_admin.py

# Baked, non-deployer-facing settings. These are literals, and templateGenerate
# drops a literal default (the variable then publishes as required-and-blank),
# so they belong in the image rather than in the template's variable list.
ENV BASEROW_ADMIN_NAME=Admin \
    BASEROW_ENABLE_SECURE_PROXY_SSL_HEADER=yes \
    BASEROW_AMOUNT_OF_WORKERS=1 \
    BASEROW_AMOUNT_OF_GUNICORN_WORKERS=2 \
    BASEROW_TRIGGER_SYNC_TEMPLATES_AFTER_MIGRATION=false \
    BASEROW_BACKEND_LOG_LEVEL=WARNING \
    BASEROW_BACKEND_DEBUG=false \
    NODE_OPTIONS=--max-old-space-size=512 \
    DISABLE_VOLUME_CHECK=yes

ENTRYPOINT ["/railway-entrypoint.sh"]
CMD []
