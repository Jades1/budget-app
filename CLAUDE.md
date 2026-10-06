# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Architecture

- **Single file: `index.html`** holds all HTML, CSS (`<style>`), and JS (`<script>`). No framework, no build, no npm, no bundler. Edit it directly.
- **Chart.js 4.4.1 is vendored** at `vendor/chart.umd.min.js` and loaded via a plain `<script src>` so the app works offline. Never replace it with a CDN link or add other external `<script>`/`<link>`/font URLs — offline support depends on everything being local.
- **PWA:** `manifest.json` + `sw.js` (cache-first app shell). Deep architecture notes live in `@HANDOFF.md`.

## Gotchas

- **Bump `CACHE` in `sw.js`** (e.g. `budget-v4` → `budget-v5`) whenever you change any cached asset (`index.html`, the vendored Chart.js, icons). Otherwise installed/served clients keep serving the stale cached version.
- **Data model:** one localStorage blob under key `budget.v1` — `{ categories, entries, tombstones }`. A "month" is *derived* from `entry.date` via `date.slice(0,7)` (`"YYYY-MM"`); there are no month objects. Always run imported/restored data through `normalize()`.
- **Cloud sync is active** (restored in v1.4). `SB_URL` / `SB_KEY` near the bottom of `index.html` point at Supabase project `mzzdijjofzajbjmttcrl`; the whole state lives in one `sync_state` row keyed by `budget:<syncCode>`. `SB_KEY` is a *publishable* key — safe to commit/ship (it has no table access; it can only call the `sync_get` / `sync_put` SECURITY DEFINER functions in `supabase-setup.sql`, which touch one row by its exact code, so rows cannot be listed); never put a `service_role`/secret key in client code. Merge (`mergeState`) is commutative + idempotent — preserve that if you touch it. Free-tier Supabase auto-pauses after ~a week idle (sync then fails with a network error; restore it in the dashboard).

## Deploy

Hosted on GitHub Pages at `https://jades1.github.io/budget-app/` — `git push` to update. See `DEPLOY.md` for the full flow (and remember to bump `sw.js` `CACHE` before deploying asset changes).
