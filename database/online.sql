-- Geo Battle online foundation (Supabase)
-- Run once in Supabase Dashboard -> SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.gb_rooms (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[A-Z0-9]{6}$'),
  host_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'waiting' check (status in ('waiting','in_progress','finished')),
  state jsonb not null default '{"phase":"lobby","round":1}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.gb_room_players (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.gb_rooms(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  commander_name text not null default 'COMMANDER',
  nation text not null default 'india',
  is_ready boolean not null default false,
  joined_at timestamptz not null default now(),
  unique(room_id,user_id)
);

create table if not exists public.gb_territory_claims (
  tile_id integer primary key check (tile_id between 0 and 1000),
  owner_nation text not null,
  owner_user uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

alter table public.gb_rooms enable row level security;
alter table public.gb_room_players enable row level security;
alter table public.gb_territory_claims enable row level security;

grant select, insert, update, delete on public.gb_rooms to authenticated;
grant select, insert, update, delete on public.gb_room_players to authenticated;
grant select, insert, update on public.gb_territory_claims to authenticated;

drop policy if exists "Authenticated users can view rooms" on public.gb_rooms;
create policy "Authenticated users can view rooms" on public.gb_rooms
  for select to authenticated using (true);
drop policy if exists "Users create rooms as themselves" on public.gb_rooms;
create policy "Users create rooms as themselves" on public.gb_rooms
  for insert to authenticated with check (host_id = auth.uid());
drop policy if exists "Only room host updates room" on public.gb_rooms;
create policy "Only room host updates room" on public.gb_rooms
  for update to authenticated using (host_id = auth.uid()) with check (host_id = auth.uid());
drop policy if exists "Only room host deletes room" on public.gb_rooms;
create policy "Only room host deletes room" on public.gb_rooms
  for delete to authenticated using (host_id = auth.uid());

drop policy if exists "Authenticated users view room players" on public.gb_room_players;
create policy "Authenticated users view room players" on public.gb_room_players
  for select to authenticated using (true);
drop policy if exists "Users join as themselves" on public.gb_room_players;
create policy "Users join as themselves" on public.gb_room_players
  for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "Users update their own room presence" on public.gb_room_players;
create policy "Users update their own room presence" on public.gb_room_players
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "Users leave their own rooms" on public.gb_room_players;
create policy "Users leave their own rooms" on public.gb_room_players
  for delete to authenticated using (user_id = auth.uid());

drop policy if exists "Authenticated users view territory map" on public.gb_territory_claims;
create policy "Authenticated users view territory map" on public.gb_territory_claims
  for select to authenticated using (true);
drop policy if exists "Users claim neutral tiles as themselves" on public.gb_territory_claims;
create policy "Users claim neutral tiles as themselves" on public.gb_territory_claims
  for insert to authenticated with check (owner_user = auth.uid());
drop policy if exists "Users update their own tile claims" on public.gb_territory_claims;
create policy "Users update their own tile claims" on public.gb_territory_claims
  for update to authenticated using (owner_user = auth.uid()) with check (owner_user = auth.uid());

do $$
begin
  alter publication supabase_realtime add table public.gb_rooms;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.gb_room_players;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.gb_territory_claims;
exception when duplicate_object then null;
end $$;
