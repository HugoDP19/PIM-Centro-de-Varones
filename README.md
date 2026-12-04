# SICE-Local

Registro, seguimiento e informes de incidencias escolares de la **I.E.P. N.° 20874 Centro de Varones, San Vicente de Cañete**.

Portada ajustada: ubicación una sola vez, escudo y número institucional agrupados, cabecera y pie simplificados. Mantiene el diseño blanco y guinda. Verificada en Chrome a 375, 768, 1024 y 1280 píxeles, sin desbordamiento horizontal.

Node.js 24 o superior, Express, **SQL Server 2022** y mssql. Interfaz HTML/CSS, Bootstrap 5 y JavaScript vanilla; informes con PDFKit.

## Ejecución local

La instalación principal usa **SICE en SQL Server** y `http://127.0.0.1:3000`. Se inicia con `npm start`. Por solicitud del usuario se promovió la base con las siete cuentas ficticias indicadas abajo; claves en `.env.escolar.local` y conexión en `.env`, ambos privados. Ya no se necesita el puerto 3001 ni `start:demo`.

La base anterior permanece íntegra como `SICE_Anterior_20261203`, con su configuración en `.env.anterior.local`. Sus personas, estudiantes y expedientes no se trasladaron a las nuevas identidades. La principal conserva sus 22 tablas y, por solicitud expresa, tiene 99 alumnos ficticios de prueba: 3 por sección A/B/C en primaria 1.º–6.º y secundaria 1.º–5.º, año 2026. No hay carga de datos al iniciar ni documentos de identidad inventados.

| Usuario principal | Persona ficticia | Rol |
| --- | --- | --- |
| rsalazar | Ricardo Alberto Salazar Mendoza | Director |
| mhuaman | María Elena Huamán Rojas | Subdirector |
| jparedes | José Luis Paredes Díaz | Coordinador de Tutoría |
| lramos | Lucía Patricia Ramos Vega | Docente |
| ctorres | Carlos Enrique Torres Castillo | Auxiliar |
| hugodp19 | Hugo Vargas | Administrador |
| rvega | Roberto Andrés Vega López | Docente |

Prioridad: distintivos con texto, símbolo y color para Baja, Normal, Alta y Urgente. PDF de fondo blanco, encabezados de tabla gris claro, bordes finos y guinda en títulos para reducir superficies entintadas; no se ha medido consumo físico de tinta.

1. Instalar las dependencias con `npm ci`.
2. Copiar `.env.example` a `.env` solo si no existe. Completar DB_HOST, DB_USER y DB_PASSWORD localmente; DB_PORT=1433 y DB_NAME=SICE. No compartir claves.
3. Ejecutar:

```text
npm run db:check
npm run db:prepare
npm start
```

En PowerShell puede usarse `npm.cmd`. Abrir http://127.0.0.1:3000. APP_ORIGIN debe coincidir con esa dirección. `db:prepare` **solo verifica** el esquema; no carga datos ni modifica tablas.

DB_ENCRYPT=true cifra la conexión. DB_TRUST_CERTIFICATE=true permite el certificado de la instancia local; usar false cuando exista un certificado confiable. Las rutas de gestión requieren actualmente NODE_ENV=development por los pendientes institucionales descritos abajo.

## Instalación y SSMS 22

Conectar al motor `tcp:127.0.0.1,1433` con autenticación de Windows autorizada o una cuenta SQL. Para esta instancia local, seleccionar **Confiar en el certificado del servidor**. Abrir **Bases de datos > SICE > Tablas**.

Para ver nombres junto a usuarios, roles y códigos de alumnos, abrir y ejecutar [database/consultar-personas.sql](database/consultar-personas.sql) en SSMS. Devuelve dos listas; la segunda incluye el historial de matrículas, por lo que un alumno puede tener varias filas. Solo consulta: no modifica tablas ni registros. Los identificadores relacionan las tablas; los nombres se guardan en `personas`.

`contrasena_hash` contiene la verificación scrypt, no una contraseña legible ni reversible. Las claves iniciales de esta instalación de prueba están en el archivo privado `.env.escolar.local`; si una clave se cambia, ese archivo puede quedar desactualizado. Una contraseña olvidada se restablece mediante el flujo autorizado, no se recupera de SQL Server.

