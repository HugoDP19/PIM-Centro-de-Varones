# Revisión técnica de SICE-Local

9 de diciembre de 2026. Revisión del SQL, consultas, rutas, interfaz y pruebas. La evidencia ejecutada está en [RESULTADOS.md](../RESULTADOS.md); las 225 columnas y 76 relaciones están en el [diccionario](DICCIONARIO_DATOS.md).

## Evaluación individual de las 22 tablas

| Tabla | Uso real y decisión |
| --- | --- |
| personas | Fuente única de identidad en autenticación, cuentas y gestión escolar. Conservar. Documento/contacto son opcionales; una persona puede ser personal y apoderada. |
| roles | Códigos estables usados por autorización y nombres visibles. Conservar; no sustituirlos por números de jerarquía. |
| usuarios | Vincula persona, rol y credencial. Conservar separado de personas: identidad no equivale a acceso. |
| permisos | Catálogo de 15 acciones, consultado por autenticación y gestión de cuentas. Conservar. |
| roles_permisos | Relación muchos a muchos y revocación de sesiones por cambios. Conservar; no duplicar permisos dentro de usuarios. |
| estudiantes | Extensión de personas, código y nacimiento. Conservar; ya evita duplicar nombres y documento. |
| estudiantes_apoderados | Vínculos y períodos históricos, consultados por gestión escolar y reserva. Conservar. Un apoderado puede representar varios alumnos. |
| aulas | Año, nivel, grado y sección con unicidad conjunta. Conservar; no duplicar esos campos en cada estudiante. |
| matriculas | Pertenencia histórica al aula; involucrados conserva la matrícula del hecho. Conservar IDs y períodos. |
| tipos_incidencia | Categoría, nombre y mínimo de estudiantes. Conservar. La selección «otro hecho» usa un tipo controlado; no habilita gestión general de catálogos. |
| incidencias | Identidad del expediente, autoría, estado, prioridad, reserva y versión vigente. Conservar; sus datos operativos tienen ciclo distinto de los hechos. |
| versiones_incidencia | Utilizada al registrar, editar borradores y proponer rectificaciones. Conservar: una sola fila mutable destruiría hechos y propuestas anteriores. Los campos por categoría comparten tabla y los demás quedan NULL; dividirla en seis tablas añadiría complejidad sin requisito. |
| involucrados | Relación por versión con personas y matrícula opcional, usada en consultas, reserva, confirmación y PDF. Conservar las FK compuestas. |
| actuaciones | Seguimiento por adición, responsable, plazo y corrección enlazada. Conservar. Ya permite documentar compromisos, sin inventar un módulo de tareas o sanciones. |
| solicitudes_cambio | Base/propuesta, evaluación y resolución independientes. Conservar. La decisión documental funciona; la aprobación formal permanece bloqueada. |
| revisiones | Estructura para revisión, reunión y acta. No tiene rutas de alta/edición en la aplicación actual; se ejercita con datos aislados de prueba. Conservar por relaciones y trazabilidad prevista; su existencia no demuestra que el módulo formal esté habilitado. |
| participantes_revision | Participantes, nombre histórico y asistencia. El servidor consulta su existencia para proteger identidades históricas; no ofrece gestión de participantes ni cálculo de quórum. Conservar. No reemplazar por texto dentro del acta. |
| conflictos_interes | El filtro de consultas bloquea conflictos pendientes/inhibidos y protege las decisiones. No hay ruta pública para declarar o resolver conflictos. Conservar y documentar ese límite; no añadir desbloqueos sin procedimiento. |
| historial | Inserciones de acceso, consultas sensibles y cambios, con referencias, actor y rol. Conservar. No es sustituible por versiones: registra también cuentas, sesiones, estados y operaciones sin cambio de hechos. La cuenta SQL no puede editarlo ni borrarlo. |
| sesiones | Tokens y credenciales resumidos, vencimiento e inactividad. Conservar: permite revocación y persistencia al reiniciar Node. |
| intentos_acceso | Límites persistentes por identidad resumida. Conservar; no sustituir por contadores en memoria. |
| autorizaciones_cuentas | Valores exactos, huella, decisiones, vencimiento y ejecución. Conservar. Los campos de autorización anterior mantienen registros legado y no autorizan a continuar solicitudes obsoletas. |

