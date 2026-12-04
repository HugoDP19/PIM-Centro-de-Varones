# Contexto de SICE-Local

## Icono del colegio y continuidad del contexto — 4 de diciembre de 2026

El acceso y el panel declaran el logo original `image/images.jpg` como icono de la pestaña; sin crear otra imagen ni modificar el escudo. Este archivo es el contexto principal para continuar el trabajo con otro asistente; README complementa descarga, instalación y pruebas en el instituto. El estado vigente es entrega académica verificada, pendiente de la prueba final en la computadora del instituto; no habilitada para producción institucional. Los apartados más recientes prevalecen sobre decisiones históricas sustituidas.

Validación puntual: 7/7 pruebas básicas y respuesta HTTP del enlace al icono en ambas páginas; imagen JPEG disponible. Sin cambios de lógica, SQL ni datos, y sin repetir la suite completa de navegador.

## Datos de prueba para el instituto — 4 de diciembre de 2026

Confirmado que el esquema publicado en main ya contiene las 12 incidencias ficticias solicitadas: 6 confirmadas, 3 borradores, 2 en seguimiento y 1 cerrada, junto con 7 cuentas, 99 alumnos, 33 aulas y 99 matrículas. No se añadieron duplicados ni se cargaron casos en la SICE local. Descargar Git no transfiere bases ni ejecuta el esquema: el instituto debe instalar una SICE nueva siguiendo README; una base existente se conserva.

README ahora incluye descarga/actualización de main, escenarios por estado, consulta de comprobación y cantidades iniciales por usuario: rsalazar/mhuaman 9, jparedes 7, lramos/ctorres/rvega 2 cada uno; hugodp19 sin expedientes. Actualizados diseño, reglas funcionales y la instrucción de commits breves en español; corregido el enlace al esquema desde docs. Estas instrucciones son las vigentes para la entrega, por encima de las anotaciones históricas siguientes.

Repetida únicamente la instalación completa en una base temporal propia: 8/8 comprobaciones aprobadas, incluidos los seis casos internos del verificador, su agrupación y la comparación de SICE. Se verificaron estados exactos, visibilidad de las siete cuentas, PDF de seis categorías, confirmación de los borradores, rechazo de reinstalación y permisos SQL. Las 22 tablas de SICE conservaron filas y columnas; recursos temporales retirados y servidor reiniciado. No hubo cambios del servidor ni del SQL entregado; las últimas pruebas generales siguen siendo 7/7 básicas y 86/86 integración/Chrome, sin atribuirlas a esta ejecución puntual. Publicación autorizada en main con commits separados para pruebas y documentación.

## Preparación de publicación en main — 4 de diciembre de 2026

El usuario autorizó subir el trabajo para probarlo en el instituto. El remoto contenía tres commits antiguos de demostración SQLite, divergentes de los 19 commits locales. Revisados sus cambios, se concilió el historial conservando íntegra la implementación SQL Server actual, conforme al alcance vigente y AGENTS.md; sin force push ni reescritura del historial remoto. La implementación resultante coincide con la ya validada (7/7 básicas y 86/86 integración/Chrome); solo se añade esta constancia. Archivos privados excluidos y credenciales locales contrastadas con las 113 versiones de archivos salientes sin coincidencias. README conserva la instalación nueva mediante schema.sql e inicialización local; las bases y claves de esta computadora no se trasladan por Git.

## Celular obligatorio del apoderado — 4 de diciembre de 2026

Registrar y editar un apoderado exige celular de nueve dígitos tanto en el formulario como en la API. Etiquetas «Celular:» y «Correo (opcional)», sin «si se conoce». El correo puede omitirse; el contacto propio del estudiante permanece opcional y se identifica como tal. Sin cambios de esquema ni relleno de contactos existentes; no se alteró el flujo de asociación de personas ya registradas.

Validación: 7/7 básicas y 86/86 integración/Chrome aprobadas. Regresiones para celular ausente, nulo, vacío, espacios y formato inválido en creación/edición, sin inserciones parciales; correo omitido conservado como NULL. Chrome comprobó etiquetas, obligatoriedad y guardado/asociación sin correo. SICE intacta durante las pruebas, recursos temporales retirados y servidor reiniciado.

## Acceso superior a nuevo estudiante — 4 de diciembre de 2026

«Nuevo estudiante» se trasladó junto al título del módulo, antes del buscador y los resultados. Conserva el diseño y los permisos; al pulsarlo reinicia el registro, desplaza la vista al formulario y enfoca Nombres. Comprobados posición única y controlador, sintaxis y 86/86 pruebas de integración/Chrome. SICE intacta durante la suite, recursos temporales retirados y servidor reiniciado. Sin cambios del servidor ni SQL.

## Presentación del DNI — 4 de diciembre de 2026

Se omite «(PE)» al mostrar documentos peruanos en los listados de estudiantes y apoderados. Se conserva el país emisor en SQL y el sufijo de documentos extranjeros. Cambio solo de presentación: sintaxis y comprobación puntual del JavaScript servido verificadas; sin repetir la suite completa ni modificar datos.

## Separación de cuentas y corrección de acentos — 4 de diciembre de 2026

Por solicitud del titular, la gestión técnica queda exclusivamente en Administrador: crear/editar cuentas, solicitar cambios sensibles y ejecutar autorizaciones. Director y Subdirector conservan únicamente la aprobación independiente en «Aprobaciones de cuentas», sin tabla ni acciones de gestión. Los límites del servidor bloquean las acciones administrativas de los otros cinco roles incluso con concesiones SQL incompatibles. Se mantiene la prohibición de autoaprobación, cambios propios y acceso del Administrador a expedientes. Sustituye la antigua solicitud/ejecución recíproca entre autoridades; solicitudes antiguas de autoridades no se pueden continuar bajo esta política. La gestión escolar de estudiantes conserva sus roles operativos.

Se corrigió además la conversión OEM de sqlcmd por entrada/salida de consola: el ayudante administrativo usa archivos Unicode temporales propios y los retira al terminar. La instalación aislada comprueba «Nicolás Andrés» y «Chávez Castillo» exactamente, además de una ida/vuelta Unicode. La solución sigue la documentación de Microsoft sobre archivos Unicode de sqlcmd.

