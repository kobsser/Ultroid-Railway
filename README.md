# Ultroid — Railway Template (Docker, clone-on-deploy)

One-click Railway deployment for [Ultroid](https://github.com/TeamUltroid/Ultroid), the pluggable Telegram userbot (Python + Telethon).

Unlike a vendored fork, this template is **tiny**: it only contains a `Dockerfile` that clones the upstream Ultroid repo at deploy time. You always get the ref you ask for — no 17MB snapshot, no upstream secret-scanning issues.

## Deploy

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/new/template?template=https://github.com/kobsser/Ultroid-Railway)

1. Click the button (or open the [template](https://railway.com/new/template?template=https://github.com/kobsser/Ultroid-Railway)).
2. On the template page, fill the variables:
   - **GIT_REF** (optional) — branch / tag / commit SHA to deploy. Defaults to `main`.
   - **API_ID** / **API_HASH** — from [my.telegram.org](https://my.telegram.org) (or `@ScrapperRoBot`).
   - **SESSION** — Telethon/Pyrogram session string for your user account. **Required** — the bot won't start without it.
3. Add a **Redis** plugin and link it to the service (auto-fills `REDIS_URI`/`REDIS_PASSWORD`), or supply an external Redis/Mongo/Postgres URI.
4. Deploy. The build clones Ultroid at `GIT_REF` and installs deps; the worker runs `bash startup`.

## Environment variables

| Variable | Required | Notes |
|---|---|---|
| `GIT_REF` | ⚪ | Branch/tag/SHA to clone. Default `main`. |
| `API_ID` | ✅ | From my.telegram.org |
| `API_HASH` | ✅ | From my.telegram.org |
| `SESSION` | ✅ | User-account session string |
| `REDIS_URI` | ⚪ | Redis endpoint (auto from Railway Redis plugin) |
| `REDIS_PASSWORD` | ⚪ | Redis password |
| `BOT_TOKEN` | ⚪ | Assistant bot token (optional) |
| `LOG_CHANNEL` | ⚪ | Log channel/group ID (optional) |
| `DATABASE_URL` | ⚪ | PostgreSQL URL (optional) |
| `MONGO_URI` | ⚪ | MongoDB URI (optional) |

## How it runs

- `railway.json` → `DOCKERFILE` builder, start command `bash startup`, restart on failure.
- `Dockerfile` → Python 3.11 slim, installs `ffmpeg`/`git`/`mediainfo`, clones `GIT_REF`, `pip install -r requirements.txt`.
- `startup` sources `.env` if present, otherwise uses the process environment (Railway injects your variables), then runs `python3 -m pyUltroid` (or `multi_client.py` when `SESSION1..5` are set for multi-account).

## Notes / tradeoffs

- **Always-latest:** the build fetches upstream at deploy. A `main` change can alter your bot on the next rebuild — pin `GIT_REF` to a tag/SHA for reproducibility.
- **Build-time network:** requires GitHub reachable during build.
- **Not a GitHub Template repo** — Railway wires it via the deploy URL regardless.

## Credits

- Upstream: [TeamUltroid/Ultroid](https://github.com/TeamUltroid/Ultroid) (AGPL-3.0).
- Docker + Railway config added for one-click deploy.
