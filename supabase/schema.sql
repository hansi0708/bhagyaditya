begin;
create extension if not exists btree_gist;

-- 1. Every logged-in person
create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  full_name text,
  phone text,
  role text not null default 'client' check (role in ('client','astrologer','pandit','admin')),
  created_at timestamptz not null default now()
);

-- 2. Astrologers (only your father for now)
create table public.astrologers (
  id uuid primary key references public.profiles on delete cascade,
  display_name text not null,
  bio text,
  city text,
  latitude double precision,
  longitude double precision,
  is_active boolean not null default true
);

-- 3. Consultation types and fees
create table public.services (
  id uuid primary key default gen_random_uuid(),
  astrologer_id uuid not null references public.astrologers on delete cascade,
  name text not null,
  duration_minutes int not null check (duration_minutes > 0),
  price_paise int not null check (price_paise >= 0),  -- ₹500 = 50000
  is_active boolean not null default true
);

-- 4. Saved birth details
create table public.kundlis (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles on delete cascade,
  name text not null,
  birth_date date not null,
  birth_time time not null,
  birth_place text not null,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  time_zone text not null default 'Asia/Kolkata',
  created_at timestamptz not null default now(),
  unique (id, user_id)
);

-- 5. Appointments
create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.profiles,
  astrologer_id uuid not null references public.astrologers,
  service_id uuid not null references public.services,
  kundli_id uuid,
  starts_at timestamptz not null,
  ends_at timestamptz not null check (ends_at > starts_at),
  status text not null default 'pending' check (status in ('pending','confirmed','completed','cancelled')),
  created_at timestamptz not null default now(),
  -- a client can attach only their own kundli
  foreign key (kundli_id, client_id) references public.kundlis (id, user_id) on delete set null (kundli_id),
  -- no double booking
  exclude using gist (astrologer_id with =, tstzrange(starts_at, ends_at) with &&)
    where (status <> 'cancelled')
);

-- Create a profile automatically at sign-up
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data ->> 'full_name');
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

-- Security
alter table public.profiles enable row level security;
alter table public.astrologers enable row level security;
alter table public.services enable row level security;
alter table public.kundlis enable row level security;
alter table public.bookings enable row level security;

revoke all on public.profiles, public.astrologers, public.services, public.kundlis, public.bookings from anon, authenticated;
grant select on public.astrologers, public.services to anon, authenticated;
grant select on public.profiles, public.bookings to authenticated;
grant update (full_name, phone) on public.profiles to authenticated;  -- nobody can change their own role
grant select, insert, update, delete on public.kundlis to authenticated;
grant all on public.profiles, public.astrologers, public.services, public.kundlis, public.bookings to service_role;

create policy "see own or client profile" on public.profiles for select to authenticated
  using (id = auth.uid() or exists (select 1 from public.bookings b
    where b.client_id = profiles.id and b.astrologer_id = auth.uid()));
create policy "edit own profile" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
create policy "public astrologers" on public.astrologers for select using (is_active);
create policy "public services" on public.services for select using (is_active);
create policy "own kundlis" on public.kundlis for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "astrologer sees booked kundlis" on public.kundlis for select to authenticated
  using (exists (select 1 from public.bookings b where b.kundli_id = kundlis.id
    and b.astrologer_id = auth.uid() and b.status <> 'cancelled'));
create policy "see own bookings" on public.bookings for select to authenticated
  using (client_id = auth.uid() or astrologer_id = auth.uid());

commit;