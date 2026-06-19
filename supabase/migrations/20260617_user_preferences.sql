-- PayTrack: stores default receipt design per user.
-- Run in Supabase Dashboard > SQL Editor.

create table if not exists public.user_preferences (
  user_id uuid primary key references auth.users (id) on delete cascade,
  receipt_layout text not null default 'classicGradient',
  show_paid_stamp boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.user_preferences enable row level security;

drop policy if exists "Users can view own preferences" on public.user_preferences;
drop policy if exists "Users can insert own preferences" on public.user_preferences;
drop policy if exists "Users can update own preferences" on public.user_preferences;

create policy "Users can view own preferences"
on public.user_preferences for select to authenticated
using (auth.uid() = user_id);

create policy "Users can insert own preferences"
on public.user_preferences for insert to authenticated
with check (auth.uid() = user_id);

create policy "Users can update own preferences"
on public.user_preferences for update to authenticated
using (auth.uid() = user_id);