## Redundancias y simplificación

- Se conservan los nombres y roles históricos de registrador/reportante/participante: son instantáneas documentales, no duplicación accidental de identidad.
- `registrada_en`, `ocurrida_en` y `realizada_en` describen instantes distintos. `requiere_reunion` y `hubo_reunion` distinguen obligación de celebración. No se fusionan.
- `incidencias.id_version_vigente` permite elegir la versión válida sin asumir que la última propuesta está aprobada. Las referencias compuestas impiden mezclar expedientes.
- `historial` tiene referencias opcionales porque cubre varias clases de operaciones; no se transforma en JSON sin relaciones ni en una tabla por evento.
- Los campos de autorización legado son candidatos a una migración futura solo después de estudiar los registros y aprobar su conservación. No se propone eliminarlos ahora.
- Simplificación aplicada: respaldo verificado reutilizable en `scripts/respaldo.js`, compartido por mantenimiento y restauración de prueba. Sin tablas, columnas, relaciones ni dependencias nuevas. Sin eliminaciones.

## Funcionalidades comprobadas y límites

Registro, confirmación, seguimiento/corrección por adición, rectificación documental, anulación lógica por duplicado, cierre y reapertura tienen rutas y pruebas. Cambios de cuentas: solicitud, decisiones independientes, desacuerdo bloqueado, ejecución única, reautenticación, caducidad y revocación. Los PDF respetan ámbito y reserva y excluyen borradores.

La revisión formal y las actas no se habilitan mediante sus tablas ni mediante fixtures. Los casos de prueba con reuniones/conflictos demuestran integridad y bloqueos, no una operación institucional aprobada. La reducción de confidencialidad y la reescritura de identidades con historia permanecen bloqueadas.

## Propuestas pendientes de decisión institucional

| Área | Decisiones que faltan | Propuesta para revisar; sin activar |
| --- | --- | --- |
| Revisión formal, actas y quórum | Autoridades integrantes, participantes con voz/decisión, convocatoria, quórum, validez y corrección de actas | Aprobar primero el procedimiento escrito y los casos de prueba; después diseñar las rutas sobre las tablas existentes. No asignar votos o quórum por deducción. |
| Conflictos y doble impedimento | Quién recibe una declaración, quién evalúa/descarta y quién sustituye cuando ambas autoridades están impedidas | Permitir únicamente una declaración personal que suspenda intervención cuando se apruebe el flujo; toda resolución debe ser independiente. Conservar el bloqueo actual mientras tanto. |
| Desacuerdos en cuentas | Autoridad externa o mecanismo de resolución, fundamento y vigencia de una nueva decisión | Mantener el estado desacuerdo sin ejecución. No convertir el rechazo de una autoridad en aprobación automática. |
| Citaciones y compromisos | Canal autorizado, destinatarios, constancia de recepción, plazos y responsable | Los compromisos descriptivos caben en actuaciones con responsable/plazo. Una citación formal necesita reglas y evidencia propias; no enviar mensajes desde el sistema sin autorización. |
| Identidades históricas | Evidencia para corregir, independencia, homónimos y efecto en documentos anteriores | Conservar el ID y los textos históricos; proponer corrección documentada sin fusión automática. Requiere aprobación del diseño antes de añadir relaciones o alterar las reglas. |
| Catálogos | Responsables, autorización para altas/desactivaciones y vigencia histórica | Mantener formularios y tipos existentes. No conceder al Administrador competencias escolares por su rol técnico. |
| Uso institucional | Matriz, formularios, conservación, respaldo, protección de datos y habilitación de producción | Validación en el colegio, prueba en su computadora, impresión física y aprobación explícita. |

## Comparación manual/digital

La prueba de Chrome registra tiempos reales de automatización para abrir un expediente y buscar/abrir una ficha. Incluye el sondeo del navegador de hasta 100 ms; no mide velocidad humana ni ahorro frente al papel. Los valores y su alcance están en RESULTADOS.

Protocolo preparado para una medición humana controlada:

