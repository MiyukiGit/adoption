# Supabase setup

The page uses Supabase Auth for email/password accounts and the
`adoption_applications` table for shared application storage. Any valid email
address is accepted, including Gmail addresses; registration uses that address
and a password (it does not use Google OAuth).

1. Create a Supabase project.
2. The database schema is tracked in [`supabase/migrations/`](./supabase/migrations/).
   For an initial manual setup, you can run [`supabase-schema.sql`](./supabase-schema.sql)
   in the SQL Editor. For automatic updates, follow the GitHub Actions setup below.
3. Copy the project URL and the **publishable/anon key** from Project Settings
   > API into [`supabase-config.js`](./supabase-config.js).
   The browser key is public by design. Never put a `service_role` or secret
   key in this file.
4. In Authentication > URL Configuration, set the site URL to the deployed
   GitHub Pages URL and add it to the redirect URL allow-list. Keep localhost
   listed only if you also want to test auth emails from your local server.
5. Configure the Auth email provider and its SMTP settings for reliable
   confirmation and password-reset email delivery. Email confirmation can be
   enabled in the Supabase Auth provider settings.
6. Serve the page over HTTP(S), then test account registration, email
   confirmation, login, application submission, and password reset.

The SQL enables row-level security: signed-in applicants can only read their
own applications and can only insert applications owned by their account.
Applications cannot be edited or deleted by browser clients. The unique
constraint prevents duplicate applications for the same animal and account.
New applications can only be inserted with the `Submitted` status; staff can
change statuses through the Supabase dashboard.

## Automatically deploy database changes from GitHub

The workflow at [`.github/workflows/supabase-migrations.yml`](./.github/workflows/supabase-migrations.yml)
applies new migration files when they are pushed to the `master` branch. It can
also be started manually from the repository's **Actions** tab. The workflow
uses the Supabase CLI to apply files in `supabase/migrations/`; editing
`supabase-schema.sql` alone does not deploy a change.

1. In Supabase, create an access token under your account's **Access Tokens**
   settings. Copy the project's database password from the project you created.
   The project ID is the short project reference in your Supabase dashboard URL.
2. In GitHub, open the repository's **Settings > Secrets and variables >
   Actions > New repository secret** and add these three secrets:
   - `SUPABASE_ACCESS_TOKEN`: the Supabase personal access token.
   - `SUPABASE_DB_PASSWORD`: the database password for this Supabase project.
   - `SUPABASE_PROJECT_ID`: the project's reference/ID (not its URL or API key).
3. The workflow is configured for this repository's `master` branch. If the
   repository's production branch changes, update `on.push.branches` to match.
4. Commit and push the workflow and migration files to GitHub. Then open
   **Actions > Deploy Supabase migrations** and confirm the first run succeeds.

The first migration safely creates the application table and replaces its
policies if the table was already created using `supabase-schema.sql`. After
switching to migrations, make each future database change in a new,
timestamped SQL file under `supabase/migrations/` and push it to `master`.
This includes SQL that inserts or updates database records; each migration is
applied once, so do not edit a migration after it has been deployed. Do not edit
the remote schema directly in the dashboard after migration tracking has
started, or migration history can get out of sync. The publishable key in
`supabase-config.js` is not a deployment credential; never add a Supabase
secret key or database password to the repository.
