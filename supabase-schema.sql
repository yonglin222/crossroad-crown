-- Crossroad Crown Supabase schema (prototype)
create extension if not exists pgcrypto;
create table if not exists public.cc_rooms (
 id uuid primary key default gen_random_uuid(),
 code text not null unique check (code ~ '^[A-HJ-NP-Z2-9]{5}$'),
 host_token text not null,
 game_state jsonb not null,
 status text not null default 'waiting' check(status in ('waiting','playing','finished')),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.cc_rooms enable row level security;
drop policy if exists "cc rooms public read" on public.cc_rooms;
create policy "cc rooms public read" on public.cc_rooms for select to anon, authenticated using (true);
drop policy if exists "cc rooms public insert" on public.cc_rooms;
create policy "cc rooms public insert" on public.cc_rooms for insert to anon, authenticated with check (true);
drop policy if exists "cc rooms public update" on public.cc_rooms;
create policy "cc rooms public update" on public.cc_rooms for update to anon, authenticated using (true) with check (true);
grant select, insert, update on public.cc_rooms to anon, authenticated;


-- Enable Postgres Changes for Supabase Realtime
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'cc_rooms'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.cc_rooms;
  END IF;
END $$;
