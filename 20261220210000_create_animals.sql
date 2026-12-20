-- Public catalogue of adoptable animals. Names and genders come from the
-- shelter's animal document. This migration is safe to re-run.
create table if not exists public.animals (
  id text primary key,
  name text not null,
  gender text not null check (gender in ('male', 'female')),
  created_at timestamptz not null default now()
);

alter table public.animals enable row level security;

revoke all privileges on public.animals from anon, authenticated;
grant select on public.animals to anon, authenticated;

drop policy if exists "Anyone can view animals" on public.animals;
create policy "Anyone can view animals"
  on public.animals
  for select
  to anon, authenticated
  using (true);

insert into public.animals (id, name, gender) values
  ('biscuit', 'Biscuit', 'male'),
  ('milo-bruni', 'Milo and Bruni', 'male'),
  ('kiko', 'Kiko', 'male'),
  ('tara', 'Tara', 'female'),
  ('shankar', 'Shankar', 'male'),
  ('susu', 'Susu', 'female'),
  ('upin-ipin', 'Upin & Ipin', 'male'),
  ('molly', 'Molly', 'female'),
  ('bobby', 'Bobby', 'male'),
  ('panda-3kg', 'Panda', 'female'),
  ('blacky', 'Blacky', 'female'),
  ('panda-4-5kg', 'Panda', 'female'),
  ('oreo', 'Oreo', 'male'),
  ('kannama', 'Kannama', 'female'),
  ('luna', 'Luna', 'male')
on conflict (id) do update
  set name = excluded.name,
      gender = excluded.gender;
