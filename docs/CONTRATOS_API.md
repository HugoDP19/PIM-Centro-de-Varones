# Contratos HTTP vigentes

Rutas de `src/autenticacion.js`, `incidencias.js`, `cambios-incidencias.js`, `estudiantes.js` y `cuentas.js`. No hay endpoints de eliminación física, revisión formal, actas, quórum, citaciones, catálogos generales ni resolución de conflictos.

## Reglas comunes

- Base `/api`; JSON y cookies de sesión. Escrituras: `Content-Type: application/json`, `Origin` igual a APP_ORIGIN y `X-SICE-Request: 1`. HTTPS exige conexión segura y cookie Secure. Sin tokens en URL.
- ID positivo validado, representable como BIGINT; mantenerlo como texto en el cliente para no perder precisión. Los ceros de presentación de persona no cambian la PK. El nombre del rol es visual; código y FK permanecen técnicos.
- Cada acción valida sesión, permiso, ámbito, estado y conflicto en servidor. Las escrituras sensibles incluyen `contrasena` y revalidan cuenta/sesión dentro de la transacción. Producción rechaza gestión con 503.
- Errores: 400 validación, 401 sesión, 403 autorización/origen/HTTPS, 404 recurso no accesible, 409 estado/duplicado/versión, 413 tamaño, 415 contenido y 429 intentos. El 500 no expone detalles internos. No deducir existencia de expedientes a partir de un rechazo.
- Los campos opcionales se omiten o usan NULL según contrato; no rellenar documentos, fechas o identidades desconocidas. La respuesta de una operación que eleva reserva puede ser solo constancia sin contenido ni PDF.

## Autenticación y salud

| Método/ruta | Entrada | Salida y acceso |
| --- | --- | --- |
| GET `/health` | Sin cuerpo | Estado técnico; no expone conexión ni secretos. |
| POST `/auth/login` | `usuario`, `contrasena` | Usuario público y cookie; límites de intentos, rotación y auditoría. |
| GET `/auth/sesion` | Cookie | Identidad pública y permisos efectivos; 401 si no hay sesión válida. |
| POST `/auth/logout` | Cookie, JSON | Revocación en SQL y limpieza de cookie. |

## Incidencias

Requiere rol operativo y permiso correspondiente. Administrador excluido. Consulta por ámbito propio/interno/restringido; borradores solo del registrador.

| Método/ruta bajo `/incidencias` | Entrada principal | Resultado/regla |
| --- | --- | --- |
| GET `/catalogos` | Sin cuerpo | Tipos, aulas y usuarios seleccionables; identidades filtradas. |
| GET `/personas` | `buscar`, `pagina`, `id`, `id_aula`, `perfil` | Personas autorizadas y sus matrículas; 50 por página. DNI completo solo de personas incluidas por el filtro existente. |
| GET `/` | `buscar`, `pagina`, `categoria`, `estado` | Lista y paginación de 20; buscar admite código INC, estudiante o fecha. |
| POST `/` | Hechos y `X-SICE-Operation` UUID | Crea borrador; mismo UUID/contenido reutiliza, contenido distinto da 409. |
| GET `/:id` | ID | Versión vigente, involucrados, actuaciones, historia, solicitudes y responsables autorizados. |
| GET `/:id/pdf` | ID y permiso exportar | PDF A4 en memoria, auditado; borrador da 409. |
| PUT `/:id/borrador` | Hechos completos | Solo borrador propio; añade versión y conserva la anterior. |
| POST `/:id/confirmar` | JSON vacío | Valida mínimos/campos y confirma una sola vez; puede devolver constancia sin acceso. |
| POST `/:id/actuaciones` | Tipo, detalle, realizada_en, responsable/plazo opcionales, sensibilidad; corrección enlazada cuando corresponde | Adición sobre confirmada/en seguimiento; nunca reemplaza una actuación previa. |
| POST `/:id/solicitudes` | `tipo`, `justificacion`, `propuesta` o `motivo_anulacion`/`id_incidencia_duplicada`, `contrasena`; la base la fija el servidor | Solicitud independiente y propuesta conservada; una pendiente por expediente. |
| POST `/:id/solicitudes/:solicitud/evaluar` | `requiere_revision`, `fundamento`, `sin_conflicto: true`, `contrasena` | Evaluación independiente; no permite omitir revisión requerida por los hechos. |
| POST `/:id/solicitudes/:solicitud/decidir` | `decision`, `fundamento`, `sin_conflicto: true`, `contrasena` | D/SD independiente; aprobación documental limitada. Aprobación formal bloqueada. |
| POST `/:id/solicitudes/:solicitud/retirar` | `motivo`, `contrasena` | Solo solicitante; conserva evidencia. |
| POST `/:id/estado` | `accion` cerrar/reabrir, `motivo`, `contrasena`; al cerrar `seguimiento_revisado: true` | D/SD/CT según ámbito; no anuladas ni solicitudes pendientes; añade conclusión/reapertura. |

