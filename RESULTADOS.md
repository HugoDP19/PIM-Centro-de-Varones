# Resultados comprobados de SICE-Local

Revisión del 9 de diciembre y comprobación final del 10 de diciembre de 2026. Evidencia local de desarrollo; no representa una aprobación ni medición en el colegio. Se preservaron los cambios previos. El usuario autorizó la publicación mediante commits separados y Pull Request, con integración después de las pruebas.

## Cambios realizados

- SICE conserva **22 tablas, 225 columnas, 76 FK y 148 CHECK**. No se eliminaron ni alteraron estructuras. [Evaluación individual](docs/REVISION_TECNICA.md) y [diccionario completo](docs/DICCIONARIO_DATOS.md).
- Los siete códigos de personal pasaron a `CV-usuario`, con respaldo y siete eventos de auditoría. Se conservaron IDs, nombres, documentos, cuentas, contraseñas, roles, permisos, matrículas, expedientes y auditoría anterior. El código no cambia al editar el acceso.
- Se conservan códigos EST e INC. Las altas con código EST completo evitan el prefijo interno duplicado. Persona se presenta con mínimo tres dígitos en fichas y cuentas; SQL conserva claves numéricas.
- DNI completo en consultas autorizadas de los seis roles: selectores de los cinco roles operativos, gestión escolar de D/SD/CT y personal de cuentas de AD/D/SD. Los filtros de reserva y la prohibición de expedientes para AD no cambiaron. No se inventaron documentos faltantes.
- HTTPS activa cookies Secure también en demostración. HTTP se limita a loopback; la LAN requiere proxy HTTPS local de confianza. No se abrió la aplicación a la red ni se habilitó producción. [Configuración y límites](docs/RED_LOCAL.md).
- Se conservó el diseño; se guardaron cinco capturas reales de una instalación temporal ficticia. Se actualizaron modelo, diccionario, API, matriz de permisos y propuestas pendientes.

## Revisión final y limpieza — 10 de diciembre

- Repetidas las suites: **8/8 básicas y 92/92 integración/Chrome**, cero fallos, cancelaciones u omisiones; incluye instalación completa, PDF, migraciones y restauración real. La suite ya no incluye un generador de capturas; mantiene las comprobaciones visuales.
- SICE intacta antes/después; comprobación directa CHECKDB y CHECKCONSTRAINTS sin errores. Las 76 FK y 148 CHECK están activas y son confiables; DDL idéntico al commit base.
- Respaldo restaurado hoy: `SICE_respaldo_3644ab34480aac85.bak`, fuera del repositorio, con las 22 tablas y permisos idénticos; base temporal retirada tras verificar identidad.
- Git: base revisada `6604fe9`, coincidente con main remoto antes de publicar. Revisados status/diff, sintaxis de 30 JavaScript y dependencias instaladas. Sin errores de diff; avisos de conversión LF/CRLF sin cambios funcionales.
- Archivos publicables: sin .env privados, respaldos, capturas, node_modules ni coincidencias con secretos locales o patrones de claves privadas/tokens revisados. Solo se conserva el logo como imagen publicable y .env.example sin credenciales. El historial de rutas sensibles consultado solo contiene la plantilla permitida.
- Se eliminaron cinco capturas temporales propias y su generador opcional; .gitignore excluye carpetas de capturas también anidadas. No se encontraron archivos obsoletos adicionales en database/, docs/, scripts/, src/, public/ o test/. Se conservan las migraciones, pruebas y documentación técnica. No se borraron configuraciones privadas, respaldos ni dependencias locales.
- README y PROJECT_CONTEXT actualizados. No se modificaron funcionalidades ni datos en esta revisión. npm audit de producción: cero vulnerabilidades conocidas. Persisten los pendientes externos descritos abajo.

## Publicación y mantenimiento

