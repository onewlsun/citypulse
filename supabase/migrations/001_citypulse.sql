create extension if not exists pgcrypto;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  phone text,
  locale text not null default 'ru',
  created_at timestamptz not null default now()
);

create table public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  category text not null,
  district text,
  venue text not null,
  address text,
  start_at timestamptz not null,
  price_from integer not null check (price_from >= 0),
  latitude double precision,
  longitude double precision,
  image_path text,
  is_active boolean not null default true
);

create table public.seats (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  row_name text not null,
  seat_name text not null,
  price integer not null check (price >= 0),
  status text not null default 'available'
    check (status in ('available', 'held', 'sold')),
  held_by uuid references auth.users(id),
  held_until timestamptz,
  unique(event_id, row_name, seat_name)
);

create table public.reservation_groups (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  owner_id uuid not null references auth.users(id),
  expires_at timestamptz not null,
  status text not null default 'held'
    check (status in ('held', 'paid', 'cancelled', 'expired')),
  created_at timestamptz not null default now()
);

create table public.reservation_seats (
  reservation_id uuid not null references public.reservation_groups(id) on delete cascade,
  seat_id uuid not null references public.seats(id),
  primary key (reservation_id, seat_id),
  unique(seat_id)
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id),
  reservation_id uuid not null references public.reservation_groups(id),
  status text not null default 'pending'
    check (status in ('pending', 'paid', 'failed', 'refunded')),
  amount integer not null check (amount >= 0),
  payment_provider_id text,
  created_at timestamptz not null default now(),
  paid_at timestamptz
);

create table public.tickets (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id),
  user_id uuid not null references auth.users(id),
  event_id uuid not null references public.events(id),
  seat_id uuid not null references public.seats(id),
  qr_payload text not null unique,
  qr_signature text not null,
  status text not null default 'active'
    check (status in ('active', 'used', 'refunded', 'cancelled')),
  created_at timestamptz not null default now(),
  unique(seat_id)
);

alter table public.profiles enable row level security;
alter table public.events enable row level security;
alter table public.seats enable row level security;
alter table public.reservation_groups enable row level security;
alter table public.reservation_seats enable row level security;
alter table public.orders enable row level security;
alter table public.tickets enable row level security;

create policy "public events" on public.events
  for select using (is_active);

create policy "public seats" on public.seats
  for select using (true);

create policy "own profile" on public.profiles
  for all using (auth.uid() = id);

create policy "own reservations" on public.reservation_groups
  for all using (auth.uid() = owner_id);

create policy "own orders" on public.orders
  for select using (auth.uid() = user_id);

create policy "own tickets" on public.tickets
  for select using (auth.uid() = user_id);

create or replace function public.reserve_seats(
  p_event_id uuid,
  p_seat_ids uuid[],
  p_user_id uuid
) returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_reservation_id uuid;
  v_count integer;
begin
  if coalesce(array_length(p_seat_ids, 1), 0) = 0 then
    raise exception 'no seats selected';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(p_event_id::text, 0));

  select count(*) into v_count
  from public.seats
  where id = any(p_seat_ids)
    and event_id = p_event_id
    and status = 'available';

  if v_count <> array_length(p_seat_ids, 1) then
    raise exception 'one or more seats are unavailable';
  end if;

  insert into public.reservation_groups(event_id, owner_id, expires_at)
  values (p_event_id, p_user_id, now() + interval '10 minutes')
  returning id into v_reservation_id;

  update public.seats
  set status = 'held',
      held_by = p_user_id,
      held_until = now() + interval '10 minutes'
  where id = any(p_seat_ids)
    and event_id = p_event_id
    and status = 'available';

  insert into public.reservation_seats(reservation_id, seat_id)
  select v_reservation_id, id
  from public.seats
  where id = any(p_seat_ids);

  return v_reservation_id;
end;
$$;

revoke all on function public.reserve_seats(uuid, uuid[], uuid) from public;
grant execute on function public.reserve_seats(uuid, uuid[], uuid) to authenticated;
