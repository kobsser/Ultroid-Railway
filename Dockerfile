# Ultroid - Railway deploy (clone-on-deploy)
# Clones TeamUltroid/Ultroid at GIT_REF (branch/tag/sha, default main) at build time.
FROM python:3.11-slim

ENV GIT_REF=main \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg git mediainfo \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Default ref; Railway injects GIT_REF as a build arg at deploy time.
ARG GIT_REF=main
# Try a shallow branch/tag clone first (fast). For a raw commit SHA (no branch),
# fall back to a full clone so the SHA can be checked out.
RUN set -e \
    && (git clone --depth 1 --branch "${GIT_REF}" https://github.com/TeamUltroid/Ultroid.git /app \
        || git clone https://github.com/TeamUltroid/Ultroid.git /app) \
    && cd /app \
    && git checkout "${GIT_REF}" || true

RUN pip install --upgrade pip \
    && pip install -r requirements.txt

# startup sources .env if present, else uses process env (Railway injects vars),
# then runs `python3 -m pyUltroid` (or multi_client.py when SESSION1..5 set).
CMD ["bash", "startup"]
