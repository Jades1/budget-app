# Budget — developer handoff

A living summary so a fresh session can pick up development instantly. Modeled on the
`Better_habits_app` single-file pattern.

## Architecture
- **One file: `index.html`** holds all HTML, CSS (in `<style>`), and JS (in `<script>`).
  No framework, no build, no npm. Only dependency is **Chart.js 4.4.1**, vendored at
  `vendor/chart.umd.min.js` (loaded via plain `<script src>`, so it works offline).
- **PWA:** `manifest.json` + `sw.js` (cache-first app shell). Bump `CACHE` in `sw.js`
  whenever a cached asset changes, or clients keep the stale version.
- **Styling:** hand-rolled CSS with `:root` custom properties (dark theme). Layout is
  card-based, `max-width: 760px` centered — same palette/vocabulary as the habits app.

## Data model (localStorage key `budget.v1`, one JSON blob)
```js
{
  categories: ["Groceries", "Entertainment", "Monthly Housing", "Monthly Other"],
  entries: [ { id, amount, category, date: "YYYY-MM-DD", note, ts } ],  // ts = ms epoch
  tombstones: { entries: { "<id>": "<ISO ts>" } }                        // deleted ids
}
```
- Month is **derived** from `entry.date` (`date.slice(0,7)` → `"YYYY-MM"`); there are no
  separate month objects.
- `normalize(data)` coerces any stored/remote blob into a valid state (defaults
  categories, parses/rounds amounts to cents, drops non-numeric amounts, fixes bad
  dates to today). Always run remote/imported data through it.

## Key functions
- **Storage:** `load()`, `saveLocal()`, `save()` (= saveLocal + `schedulePush()`).
- **Mutations:** `addEntry`, `deleteEntry` (writes a tombstone), `addCategory`,
  `renameCategory` (rewrites matching entries + bumps their `ts`), `removeCategory`
  (blocked while the category is in use).
- **Rendering:** `render()` fans out to `renderCategorySelect`, `renderMonth`
  (breakdown bars for `viewMonth`), `renderRecent` (latest 25), `renderChart`
  (stacked bar, last 6 months via `recentMonths(6)`), `renderCategoriesEditor`.
- **CSV:** `exportBtn` handler builds `date,category,amount,note` rows; `csvCell()`
  quotes/escapes commas, quotes, and newlines.

## Sync (optional, off by default)
- Same row shape as the habits app: one Supabase row in `sync_state(code, data, updated_at)`
  keyed by **`"budget:" + syncCode`** (the `budget:` prefix namespaces it so it never
  collides with other apps sharing the same table/project — see `rowCode()`).
- Access is through two rpc functions, never the table: `pullRemote()` POSTs
  `{p_code}` to `rest/v1/rpc/sync_get` (returns the row's jsonb or null) and
  `pushRemote()` POSTs `{p_code, p_data}` to `rest/v1/rpc/sync_put` (upsert). The table
  has no anon/authenticated policies or grants (`supabase-setup.sql`), so rows cannot
  be listed; `sync_put` rejects codes outside 8 to 200 chars and data over 5 MB.
- `mergeState(a, b)` is **commutative + idempotent**: entries union by `id` (later `ts`
  wins), tombstoned ids are dropped permanently, category lists union (case-insensitive).
- `canon(s)` is a deterministic string used to detect real changes. **Categories are
  sorted inside `canon` only** (change-detection), so two devices that added the same
  categories in different orders don't ping-pong pushes. Display order is left as-is.
- `reconcile(remote)` merges remote into local, adopts if changed, and pushes back if
  local holds data the remote lacks. Near-live via 8s visible-tab polling +
  pull-on-focus/visibilitychange. `schedulePush()` debounces pushes 700ms after edits.
- **Design note:** a delete is permanent for that `id` — a later touch of the same id
  (e.g. a category rename bumping `ts`) cannot resurrect it, because ids are never
  reused (every add gets a fresh `uid()`).

## How to test
- Logic (no browser needed): the scratchpad `test.cjs` extracts the real function
  source from `index.html` by brace-matching and asserts on `normalize`, month math,
  `recentMonths`, `fmt`, `csvCell`, and `mergeState` (commutativity, idempotence,
  tombstone permanence). 23 assertions, all green as of v1.0.
- Manual: open `index.html`, add spends across categories and 2+ months, switch months,
  check the chart, export CSV, delete an entry, reload (persistence), and — with a sync
  code set on two browsers — confirm merges and deletes propagate.

## Backlog / ideas
- Monthly budget targets per category with over/under indicators.
- Currency selector (currently `$` via `toLocaleString`).
- Edit an existing entry (today you delete + re-add).
- Category reordering (drag) — would need order-aware sync, not just union.
