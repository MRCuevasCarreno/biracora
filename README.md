# Bitácora Mecánica

Bitácora Mecánica. `local-preview-r1200gs.html` conserva el historial real compartido para una BMW R1200GS 2005 y es solo una demo local; no lo compartas ni despliegues con esos datos. `Index.html` sirve el acceso y el portal autenticado mediante Apps Script y Supabase: búsqueda por patente, ficha del vehículo, historial, órdenes y exportación imprimible a PDF. Los cambios de código locales no actualizan automáticamente la versión ya desplegada en Apps Script.

## Arquitectura elegida para evaluar

La aplicación usa Supabase Auth, Postgres con Row Level Security (RLS) y Storage privado para las fotos. Los registros y fotos se alojan en Supabase, no en el Drive personal de Matías. La aplicación se desplegó como web app de Apps Script con acceso `MYSELF` y ejecución como `USER_DEPLOYING`; solo la cuenta que la desplegó puede abrirla.

La matriz de permisos de la base de datos es:

| Operación | ADMIN | MECHANIC |
| --- | --- | --- |
| Listar y leer trabajos | Todos | Todos |
| Crear trabajos | Sí | Sí |
| Editar trabajos | Todos | No |
| Eliminar trabajos | Todos | No |
| Leer y crear vehículos | Sí | Sí |
| Editar nombre, contacto y chasis del vehículo | Sí | Sí |
| Cambiar marca o modelo del vehículo | Sí | No |
| Eliminar vehículos | No | No |
| Leer y agregar fotos JPG/JPEG/PNG | Según acceso al trabajo | Según acceso al trabajo |
| Eliminar fotos | Sí | No |

Roles y autoría deben derivarse de la identidad autenticada en la base de datos, nunca del selector ni de valores de rol enviados por el cliente. Una clave privilegiada de Supabase nunca debe incluirse en el navegador.

## Estado actual y límites

- `local-preview-r1200gs.html` sigue siendo una demostración visual local con el historial importado; no es una aplicación con inicio de sesión. `Index.html` es la entrada de autenticación por correo y contraseña; `AuthClient.html` recupera la sesión persistente, valida el rol desde el perfil propio y permite cerrar sesión.
- Tras iniciar sesión, el portal muestra las últimas diez patentes agregadas. Se puede buscar por patente o filtrar por marca, modelo, año y nombre del dueño; las listas de marca/modelo se generan desde los vehículos registrados. La ficha permite a ambos roles editar dueño, teléfono, correo y chasis; solo ADMIN puede modificar marca/modelo. Si la patente no existe, se puede registrar el vehículo desde la búsqueda.
- Las órdenes se abren en un diálogo sobre la ficha del vehículo, sin cambiar de vista; se cierra con el botón **Cerrar**, Escape o al pulsar fuera de la ventana. Desde el detalle, **Exportar PDF** abre el diálogo de impresión del navegador para guardarlo como PDF.
- El acceso permanece bloqueado si faltan `SUPABASE_URL` o `SUPABASE_PUBLISHABLE_KEY` en las propiedades del proyecto de Apps Script. El usuario indicó que ya las configuró; no se inspeccionaron sus valores. La app se desplegó con acceso restringido a la cuenta desplegadora, pero no se abrió ni se probó la conexión a Supabase.
- `Client.html` conserva el historial importado y su separación revisada para la demostración local. No se incluye desde la entrada autenticada; las fechas ausentes o no interpretables y los kilometrajes vacíos se muestran sin inventar valores. La fecha `3/11/0201` se conserva en las observaciones como dato no interpretado.
- Los resúmenes y la separación inicial entre trabajo, insumos y observaciones se prepararon localmente a partir del CSV. Las compras sin instalación explícita, los trabajos faltantes, los diagnósticos ambiguos y los resultados no registrados se señalan como “por confirmar”; los valores originales del CSV embebido se conservan. La instalación del DB Killer indicada en las observaciones también se muestra como trabajo. La maqueta no llama a un servicio de IA ni envía esos datos a terceros.
- La pantalla autenticada permite a ambos roles crear vehículos y órdenes vinculadas; ambos pueden editar dueño, teléfono, correo y chasis, mientras que solo ADMIN puede cambiar marca/modelo. Solo ADMIN puede editar órdenes existentes; RLS y los permisos por columna aplican la restricción también a solicitudes directas. Costo y mecánico encargado se guardan en campos separados de observaciones.
- Las órdenes muestran y permiten cargar varias imágenes JPG, JPEG y PNG de hasta 10 MiB cada una. Se listan por nombre y se leen con enlaces firmados de corta duración. El cliente registra primero los metadatos requeridos por la política de Storage; si la carga del archivo falla después de crear esos metadatos, informa que quedó un registro pendiente para revisión.
- En `Client.html`, crear, editar o eliminar servicios solo cambia la página en memoria. Esos cambios se pierden al recargar; el historial de esa maqueta permanece en el código local y no incluye carga de fotos.
- `Code.gs` sirve la plantilla `index` (y acepta `Index` como nombre heredado) y lee la configuración pública de las propiedades del proyecto; conserva funciones de API heredadas que rechazan operaciones reales. `APP_CONFIG.liveModeEnabled` permanece desactivado y no hay usuarios autorizados allí. `appsscript.json` configura el proyecto. No habilites esas funciones heredadas.
- `supabase/migrations/20261119210000_initial_rls_schema.sql`, `supabase/migrations/20261120112500_photo_upload_limits.sql`, `supabase/migrations/20261123130000_vehicles_and_order_creation.sql`, `supabase/migrations/20261201150000_vehicle_contact_and_admin_edit.sql` y `supabase/migrations/20261201180000_admin_job_edits_and_jpg_png_photos.sql` definen el esquema y permisos. La migración nueva queda preparada; no se aplicó SQL remoto.
- `supabase/tests/database/rls.sql` contiene pruebas pgTAP con usuarios, trabajos y fotos ficticios; crea pgTAP dentro de la transacción si falta y revierte ese cambio al finalizar. No crea cuentas utilizables ni usa contraseñas reales.
- El código de persistencia está implementado, pero no se conectó ni probó contra Supabase remoto. El historial de la moto es el único conjunto de datos reales incluido en el repositorio; no importes ese historial ni otros datos personales/fotos a Supabase.
- El registro público de Auth está deshabilitado en `supabase/config.toml`. Antes de habilitar una conexión real, verifica en la configuración Auth del proyecto que también esté deshabilitado: ocultar un botón de registro no bloquea la API pública y los nuevos perfiles tienen rol `MECHANIC`.

