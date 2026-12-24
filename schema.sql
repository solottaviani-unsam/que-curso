-- QueCurso: tablas y reglas de seguridad. Pegalo completo en Supabase > SQL Editor > Run.

-- Perfil de cada usuario (la contraseña NO se guarda acá: la maneja Supabase Auth, cifrada).
create table if not exists public.perfiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nombre text not null default '' check (length(nombre) <= 40),
  plan_actual uuid,
  creado timestamptz not null default now()
);

-- Planes de carrera, por universidad. Los ven todas las personas registradas.
create table if not exists public.planes (
  id uuid primary key default gen_random_uuid(),
  universidad text not null check (length(btrim(universidad)) between 2 and 120),
  carrera text not null check (length(btrim(carrera)) between 2 and 120),
  mats jsonb not null check (jsonb_typeof(mats) = 'array' and jsonb_array_length(mats) between 1 and 200),
  creado_por uuid references auth.users(id) on delete set null,
  creado timestamptz not null default now()
);
-- Evita duplicados: misma universidad + misma carrera (sin importar mayúsculas ni espacios).
create unique index if not exists planes_uni_carrera on public.planes (lower(btrim(universidad)), lower(btrim(carrera)));

alter table public.perfiles drop constraint if exists perfiles_plan_actual_fkey;
alter table public.perfiles add constraint perfiles_plan_actual_fkey foreign key (plan_actual) references public.planes(id) on delete set null;

-- Avance de cada usuario en cada plan: estados, notas finales, notas de parciales y temas editados.
create table if not exists public.progreso (
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_id uuid not null references public.planes(id) on delete cascade,
  estados jsonb not null default '{}'::jsonb,
  notas jsonb not null default '{}'::jsonb,
  parciales jsonb not null default '{}'::jsonb,
  temas jsonb not null default '{}'::jsonb,
  actualizado timestamptz not null default now(),
  primary key (user_id, plan_id)
);

-- Seguridad a nivel de fila: cada persona solo accede a lo suyo.
alter table public.perfiles enable row level security;
alter table public.planes enable row level security;
alter table public.progreso enable row level security;

drop policy if exists perfiles_propio on public.perfiles;
create policy perfiles_propio on public.perfiles for all to authenticated
  using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists planes_ver on public.planes;
create policy planes_ver on public.planes for select to authenticated using (true);
drop policy if exists planes_crear on public.planes;
create policy planes_crear on public.planes for insert to authenticated with check (auth.uid() = creado_por);
-- Los planes no se editan ni se borran desde la app (para no romper el avance de otras personas).
-- Para corregir uno, hacelo desde Supabase > Table Editor.

drop policy if exists progreso_propio on public.progreso;
create policy progreso_propio on public.progreso for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.perfiles to authenticated;
grant select, insert on public.planes to authenticated;
grant select, insert, update, delete on public.progreso to authenticated;
