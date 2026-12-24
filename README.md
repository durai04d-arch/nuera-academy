# DD IoT Academy

A student learning portal for IoT fundamentals, Arduino and Arduino IDE.

## Planned stack
- React + TypeScript + Vite
- Supabase Auth + PostgreSQL + Row Level Security
- Vercel deployment

## Initial student roster
Sundhar, Nataraj, Soufia, Vedha Dharshini, Kathir, Anbu Selvan, Femina, Srija, Pavithra.

## Security
Never commit passwords, Supabase service-role keys, or other secrets. Configure credentials as environment variables and use Supabase Auth with role-based access control. Student name-only login is not secure; give each student an individual PIN/password or magic-link credential.

## Local development
```bash
npm install
npm run dev
```

## Environment
Copy `.env.example` to `.env.local` and set the Supabase project URL and publishable/anon key.

## Deployment
Import this repository into Vercel and configure:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

Deploy using the Vite preset.