En una instalación nueva, ejecutar `database/crear-base.sql` y después `database/schema.sql`, seleccionando SICE y comprobando antes que no tenga tablas. El esquema contiene **22 tablas, 225 columnas, 76 claves foráneas y 148 CHECK**, con texto Unicode e intercalación Latin1_General_100_CI_AI_SC. No repetirlo sobre una base instalada.

La cuenta SQL de aplicación debe tener SELECT/INSERT en dbo, UPDATE en cada tabla salvo historial y DELETE únicamente en sesiones, intentos_acceso y roles_permisos. Sin DDL, administración ni acceso a otras bases; no usar una cuenta administrativa en `.env`. En esta computadora esos permisos ya están configurados. Los roles de la aplicación no limitan una conexión técnica independiente de SSMS.

El esquema vacío no crea personal, cuentas ni catálogos. Su provisión inicial con identidades institucionales y hashes seguros sigue pendiente de un procedimiento de instalación; **no usar fixtures para instalar el sistema del colegio**.

## Funciones disponibles

- Seis roles: Director, Subdirector, Coordinador de Tutoría, Docente, Auxiliar y Administrador.
- Inicio/cierre de sesión, caducidad, revocación y permisos comprobados en el servidor.
- Cuentas y permisos con autorización independiente, recíproca o doble según el cambio; sin autoaprobación.
- Registro, búsqueda y edición de estudiantes y apoderados por Director, Subdirector y Coordinador de Tutoría; matrículas y vínculos principales con historial.
- Seis categorías de incidencias, borradores sin duplicar reintentos, confirmación, búsqueda, seguimiento con plazos y versiones. Selectores de personas con búsqueda y paginación.
- Rectificación documental, anulación lógica por duplicado, cierre y reapertura motivados.
- PDF autorizado con logo, autoría histórica, firma y sello. Administrador sin expedientes ni PDF escolares.

La base principal tiene las siete cuentas activas indicadas arriba. Los registros de la instalación anterior permanecen en su base conservada. Para exportar un borrador hay que completar sus campos y confirmarlo. No trasladar datos ficticios a una instalación con información real. El servidor nunca carga datos sintéticos.

## Completar una incidencia

Cada persona puede añadirse una sola vez a los involucrados. Para cambiar su participación, usa la misma fila; al quitarla vuelve a estar disponible. El reportante sí puede aparecer también como participante.

Un estudiante puede comunicar el hecho, pero el personal inicia sesión y registra el reporte. En reportante elige **Usuario del sistema** o **Estudiante**. Para estudiantes, continúa con **Nivel → Grado → Sección → Alumno**; no se mezclan con las cuentas en la lista inicial. Involucrados comienza en Estudiante y permite elegir usuarios u otras personas registradas como testigos. Al seleccionar el alumno involucrado se vincula su matrícula del aula elegida cuando es única. Ser reportante no añade automáticamente a una persona como involucrada ni concede acceso al expediente.

Filtros y datos verificados: 7/7 pruebas básicas y 78/78 de integración/Chrome; los 33 filtros de la instalación ficticia devuelven 3 alumnos cada uno. La prueba de integración usa su propia base temporal; la carga solicitada se realizó después en la instalación ficticia identificada.

El selector de personas muestra el cargo o perfil junto al nombre. La relación con el colegio indica si reporta como personal, estudiante, apoderado o persona externa. «Agregar estudiante o testigo» vincula una persona existente al hecho; no registra una ficha nueva.

El formulario ofrece lugares generales, incluido «Patio del colegio», y conserva ubicaciones antiguas al editar. La relación del reportante solo se pregunta si tiene varios perfiles. La reserva se determina por categoría y la respuesta sobre atención reservada, sin pedir elegir permisos. La búsqueda filtra automáticamente y exige seleccionar un resultado; muestra cuántos estudiantes se han vinculado al hecho.

Si el tipo no describe lo ocurrido, selecciona la categoría y pulsa **Describir otro hecho**. Redacta el título y la descripción libremente; se mantienen los campos de esa categoría, los mínimos de estudiantes y las restricciones de acceso. El texto no se convierte en un nuevo tipo del catálogo.

