# QueCurso con login y base de datos (gratis)

Esta versión guarda las cuentas, los planes de carrera por universidad y el avance de cada persona en **Supabase** (plan gratuito), y se publica en **GitHub Pages**.

## 1. Crear el proyecto en Supabase
1. Entrá a supabase.com, creá una cuenta y un proyecto nuevo (plan Free). Guardá la contraseña de la base en un lugar seguro; esta app no la usa.
2. Andá a **SQL Editor > New query**, pegá todo el contenido de `schema.sql` y tocá **Run**.
3. Andá a **Authentication > Sign In / Providers > Email** y, para probar rápido, desactivá **Confirm email**. Si lo dejás activado, cada persona tendrá que confirmar su email antes de ingresar.
4. Andá a **Project Settings > API** y copiá la **Project URL** y la clave **anon public**.

## 2. Conectar la app
Abrí `config.js` y pegá esos dos datos entre las comillas. No uses nunca la clave `service_role`.

## 3. Publicar en GitHub Pages
Igual que antes: subí estos archivos sueltos a un repositorio público (`index.html`, `config.js`, `manifest.json`, `sw.js`, `icon-192.png`, `icon-512.png`; `schema.sql` y `README.md` son opcionales) y activá **Settings > Pages** con la rama `main`.

Después volvé a Supabase, a **Authentication > URL Configuration**, y:
- Poné tu dirección de GitHub Pages en **Site URL** (por ejemplo `https://TU-USUARIO.github.io/quecurso/`).
- Agregá esa misma dirección en **Redirect URLs**. Sin esto fallan el login con Google y el enlace de recuperar contraseña.

## 4. (Opcional) Login con Google
1. Entrá a console.cloud.google.com, creá un proyecto y configurá la **pantalla de consentimiento de OAuth** (tipo Externo). Mientras esté en modo prueba, solo pueden entrar las cuentas que agregues como usuarios de prueba; para abrirlo a todos hay que publicarla.
2. En **APIs y servicios > Credenciales**, creá un **ID de cliente de OAuth** de tipo *Aplicación web*. En **URI de redireccionamiento autorizados** pegá `https://TU-PROYECTO.supabase.co/auth/v1/callback` (la URL de tu proyecto + `/auth/v1/callback`; Supabase te la muestra en la pantalla del proveedor Google).
3. Copiá el **Client ID** y el **Client Secret** y pegalos en Supabase, en **Authentication > Sign In / Providers > Google**. Activá el proveedor y guardá.
4. En `config.js` cambiá `google: false` por `google: true` y volvé a subir el archivo. Aparece el botón “Continuar con Google”.

Los nombres de los menús de Google y Supabase pueden cambiar con el tiempo; si algo no coincide, buscá la opción equivalente.

## Cómo funciona
- Al abrir la app se ve **Ingresar / Registrarme**. Con "Mantener la sesión iniciada" tildado no te pide la contraseña la próxima vez.
- Si es tu primera vez, elegís **universidad** y **carrera** en las listas desplegables, o cargás la tuya (Excel o CSV, o el plan de ejemplo). Cada plan nuevo queda disponible para todas las personas.
- Si olvidás tu contraseña, en **Ingresar** tocás “¿Olvidaste tu contraseña?” (con tu email escrito). Con Google (si lo activás) entrás con un toque y la app no guarda ninguna contraseña tuya.
- Tu avance (estados, notas, parciales y temas editados) se guarda en la nube y lo ves igual desde el celular o la computadora.
- La contraseña la guarda Supabase Auth, cifrada. Las tablas de la app no la contienen.

## Límites y cosas a saber
- Cualquier persona registrada puede cargar un plan. Si alguien carga uno incorrecto, se corrige desde Supabase > Table Editor.
- La recuperación de contraseña usa el email de Supabase: llega un enlace que abre la app en una pantalla para elegir la contraseña nueva. El servicio de email gratuito de Supabase tiene límite de envíos por hora. Quien entra con Google no tiene contraseña en la app.
- El PDF solo se puede leer dentro de claude.ai; en esta versión usá Excel o CSV.
- Los límites del plan gratuito de Supabase pueden cambiar: revisalos en su sitio. Un proyecto gratuito sin uso puede pausarse y hay que reactivarlo desde el panel.
