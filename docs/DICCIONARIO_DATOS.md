# Diccionario de datos

Revisión del 9 de diciembre de 2026: **22 tablas, 225 columnas, 76 claves foráneas y 148 CHECK**, sin cambios estructurales. Fuente: [schema.sql](../database/schema.sql).

BIGINT conserva la clave numérica; `001` es solo presentación. DATETIME2(6) representa instantes UTC y DATE fechas civiles. NULL indica dato opcional o etapa no realizada; los CHECK imponen las combinaciones obligatorias. Los nombres históricos son redundancia deliberada. Los dominios exactos, índices y restricciones se conservan en el SQL enlazado; no se relajan por esta revisión.

## personas

Clave primaria: `id`. 11 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `codigo_interno` | NVARCHAR(30) | No | Código único y estable de persona; CV- para el personal inicial. |
| `nombres` | NVARCHAR(100) | No | nombres. |
| `apellidos` | NVARCHAR(150) | No | apellidos. |
| `tipo_documento` | NVARCHAR(20) | Sí | tipo documento. |
| `numero_documento` | NVARCHAR(40) | Sí | Documento completo como texto; no se convierte a número. |
| `pais_documento` | CHAR(2) | Sí | Código de país de dos letras. |
| `es_personal` | TINYINT | No | Pertenencia al personal, sin conceder permisos por sí sola. |
| `telefono` | NVARCHAR(30) | Sí | telefono. |
| `correo` | NVARCHAR(254) | Sí | correo. |
| `activo` | TINYINT | No | Estado lógico; no elimina datos. |

## roles

Clave primaria: `id`. 3 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `codigo` | NVARCHAR(30) | No | codigo. |
| `nombre` | NVARCHAR(60) | No | nombre. |

## usuarios

Clave primaria: `id`. 7 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_persona` | BIGINT | No | Referencia a persona. FK → `personas.id`. |
| `id_rol` | BIGINT | No | Referencia a rol. FK → `roles.id`. |
| `nombre_usuario` | NVARCHAR(60) | No | Acceso de la cuenta; cambiarlo no cambia la identidad. |
| `contrasena_hash` | NVARCHAR(255) | No | Credencial scrypt con sal individual; nunca se devuelve. |
| `activo` | TINYINT | No | Estado lógico; no elimina datos. |
| `creado_en` | DATETIME2(6) | No | Instante UTC: creado en. |

Relaciones completas (incluidas las compuestas):

- `fk_usuarios_persona`: `(id_persona)` → `personas(id)`.
- `fk_usuarios_rol`: `(id_rol)` → `roles(id)`.

## permisos

Clave primaria: `id`. 3 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `codigo` | NVARCHAR(80) | No | codigo. |
| `descripcion` | NVARCHAR(255) | No | Descripción del permiso o relato de los hechos según la tabla. |

## roles_permisos

Clave primaria: `id_rol, id_permiso`. 2 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id_rol` | BIGINT | No | Referencia a rol. FK → `roles.id`. PK. |
| `id_permiso` | BIGINT | No | Referencia a permiso. FK → `permisos.id`. PK. |

Relaciones completas (incluidas las compuestas):

- `fk_roles_permisos_rol`: `(id_rol)` → `roles(id)`.
- `fk_roles_permisos_permiso`: `(id_permiso)` → `permisos(id)`.

## estudiantes

