-- 17-0 Draft: leaderboards + ranked 1v1
-- Paste all of this into Supabase → SQL Editor → New query → Run. Safe to run more than once.

create table if not exists public.scores (
  id          bigint generated always as identity primary key,
  kind        text not null check (kind in ('daily','gauntlet','dynasty')),
  day         text not null default '',
  pid         text not null check (char_length(pid) between 8 and 64),
  name        text not null check (char_length(name) between 1 and 12),
  score       int  not null check (score between 0 and 1000),
  w           int  check (w between 0 and 51),
  extra       jsonb,
  created_at  timestamptz not null default now()
);
-- one Daily score per player per day
create unique index if not exists scores_one_daily on public.scores (day, pid) where kind = 'daily';
create index if not exists scores_board on public.scores (kind, day, score desc);

create table if not exists public.ranked (
  id          bigint generated always as identity primary key,
  pid         text not null check (char_length(pid) between 8 and 64),
  name        text not null check (char_length(name) between 1 and 12),
  elo         int  not null check (elo between 100 and 4000),
  won         boolean not null,
  opp         text,
  room        text not null,
  created_at  timestamptz not null default now(),
  unique (pid, room)
);
create index if not exists ranked_recent on public.ranked (created_at desc);

-- anyone can read the boards and add a score; nobody can edit or delete through the public key
alter table public.scores enable row level security;
alter table public.ranked enable row level security;
drop policy if exists "read scores" on public.scores;
drop policy if exists "add scores"  on public.scores;
drop policy if exists "read ranked" on public.ranked;
drop policy if exists "add ranked"  on public.ranked;
create policy "read scores" on public.scores for select using (true);
create policy "add scores"  on public.scores for insert with check (true);
create policy "read ranked" on public.ranked for select using (true);
create policy "add ranked"  on public.ranked for insert with check (true);
grant select, insert on public.scores, public.ranked to anon, authenticated;