Validación: 7/7 básicas y 86/86 integración/Chrome, sin fallos ni omisiones. Incluye denegación HTTP para los cinco roles ajenos al Administrador, navegación diferenciada, aprobación/ejecución, instalación desde cero, formularios escolares, incidencias y PDF. SICE permaneció intacta durante la suite y se retiraron los recursos de prueba.

Después se aplicó mantenimiento autorizado a SICE de demostración (database_id 7): retiradas cuatro concesiones de solicitud/ejecución a Director/Subdirector, revocadas sus sesiones y restaurados los acentos de 70 alumnos; los otros 29 ya estaban correctos. Guardas comprobaron 99 códigos/DNI ficticios y ausencia de expedientes/vínculos históricos; no se ejecutó el esquema sobre la instalación. Transacción con 74 eventos explícitos de mantenimiento, sin simular aprobaciones institucionales; comparación de las 22 tablas conservó todos los datos ajenos a nombres afectados, cuatro concesiones, sesiones revocadas y nuevos eventos. Servidor reiniciado. Los pendientes de producción de la entrega siguen vigentes.

## DNI y celular — 4 de diciembre de 2026

Solicitud del usuario: DNI de exactamente 8 dígitos y celular de exactamente 9, sin letras ni exceso de longitud. El servidor ya exigía DNI válido; se restringió el celular de las fichas de estudiantes/apoderados y se ajustaron los controles de ambos formularios: teclado numérico, longitud, patrón y rechazo de escritura/pegado inválidos sin truncar identificadores. Celular desconocido sigue siendo opcional; carnet y pasaporte mantienen sus formatos alfanuméricos. Sin cambios de SQL ni datos existentes.

Las regresiones cubren longitudes menores/mayores, letras, signos, prefijo, creación y edición de apoderados, ceros iniciales del DNI y escritura/pegado en Chrome. Se eliminó una apertura duplicada del módulo escolar introducida en la secuencia nueva de pruebas; los errores de espera ahora muestran únicamente controles inválidos y mensajes, sin valores privados.

Resultado final: 7/7 pruebas básicas y 86/86 integración/Chrome aprobadas, incluidos los seis roles y la instalación nueva. SICE sin cambios durante la suite, recursos temporales retirados y servidor actualizado reiniciado. El primer intento detectó la doble navegación de la prueba; la repetición completa pasó sin omitir comprobaciones. Esquema de 22 tablas y salud HTTP verificados.

## Alumnos variados y DNI ficticios — 4 de diciembre de 2026

El usuario autorizó cambiar los nombres repetidos de los estudiantes de demostración y añadir DNI ficticios. Actualizado el lote de 99 alumnos en `schema.sql`: 99 nombres completos y pares de apellidos distintos; documentos de ocho dígitos exclusivos de la demostración, sin afirmar que correspondan a un rango oficial reservado. Se mantienen códigos y aulas. La vista `dbo.v_estudiantes` muestra código, nombres, apellidos y documento juntos, usando `personas` como fuente; las 22 tablas y sus columnas se conservan.

Después de aprobar 7/7 pruebas básicas y 85/85 integración/Chrome, se aplicó el ajuste expresamente solicitado a SICE de demostración (database_id 7). Guardas transaccionales comprobaron exactamente 99 alumnos ficticios sin documento previo ni vínculos con versiones, participantes, revisiones o cuentas. Se actualizaron solo nombres/apellidos/documento en personas y se añadieron 99 eventos explícitos de ajuste técnico a historial; vista creada. Comparación antes/después: las otras 20 tablas, los identificadores, matrículas, cuentas y todo el historial anterior se conservaron. No se ejecutó schema.sql sobre la instalación actual.

Las pruebas aisladas verificaron unicidad de identidades y DNI, consulta de la vista y búsqueda HTTP por DNI. SICE permaneció intacta durante la suite; la modificación autorizada fue posterior. Servidor reiniciado y salud comprobada. En SSMS usar SICE > Vistas > dbo.v_estudiantes y actualizar el Explorador de objetos.

## Entrega para el salón — 3 de diciembre de 2026

Alcance vigente: el usuario solicitó limpiar la entrega y disponer de un único `database/schema.sql` con estructura y datos para instalar en el salón. Confirmó las siete cuentas solicitadas y pidió incidencias ficticias para practicar. Esto autoriza una instalación nueva de demostración; no habilita producción institucional ni reemplaza SICE actual.

- `database/` contiene únicamente `schema.sql`: creación de SICE si falta, rechazo de bases con tablas y estructura/datos en transacción. Conserva las 22 tablas, 225 columnas, 76 FK y 148 CHECK. Incluye 7 cuentas inicialmente inactivas, 15 permisos, 33 aulas, 99 alumnos/matrículas y 12 incidencias ficticias de 2026: 6 confirmadas, 3 borradores, 2 en seguimiento y 1 cerrada. Salud y Protección restringidas; títulos `[PRÁCTICA]` y auditoría explícita de carga ficticia, sin autorizaciones institucionales simuladas.
- `scripts/inicializar-salon.js`, mediante `npm run db:initialize -- --salon`, genera scrypt con sales independientes, habilita el lote inicial una sola vez y crea una cuenta SQL con permisos limitados. Guarda conexión y claves en `.env` y `.env.escolar.local`, privados, sin imprimirlas ni sobrescribir archivos. Hugo y rvega reciben la misma clave inicial por preferencia previa del usuario. La inicialización exige el marcador de instalación pendiente y las siete cuentas inactivas; repetirla se rechaza.
- Movidos `preparar.js` y `administrar.js` a `scripts/`, y los documentos de diseño/reglas a `docs/`; referencias activas actualizadas. Eliminados `crear-base.sql` (integrado en schema) y `consultar-personas.sql` (consultas conservadas en README). Se mantienen pruebas, logo y herramientas necesarias. No se eliminaron bases, dependencias instaladas ni archivos privados.
- `scripts/preparar.js` extrae exclusivamente el bloque marcado de estructura para verificar el esquema y montar las pruebas funcionales; estas nunca cargan los datos del salón. El nuevo módulo de prueba de instalación ejecuta el SQL completo sobre otra base temporal propia.
- Validación final: 7/7 básicas y 85/85 integración/Chrome. Instalación nueva verificada con siete logins, seis roles, nueve casos visibles para Director, PDF de las seis categorías, confirmación de los tres borradores, permisos SQL limitados e integridad. Repetir esquema/inicialización no altera datos. El comando también rechazó la configuración privada actual sin reemplazarla. SICE permaneció intacta, recursos temporales retirados y servidor principal reiniciado con salud HTTP 200.