Clave primaria: `id_persona`. 4 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id_persona` | BIGINT | No | Referencia a persona. FK → `personas.id`. PK. |
| `codigo_estudiante` | NVARCHAR(30) | No | Código único e inmutable del estudiante. |
| `fecha_nacimiento` | DATE | Sí | Fecha civil: fecha nacimiento. |
| `activo` | TINYINT | No | Estado lógico; no elimina datos. |

Relaciones completas (incluidas las compuestas):

- `fk_estudiantes_persona`: `(id_persona)` → `personas(id)`.

## estudiantes_apoderados

Clave primaria: `id`. 7 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_estudiante` | BIGINT | No | Referencia a estudiante. FK → `estudiantes.id_persona`. |
| `id_apoderado` | BIGINT | No | Referencia a apoderado. FK → `personas.id`. |
| `vinculo` | NVARCHAR(30) | No | Relación familiar o representación. |
| `es_principal` | TINYINT | No | Principal dentro de su período de vigencia. |
| `vigente_desde` | DATE | No | Fecha civil: vigente desde. |
| `vigente_hasta` | DATE | Sí | Fecha civil: vigente hasta. |

Relaciones completas (incluidas las compuestas):

- `fk_apoderados_estudiante`: `(id_estudiante)` → `estudiantes(id_persona)`.
- `fk_apoderados_persona`: `(id_apoderado)` → `personas(id)`.

## aulas

Clave primaria: `id`. 6 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `anio_lectivo` | INT | No | anio lectivo. |
| `nivel` | NVARCHAR(20) | No | nivel. |
| `grado` | TINYINT | No | grado. |
| `seccion` | NVARCHAR(20) | No | seccion. |
| `activo` | TINYINT | No | Estado lógico; no elimina datos. |

## matriculas

Clave primaria: `id`. 5 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_estudiante` | BIGINT | No | Referencia a estudiante. FK → `estudiantes.id_persona`. |
| `id_aula` | BIGINT | No | Referencia a aula. FK → `aulas.id`. |
| `fecha_inicio` | DATE | No | Fecha civil: fecha inicio. |
| `fecha_fin` | DATE | Sí | Fecha civil: fecha fin. |

Relaciones completas (incluidas las compuestas):

- `fk_matriculas_estudiante`: `(id_estudiante)` → `estudiantes(id_persona)`.
- `fk_matriculas_aula`: `(id_aula)` → `aulas(id)`.

## tipos_incidencia

Clave primaria: `id`. 5 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `categoria` | NVARCHAR(30) | No | Una de las seis categorías. |
| `nombre` | NVARCHAR(100) | No | nombre. |
| `minimo_estudiantes` | INT | No | Mínimo exigido al confirmar ese tipo. |
| `activo` | TINYINT | No | Estado lógico; no elimina datos. |

## incidencias

Clave primaria: `id`. 10 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. FK → `versiones_incidencia.id_incidencia`. PK. IDENTITY. |
| `id_registrador` | BIGINT | No | Referencia a registrador. FK → `usuarios.id`. |
| `id_rol_registrador` | BIGINT | No | Referencia a rol registrador. FK → `roles.id`. |
| `nombre_registrador` | NVARCHAR(251) | No | Nombre histórico del registrador, conservado al registrar. |
| `registrada_en` | DATETIME2(6) | No | Instante UTC: registrada en. |
| `confirmada_en` | DATETIME2(6) | Sí | Instante UTC: confirmada en. |
| `estado` | NVARCHAR(20) | No | Estado del ciclo de vida; dominio limitado por CHECK. |
| `prioridad` | NVARCHAR(10) | No | Baja, normal, alta o urgente; no es gravedad disciplinaria. |
| `confidencialidad` | NVARCHAR(20) | No | Interna o restringida; afecta al expediente completo. |
| `id_version_vigente` | BIGINT | Sí | Referencia a version vigente. FK → `versiones_incidencia.id`. |

Relaciones completas (incluidas las compuestas):

- `fk_incidencias_registrador`: `(id_registrador)` → `usuarios(id)`.
- `fk_incidencias_rol`: `(id_rol_registrador)` → `roles(id)`.
- `fk_incidencias_version_vigente`: `(id, id_version_vigente)` → `versiones_incidencia(id_incidencia, id)`.

## versiones_incidencia

Clave primaria: `id`. 27 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_incidencia` | BIGINT | No | Referencia a incidencia. FK → `incidencias.id`. |
| `numero_version` | BIGINT | No | Secuencia dentro del expediente. |
| `estado_version` | NVARCHAR(20) | No | Estado de borrador, propuesta o confirmada. |
| `id_autor` | BIGINT | No | Referencia a autor. FK → `usuarios.id`. |
| `creada_en` | DATETIME2(6) | No | Instante UTC: creada en. |
| `id_tipo` | BIGINT | No | Referencia a tipo. FK → `tipos_incidencia.id`. |
| `titulo` | NVARCHAR(200) | No | titulo. |
| `descripcion` | NVARCHAR(MAX) | No | Descripción del permiso o relato de los hechos según la tabla. |
| `ocurrida_en` | DATETIME2(6) | Sí | Instante declarado del hecho; puede ser desconocido. |
| `lugar` | NVARCHAR(255) | Sí | lugar. |
| `id_reportante` | BIGINT | No | Referencia a reportante. FK → `personas.id`. |
| `condicion_reportante` | NVARCHAR(20) | No | Personal, estudiante, apoderado o externo. |
| `nombre_reportante` | NVARCHAR(251) | No | Nombre histórico del reportante, conservado en la versión. |
| `gravedad_disciplinaria` | NVARCHAR(20) | Sí | Valor disciplinario independiente de la prioridad. |
| `ambito_convivencia` | NVARCHAR(20) | Sí | ambito convivencia. |
| `requiere_mediacion` | TINYINT | Sí | requiere mediacion. |
| `norma_referida` | NVARCHAR(100) | Sí | norma referida. |
| `sintomas_observados` | NVARCHAR(MAX) | Sí | Observaciones o síntomas; no requiere diagnóstico. |
| `requiere_atencion_inmediata` | TINYINT | Sí | requiere atencion inmediata. |
| `riesgo_identificado` | NVARCHAR(MAX) | Sí | riesgo identificado. |
| `riesgo_persistente` | TINYINT | Sí | riesgo persistente. |
| `descripcion_dano` | NVARCHAR(MAX) | Sí | descripcion dano. |
| `monto_estimado` | DECIMAL(12,2) | Sí | Importe opcional no negativo. |
| `moneda` | CHAR(3) | Sí | Código de moneda ligado al importe. |
| `riesgo_inmediato` | TINYINT | Sí | riesgo inmediato. |
| `requiere_derivacion` | TINYINT | Sí | requiere derivacion. |

