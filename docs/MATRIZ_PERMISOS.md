# Matriz de permisos efectivos

D: Director; SD: Subdirector; CT: Coordinador de Tutoría; DO: Docente; AU: Auxiliar; AD: Administrador. Estado técnico al 9 de diciembre de 2026. Una marca permite conceder el permiso, pero la asignación SQL también es necesaria. Los límites institucionales del servidor prevalecen sobre roles_permisos.

| Acción | D | SD | CT | DO | AU | AD |
| --- | --- | --- | --- | --- | --- | --- |
| `sesion.consultar` | Sí | Sí | Sí | Sí | Sí | Sí |
| `cuentas.consultar` | Sí | Sí | — | — | — | Sí |
| `cuentas.administrar` | — | — | — | — | — | Sí |
| `cuentas.autorizar` | Sí | Sí | — | — | — | — |
| `cuentas.solicitar` | — | — | — | — | — | Sí |
| `cuentas.ejecutar` | — | — | — | — | — | Sí |
| `incidencias.registrar` | Sí | Sí | Sí | Sí | Sí | — |
| `incidencias.consultar` | Sí | Sí | Sí | Sí | Sí | — |
| `incidencias.seguimiento` | Sí | Sí | Sí | Sí | Sí | — |
| `incidencias.solicitar` | Sí | Sí | Sí | Sí | Sí | — |
| `incidencias.resolver` | Sí | Sí | — | — | — | — |
| `incidencias.cerrar` | Sí | Sí | Sí | — | — | — |
| `estudiantes.crear` | Sí | Sí | Sí | — | — | — |
| `incidencias.exportar` | Sí | Sí | Sí | Sí | Sí | — |
| `incidencias.restringidas` | Sí | Sí | — | — | — | — |

## Condiciones que ninguna concesión puede eludir

- AD gestiona exclusivamente cuentas/permisos y consulta el personal necesario. No accede a estudiantes, expedientes, historial escolar ni PDF.
- D/SD consultan expedientes internos y restringidos solo con los permisos respectivos; CT consulta internos; DO/AU consultan internos propios por registrador. Cada rol operativo ve únicamente sus borradores. Ser reportante o involucrado no concede acceso.
- El DNI se muestra completo únicamente cuando la persona ya está incluida en una consulta autorizada: gestión escolar de D/SD/CT, selectores de registro de los cinco roles operativos y personal de cuentas de AD/D/SD. La ausencia de documento se muestra sin inventarlo. Los filtros de reserva, paginación y ámbitos permanecen intactos.
- Solo AD solicita/ejecuta cambios de cuentas; D/SD aprueban o rechazan. Sin cambios propios, autoaprobación ni ejecución por quien decide. Se preservan las últimas cuentas activas de autoridad y AD y sus permisos esenciales.
- Primera decisión para activación/desactivación/restablecimiento; doble decisión para rol/permisos y creación de autoridades/AD. Desacuerdo, vencimiento, valores obsoletos o falta de independencia bloquean ejecución.
- Confirmación o seguimiento sensible puede retirar acceso al registrador y devolver solo constancia. Las consultas, búsquedas y PDF no permiten recuperar el contenido por otra ruta.
- El CT no tiene incidencias.resolver en la matriz vigente: no existe un endpoint de revisión formal para CT. No confundir una propuesta de procedimiento con una función habilitada.
- No hay eliminación física de incidencias ni modificación de auditoría. La cuenta SQL limitada tampoco puede alterar tablas.

Pruebas: seguridad.test.js, desarrollo.integration.js, cuentas.integration.js, cambios.integration.js e interfaz-browser.js. Los resultados ejecutados y los límites están en [RESULTADOS](../RESULTADOS.md).
