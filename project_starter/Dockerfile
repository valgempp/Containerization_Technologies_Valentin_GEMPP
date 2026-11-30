# syntax=docker/dockerfile:1.7

# Frozen by the semester version manifest. Students may override this build
# argument only with another instructor-approved digest.
ARG PYTHON_IMAGE=python:3.12-slim@sha256:44ff437bba879d4941b710a369a8f19266aea34b29002807f0c487fabc9eec9b

FROM ${PYTHON_IMAGE} AS builder
ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONDONTWRITEBYTECODE=1
WORKDIR /build
COPY requirements.txt ./

# STUDENT-TASK(TD02): install the hash-locked dependencies into an artifact
# that can be copied into a minimal runtime stage. Do not copy application
# source before this dependency step.
RUN python -m pip install \
    --require-hashes \
    --no-cache-dir \
    --prefix=/install \
    -r requirements.txt
# STUDENT-TASK(TD02): add a separate runtime stage that:
# - consumes the same locked PYTHON_IMAGE argument;
# - accepts APP_VERSION, GIT_SHA and SOURCE_URL build arguments;
# - records OCI version, source and full Git revision labels;
# - copies only the dependency artifact and required application files;
# - creates and selects UID/GID 10001;
# - exposes port 8000 and documents SIGTERM behavior;
# - starts Gunicorn as the exec-form PID 1 command;
# - implements a bounded liveness health check.

# This builder-only scaffold is intentionally not a runnable submission.
FROM ${PYTHON_IMAGE} AS runtime

RUN apt-get update \&\& apt-get upgrade -y \&\& rm -rf /var/lib/apt/lists/*

ARG APP_VERSION=0.0.0-dev
ARG GIT_SHA=unknown
ARG SOURCE_URL=unknown

LABEL org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.revision="${GIT_SHA}" \
      org.opencontainers.image.source="${SOURCE_URL}"

ENV APP_VERSION="${APP_VERSION}" \
    GIT_SHA="${GIT_SHA}" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY --from=builder /install /usr/local

WORKDIR /app
COPY --chown=10001:10001 --chmod=644 wsgi.py gunicorn.conf.py ./
COPY --chown=10001:10001 app/ ./app/

RUN chmod -R a+rX /app

RUN groupadd --gid 10001 appuser \
    && useradd --uid 10001 --gid 10001 \
       --no-create-home --shell /usr/sbin/nologin appuser

USER 10001:10001

EXPOSE 8000

# Docker sends SIGTERM to PID 1 during a normal stop.
# Gunicorn handles SIGTERM for graceful shutdown.
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/healthz', timeout=3)" || exit 1

CMD ["gunicorn", "--config", "gunicorn.conf.py", "wsgi:application"]