Relaciones completas (incluidas las compuestas):

- `fk_versiones_incidencia`: `(id_incidencia)` → `incidencias(id)`.
- `fk_versiones_autor`: `(id_autor)` → `usuarios(id)`.
- `fk_versiones_tipo`: `(id_tipo)` → `tipos_incidencia(id)`.
- `fk_versiones_reportante`: `(id_reportante)` → `personas(id)`.

## involucrados

Clave primaria: `id_version, id_persona`. 4 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id_version` | BIGINT | No | Referencia a version. FK → `versiones_incidencia.id`. PK. |
| `id_persona` | BIGINT | No | Referencia a persona. FK → `personas.id`, `matriculas.id_estudiante`. PK. |
| `id_matricula` | BIGINT | Sí | Referencia a matricula. FK → `matriculas.id`. |
| `participacion` | NVARCHAR(30) | No | Papel en los hechos, sin presumir responsabilidad. |

Relaciones completas (incluidas las compuestas):

- `fk_involucrados_version`: `(id_version)` → `versiones_incidencia(id)`.
- `fk_involucrados_persona`: `(id_persona)` → `personas(id)`.
- `fk_involucrados_persona_matricula`: `(id_persona, id_matricula)` → `matriculas(id_estudiante, id)`.

## actuaciones

Clave primaria: `id`. 11 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_incidencia` | BIGINT | No | Referencia a incidencia. FK → `incidencias.id`, `actuaciones.id_incidencia`. |
| `id_autor` | BIGINT | No | Referencia a autor. FK → `usuarios.id`. |
| `id_rol_autor` | BIGINT | No | Referencia a rol autor. FK → `roles.id`. |
| `tipo` | NVARCHAR(20) | No | tipo. |
| `detalle` | NVARCHAR(MAX) | No | detalle. |
| `realizada_en` | DATETIME2(6) | No | Instante declarado de la actuación, distinto de su registro. |
| `registrada_en` | DATETIME2(6) | No | Instante UTC: registrada en. |
| `id_responsable` | BIGINT | Sí | Referencia a responsable. FK → `usuarios.id`. |
| `fecha_limite` | DATE | Sí | Plazo civil del seguimiento. |
| `id_actuacion_corregida` | BIGINT | Sí | Referencia a actuacion corregida. FK → `actuaciones.id`. |

