# SICE-Local

Registro, seguimiento e informes de incidencias escolares de la **I.E.P. N.° 20874 Centro de Varones, San Vicente de Cañete**.

Node.js 24 o superior, Express, SQLite integrado para demostraciones y SQL Server 2022 con mssql para instalaciones institucionales. Interfaz HTML/CSS, Bootstrap 5 y JavaScript vanilla; informes con PDFKit.

## Demostración local con SQLite

Desde la carpeta del repositorio, con Node.js 24 o superior:

```sh
npm install
npm start
```

Abre la dirección que imprime la consola. Por defecto es **http://127.0.0.1:3000**. Si ese puerto está ocupado y no has configurado uno, la demo elige otro puerto local libre. El primer inicio crea `.local/sice-demo.sqlite` con seis cuentas, ocho estudiantes y 24 expedientes ficticios. Al volver a ejecutar `npm start`, se abre el mismo archivo y se conservan los cambios. No se necesita un servicio de base de datos ni un archivo `.env`.

| Rol | Usuario |
| --- | --- |
| Director | `rsalazar` |
| Subdirector | `mhuaman` |
| Coordinador de Tutoría | `jparedes` |
| Docente | `lramos` |
| Auxiliar | `ctorres` |
| Administrador | `hugodp19` |

Contraseña inicial para las seis cuentas ficticias: **`DemoSice26!`**. La demo solo escucha en la interfaz local. La carpeta `.local/` está excluida de Git.

## Instalación con SQL Server

La configuración existente de SQL Server sigue funcionando. También puedes seleccionar el motor explícitamente con `DB_DRIVER=sqlserver`. En producción se exige SQL Server y un origen HTTPS. Un error de conexión o de configuración del servidor SQL detiene el arranque.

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

Para exportar un borrador hay que completar sus campos y confirmarlo.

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

```text
npm test
npm run test:demo
npm run test:sqlserver
node test/interfaz-browser.js
```

`test:demo` crea un directorio SQLite temporal independiente, comprueba los flujos por HTTP, reinicia el servidor y retira la copia. Para incluir Chrome, establece `TEST_BROWSER=1` antes de ejecutar `npm run test:demo`.

La última orden incluye la integración y añade Chrome a 1280/1024/768 px. Requiere Chrome y sqlcmd con autenticación de Windows autorizada para crear una base y cuenta temporales. SQLCMD_PATH, DB_SETUP_SERVER y CHROME_PATH permiten indicar ubicaciones locales.

La colección de `database/datos-ficticios.js` se utiliza en la demo y en bases temporales de prueba. La suite comprueba los seis roles, decisiones, privacidad, integridad, PDF y persistencia tras reiniciar el servidor; compara SICE antes/después y elimina únicamente sus recursos tras verificar su identidad. No utilizar simultáneamente SICE durante esa comparación. No guarda capturas ni PDF.

Resultados y pendientes de la revisión: [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md). Modelo: [database/DISENO.md](database/DISENO.md). Reglas: [database/REGLAS_FUNCIONALES.md](database/REGLAS_FUNCIONALES.md).

## Antes de instalar en el colegio

Faltan composición y quórum de revisión formal con acta, resolución de desacuerdos/doble impedimento, gestión general de catálogos y provisión institucional inicial. La aprobación formal permanece bloqueada. También faltan validación institucional, política de conservación/respaldos y despliegue HTTPS; las rutas de gestión devuelven 503 en producción. Las pruebas aprobadas no sustituyen estos pendientes.
