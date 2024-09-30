# AGENTS.md

Config-only deployment repo: packages [subconverter](https://github.com/tindy2013/subconverter) (subscription-link → Clash/Surge/sing-box converter) as a Docker image for PaaS hosts. There is no app source, build system, or tests here — the binary comes from the prebuilt image `ghcr.io/lm-firefly/subconverter:latest` (built in the separate LM-Firefly/subconverter repo). Forked from `tindy2013/heroku-subconverter` (remote `upstream`); that upstream used `pref.ini`, this fork uses `pref.toml`.

## Branch model — read this first

One branch per deployment target; `koyeb` is the default branch. The others: `back4app`, `blitz`, `fly`, `heroku`, `railway`, `render`. Each branch is a live, independent deployment (the README deploy button pins `branch=koyeb`). They are parallel variants, not a feature hierarchy — don't merge them into each other.

All branches hold the same files; the only intended per-branch differences are:

- `base/pref.toml` → `[managed_config].managed_config_prefix` = that deployment's public URL (e.g. `https://sub.koyeb.app`)
- `Dockerfile` → the Cloudflare Analytics token in the `sed` line (each deployment has its own)
- `cloudflare-worker.js` line 2 `api` = that deployment's backend URL (the `heroku` branch has no worker file)
- platform extras only on some branches: `fly.toml` + `.github/workflows/fly-deploy.yml` (`fly`), `railway.toml` (`railway`), `.github/workflows/blitz-cloud.yml` (`blitz`), `app.json` + `heroku.yml` (`heroku`)

Shared edits must be replicated to every branch; only the values above should differ.

## Files

- `Dockerfile` — the large commented block is the retired from-source build; it is kept as reference only, do not "restore" or fix it. The live instructions: `COPY base/ /base/` overlays this repo's `base/` onto the image's full `/base` (sub-web UI, rule bases etc. come from the image, not this repo), then `sed` replaces the placeholder `cloudflare_analytics_token` in `/base/sub-web/index.html`. Runs `subconverter` with `WORKDIR /base`, listening on port **25500** (Koyeb deploy button maps `25500;http`).
- `base/pref.toml` — the entire subconverter runtime config (~2400 lines: node renames, emoji, custom groups, rulesets). Non-obvious settings:
  - `api_mode = true` — only remote subscriptions, no local file serving
  - `api_access_token = "password"` — required by the web UI for critical actions
  - `serve_file_root = "./sub-web"` — web UI is `/base/sub-web` from the image
  - `reload_conf_on_request = false` — edits to `pref.toml` need a restart/redeploy to take effect
  - `managed_config_prefix` must match the branch's public URL (see branch model)
- `cloudflare-worker.js` — optional Cloudflare Worker anti-abuse proxy in front of the backend. Before deploying, set `api` (line 2, no trailing slash) and adjust `blacklist` (blocks node-pool sites and GitHub-hosted subscription URLs). `whitelist = [".*"]` admits everyone; README notes the whitelist doesn't actually restrict anything.

## Run / verify locally

No lint, typecheck, or test toolchain exists. The only check is building and running the image:

```sh
docker build -t firefly-sub .
docker run --rm -p 25500:25500 firefly-sub
# web UI at http://127.0.0.1:25500/ ; conversion API at /sub?...
```

A cheap static sanity check on config edits: validate `base/pref.toml` as TOML.

## Gotchas

- Image updates mean bumping `FROM ghcr.io/lm-firefly/subconverter:latest` (or just redeploying); the dated note in `README.md` records which subconverter build the Dockerfile was last synced with.
- `.github/dependabot.yml` is an unfilled stub (`package-ecosystem: ""`) and is inert — don't assume Dependabot does anything here.