Relaciones completas (incluidas las compuestas):

- `fk_actuaciones_incidencia`: `(id_incidencia)` → `incidencias(id)`.
- `fk_actuaciones_autor`: `(id_autor)` → `usuarios(id)`.
- `fk_actuaciones_rol`: `(id_rol_autor)` → `roles(id)`.
- `fk_actuaciones_responsable`: `(id_responsable)` → `usuarios(id)`.
- `fk_actuaciones_correccion`: `(id_incidencia, id_actuacion_corregida)` → `actuaciones(id_incidencia, id)`.

## solicitudes_cambio

Clave primaria: `id`. 22 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_incidencia` | BIGINT | No | Referencia a incidencia. FK → `incidencias.id`, `versiones_incidencia.id_incidencia`, `revisiones.id_incidencia`. |
| `id_solicitante` | BIGINT | No | Referencia a solicitante. FK → `usuarios.id`. |
| `id_rol_solicitante` | BIGINT | No | Referencia a rol solicitante. FK → `roles.id`. |
| `tipo` | NVARCHAR(20) | No | tipo. |
| `justificacion` | NVARCHAR(MAX) | No | Motivo que sustenta la solicitud. |
| `creada_en` | DATETIME2(6) | No | Instante UTC: creada en. |
| `estado` | NVARCHAR(20) | No | Estado del ciclo de vida; dominio limitado por CHECK. |
| `id_version_base` | BIGINT | No | Referencia a version base. FK → `versiones_incidencia.id`. |
| `id_version_propuesta` | BIGINT | Sí | Referencia a version propuesta. FK → `versiones_incidencia.id`. |
| `confidencialidad_propuesta` | NVARCHAR(20) | Sí | confidencialidad propuesta. |
| `motivo_anulacion` | NVARCHAR(20) | Sí | motivo anulacion. |
| `id_incidencia_duplicada` | BIGINT | Sí | Referencia a incidencia duplicada. FK → `incidencias.id`. |
| `id_evaluador` | BIGINT | Sí | Referencia a evaluador. FK → `usuarios.id`. |
| `evaluada_en` | DATETIME2(6) | Sí | Instante UTC: evaluada en. |
| `requiere_revision` | TINYINT | Sí | Evaluación independiente; NULL hasta evaluar. |
| `fundamento_revision` | NVARCHAR(500) | Sí | fundamento revision. |
| `id_revision_resolutiva` | BIGINT | Sí | Referencia a revision resolutiva. FK → `revisiones.id`. |
| `id_decisor` | BIGINT | Sí | Referencia a decisor. FK → `usuarios.id`. |
| `id_rol_decisor` | BIGINT | Sí | Referencia a rol decisor. FK → `roles.id`. |
| `fundamento_decision` | NVARCHAR(MAX) | Sí | fundamento decision. |
| `decidida_en` | DATETIME2(6) | Sí | Instante UTC: decidida en. |

Relaciones completas (incluidas las compuestas):

- `fk_solicitudes_incidencia`: `(id_incidencia)` → `incidencias(id)`.
- `fk_solicitudes_solicitante`: `(id_solicitante)` → `usuarios(id)`.
- `fk_solicitudes_rol_solicitante`: `(id_rol_solicitante)` → `roles(id)`.
- `fk_solicitudes_base`: `(id_incidencia, id_version_base)` → `versiones_incidencia(id_incidencia, id)`.
- `fk_solicitudes_propuesta`: `(id_incidencia, id_version_propuesta)` → `versiones_incidencia(id_incidencia, id)`.
- `fk_solicitudes_duplicada`: `(id_incidencia_duplicada)` → `incidencias(id)`.
- `fk_solicitudes_evaluador`: `(id_evaluador)` → `usuarios(id)`.
- `fk_solicitudes_decisor`: `(id_decisor)` → `usuarios(id)`.
- `fk_solicitudes_rol_decisor`: `(id_rol_decisor)` → `roles(id)`.
- `fk_solicitudes_revision_resolutiva`: `(id_incidencia, id_revision_resolutiva)` → `revisiones(id_incidencia, id)`.

## revisiones

Clave primaria: `id`. 18 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_incidencia` | BIGINT | No | Referencia a incidencia. FK → `incidencias.id`, `solicitudes_cambio.id_incidencia`, `revisiones.id_incidencia`. |
| `id_solicitud` | BIGINT | Sí | Referencia a solicitud. FK → `solicitudes_cambio.id`. |
| `id_responsable` | BIGINT | No | Referencia a responsable. FK → `usuarios.id`. |
| `motivo` | NVARCHAR(MAX) | No | motivo. |
| `abierta_en` | DATETIME2(6) | No | Instante UTC: abierta en. |
| `cerrada_en` | DATETIME2(6) | Sí | Instante UTC: cerrada en. |
| `estado` | NVARCHAR(20) | No | Estado del ciclo de vida; dominio limitado por CHECK. |
| `requiere_reunion` | TINYINT | No | requiere reunion. |
| `hubo_reunion` | TINYINT | No | Indica celebración efectiva; no equivale a requiere_reunion. |
| `reunion_en` | DATETIME2(6) | Sí | Instante UTC: reunion en. |
| `requiere_acta` | TINYINT | No | Requisito documental, no aprobación institucional. |
| `fundamento_acta` | NVARCHAR(500) | No | Motivo para exigir o no acta. |
| `acta` | NVARCHAR(MAX) | Sí | Texto del acta; no representa firma electrónica. |
| `id_emisor_acta` | BIGINT | Sí | Referencia a emisor acta. FK → `usuarios.id`. |
| `acta_emitida_en` | DATETIME2(6) | Sí | Instante UTC: acta emitida en. |
| `conclusion` | NVARCHAR(MAX) | Sí | Conclusión documentada de la revisión. |
| `id_revision_anterior` | BIGINT | Sí | Referencia a revision anterior. FK → `revisiones.id`. |