La clasificación interna «Otro hecho de la categoría» no se repite en el selector: solo se muestra «Otro hecho: describir con mis palabras». Los borradores que ya la usaban siguen siendo editables. Los códigos `DEMO-*` identifican alumnos ficticios; sus nombres están en `personas` y se muestran en el formulario.

La regla del colegio es opcional: puede ser una norma de convivencia y quedar vacía si se desconoce. Interna no significa pública; los casos restringidos requieren acceso autorizado de Director/Subdirector. La matrícula opcional identifica el aula del estudiante cuando ocurrió el hecho. Solo aparecen aulas existentes; «Otro lugar» permite escribir una ubicación sin crear una matrícula.

Los borradores solo son visibles para quien los registró. Tras confirmar, la consulta depende del ámbito y los permisos. **Ver guardados anteriores** permite consultar las copias conservadas sin ocupar la vista principal.

Validación del 3 de diciembre de 2026: 7/7 pruebas básicas y 77/77 de integración/Chrome. La suite comprobó SICE antes/después sin cambios; las escrituras se hicieron en una base temporal. Portada con identidad institucional destacada y PDF con guinda más discreto.

## Estudiantes y apoderados

1. Entra con un rol autorizado y abre **Estudiantes y apoderados**. Busca por nombre, documento o código; el filtro de grado corresponde a la matrícula vigente.
2. Registra al estudiante con código único. Selecciona año/nivel, grado y sección de las aulas activas; indica la fecha de inicio y confirma con tu contraseña.
3. El documento es opcional: DNI peruano de ocho dígitos, carnet de extranjería de 9–12 letras/números o pasaporte de 3–40 letras/números. Selecciona el país emisor. Estas son validaciones de formato, no una consulta a registros oficiales. Sin documento conocido, se conserva la identidad provisional mediante el código; no se inventa DNI.
4. Abre **Consultar y editar** para actualizar la ficha. El código permanece estable. Una identidad usada en expedientes, cuentas o revisiones conserva nombres, documento y nacimiento; se permite actualizar contacto. Las correcciones de identidad histórica requieren un procedimiento institucional fuera de este formulario.
5. Busca al apoderado antes de crear otra persona. Puede representar a varios estudiantes; el personal existente se selecciona y asocia antes de editarlo como apoderado. Completa vínculo, fecha y contraseña para guardar al principal. Crear un apoderado no crea una cuenta.
6. Para cambiar de aula, registra una nueva matrícula desde la ficha. Se conserva la anterior y se finaliza el día previo. No se admite retroceder sobre fechas de hechos ya vinculados a esa matrícula.

Los cambios de matrícula y principal requieren un inicio posterior al anterior, sin períodos superpuestos. Las fechas tienen precisión de día: una segunda sustitución el mismo día se rechaza para no reescribir el historial. Los documentos se normalizan a mayúsculas y la base impide duplicar país/tipo/número; sin documento, la revisión humana evita duplicar personas con nombres semejantes. No hay fusión ni eliminación de identidades.

El permiso existente `estudiantes.crear` controla toda esta gestión para D/SD/CT. Administrador, Docente y Auxiliar no acceden a estas rutas. La reserva escolar también filtra resultados, contadores, fichas y apoderados compartidos. No se crean tablas, permisos ni dependencias.

## Lectura del código

Para sustentar un flujo, sigue este orden: formulario en `public/js/`, ruta y validaciones en `src/`, consultas en `src/consultas-*.js` y evidencia en `test/`. Las rutas comprueban la sesión y el permiso antes de trabajar; las escrituras sensibles vuelven a comprobarlos dentro de una transacción.

En `cuentas.js`, las validaciones de cuenta, permiso y solicitante están separadas. En `incidencias.js`, cada grupo de campos tiene su validación; `cambios-incidencias.js` distingue la revisión documental de la formal. `database.js` vincula los parámetros SQL y confirma o revierte la operación completa. Las funciones permanecen en los archivos actuales, sin capas adicionales.

La revisión de comentarios del 27 de noviembre examinó los 24 JavaScript propios. Añadió explicaciones breves únicamente a los cuatro que no tenían comentarios: `public/js/main.js`, `public/js/panel.js`, `test/seguridad.test.js` y `test/server.test.js`. Los otros archivos quedaron intactos y se comprobó que la lógica no cambió.