El usuario confirmó la rotación de la contraseña de base de datos expuesta y que el registro público está deshabilitado; ninguno de esos estados se verificó independientemente. Se desplegó la app web privada de Apps Script. No se conectó ni probó Supabase y no se ejecutó SQL remoto. Nunca compartas contraseñas ni claves por chat.

La demo histórica puede ocultar acciones según un rol simulado para facilitar la revisión visual; eso no es un control de seguridad. En la aplicación autenticada, los permisos dependen de RLS. No se afirma que la autenticación o el control de acceso estén listos para producción.

## Probar la maqueta

1. Abre `local-preview-r1200gs.html` para la demo visual con historial o `local-preview-auth.html` para revisar la nueva pantalla de acceso bloqueada. `index.html` contiene plantillas de Apps Script y no funciona directamente como archivo local.
2. Escribe `LZ233` carácter por carácter o prueba `LZ`, `233`, `lz 233` y `LZ-233`: las coincidencias parciales deben aparecer mientras escribes, ignorando mayúsculas, espacios y guiones. Al abrir la única motocicleta, deben aparecer sus 52 servicios, en páginas de hasta 10 entradas, con el contacto Matias Cuevas / `+569 900 91 888`.
3. Las entradas sin fecha o kilometraje se muestran como “Sin información”; las fechas vacías o no interpretables quedan al final y no se derivaron valores faltantes. El registro con `3/11/0201` conserva esa fecha original en sus observaciones.
4. El selector sigue siendo simulado: como Marco/Mecánico, los registros importados no están asignados a su identidad ficticia y no se pueden editar; como Matías/Admin demo, se pueden editar. No es una prueba de permisos reales.
5. Abre un servicio para revisar trabajo completo, resumen, insumos, observaciones, mecánico, fecha, kilometraje y costo; puedes volver al historial o a la búsqueda. Prueba crear, editar o eliminar servicios y usa la impresión. Los cambios interactivos se pierden al recargar; vuelven los 52 registros del código.
6. El historial personal está en `Client.html` y el CSV original permanece local. No compartas, publiques ni despliegues el proyecto con esos archivos; no configures credenciales ni uses la maqueta para persistir información.

