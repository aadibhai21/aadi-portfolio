# Aadi Digital Studio — backend setup

The current GitHub Pages site is static. This folder prepares a Supabase database model for a secure multi-user workspace; it does not activate a backend by itself.

## 1. Create the backend
1. Create a Supabase project at https://supabase.com/dashboard.
2. Open **SQL Editor → New query**.
3. Paste and run `supabase-schema.sql`.
4. In **Authentication → URL Configuration**, add your deployed website URL to the allowed redirect URLs:
   `https://aadibhai21.github.io`
   and
   `https://aadibhai21.github.io/aadi-portfolio/**`

## 2. Public browser configuration
Copy `supabase-config.example.js` to `supabase-config.js` and replace the placeholders with the project's **Project URL** and **publishable/anon key** from Supabase → Project Settings → API.

The publishable/anon key is designed for browser use when Row Level Security is enabled. Never put a service_role key, database password, or secret key in a public GitHub repository.

## 3. Authentication and access
- Create the studio owner's user through Supabase Authentication.
- Add a matching row to `studio_profiles` (same auth user UUID).
- Add client records in `clients`.
- After inviting a client to Supabase Auth, set that client's auth UUID in `clients.portal_user_id` and `projects.client_user_id` / `invoices.client_user_id`.
- RLS policies restrict owner records to the owner account and allow assigned clients read-only access to their own projects, milestones, invoices and visible updates.

## 4. Before using real client data
- Connect the dashboard UI to Supabase Auth and replace localStorage CRUD with authenticated database calls.
- Add server-side email, file-upload and payment workflows (never trust a browser-only payment status).
- Configure backups, MFA, domain/redirect settings and privacy/legal pages.
- Test RLS using separate owner and client accounts before launch.

## Current status
Database schema and access policies are prepared. The existing dashboard remains a local demo until the Supabase project is configured and the dashboard's data/auth layer is connected. Do not store real client, payment or confidential information in the current demo.