Hechos comunes: `id_tipo`, `titulo`, `descripcion`, `id_reportante`, `condicion_reportante`, `prioridad`, `confidencialidad`, `contenido_sensible`; `lugar` y `ocurrida_en` opcionales. `involucrados` contiene `id_persona`, `id_matricula` opcional y `participacion`. Autoría, nombre histórico y fechas del sistema no son decisiones del cliente. Los campos específicos de las seis categorías y sus condiciones están en [REGLAS_FUNCIONALES](REGLAS_FUNCIONALES.md).

## Estudiantes y apoderados

Todas las rutas de `/estudiantes` requieren `estudiantes.crear`: D/SD/CT. También las lecturas respetan la reserva de estudiantes y apoderados compartidos. No conceden este módulo a docentes, auxiliares o Administrador.

| Método/ruta | Entrada/resultado |
| --- | --- |
| GET `/aulas`, `/paises-documento` | Catálogos de selección; no permiten administrarlos. |
| GET `/` | Búsqueda por `buscar`, `grado`, `pagina`; lista autorizada. |
| GET `/:id` | Identidad, matrículas y apoderados con historia. |
| POST `/` | Identidad, código, nacimiento opcional y matrícula inicial; contraseña. Alta atómica. |
| PUT `/:id` | Datos admitidos y contraseña. Identidad histórica protegida; contacto editable. |
| GET `/apoderados`, `/apoderados/:id` | Búsqueda o detalle autorizado; no duplica personas existentes. |
| POST `/apoderados`, PUT `/apoderados/:id` | Nombres/documento opcional/contacto y contraseña. Celular obligatorio en formulario de apoderado. |
| POST `/:id/matriculas` | Aula, fecha de inicio, contraseña. Conserva IDs e historia sin superposición. |
| POST `/:id/apoderado-principal` | Apoderado, vínculo, vigencia y contraseña. Sustitución conserva el vínculo anterior. |

## Cuentas

Consultas de `/cuentas` solo para AD/D/SD, limitadas al personal. No consultan expedientes ni estudiantes. El catálogo incluye documento del personal ya autorizado; no añade acceso escolar.

| Método/ruta | Entrada/resultado |
| --- | --- |
| GET `/catalogos` | Cuentas, personal sin cuenta, roles y permisos. Nunca devuelve hashes. |
| GET `/:id/historial` | Evidencia de esa cuenta; excluye eventos de incidencias. |
| GET `/autorizaciones` | Solicitudes, estado visible y acciones/pendientes del usuario. |
| POST `/directas` | AD: creación operativa inactiva o edición básica permitida; contraseña. Autoridades requieren autorización. |
| POST `/autorizaciones` | AD: tipo, objetivo exacto, valores solicitados, motivo y contraseña. Se conserva huella y vigencia de 24 horas. |
| POST `/autorizaciones/:id/decidir` | D/SD: decisión, fundamento, `sin_conflicto: true`, contraseña. Sin decisiones propias ni repetidas. |
| POST `/autorizaciones/:id/ejecutar` | AD: contraseña y nueva clave solo cuando corresponde. Aprobada, vigente, valores actuales e independencia; revoca sesiones. |

Primera decisión válida para activación/desactivación/restablecimiento; decisiones de ambas autoridades para cambios de rol/permisos y creación de autoridad/Administrador. El desacuerdo queda bloqueado. El código de persona `CV-...` permanece estable cuando cambia `nombre_usuario`.
