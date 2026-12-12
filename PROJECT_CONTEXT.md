# SISTEMA WEB DE GESTIÓN DE CONVIVENCIA ESCOLAR PARA LA I.E.P. N.° 20874 “CENTRO DE VARONES” – CAÑETE.


Estado consolidado al 12 de diciembre de 2026. Este documento conserva el contexto vigente; el historial de cambios está en Git. Complementos: [README](README.md), [reglas funcionales](docs/REGLAS_FUNCIONALES.md), [modelo](docs/DISENO.md) y [AGENTS.md](AGENTS.md).

## Estado vigente

El título oficial se conserva en la portada, el panel y los metadatos de los informes. Los relatos y nombres revisados se instalan en bases nuevas. La actualización de código conserva los datos existentes.

- Sistema de incidencias de la I.E.P. N.° 20874 Centro de Varones, San Vicente de Cañete. Alcance: estabilización y entrega académica; falta la prueba final en el instituto. No está habilitado para producción institucional.
- Repositorio: https://github.com/HugoDP19/PIM-Centro-de-Varones.git, rama de entrega `main`. La versión vigente utiliza exclusivamente SQL Server; no tiene arranque alternativo con SQLite ni carga automática de datos ficticios.
- Interfaz blanca y guinda, responsive, con identidad del colegio y logo original `image/images.jpg` también como icono de pestaña. Prioridades con distintivos; PDF A4 con fondos claros, tablas paginadas y espacios físicos de firma/sello. Impresión física pendiente.
- La aplicación local usa SICE y `http://127.0.0.1:3000`. La actualización autorizada del 9 de diciembre dejó 99 estudiantes, 99 apoderados y 12 incidencias de demostración. Se conservaron las identidades, cuentas, permisos, matrículas y auditoría anteriores. Descargar Git no transfiere la base de datos.

## Arquitectura y organización

- Node.js 24+, Express, SQL Server 2022 y `mssql`; HTML5, CSS3, Bootstrap 5 y JavaScript vanilla. Sin React, Angular, TypeScript, ORM, Docker ni almacenamiento simulado. PDFKit genera informes; PDF.js se usa en pruebas.
- `public/`: interfaz; `src/`: rutas, validaciones, autorización y consultas separadas; `image/`: escudo original; `test/`: pruebas aisladas; `docs/`: modelo y reglas detalladas.
- `database/schema.sql` es el único SQL de instalación: estructura y datos de exposición en transacción, solo sobre una base vacía. Mantiene 22 tablas, 225 columnas, 76 claves foráneas y 148 CHECK.
- `scripts/preparar.js` verifica estructura sin modificarla y extrae el DDL para las pruebas. `scripts/inicializar-salon.js` inicializa accesos una sola vez. `scripts/administrar.js` usa autenticación Windows y archivos Unicode temporales para sqlcmd; los elimina al terminar.
- `scripts/actualizar-presentacion.js --demostracion-local` aplica una sola vez `database/actualizar-presentacion.sql`, reutilizando los bloques de datos del instalador. Exige la colección anterior conocida y sin expedientes/apoderados, hace respaldo `COPY_ONLY` con checksum y `RESTORE VERIFYONLY` antes de actualizar en transacción; rechaza cambios de identidad y repeticiones. No se ejecuta al arrancar.
- Respaldo previo local: `SICE_presentacion_1762fab28f771067.bak`, en el directorio Backup de SQL Server, fuera del repositorio. Respaldo previo verificado. En la revisión posterior se realizó una restauración aislada completa; ver RESULTADOS.md para los nuevos respaldos y evidencia.
- `personas` es la fuente de identidad/contacto; `estudiantes` no duplica nombres. `dbo.v_estudiantes` permite consultar código, nombres, apellidos y documento juntos. Texto Unicode NVARCHAR, colación Latin1_General_100_CI_AI_SC e identificadores BIGINT.
- Mantener Clean Code, KISS, DRY y YAGNI, funciones pequeñas, responsabilidades claras y dos espacios en JavaScript. Comentarios breves en español por bloques importantes del backend; no añadir comentarios en `public/`.
- Revisar y preservar cambios existentes. Commits por cambio lógico, breves y en español: `tipo(alcance): descripción`. El usuario autorizó commits separados, push, Pull Request e integración en main después de aprobar las pruebas. No usar force push.

