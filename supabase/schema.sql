-- WorkTrack worker-wise daily payment ledger
create extension if not exists pgcrypto;

create table if not exists public.workers (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null, phone text, role text,
 created_at timestamptz not null default now()
);

-- Each daily entry records new amount owed and amount received that day.
-- Current pending = SUM(amount_due) - SUM(amount_received) for that worker.
create table if not exists public.worker_entries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 worker_id uuid not null references public.workers(id) on delete cascade,
 entry_date date not null default current_date,
 amount_due numeric(12,2) not null default 0 check(amount_due >= 0),
 amount_received numeric(12,2) not null default 0 check(amount_received >= 0),
 note text,
 created_at timestamptz not null default now(),
 check(amount_due > 0 or amount_received > 0)
);

create table if not exists public.contact_messages (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 name text not null, email text not null, message text not null,
 created_at timestamptz not null default now()
);

alter table public.workers enable row level security;
alter table public.worker_entries enable row level security;
alter table public.contact_messages enable row level security;

drop policy if exists "workers own rows" on public.workers;
create policy "workers own rows" on public.workers for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists "worker entries own rows" on public.worker_entries;
create policy "worker entries own rows" on public.worker_entries for all to authenticated
 using(user_id=auth.uid() and exists(select 1 from public.workers w where w.id=worker_id and w.user_id=auth.uid()))
 with check(user_id=auth.uid() and exists(select 1 from public.workers w where w.id=worker_id and w.user_id=auth.uid()));
drop policy if exists "contacts own rows" on public.contact_messages;
create policy "contacts own rows" on public.contact_messages for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());

create index if not exists worker_entries_user_date_idx on public.worker_entries(user_id,entry_date desc);
create index if not exists worker_entries_worker_idx on public.worker_entries(worker_id,entry_date desc);
