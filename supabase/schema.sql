-- Crossroad Crown: Supabase multiplayer schema
-- Run this in Supabase SQL Editor after enabling Anonymous sign-ins.
create extension if not exists pgcrypto;

create table if not exists public.cc_rooms (
  id uuid primary key default gen_random_uuid(),
  room_code text not null unique check (room_code ~ '^[A-Z0-9]{6}$'),
  host_user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'waiting' check (status in ('waiting','playing','finished')),
  game_state jsonb not null default '{}'::jsonb,
  seat_config jsonb not null default '[]'::jsonb,
  revision bigint not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists cc_rooms_code_idx on public.cc_rooms(room_code);
alter table public.cc_rooms enable row level security;

drop policy if exists "room members can read rooms" on public.cc_rooms;
create policy "room members can read rooms"
on public.cc_rooms for select to authenticated
using (
  host_user_id = auth.uid()
  or exists (
    select 1 from jsonb_array_elements(coalesce(seat_config,'[]'::jsonb)) s
    where s->>'user_id' = auth.uid()::text
  )
);

drop policy if exists "authenticated users create own rooms" on public.cc_rooms;
create policy "authenticated users create own rooms"
on public.cc_rooms for insert to authenticated
with check (host_user_id = auth.uid());

drop policy if exists "host updates room" on public.cc_rooms;
create policy "host updates room"
on public.cc_rooms for update to authenticated
using (host_user_id = auth.uid())
with check (host_user_id = auth.uid());

create or replace function public.cc_join_room(p_code text, p_display_name text)
returns public.cc_rooms
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.cc_rooms;
  seats jsonb;
begin
  select * into r from public.cc_rooms where room_code = upper(p_code) for update;
  if not found then raise exception 'ROOM_NOT_FOUND'; end if;
  if r.status = 'finished' then raise exception 'ROOM_FINISHED'; end if;

  seats := coalesce(r.seat_config, '[]'::jsonb);
  if not exists (select 1 from jsonb_array_elements(seats) s where s->>'user_id' = auth.uid()::text)
  then
    if jsonb_array_length(seats) >= 4 then raise exception 'ROOM_FULL'; end if;
    seats := seats || jsonb_build_array(jsonb_build_object(
      'user_id', auth.uid(), 'name', left(coalesce(nullif(trim(p_display_name),''),'Player'),24),
      'kind','human','connected',true
    ));
    update public.cc_rooms set seat_config = seats, updated_at = now() where id = r.id returning * into r;
  end if;
  return r;
end;
$$;

grant execute on function public.cc_join_room(text,text) to authenticated;
grant select, insert, update on public.cc_rooms to authenticated;

-- Realtime is used for low-latency state notifications. Persisted game_state is
-- the reconnect snapshot; only the room host writes canonical game state.
