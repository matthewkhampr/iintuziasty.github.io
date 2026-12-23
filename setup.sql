-- Вставьте этот скрипт в SQL Editor нового проекта Supabase и нажмите Run.
create extension if not exists pgcrypto;
create table if not exists public.tree_wishes (
 id uuid primary key default gen_random_uuid(),
 name text not null default 'Тайный доброжелатель' check (char_length(name) between 1 and 40),
 wish text not null check (char_length(trim(wish)) between 5 and 300),
 is_seed boolean not null default false,
 created_at timestamptz not null default now()
);
alter table public.tree_wishes enable row level security;
revoke all on public.tree_wishes from anon, authenticated;
grant select, insert on public.tree_wishes to anon, authenticated;
drop policy if exists "Everyone can read wishes" on public.tree_wishes;
create policy "Everyone can read wishes" on public.tree_wishes for select to anon, authenticated using (true);
drop policy if exists "Visitors can add wishes" on public.tree_wishes;
create policy "Visitors can add wishes" on public.tree_wishes for insert to anon, authenticated with check (is_seed = false);
-- Шесть стартовых шариков (повторный запуск не добавляет дубликаты)
insert into public.tree_wishes (name,wish,is_seed)
select 'ИИнтузиасты', s.wish, true from (values
 ('Пусть новый год подарит вдохновение, открытия и радость творчества!'),
 ('Желаем здоровья, душевного тепла и счастливых моментов рядом с близкими!'),
 ('Пусть каждый день приносит повод улыбнуться и поверить в себя!'),
 ('Пусть самые смелые идеи превращаются в удивительные достижения!'),
 ('Желаем мира, дружбы, взаимопонимания и добрых встреч!'),
 ('Пусть в новом году будет больше добрых дел и маленьких чудес!')
) as s(wish)
where not exists(select 1 from public.tree_wishes t where t.wish=s.wish and t.is_seed=true);
