# Supabase setup for PulseCampus AI

PulseCampus uses Supabase for:

- anonymous auth
- mood check-in sync
- focus session sync
- saved AI results
- secure Gemini calls through an Edge Function

## 1. Enable anonymous auth

In Supabase:

Authentication -> Sign In / Providers -> Anonymous sign-ins -> Enable

This lets the app create a private user automatically without asking for email on day one.

## 2. Create database tables

Open:

SQL Editor -> New query

Paste and run this SQL:

```sql
create table if not exists public.mood_checkins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  checked_at timestamptz not null,
  mood text not null,
  emoji text,
  energy integer not null check (energy between 0 and 100),
  stress integer not null check (stress between 0 and 100),
  journal text,
  created_at timestamptz not null default now()
);

create table if not exists public.focus_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  started_at timestamptz not null,
  finished_at timestamptz not null,
  minutes integer not null check (minutes > 0),
  type text not null default 'Pomodoro',
  completed boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.ai_results (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  type text not null,
  content text not null,
  created_at timestamptz not null default now()
);

alter table public.mood_checkins enable row level security;
alter table public.focus_sessions enable row level security;
alter table public.ai_results enable row level security;

create policy "Users can read own mood checkins"
on public.mood_checkins for select
to authenticated
using (auth.uid() = user_id);

create policy "Users can insert own mood checkins"
on public.mood_checkins for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Users can read own focus sessions"
on public.focus_sessions for select
to authenticated
using (auth.uid() = user_id);

create policy "Users can insert own focus sessions"
on public.focus_sessions for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Users can read own ai results"
on public.ai_results for select
to authenticated
using (auth.uid() = user_id);

create policy "Users can insert own ai results"
on public.ai_results for insert
to authenticated
with check (auth.uid() = user_id);
```

## 3. Configure the Gemini secret

The Gemini API key must not be stored in Flutter or in database tables.
Store it as a Supabase secret for the Edge Function:

```powershell
npx supabase login
npx supabase link --project-ref guoesddwifoisympzpnf
npx supabase secrets set GEMINI_API_KEY=your_gemini_key
```

## 4. Deploy the Edge Function

```powershell
npx supabase functions deploy gemini-coach
```

After this, the app can call Gemini without passing `GEMINI_API_KEY` to Flutter.

## 5. Flutter commands

Run from the project root:

```powershell
flutter pub get
dart format lib\main.dart lib\config\supabase_config.dart lib\services\supabase_service.dart lib\services\gemini_service.dart lib\screens\mood_screen.dart lib\screens\focus_screen.dart lib\screens\insights_screen.dart
flutter analyze
```

## 6. Run with custom Supabase values

The app already has the current Supabase project values as defaults. To override them:

```powershell
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your_publishable_key
```

You only need `--dart-define=GEMINI_API_KEY=...` for local fallback testing before the Edge Function is deployed.
