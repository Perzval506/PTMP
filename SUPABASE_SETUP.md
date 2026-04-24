# Supabase Setup

## 1. Add your project credentials

Open [lib/services/supabase_service.dart](/Users/jedmearns/Documents/ptmp/mobile_viewer_login_app/lib/services/supabase_service.dart) and replace:

- `YOUR_SUPABASE_URL`
- `YOUR_SUPABASE_ANON_KEY`

## 2. Enable auth providers in Supabase

In Supabase Dashboard:

- Go to `Authentication` -> `Providers`
- Enable `Email`
- Enable `Google`

For Google OAuth, set the redirect URL to:

- `io.supabase.flutter://login-callback/`

Also add the callback URL shown by Supabase to your Google Cloud OAuth client.

## 3. Routes table

The mobile app expects this `routes` schema:

```sql
create table if not exists public.routes (
  id uuid primary key default gen_random_uuid(),
  route_name text not null,
  terminals text[] not null default '{}',
  fare numeric(10,2) not null default 0,
  via_landmarks text[] not null default '{}',
  route_views integer not null default 0
);

insert into public.routes (route_name, terminals, fare, via_landmarks, route_views)
values
  (
    'Bajada to Roxas via JP Laurel',
    array['Bajada', 'Abreeza', 'Victoria Plaza', 'Gaisano Mall', 'Roxas Avenue'],
    15,
    array['JP Laurel Avenue'],
    120
  ),
  (
    'Matina to Downtown via Quimpo',
    array['Matina Crossing', 'SM City Davao', 'Quimpo Boulevard', 'San Pedro Street', 'Downtown Terminal'],
    20,
    array['Quimpo Boulevard'],
    85
  );
```

## 4. Advisories table for mobile realtime pinning

The mobile app listens to `public.advisories` through Supabase Realtime and shows any active pinned advisory on the dashboard and on matching route screens.

```sql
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
```

If you want advisories to be visible to viewer users on mobile, enable Realtime on the table and add a read policy:

```sql
alter publication supabase_realtime add table public.advisories;

create policy "viewer can read published advisories"
on public.advisories
for select
to authenticated, anon
using (
  status = 'published'
  and is_pinned = true
  and (expires_at is null or expires_at > timezone('utc', now()))
);
```

Notes:

- Put route UUIDs from `public.routes.id` into `affected_route_ids`.
- Leave `affected_route_ids` empty to show the advisory to all routes.
- Set `status = 'published'` and `is_pinned = true` for the mobile app to display it.
- `published_at` should be set when the admin publishes the advisory.

## 5. Guest login behavior

Guest login is local only and is stored with `SharedPreferences`. It does not create a Supabase user.

## 6. Demo mode

If the URL and anon key are still placeholders, the app runs in local demo mode so the exam flow still works.
