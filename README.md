# Mi entrenamiento híbrido · v2

Aplicación web estática (PWA) para GitHub Pages, con Supabase Auth y PostgreSQL. Conserva las 34 actividades originales y sus identificadores. No necesita Node.js, npm ni un servidor propio.

## 1. Antes de publicar

- Si ya usas v1, exporta su respaldo JSON en cada dispositivo con historial. Conserva las copias en privado: **no las subas a GitHub**. No borres los datos del navegador.
- En Supabase > Table Editor comprueba `rutina_ejercicios` (34 filas) y `registros_entrenamiento`. Si no existen, abre SQL Editor y ejecuta todo `database_entrenamiento.sql` una sola vez. Es el mismo esquema anterior, no una migración destructiva. Si ya existen ambas tablas, no vuelvas a ejecutarlo; comprueba que las columnas y políticas RLS coincidan con el archivo. Si existe solo una tabla, revisa antes de continuar.
- En Authentication > Users crea tu usuario con correo y contraseña, Auto Confirm User si corresponde. Para uso personal, desactiva el registro público desde la configuración de Auth. Asegúrate de que el proveedor Email esté habilitado y no limites la sesión a un solo dispositivo.
- Abre `config.js`: la URL ya está configurada. Sustituye `COLOCA_AQUI_TU_PUBLISHABLE_KEY` por la clave **sb_publishable_...** (sin cambiar las comillas). Esta clave es pública; la protección de registros depende de Auth y RLS. Nunca pongas la contraseña de PostgreSQL, service_role, sb_secret, tu contraseña de inicio de sesión ni archivos de respaldo en GitHub.

## 2. GitHub Pages

1. Descomprime el ZIP. Sube los archivos de su raíz al repositorio `mi-entrenamiento`, reemplazando los anteriores; no subas el ZIP ni una carpeta contenedora. Puedes quitar el antiguo LEEME.txt. El SQL es solo para ejecutarlo en Supabase, no se ejecuta en Pages.
2. Settings > Pages > Deploy from a branch > main > / (root) > Save (si ya está configurado, no hay que repetirlo).
3. En Actions comprueba que el despliegue finalice correctamente; abre tu enlace `https://TU-USUARIO.github.io/mi-entrenamiento/`. Si aparece la versión anterior, recarga con Ctrl+F5 y cierra/reabre la PWA. Si persiste, elimina el service worker antiguo desde las herramientas del navegador (sin borrar almacenamiento local) y recarga.
4. Inicia sesión con el usuario de Supabase. En iPhone abre el enlace en Safari > Compartir > Añadir a pantalla de inicio. Usa la misma cuenta en el PC. Las sesiones de la app instalada y Safari pueden tener almacenamiento separado.

## 3. Prueba de aceptación (antes de migrar todo)

1. En el PC, abre un ejercicio del día actual, marca realizado, registra `45 lb` y reps `10/10/8`. Pulsa fuera del campo para guardarlo. En Perfil, pulsa Sincronizar ahora y espera el estado Sincronizado.
2. En Supabase > Table Editor > registros_entrenamiento verifica una fila con tu usuario, fecha, ejercicio, estado done y peso_kg cercano a 20.412. En el móvil entra con la misma cuenta y usa Sincronizar ahora: deben verse los mismos valores.
3. En el móvil cambia las repeticiones, sincroniza y verifica en PC. Abre Progreso e Historial; verifica que la carga aparezca para el ejercicio correcto.
4. Para probar offline, abre primero la app en línea, con sesión iniciada. Desconecta internet, modifica un ejercicio, reconecta y comprueba que se sincronice. El almacenamiento del navegador puede ser eliminado por el sistema; no es un sustituto del respaldo.
5. Si tienes un segundo usuario de prueba, verifica que no pueda ver registros del primero. RLS debe estar activa en las dos tablas y las políticas deben coincidir con el SQL.
6. Devuelve el ejercicio de prueba a su estado real. En Perfil, pulsa Migrar datos anteriores (mismo navegador/origen) o Importar respaldo y elige los JSON v1. Se importan solo registros ausentes. Si ocurre un fallo parcial, puedes repetir la importación. Los pesos antiguos sin unidades explícitas conservan el texto y no se convierten automáticamente; edítalos indicando kg o lb para incorporarlos a los gráficos.

## Uso y límites

- La navegación semanal usa fechas locales; se registra una fila por fecha programada y actividad. Las repeticiones se pueden anotar por serie, pero se guarda una sola carga por actividad (no una carga por serie).
- Los gráficos muestran registros marcados como realizados: carga máxima anotada por fecha/ejercicio (agrupa ejercicios del mismo nombre), kilómetros semanales de running y ritmo por salida. No estiman 1RM ni récords de carrera a distancias específicas.
- Sincronización automática al editar, volver a la app, reconectar y cada 30 segundos mientras esté visible; también manual. No es tiempo real por WebSocket. Los cambios pendientes se guardan localmente por cuenta y se reintentan. Si dos dispositivos modifican el mismo campo, gana la última escritura que llegue a Supabase; evita editar el mismo ejercicio simultáneamente. La app impide cerrar sesión con cambios pendientes.
- Funciona sin internet de forma condicionada a tener sesión y recursos previamente cargados. El primer inicio de sesión y la importación requieren conexión. El SDK se carga de un CDN y se intenta almacenar en caché. No se almacenan respuestas de la API en el service worker.
- Los datos locales permanecen en el navegador hasta que los borres; no uses un equipo compartido sin precauciones. Exporta respaldos periódicamente. No se han agregado todavía métricas corporales ni seguimiento por serie con cargas distintas.
- No se ha probado contra tu instancia real: requiere tu publishable key y las tablas/usuario listos. Si aparece un error, comprueba las tablas, RLS y el estado del proyecto Supabase.

Documentación: https://supabase.com/docs/reference/javascript/initializing ; https://supabase.com/docs/reference/javascript/auth-signinwithpassword ; https://docs.github.com/pages
