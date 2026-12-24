# DD IoT Academy

A responsive learning portal for IoT fundamentals, Arduino and Arduino IDE, with an instructor dashboard for lessons and student performance.

## Features
- Student and administrator entry points
- Nine initial students in the roster
- IoT, Arduino hardware and Arduino IDE learning modules
- Arduino sketches and practical exercises
- Lesson completion and points tracking
- Admin dashboard, student roster, lesson publishing and code library
- Supabase integration points and starter schema with Row Level Security
- Vercel SPA rewrite configuration

## Stack
React 18, TypeScript, Vite, Supabase JS, Lucide icons, Vercel.

## Run locally
```bash
npm install
cp .env.example .env.local
npm run dev
```

Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in `.env.local`.

## Supabase setup
1. Create a Supabase project.
2. Run `supabase/schema.sql` in the Supabase SQL Editor.
3. Set the Vite environment variables in Vercel.
4. Create the administrator in Supabase Auth. Add a row in `public.profiles` with `role='admin'` for the user's UUID.
5. Create one Supabase Auth user per student, then link the account to the student record via `auth_user_id`.

## Security
Student name-only login is a prototype, not secure authentication. Before exposing student data publicly, replace it with Supabase Auth (individual password or magic link) and bind each account to its roster record. Do not deploy shared passwords or service-role keys in frontend code. Admin sign-in uses Supabase Auth email/password; never commit credentials.

## Deploy to Vercel
Import this repository in Vercel, select the Vite preset, and add:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

Build command: `npm run build`; output directory: `dist`.