README contiene el recorrido reproducible de instalación y demostración. En la computadora actual se conserva la base previa: los 12 casos se incluyen en el SQL de la nueva instalación, no se agregaron a SICE local. Siguen pendientes revisión formal/quórum, desacuerdos, validación institucional, gestión general de catálogos, provisión real, respaldos/restauración e HTTPS; el modo production continúa bloqueado. Los apartados siguientes describen etapas anteriores y sus rutas antiguas.

## Orden y comentarios de pruebas — 3 de diciembre de 2026

Por solicitud del usuario se uniformaron los siete JavaScript de `test/`: sangría, llamadas y datos en varias líneas, llaves explícitas en condiciones/bucles y comentarios breves para preparación, aislamiento, peticiones y limpieza. Se conservaron funciones, orden de casos, aserciones y datos. Comparación sintáctica antes/después equivalente al ignorar formato, comentarios y bloques añadidos de una sola sentencia; sintaxis y formato comprobados. Se utilizó una herramienta ya disponible en caché, sin nuevas dependencias ni configuración del proyecto. Sin cambios en servidor, interfaz, SQL o reglas funcionales.

Validación posterior: 7/7 pruebas básicas y 78/78 integración/Chrome, sin fallos. SICE permaneció intacta y se retiraron los recursos temporales propios. Servidor local reiniciado al terminar.

## Comprobación de entrega y consulta de nombres — 3 de diciembre de 2026

Repetición integral solicitada después de esta revisión: 7/7 básicas y 78/78 integración/Chrome, cero fallos, omisiones o cancelaciones. Director, Subdirector, Coordinador de Tutoría, Docente, Auxiliar y Administrador comprobados en navegación, sesión y permisos; incluye acciones permitidas y rechazos obligatorios. SICE sin cambios durante la suite, recursos temporales retirados, servidor reiniciado y portada/salud HTTP 200. Se repitieron conexión, esquema, integridad, sintaxis de 24 JavaScript y auditoría npm, sin incidencias. Sin cambios de lógica ni reglas; los pendientes institucionales e impresión física indicados abajo continúan.

Añadido `database/consultar-personas.sql`, consulta de solo lectura para SSMS: usuarios con nombre completo/rol/estado y estudiantes con nombre/código/historial de aulas. Verificada contra SICE: 7 usuarios y 99 filas de alumnos/matrículas. No duplica nombres en tablas, modifica identidades ni expone hashes. Las contraseñas permanecen como scrypt; las claves iniciales privadas pueden quedar desactualizadas tras un restablecimiento.

Revisión actual: 7/7 pruebas básicas y 78/78 integración/Chrome, sin fallos. Incluye seis roles, sesiones, permisos, cuentas, incidencias, participantes duplicados, seguimiento, decisiones, alumnos/apoderados, concurrencia, paginación, protección de entradas, diez PDF en memoria y formularios adaptables. El servidor principal se pausó durante la suite para evitar actividad de sesiones; comparación completa de SICE sin cambios y recursos temporales propios retirados. Esta ejecución supera el fallo de comparación de sesiones de la revisión anterior. Servidor principal reiniciado al terminar.

Conexión y esquema comprobados: 22 tablas, 225 columnas, 76 claves foráneas y 148 CHECK; sin infracciones ni restricciones desactivadas o no confiables. Sintaxis correcta en 24 JavaScript. `npm audit` no reportó vulnerabilidades conocidas entre las 167 dependencias contabilizadas. Solo `.env.example` está versionado. Estas comprobaciones no equivalen a una auditoría exhaustiva de seguridad ni a validación institucional.

Prioridades pendientes de entrega:
1. Demostración: SICE contiene 7 cuentas, 99 alumnos, 33 aulas y cero incidencias. Registrar desde el formulario un caso de demostración, confirmarlo y comprobarlo con el director; no cargar expedientes ficticios automáticamente. Validar el PDF en una impresora física, aún no probado.
2. Uso institucional: aprobar matriz de permisos, formularios y flujo de cuentas; definir composición/quórum de revisión formal y resolución de desacuerdos o doble impedimento. Estos procesos siguen bloqueados donde corresponde.
3. Instalación real: completar provisión de personal/cuentas/catálogos y su gestión, política de conservación y respaldo con restauración probada, HTTPS y habilitación de producción tras aprobación. Actualmente las rutas de gestión devuelven 503 en producción. No trasladar las identidades ficticias al colegio.

## Participantes sin duplicados — 3 de diciembre de 2026

El formulario oculta y deshabilita en las demás filas a las personas ya añadidas, aunque cambie su participación. Mantiene la exclusión al buscar o paginar y vuelve a habilitar al quitar la fila. El reportante permanece independiente. La validación de duplicados del servidor ya existía y se conserva; sin cambios de SQL ni datos.

Validación: 7/7 pruebas básicas; integración/Chrome 77/78. Pasaron las comprobaciones de exclusión, recarga de búsqueda, bloqueo de duplicado forzado, eliminación de fila y rechazo HTTP 400. La comprobación final de SICE falló únicamente por una huella distinta en sesiones, con el servidor principal activo; las otras 21 tablas coincidieron. La base temporal se retiró antes de esa comparación. No se declara la suite completa aprobada.

## Separación de usuarios y alumnos — 3 de diciembre de 2026

Reportante comienza con usuarios activos del sistema, sin listar todos los alumnos. El tipo Estudiante exige nivel/grado/sección antes de buscar o elegir. Involucrados comienza en Estudiante y conserva usuarios y otros adultos registrados para testigos. No aparece «Todas las personas». Filtrado por perfil parametrizado en el servidor, manteniendo el ámbito de reserva; la lista inicial de usuarios tiene paginación propia. Edición conserva personas guardadas incluso fuera de la primera página o sin aula actual.

