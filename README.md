# Bot Comercial Oami

Demo del chatbot de ventas de Oami para ex asegurados y prospectos.

## Contenido

| Ruta | Qué es |
|---|---|
| `demo/demo-bot-comercial.html` | Demo autocontenida (chat + panel de lead tipo Kommo). Se abre con doble clic en el navegador. |
| `supabase/consultar_ex_asegurado.sql` | Función RPC que consulta un ex asegurado por CI en la tabla real `ex_asegurados_oami` (proyecto Supabase OamiCrm). |
| `supabase/demo_ex_asegurados_ficticios.sql` | Script alternativo: crea una tabla `ex_asegurados` con 12 filas **ficticias** y la misma función, para probar en otro proyecto. |

## Cómo usar la demo

1. Abrir `demo/demo-bot-comercial.html` en el navegador.
2. Sin configurar nada, la demo usa una base de ejemplo local (datos ficticios).
3. Para consultar Supabase: en **⚙ Configuración** cargar el *Project URL* y la clave **publishable (anon)** del proyecto. Se guardan solo en ese navegador (localStorage).

Los tres planes (Cuidado Esencial, Preferencial e Integral) se cargaron a partir de los PDF de coberturas de Oami (versión 03, 01/01/2024); la demo no muestra precios. Las demás preguntas frecuentes (edad, pagos, beneficiarios, baja) siguen siendo de **ejemplo**.

## Claves y seguridad

- La clave *publishable / anon* de Supabase es pública por diseño (va en el navegador). Aun así, **no está guardada en este repositorio**: la URL y la clave se cargan desde la configuración de la demo.
- La clave pública no lee la tabla directamente; solo puede llamar a `consultar_ex_asegurado`, que devuelve un registro por CI exacta.
- **Nunca** subir aquí la clave `service_role` / secret, ni exportaciones de la tabla de ex asegurados.

## Publicar en Vercel

1. En [vercel.com](https://vercel.com) → **Add New… → Project** → importar el repositorio `Bot_Comercial`.
2. Framework: **Other**. Sin comando de build. **Deploy**.
3. La raíz del sitio abre la demo (`vercel.json` redirige `/` a `demo/demo-bot-comercial.html`). Cada cambio en `main` se publica solo.

La versión publicada usa la base de ex asegurados de ejemplo. No cargar la URL ni la clave de Supabase en el código: con el link público, cualquiera podría consultar nombres por CI.
