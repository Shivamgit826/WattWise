-- WattWise database schema. Run this whole script in Supabase SQL Editor.
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '',
 tariff numeric(10,3) not null default 8 check (tariff >= 0),
 fixed_charge numeric(10,2) not null default 0 check (fixed_charge >= 0),
 created_at timestamptz not null default now()
);
create table if not exists public.appliances (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 name text not null,
 category text not null default 'Other',
 wattage numeric(10,2) not null check (wattage >= 0),
 quantity integer not null default 1 check (quantity > 0),
 hours_per_day numeric(5,2) not null default 0 check (hours_per_day >= 0 and hours_per_day <= 24),
 days_per_month integer not null default 30 check (days_per_month between 0 and 31),
 created_at timestamptz not null default now()
);
create table if not exists public.usage_records (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 appliance_id uuid references public.appliances(id) on delete set null,
 appliance_name text not null,
 wattage_snapshot numeric(10,2) not null check (wattage_snapshot >= 0),
 quantity_snapshot integer not null default 1 check (quantity_snapshot > 0),
 hours_used numeric(5,2) not null check (hours_used >= 0 and hours_used <= 24),
 usage_date date not null,
 kwh numeric(12,4) not null check (kwh >= 0),
 created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.appliances enable row level security;
alter table public.usage_records enable row level security;
drop policy if exists "profile own select" on public.profiles;
create policy "profile own select" on public.profiles for select using (auth.uid()=id);
drop policy if exists "profile own insert" on public.profiles;
create policy "profile own insert" on public.profiles for insert with check (auth.uid()=id);
drop policy if exists "profile own update" on public.profiles;
create policy "profile own update" on public.profiles for update using (auth.uid()=id) with check (auth.uid()=id);
drop policy if exists "appliances own" on public.appliances;
create policy "appliances own" on public.appliances for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "usage own" on public.usage_records;
create policy "usage own" on public.usage_records for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
-- Automatically create a profile after signup.
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(id,full_name) values(new.id, coalesce(new.raw_user_meta_data->>'full_name','')); return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