Oculta únicamente la opción interna duplicada «Otro hecho de la categoría», conservando su ID en SQL y representándola como «Otro hecho: describir con mis palabras» al editar. El botón Describir otro hecho se mantiene. No se modifican alumnos, códigos, matrículas, cuentas ni datos de SICE.

Pruebas de regresión adaptadas: la paginación de más de 250 personas se verifica en alumnos matriculados de la base temporal, sin convertirlos en cuentas de usuario. Se comprueba filtrado de usuarios/otras personas, rechazo de perfil inválido y selección de estudiante reportante.

Validación: 7/7 pruebas básicas y 78/78 integración/Chrome. Comparación de SICE sin cambios durante la suite; recursos temporales retirados. Servidor reiniciado, salud HTTP 200.

## Alumnos por nivel, grado y sección — 3 de diciembre de 2026

El usuario autorizó específicamente cargar alumnos ficticios en la instalación principal de prueba ya promovida (SICE, database_id 7), que tenía siete personas/cuentas ficticias y cero estudiantes. Carga inicial transaccional: 99 alumnos varones, códigos `DEMO-*`, 33 aulas de 2026 (primaria 1–6 y secundaria 1–5, secciones A/B/C) y 99 matrículas desde el 2 de marzo. Se reutilizó el aula existente; no se modificaron cuentas, identidades anteriores ni SICE_Anterior_20261203. Sin DNI inventados, cuentas estudiantiles ni carga al arrancar. Auditoría explícita de carga técnica ficticia, sin simular decisiones institucionales. Esta autorización no permite mezclar datos ficticios con una instalación real.

Selector compartido en reportante e involucrados: Nivel → Grado → Sección/año → Alumno. Conserva «Todas las personas», búsqueda y paginación. El servidor recibe un ID de aula validado y parametrizado; mantiene filtro de privacidad y solo devuelve estudiantes activos matriculados en el aula activa. La matrícula se completa al seleccionar un alumno cuando hay una sola de esa aula; fechas y pertenencia siguen validadas al guardar. Se conservan selecciones históricas al editar.

Un estudiante puede reportar, pero registra el personal con su sesión; no se crea un nuevo rol ni acceso estudiantil. Verificación: `npm test` 7/7, integración/Chrome 78/78, incluida cascada, filtro por aula, entrada inválida, Administrador bloqueado y reportante estudiante. Suite temporal con SICE sin cambios y recursos propios retirados; carga solicitada posterior y consultas sin escritura sobre las 33 aulas, todas con tres alumnos. Servidor reiniciado y salud HTTP 200.

## Ajuste visual de portada — 3 de diciembre de 2026

Ubicación visible una sola vez en la identidad del colegio; pie con un único mensaje, cabecera «Portal del personal», escudo y número institucional agrupados y tarjeta con acento guinda discreto. CSS limitado a la portada; logo, colores, acceso y panel conservados. Sin cambios de servidor, SQL ni cuentas.

Validación: `npm test` 7/7 y Chrome sin sesión a 375/768/1024/1280 px, sin desbordamiento y con ubicación única. Vista de escritorio inspeccionada; perfil y captura temporales fuera del proyecto retirados. No se repitió la integración SQL porque no cambió ningún flujo ni consulta.

## Instalación principal promovida — 3 de diciembre de 2026

El usuario pidió convertir las siete cuentas solicitadas en principales. Se promovió la base aislada (database_id 7) al nombre **SICE**; la antigua SICE (database_id 5) se conserva como **SICE_Anterior_20261203**. Comparación de todas las filas de las 22 tablas de ambas bases antes/después: idénticas. No se reemplazaron identidades históricas, ejecutaron esquemas sobre tablas instaladas ni eliminaron bases.

- Principal en puerto 3000 mediante `npm start` y `.env`. Accesos: rsalazar, mhuaman, jparedes, lramos, ctorres, hugodp19 y rvega; claves en `.env.escolar.local`. Conexión técnica con permisos limitados conservados. Las cuentas y nombres son ficticios por autorización expresa.
- La principal no contiene los estudiantes ni expedientes de la anterior. `.env.anterior.local` conserva la conexión anterior y `.env.escolar.anterior.local` sus claves. `.env.prepromocion.local` guarda la configuración previa. Todos ignorados por Git. La referencia `.env.demo.local` ya apunta a la misma SICE principal y no debe usarse para abrir otro servidor.
- Retirado `start:demo`; detenido el servidor de puerto 3001. El cambio inicial de nombre fue bloqueado por SSMS; se cerraron únicamente cuatro sesiones verificadas como inactivas, sin consultas ni transacciones abiertas, y se completó el renombrado. Reconectar SSMS si conservaba una de esas sesiones.
- Verificación posterior: esquema de 22 tablas/225 columnas/76 FK/148 CHECK, `npm test` 7/7. La suite de integración/Chrome 77/77 corresponde al mismo código probado antes de la promoción; no se repitió por el cambio de nombre/configuración. La promoción no habilita producción ni resuelve pendientes institucionales.

## Prioridades, PDF y cuentas ficticias — 3 de diciembre de 2026

- Distintivos con símbolo, nombre y color en listado y detalle. PDF con fondo blanco, texto oscuro, títulos guinda y cabecera de tabla gris claro; cuadrícula continua fina, sin bandas oscuras ni texto blanco. Consumo de tinta no medido en impresora física.
- El usuario solicitó siete accesos y autorizó inventar nombres conservando Hugo Vargas. Se provisionaron desde cero en una base SQL Server aislada, sin sustituir identidades ni expedientes históricos de SICE. Se conservaron únicamente los catálogos de aulas/tipos; la demostración comienza sin estudiantes ni incidencias.
- Accesos: rsalazar, mhuaman, jparedes, lramos, ctorres, hugodp19 y rvega. Nombres y roles en README. Claves privadas en `.env.demo.local`; las seis primeras conservan las claves por rol existentes y rvega tiene una clave generada. Ninguna credencial se imprime ni versiona.
- `npm run start:demo`: puerto 3001, configuración y nombre aleatorio de la base retenida para demostración en `.env.demo.local`. La base usa prefijo `sice_test_` pero se conserva por solicitud del usuario; no es un residuo de las suites ni debe eliminarse automáticamente. `npm start`: SICE original, puerto 3000. Ambos servidores activos. No hay carga al arrancar.
- Comparación completa de SICE durante el aprovisionamiento: sin cambios. Inicialización transaccional; el primer intento revirtió íntegramente al faltar actor en la auditoría inicial. Inicialización completada con evento explícito de demostración, sin simular aprobaciones institucionales. Siete inicios/cierres de sesión y roles verificados en la base aislada.
- Validación: 7/7 pruebas básicas, 77/77 integración/Chrome y PDF, sin fallos; SICE sin cambios durante la suite y recursos temporales de esa suite retirados. Configuración de la demostración ignorada por Git. La nueva base no habilita producción ni sustituye procedimientos institucionales.