1. Usar tres casos ficticios equivalentes, sin datos personales reales: consulta de incidencia, búsqueda de estudiante y registro con seguimiento. Preparar fichas impresas con los mismos campos obligatorios.
2. La misma persona realiza una familiarización y después cada tarea manual y digital, alternando el orden entre casos. Cronometrar desde que recibe el caso hasta que localiza o completa todos los campos; incluir correcciones y anotar errores.
3. Registrar por intento caso, método, participante codificado, inicio, fin, segundos, errores y observaciones. Conservar los valores individuales; calcular mediana solo con mediciones existentes.
4. Identificar la actividad como simulación controlada fuera del colegio. No extrapolar sus resultados a docentes o estudiantes reales. La medición manual y la comparación humana quedan pendientes de participante; no se rellenan tiempos supuestos.

## Informe PIM y evaluación

Se revisó el texto completo de `C:\Users\vpier\Downloads\PIM_Centro_de_Varones_Adaptado_Final.docx`, la versión con fecha de modificación más reciente entre los seis documentos PIM encontrados (1 de noviembre de 2026). No se modificó el Word original ni se presume que sea la versión que el autor entregará. Contiene capítulos I–III. No se localizó `Informe_Evaluacion_SICE_Local` en el proyecto, OneDrive, Descargas ni adjuntos disponibles.

| Ubicación en el informe revisado | Corrección necesaria |
| --- | --- |
| Resumen; 2.1.2; objetivo específico de 2.2.2; 2.4 técnico/económico; definición de MySQL en 2.5.1 | Sustituir MySQL 8 por SQL Server 2022 y controlador mssql; explicar el motor real y las 22 tablas, sin describir una conexión alternativa. |
| 2.5.1 arquitectura y 2.5.2 LAN | No afirmar que ya opera en la LAN del colegio. Estado probado: localhost; configuración HTTPS preparada y pruebas de protocolo. Certificados, proxy y acceso desde otro equipo siguen pendientes. |
| 2.1.2, 2.2.2 y 3.1.4 sobre rectificaciones/revisiones/actas | Distinguir rectificación documental implementada de revisión formal bloqueada. No presentar quórum, gestión de actas o resolución de conflictos como funciones disponibles. |
| 3.1.4, acceso de docentes según asignación | Precisar que DO/AU consultan internos propios por registrador, no por una asignación genérica; D/SD/CT tienen los ámbitos de la matriz vigente. |
| 2.2.2 informes por categoría/estado y 3.1.4 indicadores agregados | Separar filtros del listado y PDF por expediente, que existen, de informes consolidados/indicadores agregados, que no tienen módulo implementado. |
| 2.5.1 modelo en revisión y seguridad prevista | Actualizar la implementación técnica: 22 tablas, scrypt, sesiones revocables, cookies protegidas, origen, reautenticación y auditoría. Mantener la aprobación institucional como pendiente. |
| 2.3 antecedentes y 2.4 ahorro de tiempo | No atribuir a SICE los porcentajes de otros trabajos. Sus referencias no se verificaron externamente en esta revisión. Los tiempos automatizados de RESULTADOS no miden ahorro humano. |
| 3.1.1 y 3.4, matrices/Pareto | Mantener su identificación ilustrativa. Cambiar «Determinación de frecuencias» por «Puntajes de priorización» si se conserva una valoración, no una frecuencia observada. |
| 2.5.1 ISO/IEC 25010 | Mantener explícita la edición bibliográfica elegida; no confundir una matriz orientativa con certificación o evaluación institucional. |
| 2.5.2 copia de seguridad y 3.1.5 infraestructura | Añadir el respaldo restaurado con CHECKDB. Se guardó en el directorio del mismo SQL Server; no equivale a copia externa, retención probada o recuperación tras pérdida del equipo. |
| Resumen y cierre | El Word termina en el capítulo III. Incorporar evidencia técnica a los capítulos de implementación/evaluación exigidos por la rúbrica, sin completar resultados escolares inexistentes. |

Las cifras ilustrativas del Pareto suman 63 y sus porcentajes son consistentes por redondeo; no se convierten en observaciones de campo. Las capturas nuevas y el diccionario/API/matriz sirven como anexos técnicos para el informe, sin sustituir autorización del colegio.
