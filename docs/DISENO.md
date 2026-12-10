# SICE-Local: modelo relacional vigente

Esquema técnico con SQL Server 2022: **22 tablas, 225 columnas, 76 claves foráneas y 148 CHECK**. Las restricciones comprueban dominios, relaciones y rangos numéricos. La validación técnica no sustituye aprobación institucional para producción. La definición exacta de columnas, índices y restricciones está en [schema.sql](../database/schema.sql); este documento explica sus responsabilidades sin duplicar el DDL.

## Tablas y responsabilidades

La instalación del instituto incluye 7 cuentas, 99 alumnos, 99 apoderados, 33 aulas, 99 matrículas y 12 incidencias ficticias dentro del mismo esquema. Es una colección reproducible; la base local conserva sus propios IDs e historial. Los estados y accesos iniciales están detallados en el [recorrido de prueba](../README.md#incidencias-listas-para-probar); la carga no se repite al iniciar la aplicación.

| Tablas | Función y relaciones |
| --- | --- |
| personas | Identidad común de personal, estudiantes, apoderados y externos; no obliga a tener cuenta ni documento conocido. |
| roles, usuarios, permisos, roles_permisos | Seis roles, una cuenta vinculada a persona y un rol vigente, permisos por rol. La jerarquía no depende del identificador. |
| estudiantes | Perfil estudiantil de una persona; no crea una segunda identidad. |
| estudiantes_apoderados | Múltiples apoderados por estudiante y vigencia del vínculo; un apoderado puede representar a varios estudiantes. |
| aulas, matriculas | Grupo por año/nivel/grado/sección y pertenencia histórica del estudiante. |
| tipos_incidencia | Categoría y mínimo estudiantil; sin tabla por formulario ni catálogos redundantes para dominios cerrados. |
| incidencias | Expediente, autoría, prioridad, confidencialidad, estado y versión vigente. |
| versiones_incidencia | Hechos, tipo, reportante y campos por categoría; preserva propuestas e historia. |
| involucrados | Personas relacionadas con una versión, incluidos testigos adultos. Solo estudiantes pueden tener matrícula, que debe pertenecerles. |
| actuaciones | Seguimiento por adición y correcciones enlazadas; conserva autor, responsable y fechas. |
| solicitudes_cambio | Base y propuesta, evaluación y resolución independientes de rectificación/anulación. Resolución documental implementada; aprobación con acta bloqueada hasta definir composición y quórum. |
| revisiones, participantes_revision | Revisión formal, reunión/acta y personas participantes; no sustituye las relaciones de testigos. |
| conflictos_interes | Impedimentos, inhibición y eventual resolución independiente. |
| historial | Evidencia de actores, roles, fechas, motivos y cambios; no es un motor de ejecución. |
| sesiones, intentos_acceso | Tokens resumidos y límites de acceso con vencimiento; no contraseñas ni cookies en claro. |
| autorizaciones_cuentas | Solicitudes, objetivos, decisiones separadas de D/SD, vigencia y ejecución única. Incluye el flujo actual desde su creación. |

## Decisiones que deben conservarse

- SQL Server 2022, texto Unicode NVARCHAR y Latin1_General_100_CI_AI_SC; tokens ASCII con comparación binaria. Identificadores BIGINT positivos, máximo 9223372036854775807; IDENTITY para claves generadas. PK/FK compuestas, índices de soporte y restricciones de dominios/booleanos. Los índices únicos filtrados conservan la posibilidad de varios valores NULL en campos opcionales.
- Documento, teléfono y correo son texto. País/tipo/número de documento se completan juntos o quedan NULL. Código interno para identidad provisional con verificación humana; no inventar DNI ni fusionar identidades automáticamente.
- Una persona puede ser personal y apoderada; desactivar su cuenta no elimina identidad ni autoría. Los nombres y roles históricos se conservan expresamente en documentos, aunque cambien datos actuales.
- DATE para fechas civiles y DATETIME2(6) UTC para instantes; presentación en America/Lima. Ocurrencia declarada y registro del servidor no son intercambiables.
- Categoría, prioridad y gravedad no son equivalentes. Salud no es falta disciplinaria; los campos ajenos a la categoría quedan NULL. Cero, uno o varios estudiantes según el tipo, sin inventar participantes.
- El reportante puede ser externo y distinto del registrador. Testigos adultos se relacionan mediante personas y no necesitan matrícula ni participación ficticia en una reunión.
- Confidencialidad por expediente completo, con versiones, actuaciones y actas. No existe acceso parcial por testigo ni permiso de lectura por participar en un caso.
- Borradores propios editables; hechos confirmados conservados. Correcciones por versiones o actuaciones enlazadas, anulación lógica y auditoría. Las FK sin cascadas no sustituyen autorización ni garantizan por sí solas inmutabilidad.
- Los ciclos incidencia/versión y solicitud/revisión se completan con FK al final del DDL; las operaciones del backend cierran sus referencias en transacciones sin desactivar integridad.
- Autoridades competentes e independientes por persona y cuenta. Si ambas están impedidas, bloquear; el Administrador no las sustituye. Sin excepción automática ni desbloqueo unilateral del desacuerdo.
- Una solicitud de cuenta conserva valores exactos, huella, vencimiento, decisores y ejecutor; no guarda contraseñas ni interpreta el historial como instrucciones. Estados legado permiten conservar autorizaciones antiguas, sin migrarlas automáticamente.

## Instalación y límites

`database/schema.sql` crea SICE si no existe e instala estructura y datos ficticios de exposición únicamente en una base sin tablas. Se detiene ante una instalación existente. `scripts/inicializar-salon.js` genera claves privadas y la cuenta SQL limitada una sola vez. `scripts/preparar.js` verifica la estructura sin cargar los datos del salón; las pruebas extraen solo el bloque DDL. `scripts/administrar.js` ejecuta sqlcmd con autenticación de Windows para instalación y pruebas. Las instrucciones están en [README.md](../README.md).

La ampliación de expedientes y creación de estudiantes reutiliza las 22 tablas sin modificar el esquema. Ediciones de borrador y propuestas añaden versiones/participantes, cierre y reapertura añaden actuaciones e historial y las decisiones se guardan en solicitudes_cambio. Las sesiones y cuentas se revalidan dentro de las transacciones.

La matriz de permisos, condiciones de formularios, requisitos de revisión y decisiones institucionales pendientes se mantienen en [REGLAS_FUNCIONALES.md](REGLAS_FUNCIONALES.md). Quedan fuera del alcance actual acceso parcial, adjuntos, múltiples reportantes por versión, votaciones o firmas electrónicas, inventario y seguimiento clínico; requerirían requisitos y diseño propios. No se añaden tablas anticipadamente ni se fuerza un número fijo ante nuevos requisitos aprobados.

## Revisión de entrega

Se conservan las 22 tablas y todas sus columnas y relaciones. [Revisión individual y justificación](REVISION_TECNICA.md), [diccionario de 225 columnas y 76 FK](DICCIONARIO_DATOS.md), [contratos API](CONTRATOS_API.md) y [matriz efectiva](MATRIZ_PERMISOS.md). Los códigos de personal inicial usan `CV-usuario` y permanecen estables aunque cambie el acceso. Personas muestra IDs con mínimo tres dígitos; la clave SQL sigue siendo numérica.

El diagrama agrupa relaciones principales; las FK compuestas y las referencias de auditoría se detallan en el diccionario.

```mermaid
erDiagram
  personas ||--o| usuarios : identifica
  roles ||--o{ usuarios : asigna
  roles ||--o{ roles_permisos : recibe
  permisos ||--o{ roles_permisos : concede
  personas ||--o| estudiantes : identifica
  estudiantes ||--o{ estudiantes_apoderados : representa
  personas ||--o{ estudiantes_apoderados : apoderado
  estudiantes ||--o{ matriculas : conserva
  aulas ||--o{ matriculas : ubica
  usuarios ||--o{ incidencias : registra
  incidencias ||--o{ versiones_incidencia : conserva
  tipos_incidencia ||--o{ versiones_incidencia : clasifica
  versiones_incidencia ||--o{ involucrados : vincula
  personas ||--o{ involucrados : participa
  matriculas o|--o{ involucrados : contextualiza
  incidencias ||--o{ actuaciones : seguimiento
  incidencias ||--o{ solicitudes_cambio : solicita
  incidencias ||--o{ revisiones : revisa
  revisiones ||--o{ participantes_revision : documenta
  personas ||--o{ participantes_revision : interviene
  incidencias ||--o{ conflictos_interes : restringe
  usuarios ||--o{ conflictos_interes : afecta
  usuarios ||--o{ historial : audita
  usuarios ||--o{ sesiones : autentica
  usuarios ||--o{ autorizaciones_cuentas : solicita
  intentos_acceso {
    char clave PK
    bigint cantidad
    datetime vence_en
  }
```

`intentos_acceso` usa claves resumidas independientes de la existencia de una cuenta; por eso no tiene FK a usuarios. El diagrama no declara habilitada la revisión formal.
