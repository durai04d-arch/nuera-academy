# DD IoT Academy
React + TypeScript + Vite learning portal for IoT basics, Arduino and Arduino IDE.

## Features
- Student and administrator portals
- Nine initial student names
- Starter IoT / Arduino lessons with code samples
- Lesson completion / points UI
- Instructor dashboard, roster, lesson publishing and code library
- Supabase Auth integration and RLS starter schema
- Vercel SPA rewrite

## Local run
```bash
npm install
cp .env.example .env.local
npm run dev
```
Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in the environment.

## Supabase setup
1. Create a Supabase project and run `supabase/schema.sql` in SQL Editor.
2. Create admin with Supabase Auth; insert a matching `profiles` row with `role='admin'`.
3. Create a separate Auth account for each student and set `students.auth_user_id` to the corresponding Auth UUID.
4. Configure Vercel variables `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.

## Security caveat
The current student name selector is a UI prototype, not secure authentication; do not expose real student data until each learner uses a distinct Supabase Auth account and the session is mapped to a roster row. Admin password is not stored in source. Never put a Supabase service-role key in browser code.

## Vercel
Import this repository, use the Vite preset, build command `npm run build`, output directory `dist`.
