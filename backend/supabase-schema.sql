-- Aadi Digital Studio: Supabase starter schema
-- Run in Supabase SQL Editor after creating a project.
-- All money values are stored as integer paise to avoid floating-point rounding.
create extension if not exists pgcrypto;

create table if not exists public.studio_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  studio_name text not null default 'Aadi Digital Studio',
  created_at timestamptz not null default now()
);

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  portal_user_id uuid references auth.users(id) on delete set null,
  name text not null,
  business_name text not null default '',
  email text not null default '',
  phone text not null default '',
  notes text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  business_name text not null default '',
  email text not null default '',
  service text not null default '',
  stage text not null default 'New' check (stage in ('New','Contacted','Qualified','Proposal','Won','Lost')),
  follow_up_on date,
  notes text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid references public.clients(id) on delete set null,
  client_user_id uuid references auth.users(id) on delete set null,
  name text not null,
  description text not null default '',
  status text not null default 'Planning' check (status in ('Planning','In progress','Review','Completed','On hold')),
  progress smallint not null default 0 check (progress between 0 and 100),
  budget_paise bigint not null default 0 check (budget_paise >= 0),
  due_date date,
  created_at timestamptz not null default now()
);

create table if not exists public.project_milestones (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  details text not null default '',
  status text not null default 'Pending' check (status in ('Pending','In progress','Done')),
  due_date date,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid references public.clients(id) on delete set null,
  client_user_id uuid references auth.users(id) on delete set null,
  invoice_number text not null,
  description text not null default '',
  amount_paise bigint not null check (amount_paise >= 0),
  status text not null default 'Draft' check (status in ('Draft','Sent','Paid','Overdue','Cancelled')),
  issue_date date not null default current_date,
  due_date date,
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  unique(owner_id, invoice_number)
);

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  category text not null default 'Other',
  description text not null,
  amount_paise bigint not null check (amount_paise >= 0),
  spent_on date not null default current_date,
  created_at timestamptz not null default now()
);

create table if not exists public.project_updates (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  author_id uuid not null references auth.users(id) on delete cascade,
  message text not null,
  visible_to_client boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists clients_owner_idx on public.clients(owner_id);
create index if not exists leads_owner_idx on public.leads(owner_id);
create index if not exists projects_owner_idx on public.projects(owner_id);
create index if not exists projects_client_user_idx on public.projects(client_user_id);
create index if not exists invoices_owner_idx on public.invoices(owner_id);
create index if not exists expenses_owner_date_idx on public.expenses(owner_id, spent_on);

alter table public.studio_profiles enable row level security;
alter table public.clients enable row level security;
alter table public.leads enable row level security;
alter table public.projects enable row level security;
alter table public.project_milestones enable row level security;
alter table public.invoices enable row level security;
alter table public.expenses enable row level security;
alter table public.project_updates enable row level security;

-- Studio owner can manage their own workspace. Clients get read-only access
-- only to projects/invoices explicitly assigned to their authenticated account.
drop policy if exists "profile self access" on public.studio_profiles;
create policy "profile self access" on public.studio_profiles
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "owner manages clients" on public.clients;
create policy "owner manages clients" on public.clients
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "owner manages leads" on public.leads;
create policy "owner manages leads" on public.leads
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "owner manages projects" on public.projects;
create policy "owner manages projects" on public.projects
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "assigned client reads project" on public.projects;
create policy "assigned client reads project" on public.projects
for select to authenticated using (client_user_id = auth.uid());

drop policy if exists "owner manages milestones" on public.project_milestones;
create policy "owner manages milestones" on public.project_milestones
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "client reads assigned milestones" on public.project_milestones;
create policy "client reads assigned milestones" on public.project_milestones
for select to authenticated using (
  exists (select 1 from public.projects p where p.id = project_id and p.client_user_id = auth.uid())
);

drop policy if exists "owner manages invoices" on public.invoices;
create policy "owner manages invoices" on public.invoices
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "client reads assigned invoices" on public.invoices;
create policy "client reads assigned invoices" on public.invoices
for select to authenticated using (client_user_id = auth.uid());

drop policy if exists "owner manages expenses" on public.expenses;
create policy "owner manages expenses" on public.expenses
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "owner manages project updates" on public.project_updates;
create policy "owner manages project updates" on public.project_updates
for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "client reads visible project updates" on public.project_updates;
create policy "client reads visible project updates" on public.project_updates
for select to authenticated using (
  visible_to_client and exists (
    select 1 from public.projects p where p.id = project_id and p.client_user_id = auth.uid()
  )
);

-- No public/anon policies are created. Keep the service-role key server-side only.
