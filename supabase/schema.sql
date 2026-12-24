-- DD IoT Academy starter schema
-- Apply in Supabase SQL Editor. RLS is enabled on every exposed table.
create extension if not exists pgcrypto;

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  auth_user_id uuid unique references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.lessons (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  module text not null,
  duration text not null default '30 min',
  description text not null default '',
  code text not null default '',
  order_index integer not null default 0,
  published boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.progress (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  status text not null default 'in_progress' check (status in ('in_progress','completed')),
  score integer not null default 0 check (score between 0 and 100),
  completed_at timestamptz,
  updated_at timestamptz not null default now(),
  unique(student_id, lesson_id)
);

create table if not exists public.lesson_submissions (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  submission_text text not null default '',
  submitted_at timestamptz not null default now(),
  instructor_feedback text
);

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'student' check (role in ('admin','student')),
  student_id uuid unique references public.students(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.students enable row level security;
alter table public.lessons enable row level security;
alter table public.progress enable row level security;
alter table public.lesson_submissions enable row level security;
alter table public.profiles enable row level security;

-- Profiles: a signed-in user can read/update only their own profile.
drop policy if exists "profile own read" on public.profiles;
create policy "profile own read" on public.profiles for select to authenticated using (user_id = (select auth.uid()));

-- Students can read their own student record; admins can read all roster records.
drop policy if exists "student own or admin read" on public.students;
create policy "student own or admin read" on public.students for select to authenticated using (
  auth_user_id = (select auth.uid()) or exists (
    select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin'
  )
);

-- All authenticated students can read published curriculum.
drop policy if exists "published lessons read" on public.lessons;
create policy "published lessons read" on public.lessons for select to authenticated using (
  published or exists (select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin')
);
drop policy if exists "admin manage lessons" on public.lessons;
create policy "admin manage lessons" on public.lessons for all to authenticated using (
  exists (select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin')
) with check (
  exists (select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin')
);

-- A student may read/write their own progress; admins may read all.
drop policy if exists "progress own or admin read" on public.progress;
create policy "progress own or admin read" on public.progress for select to authenticated using (
  exists (select 1 from public.students s where s.id = student_id and s.auth_user_id = (select auth.uid()))
  or exists (select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin')
);
drop policy if exists "progress student insert own" on public.progress;
create policy "progress student insert own" on public.progress for insert to authenticated with check (
  exists (select 1 from public.students s where s.id = student_id and s.auth_user_id = (select auth.uid()))
);
drop policy if exists "progress student update own" on public.progress;
create policy "progress student update own" on public.progress for update to authenticated using (
  exists (select 1 from public.students s where s.id = student_id and s.auth_user_id = (select auth.uid()))
) with check (
  exists (select 1 from public.students s where s.id = student_id and s.auth_user_id = (select auth.uid()))
);

-- Students may submit work only for themselves; admins can review all submissions.
drop policy if exists "submission own or admin read" on public.lesson_submissions;
create policy "submission own or admin read" on public.lesson_submissions for select to authenticated using (
  exists (select 1 from public.students s where s.id = student_id and s.auth_user_id = (select auth.uid()))
  or exists (select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin')
);
drop policy if exists "submission own insert" on public.lesson_submissions;
create policy "submission own insert" on public.lesson_submissions for insert to authenticated with check (
  exists (select 1 from public.students s where s.id = student_id and s.auth_user_id = (select auth.uid()))
);
drop policy if exists "admin manage submissions" on public.lesson_submissions;
create policy "admin manage submissions" on public.lesson_submissions for update to authenticated using (
  exists (select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin')
) with check (
  exists (select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin')
);

grant usage on schema public to authenticated;
grant select on public.students, public.lessons, public.progress, public.lesson_submissions, public.profiles to authenticated;
grant insert, update on public.progress to authenticated;
grant insert on public.lesson_submissions to authenticated;
grant insert, update, delete on public.lessons to authenticated;
grant update on public.lesson_submissions to authenticated;

-- Seed the nine student names. Admin must provision individual Auth accounts and link auth_user_id.
insert into public.students(name) values
 ('Sundhar'),('Nataraj'),('Soufia'),('Vedha Dharshini'),('Kathir'),
 ('Anbu Selvan'),('Femina'),('Srija'),('Pavithra')
on conflict (name) do nothing;