La vista previa local usa una configuración vacía, por lo que deja el botón de acceso deshabilitado y no carga el SDK. No se pudieron inspeccionar las propiedades privadas de Apps Script desde este entorno. Si se configuran las propiedades, `AuthClient.html` carga Supabase JS y el SDK gestiona la sesión y sus tokens; el cliente solo acepta la clave publicable. La demo histórica local sigue usando datos estáticos y no autentica ni persiste cambios.

## Esquema y pruebas de seguridad (sin SQL remoto)

La migración define `profiles` ligado a `auth.users`, `jobs` con autoría y `job_photos` con metadatos/ruta de almacenamiento. Un trigger crea cada perfil como `MECHANIC` para nuevos usuarios y la migración crea perfiles `MECHANIC` para cuentas Auth existentes, sin cambiar perfiles que ya existan ni confiar en metadatos del usuario. La migración no concede a clientes permisos para insertar/cambiar IDs, autoría o roles; la política de rol no permite escrituras desde el cliente.

### Asignación inicial de ADMIN (procedimiento elegido; pendiente)

Para este prototipo se elige una única asignación inicial y manual: Matías será el único ADMIN. No se construirá un flujo recurrente de administración desde un backend. Esto no crea una cuenta ni asigna el rol ahora: no se verificó ninguna identidad en el proyecto. El nombre “Matías” por sí solo no identifica de forma segura una cuenta; antes de la operación habrá que comprobar la identidad autenticada y su UUID exacto.

Cuando una persona operadora autorizada pueda acceder al canal administrativo confiable del proyecto:

1. Usa la cuenta individual ya establecida para Matías y verifica su identidad por el proceso administrativo aprobado. Mantén deshabilitado el registro público. No compartas contraseñas ni uses metadatos de Auth para otorgar el rol.
2. La persona operadora inicia sesión en el panel administrativo del proyecto correcto y confirma que no haya otro perfil `ADMIN`. Identifica el perfil de Matías mediante la cuenta verificada y comprueba su UUID y rol actual. Si hay cero o más de una coincidencia, o ya existe otro `ADMIN`, se detiene y resuelve la identidad/situación antes de cambiar nada.
3. En el SQL Editor del proyecto correcto, la persona operadora ejecuta una sola actualización reemplazando el marcador por el UUID que verificó. El UUID debe coincidir con Matías; no se debe buscar ni asignar por nombre:

   ```sql
   update public.profiles
   set role = 'ADMIN'
   where id = '<UUID_VERIFICADO_DE_MATIAS>'::uuid
     and role = 'MECHANIC'
   returning id, role;
   ```

   Solo se continúa si la consulta devuelve exactamente el UUID confirmado y el rol `ADMIN`. Si no devuelve una fila, se detiene y se investiga; no se amplía el filtro ni se repite a ciegas.
4. La persona operadora verifica que ese perfil sea el único `ADMIN` y registra en el registro operativo quién hizo el cambio, cuándo, el proyecto y el UUID verificado. No registra contraseñas, tokens ni claves. Cualquier corrección o cambio posterior de rol requiere de nuevo una operación administrativa autorizada.

Este procedimiento es una guía para una futura operación, no una migración ni una consulta ejecutada. Nunca se debe efectuar desde el cliente, el selector visual, ni con una clave privilegiada en el navegador. No demuestra que el sistema esté listo para producción.

Las políticas RLS cubren llamadas directas a las tablas y a `storage.objects`: ambos roles pueden leer todos los trabajos visibles y agregar metadatos/fotos; solo ADMIN puede editar o borrar órdenes, metadatos y archivos. El bucket privado `work-photos` permite JPEG y PNG (incluidos `.jpg` y `.jpeg`), con un máximo de 10 MiB por archivo; WebP y HEIC no se permiten para nuevas cargas. La configuración local mantiene además un límite global de 50 MiB. La migración `20261201180000_admin_job_edits_and_jpg_png_photos.sql` actualiza la política de edición y las restricciones para nuevas filas; no valida retroactivamente metadatos preexistentes. Los controles de metadatos no verifican que MIME y tamaño correspondan a los bytes reales. El archivo debe tener una fila de metadatos antes de poder cargarse; la lectura requiere metadatos asociados. Si una carga falla después de insertar la fila de metadatos, esta queda pendiente de revisión; el cliente informa el error. El borrado de un trabajo elimina metadatos en cascada, no los objetos de Storage: antes de borrar, un cliente debe coordinar la limpieza de archivos. ADMIN puede borrar objetos huérfanos.