Relaciones completas (incluidas las compuestas):

- `fk_revisiones_incidencia`: `(id_incidencia)` → `incidencias(id)`.
- `fk_revisiones_solicitud`: `(id_incidencia, id_solicitud)` → `solicitudes_cambio(id_incidencia, id)`.
- `fk_revisiones_responsable`: `(id_responsable)` → `usuarios(id)`.
- `fk_revisiones_emisor`: `(id_emisor_acta)` → `usuarios(id)`.
- `fk_revisiones_anterior`: `(id_incidencia, id_revision_anterior)` → `revisiones(id_incidencia, id)`.

## participantes_revision

Clave primaria: `id_revision, id_persona`. 6 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id_revision` | BIGINT | No | Referencia a revision. FK → `revisiones.id`. PK. |
| `id_persona` | BIGINT | No | Referencia a persona. FK → `personas.id`. PK. |
| `funcion` | NVARCHAR(40) | No | funcion. |
| `asistencia` | NVARCHAR(15) | No | Estado de asistencia; no establece quórum. |
| `intervencion` | NVARCHAR(MAX) | Sí | intervencion. |
| `nombre_participante` | NVARCHAR(251) | No | Nombre histórico conservado en la revisión. |

Relaciones completas (incluidas las compuestas):

- `fk_participantes_revision`: `(id_revision)` → `revisiones(id)`.
- `fk_participantes_persona`: `(id_persona)` → `personas(id)`.

## conflictos_interes

Clave primaria: `id`. 10 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_incidencia` | BIGINT | No | Referencia a incidencia. FK → `incidencias.id`. |
| `id_usuario_afectado` | BIGINT | No | Referencia a usuario afectado. FK → `usuarios.id`. |
| `id_declarante` | BIGINT | No | Referencia a declarante. FK → `usuarios.id`. |
| `motivo` | NVARCHAR(MAX) | No | motivo. |
| `declarado_en` | DATETIME2(6) | No | Instante UTC: declarado en. |
| `estado` | NVARCHAR(20) | No | Estado del ciclo de vida; dominio limitado por CHECK. |
| `id_resolutor` | BIGINT | Sí | Referencia a resolutor. FK → `usuarios.id`. |
| `resuelto_en` | DATETIME2(6) | Sí | Instante UTC: resuelto en. |
| `fundamento_resolucion` | NVARCHAR(MAX) | Sí | fundamento resolucion. |