## Seguridad y reglas comunes

- Las prohibiciones institucionales prevalecen sobre permisos SQL configurables. Autorizar y validar cada acción en el servidor, parametrizar consultas y revalidar cuenta, sesión, credencial, rol y permisos dentro de las transacciones sensibles.
- Bloqueo común de gestión antes de cuenta/expediente; una escritura termina antes de una desactivación efectiva o se rechaza después. Sin autoaprobación, suplencias inventadas ni eliminación física de incidencias, versiones o evidencia.
- Contraseñas con scrypt y sal individual; política de 8–12 caracteres con mayúscula, minúscula, número y signo. Tokens resumidos, sesiones revocables de ocho horas y treinta minutos de inactividad, cookies httpOnly/SameSite, protección de origen y límites de intentos. HTTPS/cookie Secure exigidos cuando APP_ORIGIN es HTTPS, también en development; el modo production sigue bloqueando la gestión. Node escucha solo en loopback; la LAN requiere un proxy HTTPS local de confianza.
- Auditoría sin contraseñas, tokens ni hashes de cuentas. `.env` y `.env.escolar.local` son privados; solo `.env.example`, sin credenciales, se versiona. No imprimir secretos ni errores internos.
- Las rutas de gestión siguen bloqueadas con HTTP 503 en `NODE_ENV=production`, hasta la validación institucional pendiente. El funcionamiento de demostración usa `development`.

## Roles y gestión de cuentas

- Director/Subdirector consultan expedientes internos y restringidos con permiso; Coordinador de Tutoría, internos; Docente/Auxiliar, internos propios por registrador. Ser reportante o participante no concede lectura. Cada rol operativo ve solo sus borradores.
- Administrador gestiona exclusivamente cuentas/permisos: no accede a expedientes, estudiantes, historial escolar ni PDF. Solo él solicita y ejecuta cambios de cuentas. Director/Subdirector ven «Aprobaciones de cuentas» y únicamente aprueban o rechazan; los otros roles no acceden al módulo.
- Administrador puede crear cuentas operativas inactivas de personal existente y editar su nombre de acceso. Activación es independiente; cuentas de autoridad/Administrador requieren autorización. No cambia identidades escolares.
- Activación/desactivación/restablecimiento se resuelven con la primera decisión válida. Cambios de rol/permisos y creación de autoridades/Administrador requieren ambas decisiones: ambas aprueban, aprobada; Director rechaza, rechazada tras registrar ambas; Director aprueba y Subdirector rechaza, desacuerdo bloqueado.
- Operación exacta y vigente durante 24 horas, fundamento, reautenticación, declaración de independencia y ejecución única. Sin cambios propios ni permisos del propio rol; quien decide no ejecuta. Conservar una cuenta activa de cada autoridad y Administrador y sus permisos esenciales; cambios de cuentas/permisos revocan sesiones.
- Si falta autoridad independiente o existe conflicto, se bloquea. Administrador no sustituye autoridades. Solicitudes antiguas de autoridades no se continúan bajo la política actual de gestión exclusiva del Administrador.

## Incidencias, seguimiento y PDF