Las pruebas usan únicamente identidades `example.invalid` y UUIDs de fixture. Cubren acceso anónimo, lectura/listado, creación, autoría derivada de `auth.uid()`, edición/borrado por rol, fotos y Storage, cambio de IDs, falsificación de rol/autoría mediante llamadas SQL directas y las restricciones de tipo/tamaño de los metadatos. No verifican que la API de Storage rechace cargas reales.

La configuración `supabase/config.toml` no está vinculada a un proyecto remoto. Una ejecución previa de `supabase test db` pasó 38 pruebas pgTAP, antes de los cambios actuales. Las pruebas pgTAP del estado actual incluyen permisos de vehículos, edición de órdenes solo por ADMIN y límites JPG/PNG, con identidades `example.invalid` y fixtures ficticios. No se pudieron ejecutar en este entorno porque Supabase CLI y `psql` no están disponibles; no se inició la API local ni se ejecutó SQL remoto. Las pruebas no son una garantía de producción.

Antes de habilitar datos reales aún hay que definir el alta segura de administradores, probar la carga y rechazo de archivos a través de Storage, validar la correspondencia entre metadatos y contenido, definir errores y enlaces firmados, limpieza coordinada de Storage, respaldos, retención, sesiones, costos y revisión independiente de políticas. No se afirma que la seguridad esté lista para producción.

La documentación oficial describe [Supabase Auth](https://supabase.com/docs/guides/auth), [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security) y [control de acceso a Storage](https://supabase.com/docs/guides/storage/security/access-control). El plan gratuito publica límites de almacenamiento —incluidos 500 MB de base de datos y 1 GB de archivos— y pausa proyectos tras una semana de inactividad. Revisar [precios y límites actuales](https://supabase.com/pricing) antes de depender del servicio; pueden cambiar.

## Archivos del prototipo

- `index.html`: página principal de acceso por correo y contraseña, servida por Apps Script.
- `Styles.html`: estilos adaptables para escritorio, móvil e impresión.
- `AuthClient.html`: cliente de autenticación y operaciones de vehículos/órdenes; Supabase JS se carga solo cuando la configuración está presente. Las sesiones y sus tokens los administra el SDK.
- `local-preview-auth.html`: vista estática de acceso, bloqueada mientras la configuración esté vacía.
- `Client.html`: historial local importado del CSV y comportamiento interactivo solo en memoria; no se incluye en la entrada autenticada.
- `Code.gs`: sirve la plantilla `index` (con respaldo para `Index`) y lee la configuración pública de Supabase desde propiedades del proyecto; sus APIs de datos siguen deliberadamente bloqueadas.
- `appsscript.json`: configuración del prototipo Apps Script.
- `prompt-inicial.txt`: prompt original, conservado.

La app ya está desplegada en Apps Script con acceso `MYSELF`. El archivo HTML principal puede llamarse `index` o `Index`; `Code.gs` prefiere `index`, para que una plantilla actualizada no quede oculta por una `Index` antigua si ambas existen. En **Project Settings → Script properties**, configura `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` copiando ambos valores desde los ajustes API del proyecto correcto. No los compartas por chat ni los guardes en el repositorio; no uses `service_role`. Los usuarios deben ser las cuentas individuales existentes e indicadas para el proyecto, con sus propios correos/contraseñas; no se implementa registro ni se crean claves compartidas. Los perfiles nuevos reciben `MECHANIC`; la asignación inicial de ADMIN sigue el procedimiento documentado arriba.

Al abrir la app, la interfaz consulta y crea vehículos y órdenes directamente con la clave publicable, siempre que las propiedades estén configuradas. La conexión aún no se ha probado. La sesión/rol no reemplazan a RLS: Postgres valida el rol, la autoría, la selección de vehículo y las columnas permitidas.