Relaciones completas (incluidas las compuestas):

- `fk_conflictos_incidencia`: `(id_incidencia)` → `incidencias(id)`.
- `fk_conflictos_usuario`: `(id_usuario_afectado)` → `usuarios(id)`.
- `fk_conflictos_declarante`: `(id_declarante)` → `usuarios(id)`.
- `fk_conflictos_resolutor`: `(id_resolutor)` → `usuarios(id)`.

## historial

Clave primaria: `id`. 26 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `id_actor` | BIGINT | No | Referencia a actor. FK → `usuarios.id`. |
| `id_rol_actor` | BIGINT | No | Referencia a rol actor. FK → `roles.id`. |
| `ocurrido_en` | DATETIME2(6) | No | Instante UTC: ocurrido en. |
| `accion` | NVARCHAR(60) | No | accion. |
| `id_incidencia` | BIGINT | Sí | Referencia a incidencia. FK → `incidencias.id`. |
| `id_persona` | BIGINT | Sí | Referencia a persona. FK → `personas.id`. |
| `id_usuario_afectado` | BIGINT | Sí | Referencia a usuario afectado. FK → `usuarios.id`. |
| `id_rol_afectado` | BIGINT | Sí | Referencia a rol afectado. FK → `roles.id`. |
| `id_permiso` | BIGINT | Sí | Referencia a permiso. FK → `permisos.id`. |
| `id_vinculo_apoderado` | BIGINT | Sí | Referencia a vinculo apoderado. FK → `estudiantes_apoderados.id`. |
| `id_aula` | BIGINT | Sí | Referencia a aula. FK → `aulas.id`. |
| `id_matricula` | BIGINT | Sí | Referencia a matricula. FK → `matriculas.id`. |
| `id_tipo_incidencia` | BIGINT | Sí | Referencia a tipo incidencia. FK → `tipos_incidencia.id`. |
| `id_version` | BIGINT | Sí | Referencia a version. FK → `versiones_incidencia.id`. |
| `id_estudiante` | BIGINT | Sí | Referencia a estudiante. FK → `estudiantes.id_persona`. |
| `id_actuacion` | BIGINT | Sí | Referencia a actuacion. FK → `actuaciones.id`. |
| `id_solicitud` | BIGINT | Sí | Referencia a solicitud. FK → `solicitudes_cambio.id`. |
| `id_revision` | BIGINT | Sí | Referencia a revision. FK → `revisiones.id`. |
| `id_conflicto` | BIGINT | Sí | Referencia a conflicto. FK → `conflictos_interes.id`. |
| `id_rol_anterior` | BIGINT | Sí | Referencia a rol anterior. FK → `roles.id`. |
| `id_rol_nuevo` | BIGINT | Sí | Referencia a rol nuevo. FK → `roles.id`. |
| `campo` | NVARCHAR(60) | Sí | Atributo auditado. |
| `valor_anterior` | NVARCHAR(MAX) | Sí | Valor previo, sin credenciales ni tokens. |
| `valor_nuevo` | NVARCHAR(MAX) | Sí | Valor resultante, sin credenciales ni tokens. |
| `motivo` | NVARCHAR(MAX) | Sí | motivo. |

