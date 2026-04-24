create extension if not exists pgcrypto;

create table if not exists public.advisories (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  message text not null,
  level text not null default 'info' check (level in ('info', 'warning', 'critical')),
  status text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  is_pinned boolean not null default true,
  affected_route_ids uuid[] not null default '{}',
  published_at timestamptz,
  expires_at timestamptz,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = timezone('utc', now());
  return new;
end;
$$;

drop trigger if exists advisories_set_updated_at on public.advisories;
create trigger advisories_set_updated_at
before update on public.advisories
for each row
execute function public.set_updated_at();

alter table public.advisories enable row level security;

drop policy if exists "viewer can read published advisories" on public.advisories;
create policy "viewer can read published advisories"
on public.advisories
for select
to authenticated, anon
using (
  status = 'published'
  and is_pinned = true
  and (expires_at is null or expires_at > timezone('utc', now()))
);

alter publication supabase_realtime add table public.advisories;

insert into public.advisories (
  title,
  message,
  level,
  status,
  is_pinned,
  affected_route_ids,
  published_at
)
select
  'Sample route advisory',
  'Northbound traffic is delayed due to road maintenance.',
  'warning',
  'published',
  true,
  '{}',
  timezone('utc', now())
where not exists (
  select 1
  from public.advisories
  where title = 'Sample route advisory'
);