## Mejora del registro — 3 de diciembre de 2026

Ajuste posterior solicitado: lugares generales con «Patio del colegio» y conservación de lugares históricos; selector de confidencialidad oculto, manteniendo reserva de categoría/contenido y la ya guardada. Relación del reportante visible solo para múltiples perfiles. Búsqueda automática antes del selector, limpieza de la selección al cambiar la búsqueda, mensaje sin coincidencias y contador de estudiantes participantes. No crea personas al escribir nombres ni considera al reportante participante automáticamente.

Revalidación del ajuste: 7/7 pruebas básicas y 77/77 de integración/Chrome, incluida búsqueda sin coincidencias, limpieza de selección y perfil único oculto. SICE sin cambios durante la suite; base temporal retirada. Servidor actualizado para prueba local.

Alcance actual autorizado: aclarar el formulario, mostrar cargo/perfil junto a la persona, describir otros hechos dentro de una categoría, simplificar la consulta de guardados anteriores, destacar el colegio y suavizar el guinda del PDF. Sustituye el alcance de comentarios de noviembre; no autoriza publicar ni cargar datos ficticios en SICE.

- «Describir otro hecho» usa título y descripción libres. El servidor valida la categoría y conserva mínimos y reserva. Al guardar por primera vez crea una clasificación general por categoría en la tabla existente, dentro de la misma transacción; no crea un tipo por cada texto ni carga catálogos al iniciar. Conserva como mínimo el mayor requisito de los tipos activos de esa categoría, y al menos un estudiante salvo Seguridad.
- El selector identifica cargo y perfiles; la relación con el colegio se selecciona automáticamente cuando solo existe una. La matrícula opcional se presenta como aula del estudiante en la fecha del hecho y se oculta para adultos.
- Las copias anteriores permanecen en «Ver guardados anteriores», cerrado inicialmente, con fecha, título, descripción, lugar y reportante. Sin eliminación del historial.
- SICE contiene una sola aula (5.º primaria A). En la comprobación inicial había seis borradores del docente y una incidencia confirmada del director. Los borradores ajenos no se comparten; no se inventan aulas ni expedientes para llenar las listas.
- SQL Server, las 22 tablas, cuentas, permisos y registros conservados. Las actualizaciones remotas de `main` con SQLite no se incorporaron.
- Validación final: `npm test` 7/7 y `node test/interfaz-browser.js` 77/77, sin fallos. Incluye cargos en selector, opción de texto libre, rechazo de categorías inválidas/ambiguas, acceso del Administrador bloqueado, mínimos, reserva y reutilización de clasificación. Comparación de SICE sin cambios durante la suite y recursos temporales retirados. Servidor reiniciado con la versión actual; salud y portada HTTP 200.

## Estado vigente — 27 de noviembre de 2026

Proyecto de la I.E.P. N.° 20874 Centro de Varones, San Vicente de Cañete. Los estudiantes son varones; personal y reportantes pueden ser hombres o mujeres. Conservar el logo original de image/, el diseño blanco y guinda y la interfaz responsive.

Rama de trabajo: `feature/incidencias-informes`. Repositorio: https://github.com/HugoDP19/PIM-Centro-de-Varones.git. Alcance autorizado: comentar únicamente JavaScript propios que carecían de comentarios, repetir las pruebas y publicar los commits pendientes mediante Pull Request hacia `develop` y después `main`. Sin cambios de lógica, diseño, estructura ni datos de SICE; sin borrar ramas ni usar force push.

## Motor y datos

- Aplicación exclusivamente con SQL Server 2022 y mssql. Instancia local verificada: Developer 16.0.1000.6, MSSQLSERVER, 127.0.0.1:1433; SSMS 22.
- Migración terminada: identificadores, contraseñas derivadas, relaciones, versiones e historial conservados y comparados. Las bases anteriores permanecen independientes e intactas; no se eliminan.
- SICE conserva 22 tablas, 225 columnas, 76 FK y 148 CHECK activos y confiables. NVARCHAR/Latin1_General_100_CI_AI_SC, DATETIME2(6) UTC, identificadores BIGINT positivos hasta 9223372036854775807 e índices únicos filtrados para datos opcionales.
- Seis cuentas activas, tres estudiantes y seis borradores sintéticos, uno por categoría. No hay 26 expedientes en esta instalación y no deben inventarse. Los borradores requieren completar campos y confirmar antes del PDF.
- Conexión y claves en archivos privados ignorados por Git. Cuenta SQL limitada a SICE: SELECT/INSERT, UPDATE salvo historial, DELETE solo en sesiones/intentos_acceso/roles_permisos. Sin DDL ni administración.
- No cargar datos al iniciar. Los fixtures de test/datos.js son exclusivos de bases temporales; no sirven para una instalación con información real.

## Organización y mecanismos conservados

- public/: login y panel, HTML/CSS/Bootstrap 5 y JavaScript vanilla; sin información técnica innecesaria.
- src/: Express, autenticación, autorización, cuentas, estudiantes, expedientes, consultas parametrizadas e informes PDFKit. Transacciones reales y comprobación de permisos dentro de operaciones sensibles.
- database/crear-base.sql: crea SICE solo si no existe. schema.sql: instala las 22 tablas en una base vacía. preparar.js: verifica estructura sin alterarla. administrar.js: sqlcmd con autenticación de Windows para montar y retirar pruebas aisladas.
- test/: seguridad/HTTP, colección sintética, integración SQL Server, cuentas, cambios de expedientes y Chrome. PDF.js solo verifica informes en pruebas.
- database/DISENO.md y REGLAS_FUNCIONALES.md conservan modelo, reglas detalladas y decisiones institucionales pendientes.
- No se usan ORM, Docker, frameworks de interfaz, almacenamiento simulado ni nuevas dependencias para esta limpieza.