Relaciones completas (incluidas las compuestas):

- `fk_historial_actor`: `(id_actor)` → `usuarios(id)`.
- `fk_historial_rol_actor`: `(id_rol_actor)` → `roles(id)`.
- `fk_historial_incidencia`: `(id_incidencia)` → `incidencias(id)`.
- `fk_historial_persona`: `(id_persona)` → `personas(id)`.
- `fk_historial_usuario`: `(id_usuario_afectado)` → `usuarios(id)`.
- `fk_historial_rol`: `(id_rol_afectado)` → `roles(id)`.
- `fk_historial_permiso`: `(id_permiso)` → `permisos(id)`.
- `fk_historial_apoderado`: `(id_vinculo_apoderado)` → `estudiantes_apoderados(id)`.
- `fk_historial_aula`: `(id_aula)` → `aulas(id)`.
- `fk_historial_matricula`: `(id_matricula)` → `matriculas(id)`.
- `fk_historial_tipo`: `(id_tipo_incidencia)` → `tipos_incidencia(id)`.
- `fk_historial_version`: `(id_version)` → `versiones_incidencia(id)`.
- `fk_historial_estudiante`: `(id_estudiante)` → `estudiantes(id_persona)`.
- `fk_historial_actuacion`: `(id_actuacion)` → `actuaciones(id)`.
- `fk_historial_solicitud`: `(id_solicitud)` → `solicitudes_cambio(id)`.
- `fk_historial_revision`: `(id_revision)` → `revisiones(id)`.
- `fk_historial_conflicto`: `(id_conflicto)` → `conflictos_interes(id)`.
- `fk_historial_rol_anterior`: `(id_rol_anterior)` → `roles(id)`.
- `fk_historial_rol_nuevo`: `(id_rol_nuevo)` → `roles(id)`.

## sesiones

Clave primaria: `token_hash`. 6 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `token_hash` | CHAR(64) | No | SHA-256 del token; no contiene la cookie en claro. PK. Comparación binaria. |
| `id_usuario` | BIGINT | No | Referencia a usuario. FK → `usuarios.id`. |
| `credencial_hash` | CHAR(64) | No | Huella de credencial para revocar sesiones tras cambios. Comparación binaria. |
| `creada_en` | DATETIME2(6) | No | Instante UTC: creada en. |
| `ultima_actividad_en` | DATETIME2(6) | No | Instante UTC: ultima actividad en. |
| `vence_en` | DATETIME2(6) | No | Instante UTC: vence en. |

Relaciones completas (incluidas las compuestas):

- `fk_sesiones_usuario`: `(id_usuario)` → `usuarios(id)`.

## intentos_acceso

Clave primaria: `clave`. 3 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `clave` | CHAR(64) | No | Huella del identificador limitado por intentos. PK. Comparación binaria. |
| `cantidad` | BIGINT | No | Intentos dentro de la ventana. |
| `vence_en` | DATETIME2(6) | No | Instante UTC: vence en. |

## autorizaciones_cuentas

Clave primaria: `id`. 29 columnas.

