-- =====================================================================
-- Base de ex asegurados para la demo del bot comercial
-- Pegar completo en Supabase > SQL Editor > Run.
-- Los datos son FICTICIOS (de ejemplo). No cargar datos reales en la demo.
-- =====================================================================

-- 1) Tabla
create table if not exists public.ex_asegurados (
  ci               text primary key check (ci ~ '^[0-9]{5,8}$'),
  nombre           text not null,
  fecha_nacimiento date not null,
  plan_anterior    text,
  fecha_baja       date,
  telefono         text,
  creado_en        timestamptz not null default now()
);

-- 2) Seguridad: la tabla NO se puede leer directamente con la clave pública.
--    RLS activado y sin políticas = nadie con la clave "anon" lee la tabla.
alter table public.ex_asegurados enable row level security;
revoke all on public.ex_asegurados from anon, authenticated;

-- 3) Función de consulta por CI.
--    Devuelve solo lo que el bot necesita (sin teléfono) y para una sola CI.
--    Devuelve null si no existe.
create or replace function public.consultar_ex_asegurado(p_ci text)
returns json
language sql
stable
security definer
set search_path = public
as $$
  select json_build_object(
           'ci', e.ci,
           'nombre', e.nombre,
           'fecha_nacimiento', to_char(e.fecha_nacimiento, 'DD/MM/YYYY'),
           'plan_anterior', e.plan_anterior,
           'anio_baja', extract(year from e.fecha_baja)::int
         )
  from public.ex_asegurados e
  where p_ci ~ '^[0-9]{5,8}$'
    and e.ci = p_ci
  limit 1;
$$;

revoke all on function public.consultar_ex_asegurado(text) from public;
grant execute on function public.consultar_ex_asegurado(text) to anon, authenticated, service_role;

-- 4) Datos de ejemplo (ficticios)
insert into public.ex_asegurados (ci, nombre, fecha_nacimiento, plan_anterior, fecha_baja, telefono) values
  ('1234567', 'María Fernanda González', '1985-03-14', 'Plan Integral',     '2024-06-30', '+595981000001'),
  ('3456789', 'Jorge Ramírez',           '1958-11-02', 'Plan Esencial',     '2023-02-28', '+595981000002'),
  ('2345678', 'Lucas Benítez',           '1992-07-21', 'Plan Esencial',     '2025-01-31', '+595981000003'),
  ('4567890', 'Carolina Duarte',         '1988-12-05', 'Plan Familia Plus', '2024-09-30', '+595981000004'),
  ('5678901', 'Rodrigo Villalba',        '1979-04-17', 'Plan Integral',     '2022-11-30', '+595981000005'),
  ('6789012', 'Paola Cáceres',           '1995-01-09', 'Plan Esencial',     '2025-05-31', '+595981000006'),
  ('7890123', 'Diego Martínez',          '1983-08-28', 'Plan Integral',     '2023-07-31', '+595981000007'),
  ('8901234', 'Fernanda Acosta',         '1990-10-12', 'Plan Familia Plus', '2024-03-31', '+595981000008'),
  ('1122334', 'Gustavo Ortiz',           '1969-06-03', 'Plan Integral',     '2021-12-31', '+595981000009'),
  ('2233445', 'Natalia Rojas',           '2000-02-25', 'Plan Esencial',     '2025-08-31', '+595981000010'),
  ('3344556', 'Andrés Insfrán',          '1975-09-19', 'Plan Esencial',     '2023-10-31', '+595981000011'),
  ('4455667', 'Verónica Aquino',         '1987-05-30', 'Plan Familia Plus', '2024-12-31', '+595981000012')
on conflict (ci) do nothing;

-- 5) Prueba: debería devolver a María Fernanda González
select public.consultar_ex_asegurado('1234567');