## Reglas institucionales que deben preservarse

Director (D), Subdirector (SD), Coordinador de Tutoría (CT), Docente (DO), Auxiliar (AU) y Administrador (AD). Las prohibiciones prevalecen sobre concesiones configurables.

- D/SD consultan internos y restringidos con permiso; CT internos; DO/AU internos propios. AD no consulta estudiantes, expedientes, historial escolar ni PDF. Participar o ser reportante no concede lectura.
- Salud y Protección estudiantil son restringidas; sensibilidad declarada, testigos confidenciales y violencia también protegen el expediente completo, incluidas versiones y actuaciones. Sin clasificador narrativo automático ni acceso parcial.
- Todos los roles operativos pueden reportar un caso sensible; quien pierde acceso tras confirmar o aportar recibe solo constancia. El registrador se obtiene de sesión y puede diferir del reportante. Fechas del servidor, identidad y rol históricos conservados.
- Borradores propios editables mediante nuevas versiones; hechos confirmados sin edición directa. Seguimiento por adición y correcciones enlazadas. Sin eliminación física de incidencias o evidencia.
- Rectificación/anulación exige solicitud, justificación, versión base y decisión independiente por cuenta y persona. D/SD evalúan y deciden; DO/AU solo solicitan dentro de su ámbito. No autoaprobación, solicitudes duplicadas ni decisiones repetidas.
- Resolución documental solo para errores materiales de título/lugar y duplicados comprobados. Hechos, participantes, clasificación o reducción de confidencialidad requieren revisión formal, actualmente bloqueada por falta de composición y quórum. Una propuesta sensible protege inmediatamente el expediente.
- Cierre/reapertura por D/SD/CT dentro del ámbito, motivo y reautenticación. Cerrar requiere revisar actuaciones/plazos y ausencia de solicitudes pendientes; añade conclusión. No se reabren anuladas.
- D/SD/CT gestionan estudiantes, matrículas y apoderados mediante el permiso existente `estudiantes.crear`. Registro inicial atómico, código estable y único, aula activa y año lectivo coherente. Documento alternativo o identidad provisional; sin DNI inventado ni edición de identidades usadas en expedientes, cuentas o revisiones. Administrador, Docente y Auxiliar no acceden a esta gestión.
- AD/D/SD solicitan cambios de cuentas. D/SD requieren aprobación recíproca; AD necesita una decisión válida para activación/desactivación/restablecimiento y ambas autoridades para rol/permisos o creación de autoridad/AD.
- En decisiones dobles: ambas aprueban, aprobada; D rechaza, rechazada tras registrar ambas; D aprueba y SD rechaza, revisión por desacuerdo bloqueada.
- AD puede crear cuentas operativas inactivas para personal existente y editar su nombre de acceso. Activación independiente. Sin cambios propios, autoasignación de permisos ni decisión y ejecución por la misma persona.
- Cambios exactos, plazo de 24 horas, fundamento, reautenticación y ejecución única. Conservar al menos una cuenta activa de D/SD/AD y sus permisos esenciales. Revocar sesiones al cambiar cuentas o permisos.
- Conflicto o ausencia de autoridad independiente bloquea decisiones; AD no sustituye autoridades. No inventar suplencias ni desbloqueo unilateral.

Contraseñas scrypt con sal individual; política actual autorizada de 8–12 caracteres con mayúscula, minúscula, número y signo. Sesiones con token resumido, caducidad absoluta de ocho horas/inactividad de treinta minutos, cookies httpOnly/SameSite y protección de origen. Producción exige HTTPS y cookies Secure.

PDF con autorización separada, sin borradores ni contenido fuera del ámbito; firma del registrador histórico, no del descargador, y espacios físicos de firma/sello. Nunca guardar contraseñas, tokens ni hashes de cuentas locales en auditoría o salidas.

## Limpieza de entrega

- Retirados database/migrar-mariadb.js y su comando, dependencia del conector anterior y variables obsoletas de la plantilla. La migración se verificó antes de retirar su herramienta.
- Retirado database/datos-prueba.sql: duplicaba datos sintéticos y cuentas desactivadas; la colección aislada existente cubre las pruebas sin carga sobre SICE.
- .local/, capturas, PDF y respaldos internos ya estaban ausentes. Se conservan configuraciones privadas fuera de Git y todas las bases existentes.
- Se mantienen crear-base.sql, schema.sql, preparar.js y administrar.js por sus funciones distintas. .gitignore cubre también archivos físicos y respaldos de SQL Server.
- README y reglas de trabajo actualizados; contexto consolidado para eliminar instrucciones técnicas caducadas. Los detalles de etapas anteriores ya versionados permanecen consultables en Git.
- Correcciones documentales: tipos DATETIME2, verificador sin creación de tablas, 22 tablas y flujo de autorizaciones realmente implementado.

## Correcciones de auditoría — 24 de noviembre de 2026

1. Operaciones sensibles revalidan cuenta, sesión, credencial, rol y permisos dentro de la transacción. Usan el bloqueo de gestión existente antes de bloquear cuenta y expediente, también en acceso/cierre de sesión. Una escritura termina antes de la desactivación efectiva o se rechaza tras ella; nunca continúa después. La serialización común prioriza consistencia sobre concurrencia de escrituras.
2. Personas: búsqueda y páginas de 50, identidad seleccionada validada individualmente y reserva compartida entre selector y backend. Edición conserva selecciones fuera de la primera página.
3. Registro: formulario bloqueado durante el envío y referencia UUID por operación en `X-SICE-Operation`. Reintentos del mismo usuario/contenido devuelven el registro existente, incluso tras reiniciar; referencia reutilizada con otro contenido devuelve 409. Dos referencias distintas admiten hechos legítimos iguales.
4. Búsqueda parametrizada trata literalmente corchetes, porcentajes, guiones bajos y el escape; conserva código, estudiante, fecha, título, categoría, estado y páginas de 20.
5. Nombres y apellidos validados coherentemente en navegador y servidor: letras Unicode, tildes, espacios, apóstrofes y guiones; rechazo de números y símbolos ajenos al nombre.
6. Límite de reautenticación devuelve 429, mensaje de espera y Retry-After de 900 segundos.
7. Responsables usan la misma consulta para selector y guardado: cuenta/personal activos, consulta y seguimiento, ámbito, reserva y ausencia de conflicto.
8. Detalle muestra el plazo civil junto a la actuación y su responsable, sin desplazar el día por zona horaria.
9. Editar/confirmar borrador y retirar solicitud requieren permiso efectivo también para mostrarse. El servidor conserva sus comprobaciones obligatorias.

