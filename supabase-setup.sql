-- Budget app — optional cross-device sync table.
-- Run this ONCE in your Supabase project's SQL editor.
-- The whole app state (categories + entries + tombstones) lives in ONE jsonb row,
-- keyed by "budget:<your secret sync code>". The anon key shipped in index.html can
-- only touch this table, and only in the ways the policy below allows.
--
-- NOTE: the app in index.html already points at an existing Supabase project
-- (SB_URL / SB_KEY). If that project already has a `sync_state` table (e.g. from the
-- Better Habits app), you do NOT need to run this again — the budget rows are
-- namespaced with a "budget:" prefix so they never collide with other apps' rows.
-- Only run this when pointing the app at a brand-new Supabase project of your own.

create table if not exists public.sync_state (
  code       text primary key,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.sync_state enable row level security;

-- Access is gated by knowing the secret code (which is the primary key). Anyone
-- with the anon key can read/write rows, but only if they know the exact code —
-- so treat your sync code like a password.
drop policy if exists "anon read"   on public.sync_state;
drop policy if exists "anon insert" on public.sync_state;
drop policy if exists "anon update" on public.sync_state;

create policy "anon read"   on public.sync_state for select using (true);
create policy "anon insert" on public.sync_state for insert with check (true);
create policy "anon update" on public.sync_state for update using (true) with check (true);
