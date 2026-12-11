-- Manual bootstrap copy. For ongoing schema changes, add a new migration under
-- supabase/migrations/ and deploy it through GitHub Actions.
create table if not exists public.adoption_applications (
  id uuid primary key default gen_random_uuid(),
  applicant_id uuid not null references auth.users (id) on delete cascade,
  applicant_name text not null,
  applicant_email text not null,
  contact_email text not null,
  animal_id text not null,
  animal_name text not null,
  animal_image text not null,
  animal_alt text not null,
  phone text not null,
  address text not null,
  reason text not null,
  status text not null default 'Submitted'
    check (status in ('Submitted', 'Reviewing', 'Approved', 'Rejected')),
  submitted_at timestamptz not null default now(),
  constraint one_application_per_animal_per_applicant unique (applicant_id, animal_id)
);

alter table public.adoption_applications enable row level security;

revoke all privileges on public.adoption_applications from anon, authenticated;
grant select, insert on public.adoption_applications to authenticated;

drop policy if exists "Applicants can read their own applications"
  on public.adoption_applications;
create policy "Applicants can read their own applications"
  on public.adoption_applications
  for select
  to authenticated
  using ((select auth.uid()) = applicant_id);

drop policy if exists "Applicants can submit their own applications"
  on public.adoption_applications;
create policy "Applicants can submit their own applications"
  on public.adoption_applications
  for insert
  to authenticated
  with check (
    (select auth.uid()) = applicant_id
    and status = 'Submitted'
  );
