
-- 1) PERFIL (una fila por usuario: presupuesto, meta de ahorro, recordatorio)
create table if not exists public.perfiles (
  user_id             uuid primary key references auth.users (id) on delete cascade,
  nombre              text not null default '',
  municipio           text not null default '',
  presupuesto_semanal numeric(12,2) not null default 0,
  inicio_semana       date,
  meta_nombre         text,
  meta_objetivo       numeric(12,2),
  meta_ahorrado       numeric(12,2) default 0,
  recordatorio_activo boolean not null default true,
  hora_recordatorio   int not null default 20,
  minuto_recordatorio int not null default 0,
  actualizado         timestamptz not null default now()
);

-- 2) CATEGORÍAS PERSONALIZADAS
create table if not exists public.categorias (
  user_id uuid not null references auth.users (id) on delete cascade,
  id      bigint not null,
  nombre  text not null,
  activa  boolean not null default true,
  primary key (user_id, id)
);

-- 3) GASTOS FIJOS
create table if not exists public.gastos_fijos (
  user_id uuid not null references auth.users (id) on delete cascade,
  id      bigint not null,
  nombre  text not null,
  monto   numeric(12,2) not null default 0,
  activo  boolean not null default true,
  primary key (user_id, id)
);

-- 4) ACTIVIDADES (planeadas de la semana)
create table if not exists public.actividades (
  user_id                 uuid not null references auth.users (id) on delete cascade,
  id                      bigint not null,
  nombre                  text not null,
  dia                     int not null,
  costo                   numeric(12,2) not null default 0,
  categoria               text not null default 'otro',
  categoria_personalizada text,
  estado                  text not null default 'pendiente',
  monto_real              numeric(12,2),
  es_hormiga              boolean not null default false,
  primary key (user_id, id)
);

-- 5) GASTOS (lo que realmente se gastó)
create table if not exists public.gastos (
  user_id                 uuid not null references auth.users (id) on delete cascade,
  id                      bigint not null,
  concepto                text not null,
  monto                   numeric(12,2) not null default 0,
  categoria               text not null default 'otro',
  categoria_personalizada text,
  fecha                   timestamptz not null default now(),
  actividad_id            bigint,
  es_hormiga              boolean not null default false,
  primary key (user_id, id)
);

-- 6) HISTORIAL DE SEMANAS CERRADAS
create table if not exists public.semanas (
  user_id      uuid not null references auth.users (id) on delete cascade,
  inicio       date not null,
  fin          date not null,
  presupuesto  numeric(12,2) not null default 0,
  gastado      numeric(12,2) not null default 0,
  ahorro       numeric(12,2) not null default 0,
  actividades  jsonb not null default '[]'::jsonb,
  primary key (user_id, inicio)
);

-- 7) MOVIMIENTOS DE AHORRO
create table if not exists public.movimientos_ahorro (
  user_id   uuid not null references auth.users (id) on delete cascade,
  id        bigint not null,
  monto     numeric(12,2) not null default 0,
  fecha     timestamptz not null default now(),
  es_retiro boolean not null default false,
  nota      text not null default '',
  primary key (user_id, id)
);

-- 8) LISTA DE CONTROL
create table if not exists public.lista (
  user_id uuid not null references auth.users (id) on delete cascade,
  id      bigint not null,
  texto   text not null,
  hecho   boolean not null default false,
  primary key (user_id, id)
);

-- =====================================================================
--  SEGURIDAD (Row Level Security): cada usuario SOLO ve y modifica
--  sus propias filas.
-- =====================================================================
do $$
declare
  t text;
begin
  foreach t in array array[
    'perfiles','categorias','gastos_fijos','actividades',
    'gastos','semanas','movimientos_ahorro','lista'
  ]
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "dueno_total" on public.%I', t);
    execute format(
      'create policy "dueno_total" on public.%I
         for all to authenticated
         using (auth.uid() = user_id)
         with check (auth.uid() = user_id)', t);
  end loop;
end $$;
