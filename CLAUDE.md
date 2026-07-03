# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Architecture

- **Single file: `index.html`** holds all HTML, CSS (`<style>`), and JS (`<script>`). No framework, no build, no npm, no bundler. Edit it directly.
- **Chart.js 4.4.1 is vendored** at `vendor/chart.umd.min.js` and loaded via a plain `<script src>` so the app works offline. Never replace it with a CDN link or add other external `<script>`/`<link>`/font URLs — offline support depends on everything being local.
- **PWA:** `manifest.json` + `sw.js` (cache-first app shell). Deep architecture notes live in `@HANDOFF.md`.

## Gotchas

- **Bump `CACHE` in `sw.js`** (e.g. `budget-v4` → `budget-v5`) whenever you change any cached asset (`index.html`, the vendored Chart.js, icons). Otherwise installed/served clients keep serving the stale cached version.
- **Data model:** one localStorage blob under key `budget.v1` — `{ categories, entries, tombstones }`. A "month" is *derived* from `entry.date` via `date.slice(0,7)` (`"YYYY-MM"`); there are no month objects. Always run imported/restored data through `normalize()`.
- **Stale docs:** the cloud-sync sections of `HANDOFF.md` and `README.md` describe a Supabase sync feature that was **removed** — the app is local-only (Backup / Restore moves data between devices). Don't reintroduce sync code from those docs without being asked.

## Deploy

Hosted on GitHub Pages at `https://jades1.github.io/budget-app/` — `git push` to update. See `DEPLOY.md` for the full flow (and remember to bump `sw.js` `CACHE` before deploying asset changes).
