-- Aadi Digital Studio: initial secure CRM schema
-- Run this file in Supabase SQL Editor after reviewing it.
-- Admin account is assigned by exact email at signup. Client accounts default to role=client.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  full_name text,
  phone text,
  role text not null default 'client' check (role in ('admin','client')),
  created_at timestamptz not null default now()
);

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  business_name text,
  email text,
  phone text,
  country text,
  source text default 'Website enquiry',
  website_type text,
  requirements text,
  stage text not null default 'New',
  follow_up_at date,
  internal_notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  client_user_id uuid references public.profiles(id) on delete set null,
  client_name text not null,
  client_email text,
  project_name text not null,
  website_type text,
  scope text,
  agreed_price numeric(12,2) not null default 0 check (agreed_price >= 0),
  advance_received numeric(12,2) not null default 0 check (advance_received >= 0),
  progress integer not null default 0 check (progress between 0 and 100),
  status text not null default 'Planning',
  start_date date,
  deadline date,
  live_url text,
  domain_name text,
  hosting_details text,
  internal_notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  amount numeric(12,2) not null check (amount > 0),
  paid_at date not null default current_date,
  method text,
  reference text,
  created_at timestamptz not null default now()
);

create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  invoice_number text not null unique,
  amount numeric(12,2) not null check (amount >= 0),
  issued_at date not null default current_date,
  due_at date,
  status text not null default 'Pending',
  file_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.project_messages (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  message text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.project_revisions (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  requested_by uuid not null references public.profiles(id) on delete cascade,
  request text not null,
  status text not null default 'Open',
  created_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  description text not null,
  category text,
  amount numeric(12,2) not null check (amount >= 0),
  spent_at date not null default current_date,
  internal_notes text,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin');
$$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    case when lower(coalesce(new.email,'')) = 'adityaayadav91025@gmail.com' then 'admin' else 'client' end
  )
  on conflict (id) do update set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_aadi on auth.users;
create trigger on_auth_user_created_aadi
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.leads enable row level security;
alter table public.projects enable row level security;
alter table public.payments enable row level security;
alter table public.invoices enable row level security;
alter table public.project_messages enable row level security;
alter table public.project_revisions enable row level security;
alter table public.expenses enable row level security;

drop policy if exists "profiles read own or admin" on public.profiles;
create policy "profiles read own or admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.is_admin());

drop policy if exists "admin manage profiles" on public.profiles;
create policy "admin manage profiles" on public.profiles for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "admin manage leads" on public.leads;
create policy "admin manage leads" on public.leads for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "admin and assigned client read projects" on public.projects;
create policy "admin and assigned client read projects" on public.projects for select to authenticated
using (public.is_admin() or client_user_id = auth.uid());

drop policy if exists "admin manage projects" on public.projects;
create policy "admin manage projects" on public.projects for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "admin and assigned client read payments" on public.payments;
create policy "admin and assigned client read payments" on public.payments for select to authenticated
using (public.is_admin() or exists (select 1 from public.projects p where p.id = project_id and p.client_user_id = auth.uid()));

drop policy if exists "admin manage payments" on public.payments;
create policy "admin manage payments" on public.payments for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "admin and assigned client read invoices" on public.invoices;
create policy "admin and assigned client read invoices" on public.invoices for select to authenticated
using (public.is_admin() or exists (select 1 from public.projects p where p.id = project_id and p.client_user_id = auth.uid()));

drop policy if exists "admin manage invoices" on public.invoices;
create policy "admin manage invoices" on public.invoices for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "project members read messages" on public.project_messages;
create policy "project members read messages" on public.project_messages for select to authenticated
using (public.is_admin() or exists (select 1 from public.projects p where p.id = project_id and p.client_user_id = auth.uid()));

drop policy if exists "project members send messages" on public.project_messages;
create policy "project members send messages" on public.project_messages for insert to authenticated
with check (sender_id = auth.uid() and (public.is_admin() or exists (select 1 from public.projects p where p.id = project_id and p.client_user_id = auth.uid())));

drop policy if exists "admin manage revisions" on public.project_revisions;
create policy "admin manage revisions" on public.project_revisions for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "client create own project revision" on public.project_revisions;
create policy "client create own project revision" on public.project_revisions for insert to authenticated
with check (requested_by = auth.uid() and exists (select 1 from public.projects p where p.id = project_id and p.client_user_id = auth.uid()));

drop policy if exists "admin manage expenses" on public.expenses;
create policy "admin manage expenses" on public.expenses for all to authenticated
using (public.is_admin()) with check (public.is_admin());

-- Remaining balance is derived, not manually trusted:
create or replace view public.project_financial_summary
with (security_invoker = true) as
select p.id as project_id,
       p.agreed_price,
       coalesce(sum(pay.amount), 0)::numeric(12,2) as total_paid,
       greatest(p.agreed_price - coalesce(sum(pay.amount), 0), 0)::numeric(12,2) as balance_due
from public.projects p
left join public.payments pay on pay.project_id = p.id
group by p.id, p.agreed_price;

grant select on public.project_financial_summary to authenticated;
