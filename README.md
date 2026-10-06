# 💵 Budget

A simple, private budget tracker. Log a spend the moment money goes out, watch each
month's total build up by category, and see how categories trend month to month.
Everything is one `index.html` — no accounts, no server, no build step. Your data
lives in your browser (with optional cross-device sync).

## Features

- **Log a spend** — amount, category, date (defaults to today), and an optional note.
- **This month** — the current month's total plus a per-category breakdown with
  share bars; step to any other month with the ‹ › arrows.
- **This month by category** — a bar chart of the selected month's spending, one bar
  per category (highest first, colour-matched to the breakdown); follows the ‹ ›
  arrows, defaulting to the current month.
- **Month to month** — a stacked bar chart of the last 6 months, one colour per
  category, so you can see both the monthly total and where the money went.
- **Recent entries** — your latest logged spends, each deletable with one tap.
- **Editable categories** — starts with Groceries, Food Out, Entertainment, Monthly
  Housing, and Monthly Other; add, rename, or remove your own from *Manage categories*.
- **Export CSV** — one row per spend across all history (`date, category, amount,
  note`), ready for Excel / Google Sheets / pivot tables.
- **Cloud sync (optional)** — tap **⇅ Sync** and set the *same* secret code on every
  device; entries, deletes, and categories then merge automatically across them. Leave
  it off to stay fully local. Your sync code is the only key to your data — treat it
  like a password.
- **Backup / Restore** — download your whole dataset as JSON and load it back later
  (a manual alternative to sync, and a portable archive of your data).
- **Installable PWA** — "Add to Home Screen" for an app-like, offline-capable icon.

## Project layout

```
index.html               The entire app — HTML + CSS + JS inline
vendor/chart.umd.min.js  Vendored Chart.js 4.4.1 (offline copy, no CDN)
manifest.json            PWA manifest (installable metadata)
sw.js                    Service worker (cache-first app shell for offline)
icons/                   App icons (192 / 512) + apple-touch-icon.png
supabase-setup.sql       Table + sync_get/sync_put functions for optional cross-device sync
README.md                This file
HANDOFF.md               Architecture / data-shape notes for future development
```

## Running it

Just open `index.html` in a browser (double-click, or `open index.html`). Nothing to
install. The installable/offline PWA features only activate when the page is served
over http(s) — locally that's `python3 -m http.server 8000` then visit
`http://localhost:8000`, or host the folder on GitHub Pages.

## Seeing your changes on your phone

The live app is at **https://jades1.github.io/budget-app/**, already added to your
home screen (the 💵 icon). After editing the code, to get the new version onto your
phone:

1. **Bump `CACHE` in `sw.js`** (e.g. `budget-v4` → `budget-v5`) *if* you changed any
   cached asset (`index.html`, the vendored Chart.js, icons). Skip this only for
   changes to files the service worker doesn't cache. Without the bump, your phone
   keeps serving the old cached version.
2. **Push:** `git add -A && git commit -m "…" && git push`. GitHub Pages redeploys in
   ~1 minute.
3. **On your phone:** open the app from the 💵 home-screen icon. The bumped `CACHE`
   makes the service worker fetch the new version on the next launch. If it still
   looks stale, fully swipe the app closed and reopen it (iOS caches aggressively);
   as a last resort, open the URL in Safari and pull down to refresh.

Your logged spending isn't affected by updates — it lives in the browser's local
storage on each device, separate from the app code. See `DEPLOY.md` for first-time
hosting and install steps.

## Cross-device sync (optional)

Sync is off until you set a code. Tap **⇅ Sync** in the top-right, enter the *same*
secret code on every device, and your data merges automatically — entries union by id,
deletes travel as tombstones, categories union. No login: **the secret code is the
password**, so make it long and unguessable and keep it private.

**How it's wired:** the app talks to a Supabase project (`SB_URL` / `SB_KEY` near the
bottom of `index.html`) that stores everything in one `sync_state` row keyed by
`budget:<your code>`. `SB_KEY` is a *publishable* key, safe to ship in client code:
it has no direct access to the table and can only call the two functions in
`supabase-setup.sql` (`sync_get` / `sync_put`), which read or write exactly one row by
its exact code, so nobody can list rows or discover other codes. To
repoint at a different Supabase project: run `supabase-setup.sql` there, then swap
`SB_URL` / `SB_KEY`. See `../SUPABASE_NOTES.md` for auth/redirect and the free-tier
auto-pause gotchas.

> **Security note:** because access is gated only by the code, anyone who has both the
> (public) key and your code can read or overwrite your data — fine for personal use
> with a strong code, but don't treat it as private/encrypted storage.
>
> **Keep-alive:** free Supabase projects auto-pause after ~a week idle; if sync ever
> fails with a network error, the project may just be asleep — reopen it in the
> Supabase dashboard and hit **Restore**.

## Changelog

### v1.4
- **Cross-device cloud sync is back**, wired to a dedicated Supabase project via a
  publishable key. Set the same secret code on each device to keep them in sync;
  merge is commutative/idempotent so devices can't clobber each other. Restores the
  proven sync design that was removed in v1.1.

### v1.3
- Added a **This month by category** bar chart above the month-to-month view — one
  bar per category for the selected month, colour-matched to the breakdown.

### v1.2
- Added a **Food Out** category (new default, plus a one-time migration so existing
  devices pick it up automatically).

### v1.1
- Removed cross-device sync: it targeted a Supabase project that no longer exists and
  only surfaced a "Sync error". App is now purely local per-device (use Backup /
  Restore to move data). Sync can be re-added against your own Supabase project.

### v1.0
- Initial release: log spends, monthly per-category breakdown, month-to-month
  stacked chart, editable categories, CSV export, JSON backup/restore, optional
  Supabase sync, and PWA install/offline support.