No se añadieron tablas, dependencias ni archivos. El recibo de registro reutiliza el evento existente de creación en historial: referencia y huella del contenido, ocultas en el detalle escolar. No contiene credenciales ni se usa para ejecutar instrucciones.

## Revisión de legibilidad — 26 de noviembre de 2026

- Reorganizados los 17 JavaScript de aplicación y administración: llaves en condiciones y bucles, bloques separados, consultas SQL en varias líneas y nombres más descriptivos. De 629 líneas mayores de 100 caracteres quedan tres excepciones de 101–108 caracteres en dos consultas SQL y una expresión regular; no quedan ternarios anidados ni `if` sin llaves en esos archivos.
- Cuentas separa validaciones de cuenta, permiso y solicitante. Incidencias separa tipos de campos y validaciones de identidad/matrícula. Cambios de incidencias reúne los criterios de revisión formal en una función; autenticación y conexión SQL expresan sus comprobaciones por pasos.
- Formularios e informes conservan textos, controles y presentación. Los cinco bloques de HTML generado se compararon con el original: idénticos. Comentarios breves en español fuera de `public/`; README incluye una guía de lectura para sustentar los flujos.
- Sin archivos de código nuevos, dependencias del proyecto, cambios de esquema, permisos ni reglas institucionales. Se conservan consultas parametrizadas, transacciones, bloqueos, scrypt, sesiones revocables y auditoría. Pruebas existentes sin modificaciones.
- Siete commits locales de código separados por responsabilidad y uno de documentación; sin push ni Pull Request. El servidor principal no se reinició durante la revisión.

## Gestión de estudiantes — 27 de noviembre de 2026

- Registro y edición de fichas, nacimiento y contacto; DNI, carnet de extranjería, pasaporte o documento desconocido. Validación de formato y país emisor, normalización a mayúsculas y unicidad SQL por país/tipo/número. No se verifica identidad contra servicios oficiales ni se fusionan personas por coincidencia de nombres.
- Búsqueda paginada por nombre, documento o código y filtro de grado vigente. Selección dependiente de año/nivel, grado y sección; únicamente aulas activas existentes. Sin gestión adicional de catálogos.
- Apoderados sobre `personas` y `estudiantes_apoderados`: registro, búsqueda, consulta, edición, reutilización de personal y asociación principal. Un adulto puede representar a varios estudiantes; asociar no crea una cuenta. El personal aún no asociado no se edita mediante estas rutas.
- Nueva matrícula y sustitución de principal conservan filas e identificadores anteriores, finalizan su vigencia el día previo y añaden una relación nueva con auditoría. Se rechazan períodos superpuestos y sustituciones el mismo día. No se acorta una matrícula dejando fuera hechos ya vinculados a ella.
- Identidades usadas en expedientes, cuentas o revisiones conservan nombre y documento; en estudiantes también nacimiento. Contacto editable. El código del estudiante no se renombra. La corrección de identidad histórica necesita un procedimiento institucional que este alcance no incorpora.
- D/SD/CT conservan el permiso existente; AD/DO/AU quedan fuera de esta gestión. Todas las rutas revalidan actor y sesión en transacción, y las escrituras exigen contraseña. La reserva de identidad alcanza fichas, búsquedas, contadores y apoderados compartidos, incluso sus vínculos anteriores.
- Formulario institucional con mensajes de guardado/error, bloqueo durante el envío y limpieza de contraseñas. Sin comentarios en `public/`. Lógica en `src/estudiantes.js`, consultas en el archivo existente y pruebas ampliadas; sin archivos, tablas, dependencias ni permisos nuevos.

## Comentarios y publicación — 27 de noviembre de 2026