| Columna | Tipo | NULL | Uso y relación |
| --- | --- | --- | --- |
| `id` | BIGINT | No | Clave numérica estable. PK. IDENTITY. |
| `tipo` | NVARCHAR(30) | No | tipo. |
| `id_usuario_objetivo` | BIGINT | Sí | Referencia a usuario objetivo. FK → `usuarios.id`. |
| `id_persona` | BIGINT | Sí | Referencia a persona. FK → `personas.id`. |
| `id_rol_objetivo` | BIGINT | Sí | Referencia a rol objetivo. FK → `roles.id`. |
| `id_permiso` | BIGINT | Sí | Referencia a permiso. FK → `permisos.id`. |
| `nombre_usuario` | NVARCHAR(60) | Sí | Acceso de la cuenta; cambiarlo no cambia la identidad. |
| `activo` | TINYINT | Sí | Estado lógico; no elimina datos. |
| `huella_objetivo` | CHAR(64) | Sí | Huella de los valores exactos sujetos a autorización. |
| `id_autorizante` | BIGINT | Sí | Referencia a autorizante. FK → `usuarios.id`. |
| `id_rol_autorizante` | BIGINT | Sí | Referencia a rol autorizante. FK → `roles.id`. |
| `motivo` | NVARCHAR(500) | No | motivo. |
| `autorizada_en` | DATETIME2(6) | Sí | Instante UTC: autorizada en. |
| `vence_en` | DATETIME2(6) | No | Instante UTC: vence en. |
| `id_ejecutor` | BIGINT | Sí | Referencia a ejecutor. FK → `usuarios.id`. |
| `ejecutada_en` | DATETIME2(6) | Sí | Instante UTC: ejecutada en. |
| `id_solicitante` | BIGINT | Sí | Referencia a solicitante. FK → `usuarios.id`. |
| `id_rol_solicitante` | BIGINT | Sí | Referencia a rol solicitante. FK → `roles.id`. |
| `solicitada_en` | DATETIME2(6) | Sí | Instante UTC: solicitada en. |
| `estado` | NVARCHAR(30) | No | Estado del ciclo de vida; dominio limitado por CHECK. |
| `revision_doble` | TINYINT | No | Requiere decisiones de ambas autoridades. |
| `id_decisor_director` | BIGINT | Sí | Referencia a decisor director. FK → `usuarios.id`. |
| `decision_director` | NVARCHAR(10) | Sí | decision director. |
| `fundamento_director` | NVARCHAR(500) | Sí | fundamento director. |
| `decidida_director_en` | DATETIME2(6) | Sí | Instante UTC: decidida director en. |
| `id_decisor_subdirector` | BIGINT | Sí | Referencia a decisor subdirector. FK → `usuarios.id`. |
| `decision_subdirector` | NVARCHAR(10) | Sí | decision subdirector. |
| `fundamento_subdirector` | NVARCHAR(500) | Sí | fundamento subdirector. |
| `decidida_subdirector_en` | DATETIME2(6) | Sí | Instante UTC: decidida subdirector en. |

Relaciones completas (incluidas las compuestas):

- `fk_autcuenta_usuario`: `(id_usuario_objetivo)` → `usuarios(id)`.
- `fk_autcuenta_persona`: `(id_persona)` → `personas(id)`.
- `fk_autcuenta_rol`: `(id_rol_objetivo)` → `roles(id)`.
- `fk_autcuenta_permiso`: `(id_permiso)` → `permisos(id)`.
- `fk_autcuenta_autor`: `(id_autorizante)` → `usuarios(id)`.
- `fk_autcuenta_rol_autor`: `(id_rol_autorizante)` → `roles(id)`.
- `fk_autcuenta_ejecutor`: `(id_ejecutor)` → `usuarios(id)`.
- `fk_autcuenta_solicitante`: `(id_solicitante)` → `usuarios(id)`.
- `fk_autcuenta_rol_solicitante`: `(id_rol_solicitante)` → `roles(id)`.
- `fk_autcuenta_decisor_d`: `(id_decisor_director)` → `usuarios(id)`.
- `fk_autcuenta_decisor_sd`: `(id_decisor_subdirector)` → `usuarios(id)`.
