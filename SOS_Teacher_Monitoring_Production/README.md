# SOS Teacher Monitoring — Sialkot (Vercel + Supabase)

This project is a static Vite frontend with Supabase Auth, Postgres and private Supabase Storage. It has one administrator login alias (`sosadmin`) with full application access. Database and photo policies are restricted to the one configured administrator email. The administrator can create/edit/delete reports, approve/return reports, view attendance and view photo evidence. Reports support Kamil Awais (Computer) and Hafiz Suleman (Quran), with Boys Class and Girls Class selected independently. Topics are entered manually; no student names or counts are collected.

## 1. Create Supabase project
1. Create a project at https://supabase.com and save its database password safely.
2. Open **SQL Editor**, paste and run `supabase/schema.sql`.
3. Open **Project Settings → API** (or API Keys) and copy the Project URL and publishable/anon key. Never use the `service_role` key in the website.
4. Open **Authentication → Users → Add user**. Create exactly one administrator user using an email address you control and the strong password you choose. Disable public sign-ups in Authentication settings.
5. Keep the admin email; you will enter it in `.env.local` and Vercel environment variables. The visible login username is `sosadmin`.

## 2. Configure locally
Create a `.env.local` file in the project root using `.env.example` as a template. Fill in your Supabase Project URL, publishable/anon key, and the exact administrator email. These values are read at build time by Vite. The same email must replace `admin@example.com` in the SQL policies before you run the SQL script.

The password is not stored in source code. Supabase Auth verifies it. Do not commit passwords, service-role keys, or private credentials to GitHub.

## 3. Run and test
Install Node.js LTS, then from this folder run:
```bash
npm install
npm run dev
```
Open the local URL Vite prints. Test sign-in, create a report for each teacher, select one/both sessions, upload photos, approve/return, edit, delete, sign out, and sign in from a second device/browser.

Build check:
```bash
npm run build
```

## 4. Deploy to Vercel using GitHub
1. Push this project folder to a GitHub repository.
2. In Vercel choose **Add New → Project**, import that repository.
3. Framework preset: **Vite**; Build command: `npm run build`; Output directory: `dist`.
4. Deploy. No Supabase service-role key or backend secret is required in Vercel because the frontend uses Supabase Auth + RLS with the public anon/publishable key.

## Security and production notes
- Authentication is server-verified by Supabase Auth. The website's single username is a UI alias; the account email is configured through the `VITE_ADMIN_EMAIL` environment variable.
- RLS policies require an authenticated Supabase session for all report and photo operations. Public sign-up must remain disabled. Create only the intended administrator account.
- The `anon`/publishable key is public by design; never put the `service_role` key in frontend code.
- Photos are stored in a private bucket and shown using expiring signed URLs. Maximum upload size is 8 MB per image.
- This is a prepared application package, not yet a connected or live deployment. You must create/configure the Supabase project and administrator account, then deploy through your own Vercel/GitHub account.
- The SQL script restricts database and storage access to the exact administrator email. Before running it, replace every occurrence of `admin@example.com` in `supabase/schema.sql` with the exact email used for the single Supabase Auth user. Disable public sign-ups and do not create additional accounts.
