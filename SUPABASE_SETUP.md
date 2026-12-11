# Supabase setup

The page uses Supabase Auth for email/password accounts and the
`adoption_applications` table for shared application storage. Any valid email
address is accepted, including Gmail addresses; registration uses that address
and a password (it does not use Google OAuth).

1. Create a Supabase project.
2. In the SQL Editor, run [`supabase-schema.sql`](./supabase-schema.sql).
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