La repetición posterior aprobó 7/7 pruebas básicas, 63/63 SQL y 76/76 de integración/Chrome, sin fallos y con SICE intacta. Son 83 comprobaciones funcionales; las 63 SQL también están incluidas en la suite con Chrome. El servidor principal permaneció funcionando durante esta revisión.

La integración autorizada sigue `feature/incidencias-informes` → `develop` mediante el [PR #4](https://github.com/HugoDP19/PIM-Centro-de-Varones/pull/4), y `develop` → `main` mediante el [PR #3](https://github.com/HugoDP19/PIM-Centro-de-Varones/pull/3), conservando ramas e historial. La versión disponible mantiene los límites institucionales descritos al final.

## Pruebas

Los siete archivos de `test/` mantienen sangría de dos espacios, condiciones y bucles con llaves, llamadas extensas distribuidas en varias líneas y comentarios breves por bloques importantes. Conservar la separación entre preparación, peticiones, comprobaciones y limpieza; evitar comentarios por cada instrucción. Los títulos de los casos describen el comportamiento esperado.

La repetición integral solicitada confirmó los mismos resultados: seis roles con acciones autorizadas y bloqueos esperados, cero fallos/omisiones/cancelaciones, SICE sin cambios y servidor local restablecido. Las funciones institucionales aún bloqueadas no se consideran habilitadas por superar estas pruebas.

Revisión vigente del 3 de diciembre de 2026: **7/7 básicas y 78/78 integración/Chrome aprobadas**. SICE permaneció intacta con el servidor principal pausado durante la suite y reiniciado al terminar. Esquema e integridad correctos; `npm audit` sin vulnerabilidades conocidas. La instalación de prueba tiene cero incidencias: para demostrar el flujo hay que registrar y confirmar un caso desde el formulario. Impresión física y pendientes institucionales siguen sin validar.

```text
npm test
npm run test:sqlserver
node test/interfaz-browser.js
```

La última orden incluye la integración y añade Chrome a 1280/1024/768 px. Requiere Chrome y sqlcmd con autenticación de Windows autorizada para crear una base y cuenta temporales. SQLCMD_PATH, DB_SETUP_SERVER y CHROME_PATH permiten indicar ubicaciones locales.

La colección de `test/datos.js` solo admite bases temporales. La suite comprueba los seis roles, decisiones, privacidad, integridad, PDF y persistencia tras reiniciar el servidor; compara SICE antes/después y elimina únicamente sus recursos tras verificar su identidad. No utilizar simultáneamente SICE durante esa comparación. No guarda capturas ni PDF.

Verificación de gestión escolar del 27 de noviembre de 2026: **7 pruebas básicas y 76 de integración/Chrome aprobadas, cero fallidas**. Son las 66 comprobaciones anteriores y 17 nuevas. La ejecución SQL independiente aprobó **63/63**: las 50 anteriores y 13 nuevas, incluidas también en la suite con Chrome. Los formularios nuevos se comprobaron a 1280/768/375 px. SICE permaneció sin cambios y se retiraron las bases, cuentas y perfiles temporales.

Los escenarios nuevos se ejecutan después de los anteriores para no cambiar sus datos de referencia. Antes del nuevo bloque SQL se simula otra ventana de reautenticación exclusivamente en la base temporal identificada; la prueba previa conserva la comprobación del bloqueo 429. No se alteraron los límites de la aplicación ni las aserciones existentes.

El servidor local quedó reiniciado en http://127.0.0.1:3000 con SQL Server 2022 y la versión actual. Se compararon las 22 tablas durante el reinicio: sin cambios; no había registros técnicos caducados que retirar.

Resultados y pendientes de la revisión: [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md). Modelo: [database/DISENO.md](database/DISENO.md). Reglas: [database/REGLAS_FUNCIONALES.md](database/REGLAS_FUNCIONALES.md).

## Antes de instalar en el colegio

Faltan composición y quórum de revisión formal con acta, resolución de desacuerdos/doble impedimento, gestión general de catálogos y provisión institucional inicial. La aprobación formal permanece bloqueada. También faltan validación institucional, política de conservación/respaldos y despliegue HTTPS; las rutas de gestión devuelven 503 en producción. Las pruebas aprobadas no sustituyen estos pendientes.