- Revisados los 24 JavaScript propios, excluyendo dependencias y terceros. Solo carecían de comentarios `public/js/main.js`, `public/js/panel.js`, `test/seguridad.test.js` y `test/server.test.js`: se añadieron 40 comentarios `//` breves en español, en el commit separado `8339853`. Los otros 20 archivos quedaron intactos.
- La instrucción actual del usuario incluye todos los JavaScript sin comentarios y sustituye, para esta revisión, la exclusión anterior de `public/`. Los comentarios explican acceso, peticiones, formularios, validaciones, historial y pruebas. La comparación de los 24 árboles de código confirma lógica idéntica a la versión anterior.
- Revisados los 39 archivos versionados y los 71 contenidos de archivo pendientes de publicación al comenzar: sin coincidencias con credenciales privadas locales, claves de servicio ni archivos innecesarios detectados. `.env` y `.env.escolar.local` siguen ignorados; la plantilla no contiene credenciales. Los datos de `test/datos.js` son sintéticos y exclusivos de pruebas aisladas.
- Ruta de publicación autorizada: [PR #4, feature → develop](https://github.com/HugoDP19/PIM-Centro-de-Varones/pull/4), seguido del [PR #3, develop → main](https://github.com/HugoDP19/PIM-Centro-de-Varones/pull/3). Se reutilizan los PR existentes, actualizando sus descripciones al estado de SQL Server 2022. Las fusiones conservan los commits y las ramas. No hay pipeline CI configurado; la validación se realiza localmente.
- La publicación de la última versión disponible no habilita producción ni resuelve los procedimientos institucionales pendientes enumerados más abajo.
- Repetición final tras los comentarios: `npm test` **7/7**, SQL independiente **63/63** y suite con Chrome **76/76**, cero fallos. Se conservan las 83 comprobaciones funcionales; la cobertura SQL está incluida en Chrome. Las suites compararon SICE antes/después sin cambios. El servidor principal se mantuvo funcionando, sin reiniciarlo ni ejecutar limpieza sobre SICE en esta revisión.

## Verificación y límites

Verificación final de gestión escolar, 27 de noviembre de 2026:

- `npm test`: **7/7**; `npm run test:sqlserver`: **63/63**; `node test/interfaz-browser.js`: **76/76**, sin fallos ni omisiones. Total funcional **83**: las 66 anteriores y 17 nuevas. SQL conserva las 50 anteriores y añade 13, incluidas en Chrome; no sumar ambas suites como pruebas distintas.
- Trece casos nuevos de API/SQL: documentos y provisionales, validaciones, duplicados, seis roles/origen/reautenticación, búsqueda, edición auditada, apoderados compartidos, principal e historial, conservación del expediente, reserva, concurrencia y reutilización de personal. Cuatro casos nuevos de Chrome: alta extranjera y selección dependiente, duplicado/edición, apoderado y vínculo, nueva matrícula/adaptación a 375 px.
- Se corrigió el rechazo de filtros mal formados. Los casos sensibles nuevos se trasladaron después de la cobertura anterior para no interferir con la elección de duplicado de una prueba antigua. El volumen completo alcanzó el límite real de reautenticación por IP; el nuevo bloque SQL simula otra ventana solo en su base temporal verificada. Se conservan las aserciones anteriores, los límites de seguridad y la prueba 429.
- Comparación completa de SICE antes/después de las suites: sin cambios. Cero bases, cuentas y perfiles de Chrome temporales restantes; sin capturas, PDF ni archivos de verificación en el proyecto. Sintaxis de los 24 JavaScript válida; sin dependencias, esquema, logo ni archivos privados modificados.
- Servidor actualizado y funcionando en `http://127.0.0.1:3000`, SQL Server 2022 16.0.1000.6, base SICE. Reinicio comparado sobre las 22 tablas: ninguna cambió; la limpieza habitual autorizada retiró cero sesiones e intentos caducados. Salud HTTP 200, rutas escolares sin sesión 401 y registro de errores vacío. Las pruebas de escritura se hicieron exclusivamente en la copia temporal.

Referencia de la revisión anterior:

- Repetición final del 26 de noviembre: `npm test`, **7 aprobadas, 0 fallidas**; `node test/interfaz-browser.js`, **59 aprobadas, 0 fallidas**. Total: **66**, las 43 originales y 23 regresiones existentes. También se ejecutó `npm run test:sqlserver`: **50 aprobadas**, cobertura incluida en la suite con Chrome.
- Hubo dos esperas de interfaz agotadas y una ejecución interrumpida por lentitud y tiempos de conexión SQL. El motor informó presión de memoria; el usuario liberó memoria antes de la repetición final satisfactoria. La ejecución detenida requirió retirar sus dos procesos y su base/login propios, verificando servidor, nombre, ID y fecha de creación. No se cambiaron aserciones ni tiempos de espera de las pruebas.
- Seis roles en Chrome, login/logout/caducidad, permisos, reserva, cuentas y decisiones independientes, seguimiento, estudiantes, rectificación documental, anulación lógica, cierre y reapertura. Chrome a 1280/1024/768 px; diez PDF de cinco roles operativos y seis categorías verificados en memoria, sin descargas a disco.
- Escenarios reproducidos: ambas secuencias de revocación concurrente, doble confirmación, doble envío, respuesta perdida y reintento, UUID repetido/alterado, búsqueda literal y paginación, nombres inválidos/Unicode, 429, responsable sin permiso de reserva, plazos y botones sin permiso. Catálogo con 260 estudiantes y 260 integrantes del personal adicionales, exclusivamente temporales.
- Registros, versiones, sesiones y referencia de reintento sobreviven al reinicio de Node contra la base temporal. Pérdida de conexión SQL y recuperación comprobadas mediante un puente temporal; no se reinició el servicio SQL Server ni se interrumpieron otras bases.
- La suite comparó todas las filas y columnas de SICE antes/después: sin cambios. Eliminó únicamente su base y login temporales tras verificar servidor, nombre, ID y fecha de creación. Perfil temporal de Chrome retirado; sin capturas, PDF ni auxiliares permanentes.
- Esquema principal verificado: 22 tablas/225 columnas/76 FK/148 CHECK. DBCC CHECKCONSTRAINTS sin infracciones, restricciones activas y confiables, cero bases/cuentas temporales restantes. SQL Server 2022 conservado; sin cambios de esquema, claves locales ni permisos SQL.
- Sintaxis de los 24 JavaScript revisada. Archivos privados excluidos de Git y sin credenciales incorporadas a los cambios. Logo y dependencias conservados.
- Al cerrar la revisión de legibilidad del 26 de noviembre no había servicio en el puerto 3000; su arranque se comprobó entonces solo en la base aislada. Posteriormente se autorizó iniciar SICE con su limpieza técnica habitual. El estado actualizado del servidor consta en la verificación del 27 de noviembre anterior.
- No quedaron fallos en los escenarios ejecutados. Las correcciones y pruebas se entregan mediante commits locales separados, sin push ni PR. Esto no habilita las funciones institucionales pendientes.

Pendientes institucionales y de instalación:
1. Composición y quórum de revisión formal con acta; aprobación bloqueada hasta definirlos.
2. Resolución documentada de desacuerdos y doble impedimento.
3. Gestión general de catálogos, provisión inicial de personal/cuentas/catálogos en una instalación vacía y procedimiento de entrega de credenciales; no usar datos sintéticos como sustituto.
4. Validación institucional de matriz, formularios, mínimos, confidencialidad y flujo de cuentas.
5. Conservación, respaldos y despliegue HTTPS. Gestión limitada a NODE_ENV=development; en producción devuelve 503.

Acceso parcial, adjuntos, firmas electrónicas, votaciones, inventario y seguimiento clínico quedan fuera del alcance. No declarar entrega institucional terminada por aprobar pruebas de los flujos implementados.