- Seis categorías: convivencia, disciplina, salud, seguridad, bienes y protección estudiantil. Al confirmar: tipo, título, descripción, prioridad, confidencialidad y reportante; requisitos específicos y mínimo de estudiantes dependen del tipo y se validan en backend. No inventar datos desconocidos.
- Reportante comienza con usuarios activos; para estudiantes se eligen nivel, grado y sección. El personal registra con su sesión aunque el hecho lo comunique un estudiante. Autoría, fechas e identidad/rol históricos se conservan automáticamente.
- «Describir otro hecho» permite relato libre dentro de la categoría, sin crear tipos arbitrarios ni eludir mínimos o reserva. No se muestra la opción interna duplicada. Lugares escolares simplificados; matrícula del participante representa el aula histórica cuando se conoce.
- Involucrados admite estudiantes y testigos adultos registrados, sin repetir personas aunque cambie su participación. El reportante no se añade automáticamente. Buscar/escribir un nombre no crea una persona; búsquedas paginadas y selección conservada al editar.
- Borradores propios se editan mediante nuevas versiones. Hechos confirmados no se editan directamente; seguimiento por adición y correcciones enlazadas, con responsable y plazo civil visibles. Reintentos con UUID y mismo contenido no duplican; reutilizarlo con contenido distinto devuelve 409.
- Salud y Protección son restringidas; violencia, testigos confidenciales y sensibilidad declarada protegen todo el expediente, versiones y actuaciones. No hay clasificador narrativo automático ni acceso parcial. Al perder acceso tras confirmar/aportar, el registrador recibe solo constancia, sin contenido ni PDF.
- Rectificación/anulación exige motivo, versión base y decisión independiente por cuenta y persona. D/SD evalúan y deciden; CT puede revisar internos sin aprobar. Resolución documental limitada a errores materiales de título/lugar o duplicados comprobados; hechos, participantes, clasificación o reducción de reserva requieren revisión formal aún bloqueada. Una propuesta sensible protege inmediatamente el expediente.
- D/SD/CT pueden cerrar/reabrir dentro de su ámbito con motivo y reautenticación. Cerrar requiere revisión de actuaciones/plazos y ausencia de solicitudes pendientes; añade conclusión. No se reabren anuladas ni se borran casos.
- PDF exige autorización propia, excluye borradores y contenido fuera del ámbito; identifica al registrador histórico, no al descargador. No se guardan PDF permanentes ni se simulan firmas electrónicas.

## Estudiantes, matrícula y apoderados

- Gestión exclusiva de D/SD/CT mediante `estudiantes.crear`, con reautenticación en escrituras y reserva también en fichas, búsquedas, contadores y apoderados compartidos. Alta inicial atómica; código único e inmutable, aula activa y año lectivo coherente.
- «Nuevo estudiante» está junto al título y lleva al formulario/campo Nombres. Selección dependiente de nivel/grado/sección. Nombres admiten letras Unicode, tildes, espacios, apóstrofes y guiones; no números ni símbolos ajenos.
- Documento opcional: DNI peruano de ocho dígitos, carnet/pasaporte con formatos propios o código provisional. País/tipo/número únicos; no se consulta identidad oficial ni se fusionan homónimos. Se omite «(PE)» visualmente, conservando el país en SQL.
- Al registrar/editar apoderado, «Celular:» es obligatorio y exige nueve dígitos, sin letras ni prefijo; «Correo (opcional)» puede quedar vacío. Celular propio del estudiante opcional. Interfaz y servidor validan; escritura/pegado inválidos se rechazan sin truncar identificadores. No se rellenan contactos antiguos ni se alteró la asociación de personas existentes.
- Un adulto puede representar a varios alumnos; asociarlo no crea cuenta. Personal existente se vincula antes de poder editarlo mediante estas rutas. Identidades con expedientes/cuentas/revisiones no se reescriben; contacto editable y nacimiento histórico protegido.
- Nueva matrícula o sustitución del principal conserva IDs/filas anteriores y finaliza su vigencia el día previo. Sin superposición, sustituciones en el mismo día ni cierre de matrícula que deje fuera hechos históricos. Todo cambio se audita.

## Instalación y datos del instituto

