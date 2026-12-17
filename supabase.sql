-- Supabase > SQL Editor 에 붙여넣고 Run 한 번 실행하세요.
create table if not exists public.rank (
  user_id uuid primary key references auth.users(id) on delete cascade,
  name text not null default '익명',
  n int not null default 0,   -- 푼 문제 수
  c int not null default 0,   -- 맞힌 수
  updated_at timestamptz not null default now()
);
alter table public.rank enable row level security;
drop policy if exists "rank read" on public.rank;
create policy "rank read" on public.rank for select using (true);   -- 누구나 랭킹 조회 (쓰기는 아래 함수로만)

create or replace function public.add_score(dn int, dc int) returns void
language plpgsql security definer set search_path = public as $$
declare nm text;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  if dn < 0 or dn > 100 or dc < 0 or dc > dn then raise exception 'bad value'; end if;
  select coalesce(raw_user_meta_data->>'nickname', split_part(email,'@',1)) into nm from auth.users where id = auth.uid();
  insert into public.rank(user_id, name, n, c) values (auth.uid(), coalesce(nm,'익명'), dn, dc)
  on conflict (user_id) do update set n = rank.n + dn, c = rank.c + dc, name = excluded.name, updated_at = now();
end $$;
revoke all on function public.add_score(int,int) from public, anon;
grant execute on function public.add_score(int,int) to authenticated;

-- ===== 과목별 정답률 랭킹 (2026-12 추가) =====
create table if not exists public.rank_subj (
  user_id uuid not null references auth.users(id) on delete cascade,
  subj text not null,
  name text not null default '익명',
  n int not null default 0,   -- 푼 문제 수
  c int not null default 0,   -- 맞힌 수
  updated_at timestamptz not null default now(),
  primary key (user_id, subj)
);
alter table public.rank_subj enable row level security;
drop policy if exists "rank_subj read" on public.rank_subj;
create policy "rank_subj read" on public.rank_subj for select using (true);
grant select on public.rank_subj to anon, authenticated;

create or replace function public.add_subj_score(sj text, dn int, dc int) returns void
language plpgsql security definer set search_path = public as $$
declare nm text;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  if sj not in ('국어','수학','영어','사회','과학','한국사','도덕','체육') then raise exception 'bad subject'; end if;
  if dn < 0 or dn > 100 or dc < 0 or dc > dn then raise exception 'bad value'; end if;
  select coalesce(raw_user_meta_data->>'nickname', split_part(email,'@',1)) into nm from auth.users where id = auth.uid();
  insert into public.rank_subj(user_id, subj, name, n, c) values (auth.uid(), sj, coalesce(nm,'익명'), dn, dc)
  on conflict (user_id, subj) do update set n = rank_subj.n + dn, c = rank_subj.c + dc, name = excluded.name, updated_at = now();
end $$;
revoke all on function public.add_subj_score(text,int,int) from public, anon;
grant execute on function public.add_subj_score(text,int,int) to authenticated;