Cuatro commits: seguridad, identidad/interfaz, datos/migraciones y documentación/limpieza, mediante rama y Pull Request; sin force push. El estado final y los identificadores constan en GitHub y en el historial de Git. Las instrucciones para actualizar el instituto sin reinstalar están en [README](README.md#actualizar-una-sice-ya-instalada-en-el-instituto). No se ejecutó ninguna migración en el instituto.

## Entorno y pruebas

Windows, Node **26.13.0**, Chrome **158.0.8127.109**, SQL Server **16.0.1000.6 Developer Edition (64-bit)**, compatibilidad **160**.

| Comprobación | Resultado final |
| --- | --- |
| `npm.cmd test` | **8/8**, sin fallos ni omisiones. |
| `node test/interfaz-browser.js` (capturas desactivadas el 10 de diciembre) | **92/92**, sin fallos ni omisiones. Incluye pruebas anidadas; no sumar sus subgrupos como pruebas adicionales. |
| `npm.cmd audit --omit=dev --json` | **0 vulnerabilidades conocidas reportadas** en dependencias de producción; no equivale a ausencia absoluta de vulnerabilidades. No se modificaron dependencias. |
| Instalación nueva | Esquema completo, siete accesos, datos iniciales, rechazo de reinstalación y cuenta SQL limitada. Solo en base temporal propia. |
| Flujos escolares y de cuentas | Registro, confirmación, seguimiento, rectificación documental, anulación lógica, cierre/reapertura; solicitudes, decisiones independientes, desacuerdos bloqueados y ejecución única. |
| Seguridad | Seis roles, reserva, cookies, origen, sesión/revocación, reautenticación, límites de intentos, SQL parametrizado, XSS como texto, concurrencia y auditoría. |
| PDF | A4, texto/paginación, responsables, firmas físicas y reserva. Nueve informes iniciales del Director y diez descargas desde botones de Chrome comprobados en memoria, además de los casos de regresión. Sin PDF persistentes. |
| Persistencia | SQL y respuestas HTTP coinciden después de abrir otro proceso real del servidor en la base temporal. No se usa almacenamiento en memoria como sustituto. |
| Conservación de SICE | Comparación de todas las filas/columnas antes y después de la suite: idénticas. El servidor principal estuvo detenido durante esa comparación. |
| Esquema e integridad | 22/225/76/148; restricciones activas y confiables. La restauración pasó CHECKDB y CHECKCONSTRAINTS. |

## Respaldo y restauración real

Directorio: `C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\Backup`.

- Antes de normalizar CV: `SICE_respaldo_23bc399e07e01b90.bak`, `COPY_ONLY`, checksum y `RESTORE VERIFYONLY`. Solo se modificaron siete códigos y se añadieron sus eventos de auditoría; el resto se comparó mediante huellas SHA-256.
- Restauración comprobada el 9 de diciembre: `SICE_respaldo_7d23c04334d4235a.bak`, con el estado ya normalizado. Se restauró mediante `RESTORE DATABASE ... WITH MOVE, CHECKSUM, RECOVERY` en una base `sice_test_` aleatoria con archivos propios, sin `REPLACE`.
- Coincidieron todas las filas/columnas de las 22 tablas y la huella de permisos. `DBCC CHECKDB` y `DBCC CHECKCONSTRAINTS` no informaron errores. SICE permaneció intacta.
- Se verificaron servidor, nombre e identidad de creación antes de retirar la base temporal. Se conservó el respaldo fuera del repositorio. No se borró ninguna base existente.
- Límite: restauración en el mismo motor/equipo. No se comprobó una copia externa, retención periódica ni recuperación tras pérdida completa de la computadora.

## Evidencia visual

El 9 de diciembre se capturaron cinco pantallas del instalador ficticio. Se eliminaron como temporales en la limpieza final autorizada; no forman parte de la publicación. Chrome sigue comprobando los flujos y la presentación sin guardar imágenes ni PDF.

## Tiempos observados y comparación pendiente

Una observación por tarea, en la ejecución de Chrome automatizado del 9 de diciembre:

| Tarea digital | Tiempo observado |
| --- | --- |
| Abrir detalle desde el listado | **117 ms** |
| Buscar por código y abrir ficha con apoderado | **219 ms** |

Se cronometró con `performance.now()` desde la acción automatizada hasta la condición visible del navegador. Incluye sondeos de hasta 100 ms. No son tiempos humanos de digitación, registro completo, atención escolar ni ahorro frente al papel. No se midió el proceso manual: requiere un participante. El [protocolo manual/digital](docs/REVISION_TECNICA.md#comparación-manualdigital) queda preparado; no se inventaron valores ni se calculó una mejora porcentual.

## Errores encontrados y corregidos

- La configuración anterior reservaba Secure al modo producción. Se corrigió para todo APP_ORIGIN HTTPS y se verificó el rechazo de conexiones inseguras/proxy no confiable.
- Algunas consultas autorizadas no entregaban documento al selector; ahora muestran DNI completo sin modificar su filtro de personas.
- El alta con un código EST completo duplicaba el prefijo interno; corregido y probado, incluido rechazo de duplicados sin filas parciales.
- Dos fallos de las pruebas nuevas se corrigieron antes de la ejecución final: expectativa antigua del título de ficha y truncamiento de JSON de metadatos por sqlcmd. La comparación de permisos ahora usa el resumen del contenido completo calculado en SQL.
- Sin fallos pendientes en las suites ejecutadas. El alcance probado no equivale a auditoría exhaustiva ni aceptación institucional.

## Informe y pendientes

Se leyó `PIM_Centro_de_Varones_Adaptado_Final.docx` encontrado en Descargas. [Correcciones concretas por sección](docs/REVISION_TECNICA.md#informe-pim-y-evaluación): MySQL frente a SQL Server, LAN aún no desplegada, funciones formales bloqueadas, ámbitos de consulta, indicadores no implementados y distinción entre evidencia técnica e institucional. No se modificó el Word original. No se encontró `Informe_Evaluacion_SICE_Local`.

Pendientes que requieren información, aprobación o participación externa:

- Medición humana manual/digital y revisión del informe de evaluación no disponible.
- Prueba en la computadora del instituto, impresión física y capacitación/aceptación del personal.
- Certificados, proxy, DNS y firewall reales; prueba desde otro equipo. La configuración HTTPS y pruebas de cabeceras no acreditan un despliegue TLS institucional.
- Composición/quórum, actas, declaración/resolución de conflictos, doble impedimento, desacuerdos, citaciones, corrección de identidades históricas y responsables de catálogos. [Propuestas sin activar](docs/REVISION_TECNICA.md#propuestas-pendientes-de-decisión-institucional).
- Conservación, respaldo externo periódico, mantenimiento/edición del motor y aprobación antes de producción. No se cambiaron reglas de negocio importantes ni se dieron aprobaciones ficticias.

## Archivos modificados o añadidos

Incluye los cambios previos conservados de esta fase:

- SQL: `database/schema.sql`, `actualizar-presentacion.sql`, `actualizar-codigos-personal.sql`.
- Scripts: `scripts/actualizar-presentacion.js`, `scripts/respaldo.js`.
- Servidor: `src/autenticacion.js`, `consultas-cuentas.js`, `consultas-incidencias.js`, `estudiantes.js`, `informes.js`, `server.js`.
- Interfaz: `public/index.html`, `public/panel.html`, `public/js/panel.js`; sin cambios de estilos.
- Pruebas: `test/server.test.js`, `datos.js`, `desarrollo.integration.js`, `cambios.integration.js`, `instalacion.integration.js`, `interfaz-browser.js`, `presentacion.integration.js`, `respaldo.integration.js`.
- Documentación: `README.md`, `PROJECT_CONTEXT.md`, `RESULTADOS.md`, `docs/DISENO.md`, `REGLAS_FUNCIONALES.md`, `DICCIONARIO_DATOS.md`, `CONTRATOS_API.md`, `MATRIZ_PERMISOS.md`, `REVISION_TECNICA.md`, `RED_LOCAL.md`.
- Entrega: `.env.example` y `.gitignore`, sin archivos privados, credenciales, respaldos ni capturas.