- Para actualizar una SICE instalada, seguir [la actualización sin reinstalar](README.md#actualizar-una-sice-ya-instalada-en-el-instituto): respaldo, pull --ff-only, dependencias y comprobación de estructura. Esta entrega no necesita DDL nuevo; no ejecutar schema.sql ni inicializar claves otra vez. Las dos migraciones conservadas son exclusivas de demostraciones reconocidas; no aplicarlas a datos reales ni forzar sus validaciones.

- Requisitos: Windows, Node.js 24+, SQL Server 2022, SSMS y sqlcmd; autenticación mixta y TCP habilitado. La cuenta Windows instaladora crea bases/logins; la aplicación usa después una cuenta SQL limitada.
- Descargar `main` en una carpeta nueva; para una copia limpia existente, `git switch main` y `git pull --ff-only origin main`. No trasladar `.env*` privados ni `node_modules` de otra computadora.
- Ejecutar `database/schema.sql` completo en SSMS sobre una SICE nueva sin tablas. Crea la base si falta y rechaza reinstalaciones; nunca ejecutarlo sobre tablas instaladas ni borrar bases existentes. Si hay una instalación previa, conservarla y usar otra instancia vacía para la demostración.
- En la carpeta del proyecto: `npm.cmd ci --omit=dev`, `npm.cmd run db:initialize -- --salon`, `npm.cmd run db:check`, `npm.cmd run db:prepare` y `npm.cmd start`. Abrir `http://127.0.0.1:3000`; instrucciones completas y ajustes de servidor/puerto en README.
- Inicialización única: exige marcador pendiente y siete cuentas inactivas, genera claves scrypt con sales independientes y un login SQL limitado; guarda `.env` y `.env.escolar.local` sin sobrescribirlos ni imprimir claves. Hugo y rvega comparten la clave inicial por solicitud del titular; sus hashes son distintos.
- Cuentas: `rsalazar` Director; `mhuaman` Subdirector; `jparedes` Coordinador de Tutoría; `lramos` Docente; `ctorres` Auxiliar; `hugodp19` Administrador (Hugo Vargas); `rvega` Docente adicional. Personas y claves de acceso se detallan en README/archivo privado correspondiente.
- Datos exclusivamente ficticios de 2026: 15 permisos, 33 aulas y 99 alumnos/matrículas, tres por sección A/B/C de primaria 1.º–6.º y secundaria 1.º–5.º. Nombres variados y DNI de ocho dígitos no verificados; no representan un rango oficial reservado. Códigos `EST-2026-00001` a `EST-2026-00099`; matrículas `MAT-` y expedientes `INC-` derivados de IDs existentes. Incluye 99 apoderados ficticios, sin documentos ni contactos reales.
- Incluye 12 incidencias con relatos naturales, sin etiquetas por registro: 6 confirmadas, 3 borradores, 2 en seguimiento y 1 cerrada; seis categorías y todas las prioridades. Autoría, participantes y carga ficticia auditadas; sin aprobaciones institucionales inventadas. No se cargan al arrancar ni se mezclan con una instalación real.
- Personal inicial normalizado a `CV-usuario`, con respaldo previo y siete eventos de auditoría. Código estable aunque cambie el acceso; DNI completo solo para personas ya autorizadas y IDs de personas con mínimo tres dígitos en fichas/cuentas, sin cambiar las PK.
- Identificación general «Entorno de demostración» en acceso, panel y PDF. Fechas lectivas de noviembre de 2026, seguimiento con responsable y plazo; riesgos sin afectados no añaden estudiantes inventados como víctimas.
- Visibilidad inicial sin filtros: rsalazar/mhuaman 9 cada uno; jparedes 7; lramos/ctorres/rvega 2 cada uno, incluido su propio borrador; Administrador sin expedientes. Descargar Git o ejecutar `npm start` no agrega datos a una base existente.

## Pruebas y evidencia vigente

- 12 de diciembre. Pasaron 8 pruebas básicas y 92 de integración con Chrome en la instancia local de SQL Server 17. Se verificaron la identidad institucional en PDF, la instalación nueva, la compatibilidad de la migración anterior y la conservación de SICE.

- Revisión final del 10 de diciembre: **8/8 básicas y 92/92 integración/Chrome aprobadas**, sin fallos ni omisiones. Incluye seis roles/DNI, seguridad/HTTPS, estudiantes/apoderados, PDF en memoria, instalación nueva, actualización de códigos y restauración real aislada con datos y permisos idénticos. npm audit de producción informó cero vulnerabilidades conocidas. CHECKDB y CHECKCONSTRAINTS sobre SICE sin errores; archivos publicables sin secretos locales detectados y capturas excluidas. Publicación autorizada mediante rama y Pull Request después de las pruebas; consultar Git para el estado y los commits.
- Instalación: siete accesos, 99 estudiantes/apoderados, 12 casos, fechas lectivas, códigos, vínculos, nueve PDF del Director y navegación en Chrome. Actualización: rollback ante fallo, rechazo de identidades distintas y repetición, conservación de cuentas, permisos, matrículas e historial. Estos casos forman parte de las 92 pruebas.
- Servidor local disponible en `http://127.0.0.1:3000`; portada y aviso general comprobados con Chrome a 1280, 1024 y 768 px. Los flujos autenticados y las escrituras de prueba se comprobaron en bases temporales propias.
- Para comprobar: `npm.cmd ci`, `npm.cmd test` y `node test/interfaz-browser.js`. `npm.cmd run test:sqlserver` es la variante sin Chrome; no sumar sus resultados como pruebas distintas. No hay CI configurado: validación local.
- Toda prueba con escrituras usa bases/logins/perfiles temporales propios y comprueba identidad antes de retirarlos. Pausar el servidor principal durante la comparación de todas las filas/columnas de SICE; reiniciarlo al terminar. SICE quedó intacta durante las suites. La actualización autorizada del 9 de diciembre se aplicó por separado, con respaldo y comparación de tablas protegidas y auditoría previa; la revisión del 10 de diciembre no modificó datos. Los recursos temporales se retiraron; sin PDF temporales en el proyecto. Las cinco capturas temporales se eliminaron en la limpieza autorizada del 10 de diciembre, junto con su generador opcional; la suite conserva las verificaciones visuales sin guardar imágenes. La evidencia textual permanece en `RESULTADOS.md`; no publicar capturas, archivos privados, respaldos ni dependencias instaladas.
- Esquema e integridad verificados: 22 tablas, 225 columnas, 76 FK y 148 CHECK, sin infracciones ni restricciones deshabilitadas/no confiables. Las pruebas no sustituyen auditoría exhaustiva ni aprobación institucional.

## Pendientes y límites

1. Prueba final en la computadora del instituto: instalación desde cero, siete accesos, crear/confirmar/consultar casos y descargar/imprimir PDF; verificar legibilidad e impresión física.
2. Validación institucional de matriz de permisos, formularios, tipos/mínimos, reserva, testigos, reportes sensibles y flujo de cuentas antes de uso real.
3. Definir composición/quórum y actas de revisión formal, resolución de desacuerdos, doble impedimento y escalamiento; mantener bloqueadas las decisiones sin procedimiento aprobado.
4. Gestión general de catálogos, provisión de identidades/cuentas reales, entrega de credenciales y procedimiento para corregir identidades históricas; no sustituirlos por datos de demostración.
5. Política de conservación y respaldo operativo periódico, certificados/proxy HTTPS y prueba desde otro equipo, edición/mantenimiento del motor y habilitación de producción después de aprobación. Restauración técnica aislada ya comprobada.
6. Fuera del alcance: acceso parcial por campo, adjuntos, firmas electrónicas, votaciones, inventario individualizado y seguimiento clínico. No declarar el sistema institucional terminado solo por aprobar pruebas.

## Revisión integral de entrega

Se conserva el esquema completo; no se eliminaron tablas, columnas ni relaciones. Documentación: [revisión y propuestas](docs/REVISION_TECNICA.md), [diccionario](docs/DICCIONARIO_DATOS.md), [API](docs/CONTRATOS_API.md), [permisos](docs/MATRIZ_PERMISOS.md), [red local](docs/RED_LOCAL.md) y [resultados](RESULTADOS.md). Se revisó `PIM_Centro_de_Varones_Adaptado_Final.docx` en Descargas; las correcciones por sección están en la revisión técnica. `Informe_Evaluacion_SICE_Local` no se encontró. La comparación humana manual/digital también está pendiente: los tiempos de Chrome son automatizados y no demuestran ahorro en el colegio.
