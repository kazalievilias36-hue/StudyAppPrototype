-- Run this script once in the Supabase SQL Editor for cloud progress, ranking and rooms.
create table if not exists public.student_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.student_state enable row level security;
drop policy if exists "Students can read their own state" on public.student_state;
create policy "Students can read their own state" on public.student_state for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Students can insert their own state" on public.student_state;
create policy "Students can insert their own state" on public.student_state for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Students can update their own state" on public.student_state;
create policy "Students can update their own state" on public.student_state for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select, insert, update on public.student_state to authenticated;

-- Only nickname and learning totals are public; email and saved materials stay private.
create table if not exists public.student_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nickname text not null default 'Ученик' check (char_length(nickname) between 1 and 24),
  level integer not null default 1 check (level >= 1),
  xp integer not null default 0 check (xp between 0 and 299),
  coins integer not null default 0 check (coins >= 0),
  streak integer not null default 0 check (streak >= 0),
  updated_at timestamptz not null default now()
);
alter table public.student_profiles enable row level security;
drop policy if exists "Signed-in students can view public leaderboard" on public.student_profiles;
create policy "Signed-in students can view public leaderboard" on public.student_profiles for select to authenticated using (true);
drop policy if exists "Students can insert their own profile" on public.student_profiles;
create policy "Students can insert their own profile" on public.student_profiles for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Students can update their own profile" on public.student_profiles;
create policy "Students can update their own profile" on public.student_profiles for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select, insert, update on public.student_profiles to authenticated;

create or replace view public.student_leaderboard
with (security_invoker = true) as
select user_id, nickname, level, xp, coins, streak,
       ((level - 1) * 300 + xp) as score
from public.student_profiles;
grant select on public.student_leaderboard to authenticated;
