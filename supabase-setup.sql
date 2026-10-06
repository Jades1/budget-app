-- Budget app: optional cross-device sync, Supabase setup.
-- Paste into your Supabase project's SQL editor.
--
-- The whole app state (categories + entries + tombstones) lives in ONE jsonb row of
-- public.sync_state, keyed by "budget:<your secret sync code>".
--
-- Access model: the publishable key shipped in index.html has NO access to the table
-- itself (no policies, table privileges revoked). The app reaches its row only through
-- two SECURITY DEFINER functions, sync_get and sync_put, each of which touches exactly
-- one row by its exact code. Nobody can list rows or discover other codes; a row is
-- reachable only by someone who already knows its full code, so treat your sync code
-- like a password (long and unguessable).
--
-- HOW TO RUN
--   Fresh project: run the table block, STEP 1 and STEP 2 together.
--   Existing project (table and old open policies already there):
--     1. run STEP 1 (additive, safe any time; the old app keeps working);
--     2. deploy the index.html that calls rpc/sync_get and rpc/sync_put, and confirm
--        sync works on a device running it;
--     3. run STEP 2 (locks the table; any copy of the app still using the old
--        direct table calls stops syncing).

create table if not exists public.sync_state (
  code       text primary key,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.sync_state enable row level security;


-- =====================================================================================
-- STEP 1 (additive): the two access functions.
-- =====================================================================================

create or replace function public.sync_get(p_code text)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select data from public.sync_state where code = p_code;
$$;

create or replace function public.sync_put(p_code text, p_data jsonb)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if p_code is null or length(p_code) < 8 or length(p_code) > 200 then
    raise exception 'sync_put: code must be 8 to 200 characters';
  end if;
  if p_data is null then
    raise exception 'sync_put: data is required';
  end if;
  if octet_length(p_data::text) > 5 * 1024 * 1024 then
    raise exception 'sync_put: data exceeds 5 MB';
  end if;

  insert into public.sync_state (code, data, updated_at)
  values (p_code, p_data, now())
  on conflict (code) do update
    set data = excluded.data, updated_at = now();
end;
$$;

revoke all on function public.sync_get(text) from public;
revoke all on function public.sync_put(text, jsonb) from public;
grant execute on function public.sync_get(text) to anon, authenticated;
grant execute on function public.sync_put(text, jsonb) to anon, authenticated;


-- =====================================================================================
-- STEP 2 (lock the table): run ONLY after the new index.html is live and verified.
-- =====================================================================================

drop policy if exists "anon read"   on public.sync_state;
drop policy if exists "anon insert" on public.sync_state;
drop policy if exists "anon update" on public.sync_state;

alter table public.sync_state enable row level security;
revoke all on public.sync_state from anon, authenticated;
