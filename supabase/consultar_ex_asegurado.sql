-- Función RPC que usa el bot para consultar un ex asegurado por CI
-- sobre la tabla real public.ex_asegurados_oami (proyecto Supabase OamiCrm).
-- La tabla NO se versiona aquí (contiene datos personales reales).
--
-- - Solo acepta CI de 5 a 8 dígitos, coincidencia exacta, una fila.
-- - Devuelve solo nombre, plan anterior y año de baja (null si es 1900 o inválido).
-- - SECURITY DEFINER: la clave pública (anon) no lee la tabla, solo llama esta función.

create or replace function public.consultar_ex_asegurado(p_ci text)
returns json
language sql
stable
security definer
set search_path to 'public'
as $function$
  select json_build_object(
           'ci', e.ci,
           'nombre', initcap(lower(trim(e.nombre_completo))),
           'plan_anterior', e.ultimo_plan,
           'anio_baja', case when e.fecha_baja ~ '^\d{4}-\d{2}-\d{2}$' and left(e.fecha_baja,4) > '1900'
                             then left(e.fecha_baja,4)::int end
         )
  from public.ex_asegurados_oami e
  where p_ci ~ '^[0-9]{5,8}$'
    and e.ci = p_ci
  limit 1;
$function$;
