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
- **Backup / Restore** — download your whole dataset as JSON and load it back later;
  this is also how you move data between devices (the app is per-device).
- **Installable PWA** — "Add to Home Screen" for an app-like, offline-capable icon.

> Cross-device cloud sync is not enabled in this build (the earlier version pointed at
> a retired Supabase project). `supabase-setup.sql` is kept for wiring the app to your
> own Supabase project later; until then, use Backup / Restore to move data.

## Project layout

```
index.html               The entire app — HTML + CSS + JS inline
vendor/chart.umd.min.js  Vendored Chart.js 4.4.1 (offline copy, no CDN)
manifest.json            PWA manifest (installable metadata)
sw.js                    Service worker (cache-first app shell for offline)
icons/                   App icons (192 / 512) + apple-touch-icon.png
supabase-setup.sql       Table DDL for optional cross-device sync
README.md                This file
HANDOFF.md               Architecture / data-shape notes for future development
```

## Running it

Just open `index.html` in a browser (double-click, or `open index.html`). Nothing to
install. The installable/offline PWA features only activate when the page is served
over http(s) — locally that's `python3 -m http.server 8000` then visit
`http://localhost:8000`, or host the folder on GitHub Pages.

## Cross-device sync (optional)

Sync is off until you set a code. Tap **⇅ Sync** in the top-right, enter the *same*
secret code on every device, and your data merges automatically (adds union together,
deletes stick as tombstones). The app already points at a Supabase project, so it
works out of the box; treat your sync code like a password. To use your own Supabase
project instead, run `supabase-setup.sql` there and swap `SB_URL` / `SB_KEY` in
`index.html`. See `../SUPABASE_NOTES.md` for the auth/redirect gotchas.

## Changelog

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
