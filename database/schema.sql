-- Instalación NUEVA para exposición en el salón. Todos los datos son ficticios.
-- SQL Server 2022, SSMS: ejecutar el archivo completo. Nunca sobre una instalación en uso.
-- Las cuentas quedan inactivas hasta ejecutar npm run db:initialize -- --salon.
USE [master];
GO
IF DB_ID(N'SICE') IS NULL
    EXEC(N'CREATE DATABASE [SICE] COLLATE Latin1_General_100_CI_AI_SC');
GO
USE [SICE];
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF CAST(SERVERPROPERTY('ProductMajorVersion') AS INT) < 16
    THROW 51000, N'Se requiere SQL Server 2022 o superior.', 1;
IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
    THROW 51000, N'Instalación detenida: la base ya contiene tablas. No se modificó.', 1;
BEGIN TRY
BEGIN TRANSACTION;

-- INICIO_ESTRUCTURA
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;

CREATE TABLE personas (
    id BIGINT IDENTITY(1,1) NOT NULL,
    codigo_interno NVARCHAR(30) NOT NULL,
    nombres NVARCHAR(100) NOT NULL,
    apellidos NVARCHAR(150) NOT NULL,
    tipo_documento NVARCHAR(20) NULL,
    numero_documento NVARCHAR(40) NULL,
    pais_documento CHAR(2) NULL,
    es_personal TINYINT NOT NULL,
    telefono NVARCHAR(30) NULL,
    correo NVARCHAR(254) NULL,
    activo TINYINT NOT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_personas_codigo UNIQUE (codigo_interno),

    CONSTRAINT ck_personas_documento CHECK (
        (pais_documento IS NULL AND tipo_documento IS NULL AND numero_documento IS NULL)
        OR (pais_documento IS NOT NULL AND tipo_documento IS NOT NULL AND numero_documento IS NOT NULL)
    ),
    CONSTRAINT ck_personas_booleanos CHECK (es_personal IN (0, 1) AND activo IN (0, 1)),
    CONSTRAINT ck_personas_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE roles (
    id BIGINT IDENTITY(1,1) NOT NULL,
    codigo NVARCHAR(30) NOT NULL,
    nombre NVARCHAR(60) NOT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_roles_codigo UNIQUE (codigo),
    CONSTRAINT uq_roles_nombre UNIQUE (nombre),

    CONSTRAINT ck_roles_codigo CHECK (codigo IN (
        'director', 'subdirector', 'coordinador_tutoria', 'docente', 'auxiliar', 'administrador'
    )),
    CONSTRAINT ck_roles_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE usuarios (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_persona BIGINT NOT NULL,
    id_rol BIGINT NOT NULL,
    nombre_usuario NVARCHAR(60) NOT NULL,
    contrasena_hash NVARCHAR(255) NOT NULL,
    activo TINYINT NOT NULL,
    creado_en DATETIME2(6) NOT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_usuarios_persona UNIQUE (id_persona),
    CONSTRAINT uq_usuarios_nombre UNIQUE (nombre_usuario),
    CONSTRAINT ck_usuarios_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_usuarios_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_usuarios_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_usuarios_id_rol_rango CHECK (id_rol BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE permisos (
    id BIGINT IDENTITY(1,1) NOT NULL,
    codigo NVARCHAR(80) NOT NULL,
    descripcion NVARCHAR(255) NOT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_permisos_codigo UNIQUE (codigo),
    CONSTRAINT ck_permisos_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE roles_permisos (
    id_rol BIGINT NOT NULL,
    id_permiso BIGINT NOT NULL,
    PRIMARY KEY (id_rol, id_permiso),
    CONSTRAINT ck_roles_permisos_id_rol_rango CHECK (id_rol BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_roles_permisos_id_permiso_rango CHECK (id_permiso BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE estudiantes (
    id_persona BIGINT NOT NULL,
    codigo_estudiante NVARCHAR(30) NOT NULL,
    fecha_nacimiento DATE NULL,
    activo TINYINT NOT NULL,
    PRIMARY KEY (id_persona),    CONSTRAINT uq_estudiantes_codigo UNIQUE (codigo_estudiante),
    CONSTRAINT ck_estudiantes_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_estudiantes_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE estudiantes_apoderados (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_estudiante BIGINT NOT NULL,
    id_apoderado BIGINT NOT NULL,
    vinculo NVARCHAR(30) NOT NULL,
    es_principal TINYINT NOT NULL,
    vigente_desde DATE NOT NULL,
    vigente_hasta DATE NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_apoderados_periodo UNIQUE (id_estudiante, id_apoderado, vigente_desde),
    CONSTRAINT ck_apoderados_personas CHECK (id_estudiante <> id_apoderado),
    CONSTRAINT ck_apoderados_principal CHECK (es_principal IN (0, 1)),
    CONSTRAINT ck_apoderados_periodo CHECK (vigente_hasta IS NULL OR vigente_hasta >= vigente_desde),
    CONSTRAINT ck_estudiantes_apoderados_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_estudiantes_apoderados_id_estudiante_rango CHECK (id_estudiante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_estudiantes_apoderados_id_apoderado_rango CHECK (id_apoderado BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE aulas (
    id BIGINT IDENTITY(1,1) NOT NULL,
    anio_lectivo INT NOT NULL,
    nivel NVARCHAR(20) NOT NULL,
    grado TINYINT NOT NULL,
    seccion NVARCHAR(20) NOT NULL,
    activo TINYINT NOT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_aulas_grupo UNIQUE (anio_lectivo, nivel, grado, seccion),
    CONSTRAINT ck_aulas_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_aulas_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_aulas_anio_lectivo_rango CHECK (anio_lectivo BETWEEN 0 AND 65535),
    CONSTRAINT ck_aulas_grado_rango CHECK (grado BETWEEN 0 AND 255)
);

CREATE TABLE matriculas (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_estudiante BIGINT NOT NULL,
    id_aula BIGINT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_matriculas_inicio UNIQUE (id_estudiante, fecha_inicio),
    CONSTRAINT uq_matriculas_estudiante_id UNIQUE (id_estudiante, id),
    CONSTRAINT ck_matriculas_periodo CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT ck_matriculas_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_matriculas_id_estudiante_rango CHECK (id_estudiante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_matriculas_id_aula_rango CHECK (id_aula BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE tipos_incidencia (
    id BIGINT IDENTITY(1,1) NOT NULL,
    categoria NVARCHAR(30) NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    minimo_estudiantes INT NOT NULL,
    activo TINYINT NOT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_tipos_categoria_nombre UNIQUE (categoria, nombre),
    CONSTRAINT ck_tipos_categoria CHECK (categoria IN (
        'convivencia', 'disciplina', 'salud', 'seguridad', 'bienes', 'proteccion_estudiantil'
    )),
    CONSTRAINT ck_tipos_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_tipos_incidencia_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_tipos_incidencia_minimo_estudiantes_rango CHECK (minimo_estudiantes BETWEEN 0 AND 65535)
);

CREATE TABLE incidencias (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_registrador BIGINT NOT NULL,
    id_rol_registrador BIGINT NOT NULL,
    nombre_registrador NVARCHAR(251) NOT NULL,
    registrada_en DATETIME2(6) NOT NULL,
    confirmada_en DATETIME2(6) NULL,
    estado NVARCHAR(20) NOT NULL,
    prioridad NVARCHAR(10) NOT NULL,
    confidencialidad NVARCHAR(20) NOT NULL,
    id_version_vigente BIGINT NULL,
    PRIMARY KEY (id),
    CONSTRAINT ck_incidencias_estado CHECK (
        estado IN ('borrador', 'confirmada', 'en_seguimiento', 'cerrada', 'anulada')
    ),
    CONSTRAINT ck_incidencias_prioridad CHECK (prioridad IN ('baja', 'normal', 'alta', 'urgente')),
    CONSTRAINT ck_incidencias_confidencialidad CHECK (confidencialidad IN ('interna', 'restringida')),
    CONSTRAINT ck_incidencias_confirmacion CHECK (
        (estado = 'borrador' AND confirmada_en IS NULL)
        OR (estado <> 'borrador' AND confirmada_en IS NOT NULL AND id_version_vigente IS NOT NULL)
    ),
    CONSTRAINT ck_incidencias_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_incidencias_id_registrador_rango CHECK (id_registrador BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_incidencias_id_rol_registrador_rango CHECK (id_rol_registrador BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_incidencias_id_version_vigente_rango CHECK (id_version_vigente BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE versiones_incidencia (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_incidencia BIGINT NOT NULL,
    numero_version BIGINT NOT NULL,
    estado_version NVARCHAR(20) NOT NULL,
    id_autor BIGINT NOT NULL,
    creada_en DATETIME2(6) NOT NULL,
    id_tipo BIGINT NOT NULL,
    titulo NVARCHAR(200) NOT NULL,
    descripcion NVARCHAR(MAX) NOT NULL,
    ocurrida_en DATETIME2(6) NULL,
    lugar NVARCHAR(255) NULL,
    id_reportante BIGINT NOT NULL,
    condicion_reportante NVARCHAR(20) NOT NULL,
    nombre_reportante NVARCHAR(251) NOT NULL,
    gravedad_disciplinaria NVARCHAR(20) NULL,
    ambito_convivencia NVARCHAR(20) NULL,
    requiere_mediacion TINYINT NULL,
    norma_referida NVARCHAR(100) NULL,
    sintomas_observados NVARCHAR(MAX) NULL,
    requiere_atencion_inmediata TINYINT NULL,
    riesgo_identificado NVARCHAR(MAX) NULL,
    riesgo_persistente TINYINT NULL,
    descripcion_dano NVARCHAR(MAX) NULL,
    monto_estimado DECIMAL(12,2) NULL,
    moneda CHAR(3) NULL,
    riesgo_inmediato TINYINT NULL,
    requiere_derivacion TINYINT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_versiones_numero UNIQUE (id_incidencia, numero_version),
    CONSTRAINT uq_versiones_incidencia_id UNIQUE (id_incidencia, id),
    CONSTRAINT ck_versiones_numero CHECK (numero_version > 0),
    CONSTRAINT ck_versiones_estado CHECK (estado_version IN ('borrador', 'propuesta', 'confirmada')),
    CONSTRAINT ck_versiones_reportante CHECK (
        condicion_reportante IN ('personal', 'estudiante', 'apoderado', 'externo')
    ),
    CONSTRAINT ck_versiones_gravedad CHECK (
        gravedad_disciplinaria IS NULL
        OR gravedad_disciplinaria IN ('por_evaluar', 'leve', 'grave', 'muy_grave')
    ),
    CONSTRAINT ck_versiones_ambito CHECK (
        ambito_convivencia IS NULL OR ambito_convivencia IN ('presencial', 'digital', 'mixto')
    ),
    CONSTRAINT ck_versiones_booleanos CHECK (
        (requiere_mediacion IS NULL OR requiere_mediacion IN (0, 1))
        AND (requiere_atencion_inmediata IS NULL OR requiere_atencion_inmediata IN (0, 1))
        AND (riesgo_persistente IS NULL OR riesgo_persistente IN (0, 1))
        AND (riesgo_inmediato IS NULL OR riesgo_inmediato IN (0, 1))
        AND (requiere_derivacion IS NULL OR requiere_derivacion IN (0, 1))
    ),
    CONSTRAINT ck_versiones_importe CHECK (
        (monto_estimado IS NULL AND moneda IS NULL)
        OR (monto_estimado IS NOT NULL AND monto_estimado >= 0 AND moneda IS NOT NULL)
    ),
    CONSTRAINT ck_versiones_incidencia_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_versiones_incidencia_id_incidencia_rango CHECK (id_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_versiones_incidencia_numero_version_rango CHECK (numero_version BETWEEN 0 AND 4294967295),
    CONSTRAINT ck_versiones_incidencia_id_autor_rango CHECK (id_autor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_versiones_incidencia_id_tipo_rango CHECK (id_tipo BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_versiones_incidencia_id_reportante_rango CHECK (id_reportante BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE involucrados (
    id_version BIGINT NOT NULL,
    id_persona BIGINT NOT NULL,
    id_matricula BIGINT NULL,
    participacion NVARCHAR(30) NOT NULL,
    PRIMARY KEY (id_version, id_persona),
    CONSTRAINT ck_involucrados_participacion CHECK (participacion IN ('afectado', 'testigo', 'involucrado')),
    CONSTRAINT ck_involucrados_id_version_rango CHECK (id_version BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_involucrados_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_involucrados_id_matricula_rango CHECK (id_matricula BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE actuaciones (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_incidencia BIGINT NOT NULL,
    id_autor BIGINT NOT NULL,
    id_rol_autor BIGINT NOT NULL,
    tipo NVARCHAR(20) NOT NULL,
    detalle NVARCHAR(MAX) NOT NULL,
    realizada_en DATETIME2(6) NOT NULL,
    registrada_en DATETIME2(6) NOT NULL,
    id_responsable BIGINT NULL,
    fecha_limite DATE NULL,
    id_actuacion_corregida BIGINT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_actuaciones_incidencia_id UNIQUE (id_incidencia, id),
    CONSTRAINT ck_actuaciones_tipo CHECK (tipo IN ('actuacion', 'observacion')),
    CONSTRAINT ck_actuaciones_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_incidencia_rango CHECK (id_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_autor_rango CHECK (id_autor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_rol_autor_rango CHECK (id_rol_autor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_responsable_rango CHECK (id_responsable BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_actuacion_corregida_rango CHECK (id_actuacion_corregida BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE solicitudes_cambio (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_incidencia BIGINT NOT NULL,
    id_solicitante BIGINT NOT NULL,
    id_rol_solicitante BIGINT NOT NULL,
    tipo NVARCHAR(20) NOT NULL,
    justificacion NVARCHAR(MAX) NOT NULL,
    creada_en DATETIME2(6) NOT NULL,
    estado NVARCHAR(20) NOT NULL,
    id_version_base BIGINT NOT NULL,
    id_version_propuesta BIGINT NULL,
    confidencialidad_propuesta NVARCHAR(20) NULL,
    motivo_anulacion NVARCHAR(20) NULL,
    id_incidencia_duplicada BIGINT NULL,
    id_evaluador BIGINT NULL,
    evaluada_en DATETIME2(6) NULL,
    requiere_revision TINYINT NULL,
    fundamento_revision NVARCHAR(500) NULL,
    id_revision_resolutiva BIGINT NULL,
    id_decisor BIGINT NULL,
    id_rol_decisor BIGINT NULL,
    fundamento_decision NVARCHAR(MAX) NULL,
    decidida_en DATETIME2(6) NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_solicitudes_incidencia_id UNIQUE (id_incidencia, id),
    CONSTRAINT ck_solicitudes_tipo CHECK (tipo IN ('rectificacion', 'anulacion')),
    CONSTRAINT ck_solicitudes_estado CHECK (estado IN ('pendiente', 'aprobada', 'rechazada', 'retirada', 'obsoleta')),
    CONSTRAINT ck_solicitudes_confidencialidad CHECK (
        confidencialidad_propuesta IS NULL OR confidencialidad_propuesta IN ('interna', 'restringida')
    ),
    CONSTRAINT ck_solicitudes_contenido CHECK (
        (tipo = 'rectificacion' AND motivo_anulacion IS NULL AND id_incidencia_duplicada IS NULL
            AND (id_version_propuesta IS NOT NULL OR confidencialidad_propuesta IS NOT NULL)
            AND (id_version_propuesta IS NULL OR id_version_propuesta <> id_version_base))
        OR (tipo = 'anulacion' AND id_version_propuesta IS NULL AND confidencialidad_propuesta IS NULL
            AND motivo_anulacion IS NOT NULL AND (
                (motivo_anulacion = 'duplicado' AND id_incidencia_duplicada IS NOT NULL
                    AND id_incidencia_duplicada <> id_incidencia)
                OR (motivo_anulacion = 'otro' AND id_incidencia_duplicada IS NULL)
            ))
    ),
    CONSTRAINT ck_solicitudes_evaluacion CHECK (
        (id_evaluador IS NULL AND evaluada_en IS NULL AND requiere_revision IS NULL AND fundamento_revision IS NULL)
        OR (id_evaluador IS NOT NULL AND evaluada_en IS NOT NULL AND requiere_revision IS NOT NULL
            AND requiere_revision IN (0, 1) AND fundamento_revision IS NOT NULL
            AND id_evaluador <> id_solicitante)
    ),
    CONSTRAINT ck_solicitudes_decision CHECK (
        (estado IN ('aprobada', 'rechazada') AND id_decisor IS NOT NULL AND id_rol_decisor IS NOT NULL
            AND fundamento_decision IS NOT NULL AND decidida_en IS NOT NULL
            AND id_decisor <> id_solicitante AND id_evaluador IS NOT NULL)
        OR (estado IN ('pendiente', 'retirada', 'obsoleta') AND id_decisor IS NULL AND id_rol_decisor IS NULL
            AND fundamento_decision IS NULL AND decidida_en IS NULL)
    ),
    CONSTRAINT ck_solicitudes_revision_aprobada CHECK (
        estado <> 'aprobada' OR requiere_revision = 0 OR id_revision_resolutiva IS NOT NULL
    ),
    CONSTRAINT ck_solicitudes_cambio_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_incidencia_rango CHECK (id_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_solicitante_rango CHECK (id_solicitante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_rol_solicitante_rango CHECK (id_rol_solicitante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_version_base_rango CHECK (id_version_base BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_version_propuesta_rango CHECK (id_version_propuesta BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_incidencia_duplicada_rango CHECK (id_incidencia_duplicada BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_evaluador_rango CHECK (id_evaluador BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_revision_resolutiva_rango CHECK (id_revision_resolutiva BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_decisor_rango CHECK (id_decisor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_solicitudes_cambio_id_rol_decisor_rango CHECK (id_rol_decisor BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE revisiones (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_incidencia BIGINT NOT NULL,
    id_solicitud BIGINT NULL,
    id_responsable BIGINT NOT NULL,
    motivo NVARCHAR(MAX) NOT NULL,
    abierta_en DATETIME2(6) NOT NULL,
    cerrada_en DATETIME2(6) NULL,
    estado NVARCHAR(20) NOT NULL,
    requiere_reunion TINYINT NOT NULL,
    hubo_reunion TINYINT NOT NULL,
    reunion_en DATETIME2(6) NULL,
    requiere_acta TINYINT NOT NULL,
    fundamento_acta NVARCHAR(500) NOT NULL,
    acta NVARCHAR(MAX) NULL,
    id_emisor_acta BIGINT NULL,
    acta_emitida_en DATETIME2(6) NULL,
    conclusion NVARCHAR(MAX) NULL,
    id_revision_anterior BIGINT NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_revisiones_incidencia_id UNIQUE (id_incidencia, id),
    CONSTRAINT ck_revisiones_estado CHECK (estado IN ('abierta', 'concluida')),
    CONSTRAINT ck_revisiones_booleanos CHECK (
        requiere_reunion IN (0, 1) AND hubo_reunion IN (0, 1) AND requiere_acta IN (0, 1)
    ),
    CONSTRAINT ck_revisiones_reunion CHECK (
        (hubo_reunion = 0 AND reunion_en IS NULL) OR (hubo_reunion = 1 AND reunion_en IS NOT NULL)
    ),
    CONSTRAINT ck_revisiones_acta CHECK (
        (acta IS NULL AND id_emisor_acta IS NULL AND acta_emitida_en IS NULL)
        OR (acta IS NOT NULL AND id_emisor_acta IS NOT NULL AND acta_emitida_en IS NOT NULL)
    ),
    CONSTRAINT ck_revisiones_cierre CHECK (
        (estado = 'abierta' AND cerrada_en IS NULL)
        OR (estado = 'concluida' AND cerrada_en IS NOT NULL AND conclusion IS NOT NULL
            AND (requiere_reunion = 0 OR hubo_reunion = 1)
            AND (requiere_acta = 0 OR acta_emitida_en IS NOT NULL))
    ),
    CONSTRAINT ck_revisiones_periodo CHECK (cerrada_en IS NULL OR cerrada_en >= abierta_en),
    CONSTRAINT ck_revisiones_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_revisiones_id_incidencia_rango CHECK (id_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_revisiones_id_solicitud_rango CHECK (id_solicitud BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_revisiones_id_responsable_rango CHECK (id_responsable BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_revisiones_id_emisor_acta_rango CHECK (id_emisor_acta BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_revisiones_id_revision_anterior_rango CHECK (id_revision_anterior BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE participantes_revision (
    id_revision BIGINT NOT NULL,
    id_persona BIGINT NOT NULL,
    funcion NVARCHAR(40) NOT NULL,
    asistencia NVARCHAR(15) NOT NULL,
    intervencion NVARCHAR(MAX) NULL,
    nombre_participante NVARCHAR(251) NOT NULL,
    PRIMARY KEY (id_revision, id_persona),
    CONSTRAINT ck_participantes_asistencia CHECK (asistencia IN ('pendiente', 'asistio', 'ausente')),
    CONSTRAINT ck_participantes_revision_id_revision_rango CHECK (id_revision BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_participantes_revision_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE conflictos_interes (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_incidencia BIGINT NOT NULL,
    id_usuario_afectado BIGINT NOT NULL,
    id_declarante BIGINT NOT NULL,
    motivo NVARCHAR(MAX) NOT NULL,
    declarado_en DATETIME2(6) NOT NULL,
    estado NVARCHAR(20) NOT NULL,
    id_resolutor BIGINT NULL,
    resuelto_en DATETIME2(6) NULL,
    fundamento_resolucion NVARCHAR(MAX) NULL,
    PRIMARY KEY (id),    CONSTRAINT uq_conflictos_incidencia_id UNIQUE (id_incidencia, id),
    CONSTRAINT ck_conflictos_estado CHECK (estado IN ('pendiente', 'inhibido', 'descartado')),
    CONSTRAINT ck_conflictos_resolucion CHECK (
        (id_resolutor IS NULL AND resuelto_en IS NULL AND fundamento_resolucion IS NULL AND estado <> 'descartado')
        OR (id_resolutor IS NOT NULL AND resuelto_en IS NOT NULL AND fundamento_resolucion IS NOT NULL
            AND id_resolutor <> id_usuario_afectado AND estado <> 'pendiente')
    ),
    CONSTRAINT ck_conflictos_interes_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_conflictos_interes_id_incidencia_rango CHECK (id_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_conflictos_interes_id_usuario_afectado_rango CHECK (id_usuario_afectado BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_conflictos_interes_id_declarante_rango CHECK (id_declarante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_conflictos_interes_id_resolutor_rango CHECK (id_resolutor BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE historial (
    id BIGINT IDENTITY(1,1) NOT NULL,
    id_actor BIGINT NOT NULL,
    id_rol_actor BIGINT NOT NULL,
    ocurrido_en DATETIME2(6) NOT NULL,
    accion NVARCHAR(60) NOT NULL,
    id_incidencia BIGINT NULL,
    id_persona BIGINT NULL,
    id_usuario_afectado BIGINT NULL,
    id_rol_afectado BIGINT NULL,
    id_permiso BIGINT NULL,
    id_vinculo_apoderado BIGINT NULL,
    id_aula BIGINT NULL,
    id_matricula BIGINT NULL,
    id_tipo_incidencia BIGINT NULL,
    id_version BIGINT NULL,
    id_estudiante BIGINT NULL,
    id_actuacion BIGINT NULL,
    id_solicitud BIGINT NULL,
    id_revision BIGINT NULL,
    id_conflicto BIGINT NULL,
    id_rol_anterior BIGINT NULL,
    id_rol_nuevo BIGINT NULL,
    campo NVARCHAR(60) NULL,
    valor_anterior NVARCHAR(MAX) NULL,
    valor_nuevo NVARCHAR(MAX) NULL,
    motivo NVARCHAR(MAX) NULL,
    PRIMARY KEY (id),
    CONSTRAINT ck_historial_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_actor_rango CHECK (id_actor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_rol_actor_rango CHECK (id_rol_actor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_incidencia_rango CHECK (id_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_usuario_afectado_rango CHECK (id_usuario_afectado BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_rol_afectado_rango CHECK (id_rol_afectado BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_permiso_rango CHECK (id_permiso BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_vinculo_apoderado_rango CHECK (id_vinculo_apoderado BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_aula_rango CHECK (id_aula BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_matricula_rango CHECK (id_matricula BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_tipo_incidencia_rango CHECK (id_tipo_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_version_rango CHECK (id_version BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_estudiante_rango CHECK (id_estudiante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_actuacion_rango CHECK (id_actuacion BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_solicitud_rango CHECK (id_solicitud BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_revision_rango CHECK (id_revision BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_conflicto_rango CHECK (id_conflicto BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_rol_anterior_rango CHECK (id_rol_anterior BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_historial_id_rol_nuevo_rango CHECK (id_rol_nuevo BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE sesiones (
    token_hash CHAR(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    id_usuario BIGINT NOT NULL,
    credencial_hash CHAR(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    creada_en DATETIME2(6) NOT NULL,
    ultima_actividad_en DATETIME2(6) NOT NULL,
    vence_en DATETIME2(6) NOT NULL,
    PRIMARY KEY (token_hash),
    CONSTRAINT ck_sesiones_id_usuario_rango CHECK (id_usuario BETWEEN 0 AND 9223372036854775807)
);

CREATE TABLE intentos_acceso (
    clave CHAR(64) COLLATE Latin1_General_100_BIN2 NOT NULL,
    cantidad BIGINT NOT NULL,
    vence_en DATETIME2(6) NOT NULL,
    PRIMARY KEY (clave),
    CONSTRAINT ck_intentos_acceso_cantidad_rango CHECK (cantidad BETWEEN 0 AND 4294967295)
);

CREATE TABLE autorizaciones_cuentas (
    id BIGINT IDENTITY(1,1) NOT NULL,
    tipo NVARCHAR(30) NOT NULL,
    id_usuario_objetivo BIGINT NULL,
    id_persona BIGINT NULL,
    id_rol_objetivo BIGINT NULL,
    id_permiso BIGINT NULL,
    nombre_usuario NVARCHAR(60) NULL,
    activo TINYINT NULL,
    huella_objetivo CHAR(64) NULL,
    id_autorizante BIGINT NULL,
    id_rol_autorizante BIGINT NULL,
    motivo NVARCHAR(500) NOT NULL,
    autorizada_en DATETIME2(6) NULL,
    vence_en DATETIME2(6) NOT NULL,
    id_ejecutor BIGINT NULL,
    ejecutada_en DATETIME2(6) NULL,
    id_solicitante BIGINT NULL,
    id_rol_solicitante BIGINT NULL,
    solicitada_en DATETIME2(6) NULL,
    estado NVARCHAR(30) NOT NULL DEFAULT 'legado',
    revision_doble TINYINT NOT NULL DEFAULT 0,
    id_decisor_director BIGINT NULL,
    decision_director NVARCHAR(10) NULL,
    fundamento_director NVARCHAR(500) NULL,
    decidida_director_en DATETIME2(6) NULL,
    id_decisor_subdirector BIGINT NULL,
    decision_subdirector NVARCHAR(10) NULL,
    fundamento_subdirector NVARCHAR(500) NULL,
    decidida_subdirector_en DATETIME2(6) NULL,
    PRIMARY KEY (id),
    CONSTRAINT ck_autcuenta_tipo CHECK (tipo IN (
        'crear_cuenta', 'actualizar_cuenta', 'editar_cuenta', 'activar_cuenta', 'desactivar_cuenta',
        'restablecer_clave', 'cambiar_rol', 'asignar_permiso', 'retirar_permiso')),
    CONSTRAINT ck_autcuenta_activo CHECK (activo IS NULL OR activo IN (0, 1)),
    CONSTRAINT ck_autcuenta_ejecucion CHECK (
        (id_ejecutor IS NULL AND ejecutada_en IS NULL)
        OR (id_ejecutor IS NOT NULL AND ejecutada_en IS NOT NULL AND id_ejecutor <> id_autorizante)
    ),
    CONSTRAINT ck_autcuenta_estado CHECK (estado IN ('legado', 'pendiente', 'aprobada', 'rechazada', 'desacuerdo', 'ejecutada')),
    CONSTRAINT ck_autcuenta_solicitud CHECK (estado = 'legado' OR (id_solicitante IS NOT NULL AND id_rol_solicitante IS NOT NULL AND solicitada_en IS NOT NULL)),
    CONSTRAINT ck_autcuenta_doble CHECK (revision_doble IN (0, 1)),
    CONSTRAINT ck_autcuenta_decision_d CHECK (
        (id_decisor_director IS NULL AND decision_director IS NULL AND fundamento_director IS NULL AND decidida_director_en IS NULL)
        OR (id_decisor_director IS NOT NULL AND decision_director IS NOT NULL AND decision_director IN ('aprobar', 'rechazar')
            AND fundamento_director IS NOT NULL AND decidida_director_en IS NOT NULL AND id_decisor_director <> id_solicitante)),
    CONSTRAINT ck_autcuenta_decision_sd CHECK (
        (id_decisor_subdirector IS NULL AND decision_subdirector IS NULL AND fundamento_subdirector IS NULL AND decidida_subdirector_en IS NULL)
        OR (id_decisor_subdirector IS NOT NULL AND decision_subdirector IS NOT NULL AND decision_subdirector IN ('aprobar', 'rechazar')
            AND fundamento_subdirector IS NOT NULL AND decidida_subdirector_en IS NOT NULL AND id_decisor_subdirector <> id_solicitante)),
    CONSTRAINT ck_autcuenta_aprobada CHECK (estado NOT IN ('aprobada', 'ejecutada') OR (id_autorizante IS NOT NULL AND autorizada_en IS NOT NULL)),
    CONSTRAINT ck_autcuenta_ejecutada CHECK (estado <> 'ejecutada' OR (id_ejecutor IS NOT NULL AND ejecutada_en IS NOT NULL)),
    CONSTRAINT ck_autorizaciones_cuentas_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_usuario_objetivo_rango CHECK (id_usuario_objetivo BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_rol_objetivo_rango CHECK (id_rol_objetivo BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_permiso_rango CHECK (id_permiso BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_autorizante_rango CHECK (id_autorizante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_rol_autorizante_rango CHECK (id_rol_autorizante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_ejecutor_rango CHECK (id_ejecutor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_solicitante_rango CHECK (id_solicitante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_rol_solicitante_rango CHECK (id_rol_solicitante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_decisor_director_rango CHECK (id_decisor_director BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_autorizaciones_cuentas_id_decisor_subdirector_rango CHECK (id_decisor_subdirector BETWEEN 0 AND 9223372036854775807)
);

ALTER TABLE usuarios ADD CONSTRAINT fk_usuarios_persona FOREIGN KEY (id_persona) REFERENCES personas (id);

ALTER TABLE usuarios ADD CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol) REFERENCES roles (id);

ALTER TABLE roles_permisos ADD CONSTRAINT fk_roles_permisos_rol FOREIGN KEY (id_rol) REFERENCES roles (id);

ALTER TABLE roles_permisos ADD CONSTRAINT fk_roles_permisos_permiso FOREIGN KEY (id_permiso) REFERENCES permisos (id);

ALTER TABLE estudiantes ADD CONSTRAINT fk_estudiantes_persona FOREIGN KEY (id_persona) REFERENCES personas (id);

ALTER TABLE estudiantes_apoderados ADD CONSTRAINT fk_apoderados_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_persona);

ALTER TABLE estudiantes_apoderados ADD CONSTRAINT fk_apoderados_persona FOREIGN KEY (id_apoderado) REFERENCES personas (id);

ALTER TABLE matriculas ADD CONSTRAINT fk_matriculas_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_persona);

ALTER TABLE matriculas ADD CONSTRAINT fk_matriculas_aula FOREIGN KEY (id_aula) REFERENCES aulas (id);

ALTER TABLE incidencias ADD CONSTRAINT fk_incidencias_registrador FOREIGN KEY (id_registrador) REFERENCES usuarios (id);

ALTER TABLE incidencias ADD CONSTRAINT fk_incidencias_rol FOREIGN KEY (id_rol_registrador) REFERENCES roles (id);

ALTER TABLE versiones_incidencia ADD CONSTRAINT fk_versiones_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id);

ALTER TABLE versiones_incidencia ADD CONSTRAINT fk_versiones_autor FOREIGN KEY (id_autor) REFERENCES usuarios (id);

ALTER TABLE versiones_incidencia ADD CONSTRAINT fk_versiones_tipo FOREIGN KEY (id_tipo) REFERENCES tipos_incidencia (id);

ALTER TABLE versiones_incidencia ADD CONSTRAINT fk_versiones_reportante FOREIGN KEY (id_reportante) REFERENCES personas (id);

ALTER TABLE involucrados ADD CONSTRAINT fk_involucrados_version FOREIGN KEY (id_version) REFERENCES versiones_incidencia (id);

ALTER TABLE involucrados ADD CONSTRAINT fk_involucrados_persona FOREIGN KEY (id_persona) REFERENCES personas (id);

ALTER TABLE involucrados ADD CONSTRAINT fk_involucrados_persona_matricula FOREIGN KEY (id_persona, id_matricula) REFERENCES matriculas (id_estudiante, id);

ALTER TABLE actuaciones ADD CONSTRAINT fk_actuaciones_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id);

ALTER TABLE actuaciones ADD CONSTRAINT fk_actuaciones_autor FOREIGN KEY (id_autor) REFERENCES usuarios (id);

ALTER TABLE actuaciones ADD CONSTRAINT fk_actuaciones_rol FOREIGN KEY (id_rol_autor) REFERENCES roles (id);

ALTER TABLE actuaciones ADD CONSTRAINT fk_actuaciones_responsable FOREIGN KEY (id_responsable) REFERENCES usuarios (id);

ALTER TABLE actuaciones ADD CONSTRAINT fk_actuaciones_correccion FOREIGN KEY (id_incidencia, id_actuacion_corregida) REFERENCES actuaciones (id_incidencia, id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_solicitante FOREIGN KEY (id_solicitante) REFERENCES usuarios (id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_rol_solicitante FOREIGN KEY (id_rol_solicitante) REFERENCES roles (id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_base FOREIGN KEY (id_incidencia, id_version_base) REFERENCES versiones_incidencia (id_incidencia, id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_propuesta FOREIGN KEY (id_incidencia, id_version_propuesta) REFERENCES versiones_incidencia (id_incidencia, id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_duplicada FOREIGN KEY (id_incidencia_duplicada) REFERENCES incidencias (id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_evaluador FOREIGN KEY (id_evaluador) REFERENCES usuarios (id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_decisor FOREIGN KEY (id_decisor) REFERENCES usuarios (id);

ALTER TABLE solicitudes_cambio ADD CONSTRAINT fk_solicitudes_rol_decisor FOREIGN KEY (id_rol_decisor) REFERENCES roles (id);

ALTER TABLE revisiones ADD CONSTRAINT fk_revisiones_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id);

ALTER TABLE revisiones ADD CONSTRAINT fk_revisiones_solicitud FOREIGN KEY (id_incidencia, id_solicitud) REFERENCES solicitudes_cambio (id_incidencia, id);

ALTER TABLE revisiones ADD CONSTRAINT fk_revisiones_responsable FOREIGN KEY (id_responsable) REFERENCES usuarios (id);

ALTER TABLE revisiones ADD CONSTRAINT fk_revisiones_emisor FOREIGN KEY (id_emisor_acta) REFERENCES usuarios (id);

ALTER TABLE revisiones ADD CONSTRAINT fk_revisiones_anterior FOREIGN KEY (id_incidencia, id_revision_anterior) REFERENCES revisiones (id_incidencia, id);

ALTER TABLE participantes_revision ADD CONSTRAINT fk_participantes_revision FOREIGN KEY (id_revision) REFERENCES revisiones (id);

ALTER TABLE participantes_revision ADD CONSTRAINT fk_participantes_persona FOREIGN KEY (id_persona) REFERENCES personas (id);

ALTER TABLE conflictos_interes ADD CONSTRAINT fk_conflictos_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id);

ALTER TABLE conflictos_interes ADD CONSTRAINT fk_conflictos_usuario FOREIGN KEY (id_usuario_afectado) REFERENCES usuarios (id);

ALTER TABLE conflictos_interes ADD CONSTRAINT fk_conflictos_declarante FOREIGN KEY (id_declarante) REFERENCES usuarios (id);

ALTER TABLE conflictos_interes ADD CONSTRAINT fk_conflictos_resolutor FOREIGN KEY (id_resolutor) REFERENCES usuarios (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_actor FOREIGN KEY (id_actor) REFERENCES usuarios (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_rol_actor FOREIGN KEY (id_rol_actor) REFERENCES roles (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_persona FOREIGN KEY (id_persona) REFERENCES personas (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_usuario FOREIGN KEY (id_usuario_afectado) REFERENCES usuarios (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_rol FOREIGN KEY (id_rol_afectado) REFERENCES roles (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_permiso FOREIGN KEY (id_permiso) REFERENCES permisos (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_apoderado FOREIGN KEY (id_vinculo_apoderado) REFERENCES estudiantes_apoderados (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_aula FOREIGN KEY (id_aula) REFERENCES aulas (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_matricula FOREIGN KEY (id_matricula) REFERENCES matriculas (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_tipo FOREIGN KEY (id_tipo_incidencia) REFERENCES tipos_incidencia (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_version FOREIGN KEY (id_version) REFERENCES versiones_incidencia (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_persona);

ALTER TABLE historial ADD CONSTRAINT fk_historial_actuacion FOREIGN KEY (id_actuacion) REFERENCES actuaciones (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_solicitud FOREIGN KEY (id_solicitud) REFERENCES solicitudes_cambio (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_revision FOREIGN KEY (id_revision) REFERENCES revisiones (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_conflicto FOREIGN KEY (id_conflicto) REFERENCES conflictos_interes (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_rol_anterior FOREIGN KEY (id_rol_anterior) REFERENCES roles (id);

ALTER TABLE historial ADD CONSTRAINT fk_historial_rol_nuevo FOREIGN KEY (id_rol_nuevo) REFERENCES roles (id);

ALTER TABLE incidencias
    ADD CONSTRAINT fk_incidencias_version_vigente
    FOREIGN KEY (id, id_version_vigente)
    REFERENCES versiones_incidencia (id_incidencia, id);

ALTER TABLE solicitudes_cambio
    ADD CONSTRAINT fk_solicitudes_revision_resolutiva
    FOREIGN KEY (id_incidencia, id_revision_resolutiva)
    REFERENCES revisiones (id_incidencia, id);

ALTER TABLE sesiones ADD CONSTRAINT fk_sesiones_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_usuario FOREIGN KEY (id_usuario_objetivo) REFERENCES usuarios (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_persona FOREIGN KEY (id_persona) REFERENCES personas (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_rol FOREIGN KEY (id_rol_objetivo) REFERENCES roles (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_permiso FOREIGN KEY (id_permiso) REFERENCES permisos (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_autor FOREIGN KEY (id_autorizante) REFERENCES usuarios (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_rol_autor FOREIGN KEY (id_rol_autorizante) REFERENCES roles (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_ejecutor FOREIGN KEY (id_ejecutor) REFERENCES usuarios (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_solicitante FOREIGN KEY (id_solicitante) REFERENCES usuarios (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_rol_solicitante FOREIGN KEY (id_rol_solicitante) REFERENCES roles (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_decisor_d FOREIGN KEY (id_decisor_director) REFERENCES usuarios (id);

ALTER TABLE autorizaciones_cuentas ADD CONSTRAINT fk_autcuenta_decisor_sd FOREIGN KEY (id_decisor_subdirector) REFERENCES usuarios (id);

CREATE UNIQUE INDEX uq_personas_documento ON personas (pais_documento, tipo_documento, numero_documento) WHERE pais_documento IS NOT NULL AND tipo_documento IS NOT NULL AND numero_documento IS NOT NULL;

CREATE INDEX ix_apoderados_persona_vigencia ON estudiantes_apoderados (id_apoderado, vigente_desde);

CREATE INDEX ix_incidencias_estado_prioridad_fecha ON incidencias (estado, prioridad, registrada_en);

CREATE INDEX ix_involucrados_persona_version ON involucrados (id_persona, id_version);

CREATE INDEX ix_actuaciones_incidencia_fecha ON actuaciones (id_incidencia, registrada_en);

CREATE UNIQUE INDEX uq_solicitudes_propuesta ON solicitudes_cambio (id_version_propuesta) WHERE id_version_propuesta IS NOT NULL;

CREATE INDEX ix_solicitudes_incidencia_estado ON solicitudes_cambio (id_incidencia, estado);

CREATE UNIQUE INDEX uq_revisiones_anterior ON revisiones (id_revision_anterior) WHERE id_revision_anterior IS NOT NULL;

CREATE INDEX ix_conflictos_incidencia_usuario_estado ON conflictos_interes (id_incidencia, id_usuario_afectado, estado);

CREATE INDEX ix_historial_incidencia_fecha ON historial (id_incidencia, ocurrido_en);

CREATE INDEX ix_sesiones_vencimiento ON sesiones (vence_en);

CREATE INDEX ix_intentos_vencimiento ON intentos_acceso (vence_en);

CREATE INDEX ix_fk_usuarios_persona ON usuarios (id_persona);

CREATE INDEX ix_fk_usuarios_rol ON usuarios (id_rol);

CREATE INDEX ix_fk_roles_permisos_rol ON roles_permisos (id_rol);

CREATE INDEX ix_fk_roles_permisos_permiso ON roles_permisos (id_permiso);

CREATE INDEX ix_fk_estudiantes_persona ON estudiantes (id_persona);

CREATE INDEX ix_fk_apoderados_estudiante ON estudiantes_apoderados (id_estudiante);

CREATE INDEX ix_fk_apoderados_persona ON estudiantes_apoderados (id_apoderado);

CREATE INDEX ix_fk_matriculas_estudiante ON matriculas (id_estudiante);

CREATE INDEX ix_fk_matriculas_aula ON matriculas (id_aula);

CREATE INDEX ix_fk_incidencias_registrador ON incidencias (id_registrador);

CREATE INDEX ix_fk_incidencias_rol ON incidencias (id_rol_registrador);

CREATE INDEX ix_fk_versiones_incidencia ON versiones_incidencia (id_incidencia);

CREATE INDEX ix_fk_versiones_autor ON versiones_incidencia (id_autor);

CREATE INDEX ix_fk_versiones_tipo ON versiones_incidencia (id_tipo);

CREATE INDEX ix_fk_versiones_reportante ON versiones_incidencia (id_reportante);

CREATE INDEX ix_fk_involucrados_version ON involucrados (id_version);

CREATE INDEX ix_fk_involucrados_persona ON involucrados (id_persona);

CREATE INDEX ix_fk_involucrados_persona_matricula ON involucrados (id_persona, id_matricula);

CREATE INDEX ix_fk_actuaciones_incidencia ON actuaciones (id_incidencia);

CREATE INDEX ix_fk_actuaciones_autor ON actuaciones (id_autor);

CREATE INDEX ix_fk_actuaciones_rol ON actuaciones (id_rol_autor);

CREATE INDEX ix_fk_actuaciones_responsable ON actuaciones (id_responsable);

CREATE INDEX ix_fk_actuaciones_correccion ON actuaciones (id_incidencia, id_actuacion_corregida);

CREATE INDEX ix_fk_solicitudes_incidencia ON solicitudes_cambio (id_incidencia);

CREATE INDEX ix_fk_solicitudes_solicitante ON solicitudes_cambio (id_solicitante);

CREATE INDEX ix_fk_solicitudes_rol_solicitante ON solicitudes_cambio (id_rol_solicitante);

CREATE INDEX ix_fk_solicitudes_base ON solicitudes_cambio (id_incidencia, id_version_base);

CREATE INDEX ix_fk_solicitudes_propuesta ON solicitudes_cambio (id_incidencia, id_version_propuesta);

CREATE INDEX ix_fk_solicitudes_duplicada ON solicitudes_cambio (id_incidencia_duplicada);

CREATE INDEX ix_fk_solicitudes_evaluador ON solicitudes_cambio (id_evaluador);

CREATE INDEX ix_fk_solicitudes_decisor ON solicitudes_cambio (id_decisor);

CREATE INDEX ix_fk_solicitudes_rol_decisor ON solicitudes_cambio (id_rol_decisor);

CREATE INDEX ix_fk_revisiones_incidencia ON revisiones (id_incidencia);

CREATE INDEX ix_fk_revisiones_solicitud ON revisiones (id_incidencia, id_solicitud);

CREATE INDEX ix_fk_revisiones_responsable ON revisiones (id_responsable);

CREATE INDEX ix_fk_revisiones_emisor ON revisiones (id_emisor_acta);

CREATE INDEX ix_fk_revisiones_anterior ON revisiones (id_incidencia, id_revision_anterior);

CREATE INDEX ix_fk_participantes_revision ON participantes_revision (id_revision);

CREATE INDEX ix_fk_participantes_persona ON participantes_revision (id_persona);

CREATE INDEX ix_fk_conflictos_incidencia ON conflictos_interes (id_incidencia);

CREATE INDEX ix_fk_conflictos_usuario ON conflictos_interes (id_usuario_afectado);

CREATE INDEX ix_fk_conflictos_declarante ON conflictos_interes (id_declarante);

CREATE INDEX ix_fk_conflictos_resolutor ON conflictos_interes (id_resolutor);

CREATE INDEX ix_fk_historial_actor ON historial (id_actor);

CREATE INDEX ix_fk_historial_rol_actor ON historial (id_rol_actor);

CREATE INDEX ix_fk_historial_incidencia ON historial (id_incidencia);

CREATE INDEX ix_fk_historial_persona ON historial (id_persona);

CREATE INDEX ix_fk_historial_usuario ON historial (id_usuario_afectado);

CREATE INDEX ix_fk_historial_rol ON historial (id_rol_afectado);

CREATE INDEX ix_fk_historial_permiso ON historial (id_permiso);

CREATE INDEX ix_fk_historial_apoderado ON historial (id_vinculo_apoderado);

CREATE INDEX ix_fk_historial_aula ON historial (id_aula);

CREATE INDEX ix_fk_historial_matricula ON historial (id_matricula);

CREATE INDEX ix_fk_historial_tipo ON historial (id_tipo_incidencia);

CREATE INDEX ix_fk_historial_version ON historial (id_version);

CREATE INDEX ix_fk_historial_estudiante ON historial (id_estudiante);

CREATE INDEX ix_fk_historial_actuacion ON historial (id_actuacion);

CREATE INDEX ix_fk_historial_solicitud ON historial (id_solicitud);

CREATE INDEX ix_fk_historial_revision ON historial (id_revision);

CREATE INDEX ix_fk_historial_conflicto ON historial (id_conflicto);

CREATE INDEX ix_fk_historial_rol_anterior ON historial (id_rol_anterior);

CREATE INDEX ix_fk_historial_rol_nuevo ON historial (id_rol_nuevo);

CREATE INDEX ix_fk_sesiones_usuario ON sesiones (id_usuario);

CREATE INDEX ix_fk_autcuenta_usuario ON autorizaciones_cuentas (id_usuario_objetivo);

CREATE INDEX ix_fk_autcuenta_persona ON autorizaciones_cuentas (id_persona);

CREATE INDEX ix_fk_autcuenta_rol ON autorizaciones_cuentas (id_rol_objetivo);

CREATE INDEX ix_fk_autcuenta_permiso ON autorizaciones_cuentas (id_permiso);

CREATE INDEX ix_fk_autcuenta_autor ON autorizaciones_cuentas (id_autorizante);

CREATE INDEX ix_fk_autcuenta_rol_autor ON autorizaciones_cuentas (id_rol_autorizante);

CREATE INDEX ix_fk_autcuenta_ejecutor ON autorizaciones_cuentas (id_ejecutor);

CREATE INDEX ix_fk_autcuenta_solicitante ON autorizaciones_cuentas (id_solicitante);

CREATE INDEX ix_fk_autcuenta_rol_solicitante ON autorizaciones_cuentas (id_rol_solicitante);

CREATE INDEX ix_fk_autcuenta_decisor_d ON autorizaciones_cuentas (id_decisor_director);

CREATE INDEX ix_fk_autcuenta_decisor_sd ON autorizaciones_cuentas (id_decisor_subdirector);

-- FIN_ESTRUCTURA

-- INICIO_VISTA_ESTUDIANTES
EXEC(N'CREATE VIEW dbo.v_estudiantes AS
SELECT e.id_persona, e.codigo_estudiante, p.nombres, p.apellidos,
       p.tipo_documento, p.numero_documento, p.pais_documento,
       e.fecha_nacimiento, e.activo
FROM dbo.estudiantes e
JOIN dbo.personas p ON p.id = e.id_persona;');
-- FIN_VISTA_ESTUDIANTES

-- Catálogos y permisos iniciales, con los límites aplicados también por el servidor.
INSERT INTO roles (codigo, nombre) VALUES
    (N'director', N'Director'),
    (N'subdirector', N'Subdirector'),
    (N'coordinador_tutoria', N'Coordinador de Tutoría'),
    (N'docente', N'Docente'),
    (N'auxiliar', N'Auxiliar'),
    (N'administrador', N'Administrador');
INSERT INTO permisos (codigo, descripcion) VALUES
    (N'sesion.consultar', N'Acción institucional: sesion.consultar'),
    (N'cuentas.consultar', N'Acción institucional: cuentas.consultar'),
    (N'cuentas.administrar', N'Acción institucional: cuentas.administrar'),
    (N'cuentas.autorizar', N'Acción institucional: cuentas.autorizar'),
    (N'cuentas.solicitar', N'Acción institucional: cuentas.solicitar'),
    (N'cuentas.ejecutar', N'Acción institucional: cuentas.ejecutar'),
    (N'incidencias.registrar', N'Acción institucional: incidencias.registrar'),
    (N'incidencias.consultar', N'Acción institucional: incidencias.consultar'),
    (N'incidencias.seguimiento', N'Acción institucional: incidencias.seguimiento'),
    (N'incidencias.solicitar', N'Acción institucional: incidencias.solicitar'),
    (N'incidencias.resolver', N'Acción institucional: incidencias.resolver'),
    (N'incidencias.cerrar', N'Acción institucional: incidencias.cerrar'),
    (N'estudiantes.crear', N'Acción institucional: estudiantes.crear'),
    (N'incidencias.exportar', N'Acción institucional: incidencias.exportar'),
    (N'incidencias.restringidas', N'Acción institucional: incidencias.restringidas');
INSERT INTO roles_permisos (id_rol, id_permiso)
SELECT r.id, p.id FROM (VALUES
    (N'director', N'sesion.consultar'),
    (N'subdirector', N'sesion.consultar'),
    (N'coordinador_tutoria', N'sesion.consultar'),
    (N'docente', N'sesion.consultar'),
    (N'auxiliar', N'sesion.consultar'),
    (N'administrador', N'sesion.consultar'),
    (N'director', N'cuentas.consultar'),
    (N'subdirector', N'cuentas.consultar'),
    (N'administrador', N'cuentas.consultar'),
    (N'administrador', N'cuentas.administrar'),
    (N'director', N'cuentas.autorizar'),
    (N'subdirector', N'cuentas.autorizar'),
    (N'administrador', N'cuentas.solicitar'),
    (N'administrador', N'cuentas.ejecutar'),
    (N'director', N'incidencias.registrar'),
    (N'subdirector', N'incidencias.registrar'),
    (N'coordinador_tutoria', N'incidencias.registrar'),
    (N'docente', N'incidencias.registrar'),
    (N'auxiliar', N'incidencias.registrar'),
    (N'director', N'incidencias.consultar'),
    (N'subdirector', N'incidencias.consultar'),
    (N'coordinador_tutoria', N'incidencias.consultar'),
    (N'docente', N'incidencias.consultar'),
    (N'auxiliar', N'incidencias.consultar'),
    (N'director', N'incidencias.seguimiento'),
    (N'subdirector', N'incidencias.seguimiento'),
    (N'coordinador_tutoria', N'incidencias.seguimiento'),
    (N'docente', N'incidencias.seguimiento'),
    (N'auxiliar', N'incidencias.seguimiento'),
    (N'director', N'incidencias.solicitar'),
    (N'subdirector', N'incidencias.solicitar'),
    (N'coordinador_tutoria', N'incidencias.solicitar'),
    (N'docente', N'incidencias.solicitar'),
    (N'auxiliar', N'incidencias.solicitar'),
    (N'director', N'incidencias.resolver'),
    (N'subdirector', N'incidencias.resolver'),
    (N'director', N'incidencias.cerrar'),
    (N'subdirector', N'incidencias.cerrar'),
    (N'coordinador_tutoria', N'incidencias.cerrar'),
    (N'director', N'estudiantes.crear'),
    (N'subdirector', N'estudiantes.crear'),
    (N'coordinador_tutoria', N'estudiantes.crear'),
    (N'director', N'incidencias.exportar'),
    (N'subdirector', N'incidencias.exportar'),
    (N'coordinador_tutoria', N'incidencias.exportar'),
    (N'docente', N'incidencias.exportar'),
    (N'auxiliar', N'incidencias.exportar'),
    (N'director', N'incidencias.restringidas'),
    (N'subdirector', N'incidencias.restringidas')
) AS autorizados(rol, permiso)
JOIN roles r ON r.codigo = autorizados.rol
JOIN permisos p ON p.codigo = autorizados.permiso;

INSERT INTO tipos_incidencia (categoria, nombre, minimo_estudiantes, activo)
SELECT categoria, nombre, minimo, 1 FROM (VALUES
    (N'convivencia', N'Desacuerdo durante una actividad grupal', 1),
    (N'disciplina', N'Incumplimiento de acuerdos durante una actividad escolar', 1),
    (N'salud', N'Malestar durante la jornada', 1),
    (N'seguridad', N'Riesgo en un espacio del colegio', 0),
    (N'bienes', N'Daño o pérdida de material escolar', 1),
    (N'proteccion_estudiantil', N'Solicitud de apoyo reservado', 1)
) AS tipos(categoria, nombre, minimo);

-- Personal ficticio de la exposición. No se almacenan claves predeterminadas.
-- INICIO_PERSONAL
DECLARE @personal TABLE (usuario NVARCHAR(60), nombres NVARCHAR(100), apellidos NVARCHAR(150), rol NVARCHAR(30));
INSERT INTO @personal VALUES
    (N'rsalazar', N'Ricardo Alberto', N'Salazar Mendoza', N'director'),
    (N'mhuaman', N'María Elena', N'Huamán Rojas', N'subdirector'),
    (N'jparedes', N'José Luis', N'Paredes Díaz', N'coordinador_tutoria'),
    (N'lramos', N'Lucía Patricia', N'Ramos Vega', N'docente'),
    (N'ctorres', N'Carlos Enrique', N'Torres Castillo', N'auxiliar'),
    (N'hugodp19', N'Hugo', N'Vargas', N'administrador'),
    (N'rvega', N'Roberto Andrés', N'Vega López', N'docente');
-- FIN_PERSONAL
INSERT INTO personas (codigo_interno, nombres, apellidos, es_personal, activo)
SELECT N'CV-' + usuario, nombres, apellidos, 1, 1 FROM @personal;
INSERT INTO usuarios (id_persona, id_rol, nombre_usuario, contrasena_hash, activo, creado_en)
SELECT p.id, r.id, inicial.usuario, N'PENDIENTE_INICIALIZACION_SALON', 0, SYSUTCDATETIME()
FROM @personal inicial
JOIN personas p ON p.codigo_interno = N'CV-' + inicial.usuario
JOIN roles r ON r.codigo = inicial.rol;

-- Primaria 1–6 y secundaria 1–5, secciones A/B/C, tres alumnos por aula.
DECLARE @anio INT = 2026;
INSERT INTO aulas (anio_lectivo, nivel, grado, seccion, activo)
SELECT @anio, n.nivel, g.grado, s.seccion, 1
FROM (VALUES (N'primaria', 6), (N'secundaria', 5)) n(nivel, maximo)
CROSS JOIN (VALUES (1), (2), (3), (4), (5), (6)) g(grado)
CROSS JOIN (VALUES (N'A'), (N'B'), (N'C')) s(seccion)
WHERE g.grado <= n.maximo;
-- INICIO_ALUMNOS
DECLARE @alumnos TABLE (codigo NVARCHAR(30), nombres NVARCHAR(100), apellidos NVARCHAR(150), nivel NVARCHAR(20), grado TINYINT, seccion NVARCHAR(20), dni CHAR(8));
INSERT INTO @alumnos VALUES
    (N'EST-2026-00001', N'Diego Andrés', N'Quispe Soto', N'primaria', 1, N'A', N'90000001'),
    (N'EST-2026-00002', N'Mateo José', N'Torres Navarro', N'primaria', 1, N'A', N'90000002'),
    (N'EST-2026-00003', N'Lucas Alonso', N'Vargas Flores', N'primaria', 1, N'A', N'90000003'),
    (N'EST-2026-00004', N'Adrián Matías', N'Cárdenas Salazar', N'primaria', 1, N'B', N'90000004'),
    (N'EST-2026-00005', N'Nicolás Andrés', N'Chávez Castillo', N'primaria', 1, N'B', N'90000005'),
    (N'EST-2026-00006', N'Joaquín Renato', N'Mendoza Medina', N'primaria', 1, N'B', N'90000006'),
    (N'EST-2026-00007', N'Samuel Elías', N'Rojas López', N'primaria', 1, N'C', N'90000007'),
    (N'EST-2026-00008', N'Leonardo Jesús', N'Soto Ramos', N'primaria', 1, N'C', N'90000008'),
    (N'EST-2026-00009', N'Thiago Gabriel', N'Navarro Díaz', N'primaria', 1, N'C', N'90000009'),
    (N'EST-2026-00010', N'Pablo Enrique', N'Flores Huamán', N'primaria', 2, N'A', N'90000010'),
    (N'EST-2026-00011', N'Denilson Javier', N'Salazar Paredes', N'primaria', 2, N'A', N'90000011'),
    (N'EST-2026-00012', N'Bruno Miguel', N'Castillo Vega', N'primaria', 2, N'A', N'90000012'),
    (N'EST-2026-00013', N'Santiago Daniel', N'Medina Trillo', N'primaria', 2, N'B', N'90000013'),
    (N'EST-2026-00014', N'Sebastián Luis', N'López Barzola', N'primaria', 2, N'B', N'90000014'),
    (N'EST-2026-00015', N'Alejandro Raúl', N'Ramos García', N'primaria', 2, N'B', N'90000015'),
    (N'EST-2026-00016', N'Emiliano André', N'Díaz Gutiérrez', N'primaria', 2, N'C', N'90000016'),
    (N'EST-2026-00017', N'Tomás Emilio', N'Huamán Reyes', N'primaria', 2, N'C', N'90000017'),
    (N'EST-2026-00018', N'Daniel Santiago', N'Paredes Morales', N'primaria', 2, N'C', N'90000018'),
    (N'EST-2026-00019', N'Rafael Eduardo', N'Vega Aguilar', N'primaria', 3, N'A', N'90000019'),
    (N'EST-2026-00020', N'Benjamín Martín', N'Trillo Romero', N'primaria', 3, N'A', N'90000020'),
    (N'EST-2026-00021', N'Esteban Sebastián', N'Barzola Cruz', N'primaria', 3, N'A', N'90000021'),
    (N'EST-2026-00022', N'Ignacio Manuel', N'García Sánchez', N'primaria', 3, N'B', N'90000022'),
    (N'EST-2026-00023', N'Felipe Antonio', N'Gutiérrez Herrera', N'primaria', 3, N'B', N'90000023'),
    (N'EST-2026-00024', N'Franco Alejandro', N'Reyes Espinoza', N'primaria', 3, N'B', N'90000024'),
    (N'EST-2026-00025', N'Óscar Joaquín', N'Morales Carrillo', N'primaria', 3, N'C', N'90000025'),
    (N'EST-2026-00026', N'Ángel Rodrigo', N'Aguilar Valdez', N'primaria', 3, N'C', N'90000026'),
    (N'EST-2026-00027', N'Iván Emmanuel', N'Romero Quispe', N'primaria', 3, N'C', N'90000027'),
    (N'EST-2026-00028', N'Alonso Josué', N'Cruz Torres', N'primaria', 4, N'A', N'90000028'),
    (N'EST-2026-00029', N'José Carlos', N'Sánchez Vargas', N'primaria', 4, N'A', N'90000029'),
    (N'EST-2026-00030', N'Luis Felipe', N'Herrera Cárdenas', N'primaria', 4, N'A', N'90000030'),
    (N'EST-2026-00031', N'Carlos Alberto', N'Espinoza Chávez', N'primaria', 4, N'B', N'90000031'),
    (N'EST-2026-00032', N'Juan Pablo', N'Carrillo Mendoza', N'primaria', 4, N'B', N'90000032'),
    (N'EST-2026-00033', N'Pedro Jesús', N'Valdez Rojas', N'primaria', 4, N'B', N'90000033'),
    (N'EST-2026-00034', N'Diego Gabriel', N'Quispe Huamán', N'primaria', 4, N'C', N'90000034'),
    (N'EST-2026-00035', N'Mateo Alejandro', N'Torres Paredes', N'primaria', 4, N'C', N'90000035'),
    (N'EST-2026-00036', N'Lucas Emiliano', N'Vargas Vega', N'primaria', 4, N'C', N'90000036'),
    (N'EST-2026-00037', N'Adrián Isaac', N'Cárdenas Trillo', N'primaria', 5, N'A', N'90000037'),
    (N'EST-2026-00038', N'Nicolás Esteban', N'Chávez Barzola', N'primaria', 5, N'A', N'90000038'),
    (N'EST-2026-00039', N'Joaquín Mauricio', N'Mendoza García', N'primaria', 5, N'A', N'90000039'),
    (N'EST-2026-00040', N'Samuel Adrián', N'Rojas Gutiérrez', N'primaria', 5, N'B', N'90000040'),
    (N'EST-2026-00041', N'Leonardo Andrés', N'Soto Reyes', N'primaria', 5, N'B', N'90000041'),
    (N'EST-2026-00042', N'Thiago Leonel', N'Navarro Morales', N'primaria', 5, N'B', N'90000042'),
    (N'EST-2026-00043', N'Pablo César', N'Flores Aguilar', N'primaria', 5, N'C', N'90000043'),
    (N'EST-2026-00044', N'Denilson Joel', N'Salazar Romero', N'primaria', 5, N'C', N'90000044'),
    (N'EST-2026-00045', N'Bruno Antonio', N'Castillo Cruz', N'primaria', 5, N'C', N'90000045'),
    (N'EST-2026-00046', N'Santiago Gael', N'Medina Sánchez', N'primaria', 6, N'A', N'90000046'),
    (N'EST-2026-00047', N'Sebastián Nicolás', N'López Herrera', N'primaria', 6, N'A', N'90000047'),
    (N'EST-2026-00048', N'Alejandro Rafael', N'Ramos Espinoza', N'primaria', 6, N'A', N'90000048'),
    (N'EST-2026-00049', N'Emiliano Arturo', N'Díaz Carrillo', N'primaria', 6, N'B', N'90000049'),
    (N'EST-2026-00050', N'Tomás Andrés', N'Huamán Valdez', N'primaria', 6, N'B', N'90000050'),
    (N'EST-2026-00051', N'Daniel Salvador', N'Paredes Quispe', N'primaria', 6, N'B', N'90000051'),
    (N'EST-2026-00052', N'Rafael Luis', N'Vega Torres', N'primaria', 6, N'C', N'90000052'),
    (N'EST-2026-00053', N'Benjamín Ignacio', N'Trillo Vargas', N'primaria', 6, N'C', N'90000053'),
    (N'EST-2026-00054', N'Esteban Luciano', N'Barzola Cárdenas', N'primaria', 6, N'C', N'90000054'),
    (N'EST-2026-00055', N'Ignacio Jesús', N'García Chávez', N'secundaria', 1, N'A', N'90000055'),
    (N'EST-2026-00056', N'Felipe Eduardo', N'Gutiérrez Mendoza', N'secundaria', 1, N'A', N'90000056'),
    (N'EST-2026-00057', N'Franco Javier', N'Reyes Rojas', N'secundaria', 1, N'A', N'90000057'),
    (N'EST-2026-00058', N'Óscar David', N'Morales Soto', N'secundaria', 1, N'B', N'90000058'),
    (N'EST-2026-00059', N'Ángel Sebastián', N'Aguilar Navarro', N'secundaria', 1, N'B', N'90000059'),
    (N'EST-2026-00060', N'Iván Ángel', N'Romero Flores', N'secundaria', 1, N'B', N'90000060'),
    (N'EST-2026-00061', N'Alonso Mateo', N'Cruz Salazar', N'secundaria', 1, N'C', N'90000061'),
    (N'EST-2026-00062', N'José Miguel', N'Sánchez Castillo', N'secundaria', 1, N'C', N'90000062'),
    (N'EST-2026-00063', N'Luis Fernando', N'Herrera Medina', N'secundaria', 1, N'C', N'90000063'),
    (N'EST-2026-00064', N'Carlos Enrique', N'Espinoza López', N'secundaria', 2, N'A', N'90000064'),
    (N'EST-2026-00065', N'Juan Diego', N'Carrillo Ramos', N'secundaria', 2, N'A', N'90000065'),
    (N'EST-2026-00066', N'Pedro Martín', N'Valdez Díaz', N'secundaria', 2, N'A', N'90000066'),
    (N'EST-2026-00067', N'Diego Renzo', N'Quispe Aguilar', N'secundaria', 2, N'B', N'90000067'),
    (N'EST-2026-00068', N'Mateo Rafael', N'Torres Romero', N'secundaria', 2, N'B', N'90000068'),
    (N'EST-2026-00069', N'Lucas Sebastián', N'Vargas Cruz', N'secundaria', 2, N'B', N'90000069'),
    (N'EST-2026-00070', N'Adrián José', N'Cárdenas Sánchez', N'secundaria', 2, N'C', N'90000070'),
    (N'EST-2026-00071', N'Nicolás Alonso', N'Chávez Herrera', N'secundaria', 2, N'C', N'90000071'),
    (N'EST-2026-00072', N'Joaquín Gabriel', N'Mendoza Espinoza', N'secundaria', 2, N'C', N'90000072'),
    (N'EST-2026-00073', N'Samuel Mateo', N'Rojas Carrillo', N'secundaria', 3, N'A', N'90000073'),
    (N'EST-2026-00074', N'Leonardo Fabián', N'Soto Valdez', N'secundaria', 3, N'A', N'90000074'),
    (N'EST-2026-00075', N'Thiago Benjamín', N'Navarro Quispe', N'secundaria', 3, N'A', N'90000075'),
    (N'EST-2026-00076', N'Pablo Andrés', N'Flores Torres', N'secundaria', 3, N'B', N'90000076'),
    (N'EST-2026-00077', N'Denilson André', N'Salazar Vargas', N'secundaria', 3, N'B', N'90000077'),
    (N'EST-2026-00078', N'Bruno Joaquín', N'Castillo Cárdenas', N'secundaria', 3, N'B', N'90000078'),
    (N'EST-2026-00079', N'Santiago David', N'Medina Chávez', N'secundaria', 3, N'C', N'90000079'),
    (N'EST-2026-00080', N'Sebastián Elías', N'López Mendoza', N'secundaria', 3, N'C', N'90000080'),
    (N'EST-2026-00081', N'Alejandro Diego', N'Ramos Rojas', N'secundaria', 3, N'C', N'90000081'),
    (N'EST-2026-00082', N'Emiliano Luis', N'Díaz Soto', N'secundaria', 4, N'A', N'90000082'),
    (N'EST-2026-00083', N'Tomás Eduardo', N'Huamán Navarro', N'secundaria', 4, N'A', N'90000083'),
    (N'EST-2026-00084', N'Daniel Alejandro', N'Paredes Flores', N'secundaria', 4, N'A', N'90000084'),
    (N'EST-2026-00085', N'Rafael Jesús', N'Vega Salazar', N'secundaria', 4, N'B', N'90000085'),
    (N'EST-2026-00086', N'Benjamín Daniel', N'Trillo Castillo', N'secundaria', 4, N'B', N'90000086'),
    (N'EST-2026-00087', N'Esteban Gabriel', N'Barzola Medina', N'secundaria', 4, N'B', N'90000087'),
    (N'EST-2026-00088', N'Ignacio Emilio', N'García López', N'secundaria', 4, N'C', N'90000088'),
    (N'EST-2026-00089', N'Felipe Arturo', N'Gutiérrez Ramos', N'secundaria', 4, N'C', N'90000089'),
    (N'EST-2026-00090', N'Franco Javier', N'Reyes Díaz', N'secundaria', 4, N'C', N'90000090'),
    (N'EST-2026-00091', N'Óscar Julián', N'Morales Huamán', N'secundaria', 5, N'A', N'90000091'),
    (N'EST-2026-00092', N'Ángel Matías', N'Aguilar Paredes', N'secundaria', 5, N'A', N'90000092'),
    (N'EST-2026-00093', N'Iván Manuel', N'Romero Vega', N'secundaria', 5, N'A', N'90000093'),
    (N'EST-2026-00094', N'Alonso Ricardo', N'Cruz Trillo', N'secundaria', 5, N'B', N'90000094'),
    (N'EST-2026-00095', N'José Antonio', N'Sánchez Barzola', N'secundaria', 5, N'B', N'90000095'),
    (N'EST-2026-00096', N'Luis Ángel', N'Herrera García', N'secundaria', 5, N'B', N'90000096'),
    (N'EST-2026-00097', N'Carlos Eduardo', N'Espinoza Gutiérrez', N'secundaria', 5, N'C', N'90000097'),
    (N'EST-2026-00098', N'Juan Francisco', N'Carrillo Reyes', N'secundaria', 5, N'C', N'90000098'),
    (N'EST-2026-00099', N'Pedro Luis', N'Valdez Morales', N'secundaria', 5, N'C', N'90000099');
-- FIN_ALUMNOS
-- DNI inventados para la demostración; no son documentos verificados ni un rango reservado.
INSERT INTO personas (codigo_interno, nombres, apellidos, es_personal, activo, tipo_documento, numero_documento, pais_documento)
SELECT codigo, nombres, apellidos, 0, 1, N'DNI', dni, 'PE' FROM @alumnos;
INSERT INTO estudiantes (id_persona, codigo_estudiante, activo)
SELECT p.id, a.codigo, 1 FROM @alumnos a JOIN personas p ON p.codigo_interno = a.codigo;
INSERT INTO matriculas (id_estudiante, id_aula, fecha_inicio)
SELECT p.id, aula.id, DATEFROMPARTS(@anio, 3, 2)
FROM @alumnos a JOIN personas p ON p.codigo_interno = a.codigo
JOIN aulas aula ON aula.nivel = a.nivel AND aula.grado = a.grado AND aula.seccion = a.seccion AND aula.anio_lectivo = @anio;

-- INICIO_APODERADOS
-- Identidades inventadas; se omiten documentos y contactos para evitar datos reales.
INSERT INTO personas (codigo_interno, nombres, apellidos, es_personal, activo)
SELECT REPLACE(a.codigo, N'EST-', N'APO-'),
    CASE (CONVERT(INT, RIGHT(a.codigo, 5)) - 1) % 11
        WHEN 0 THEN N'Jorge Luis' WHEN 1 THEN N'Miguel Ángel' WHEN 2 THEN N'Luis Alberto'
        WHEN 3 THEN N'César Augusto' WHEN 4 THEN N'Víctor Manuel' WHEN 5 THEN N'Julio César'
        WHEN 6 THEN N'Óscar Eduardo' WHEN 7 THEN N'Edgar Raúl' WHEN 8 THEN N'Fernando José'
        WHEN 9 THEN N'Rubén Darío' ELSE N'Manuel Antonio' END,
    LEFT(a.apellidos, CHARINDEX(N' ', a.apellidos) - 1) + N' ' +
    CASE (CONVERT(INT, RIGHT(a.codigo, 5)) - 1) / 11
        WHEN 0 THEN N'Palomino' WHEN 1 THEN N'Gutiérrez' WHEN 2 THEN N'Carrasco'
        WHEN 3 THEN N'Villanueva' WHEN 4 THEN N'Benavides' WHEN 5 THEN N'Salcedo'
        WHEN 6 THEN N'Zambrano' WHEN 7 THEN N'Escobar' ELSE N'León' END, 0, 1
FROM @alumnos a;
INSERT INTO estudiantes_apoderados (id_estudiante, id_apoderado, vinculo, es_principal, vigente_desde)
SELECT estudiante.id, apoderado.id, N'padre', 1, m.fecha_inicio
FROM @alumnos a JOIN personas estudiante ON estudiante.codigo_interno = a.codigo
JOIN personas apoderado ON apoderado.codigo_interno = REPLACE(a.codigo, N'EST-', N'APO-')
JOIN matriculas m ON m.id_estudiante = estudiante.id;
-- FIN_APODERADOS

-- INICIO_CASOS
-- Casos de práctica: seis categorías, tres borradores, seguimiento y cierre.
DECLARE @casos TABLE (numero INT PRIMARY KEY, usuario NVARCHAR(60), categoria NVARCHAR(30), estado NVARCHAR(20), prioridad NVARCHAR(10), lugar NVARCHAR(255), alumno NVARCHAR(30), titulo NVARCHAR(200), descripcion NVARCHAR(MAX));
INSERT INTO @casos VALUES
    (1, N'lramos', N'convivencia', N'confirmada', N'normal', N'Patio del colegio', N'EST-2026-00001', N'Turnos en la losa deportiva', N'Durante el recreo, dos compañeros querían iniciar el siguiente partido. La docente escuchó a ambos y les pidió revisar el orden anotado por los delegados.'),
    (2, N'ctorres', N'disciplina', N'confirmada', N'baja', N'Aula', N'EST-2026-00013', N'Conversaciones durante la lectura', N'Mientras un compañero leía una leyenda de Cañete, un alumno interrumpió varias veces para contar el final. El auxiliar le propuso anotar sus comentarios para compartirlos después.'),
    (3, N'mhuaman', N'salud', N'confirmada', N'alta', N'Aula', N'EST-2026-00025', N'Mareo al volver del recreo', N'Al regresar al aula, un estudiante dijo que se sentía mareado. La subdirectora lo acompañó a un lugar tranquilo y coordinó con su familia la atención.'),
    (4, N'jparedes', N'seguridad', N'en_seguimiento', N'alta', N'Patio del colegio', N'EST-2026-00028', N'Agua junto al lavadero del patio', N'Al terminar el recreo, el personal de turno encontró un charco en el paso hacia las aulas de primaria. Desvió el tránsito y avisó al encargado de mantenimiento.'),
    (5, N'rvega', N'bienes', N'confirmada', N'normal', N'Biblioteca', N'EST-2026-00058', N'Cuaderno de Ciencia y Tecnología extraviado', N'Un alumno volvió a la biblioteca por su cuaderno de campo sobre los cultivos del valle. El docente revisó con él la mesa de consulta y preguntó en recepción.'),
    (6, N'rsalazar', N'proteccion_estudiantil', N'confirmada', N'urgente', N'Dirección', N'EST-2026-00070', N'Solicitud de orientación individual', N'Un estudiante pidió conversar a solas con el director al terminar la formación. El director lo atendió en privado y coordinó una entrevista con el responsable de tutoría.'),
    (7, N'lramos', N'disciplina', N'borrador', N'normal', N'Aula', N'EST-2026-00037', N'Salida del aula durante la clase de Arte', N'Un alumno salió a buscar cartulina mientras su equipo preparaba un mural. La docente conversará con él para precisar si avisó antes de salir.'),
    (8, N'ctorres', N'seguridad', N'borrador', N'alta', N'Pasillo', N'EST-2026-00049', N'Cajas frente a la escalera', N'Al pasar por el pabellón de primaria, el auxiliar encontró dos cajas de libros en el pasillo. Indicó otra ruta al grupo y solicitó el traslado de las cajas.'),
    (9, N'rvega', N'bienes', N'borrador', N'baja', N'Aula', N'EST-2026-00079', N'Falta una regla del juego de geometría', N'Al recoger los materiales, un estudiante notó que faltaba una regla de su estuche. El docente consultará al grupo que utilizó las mismas mesas en la hora anterior.'),
    (10, N'jparedes', N'convivencia', N'en_seguimiento', N'normal', N'Aula', N'EST-2026-00082', N'Reparto de tareas para la feria escolar', N'Dos integrantes del equipo querían exponer la maqueta del río Cañete y ninguno había preparado la ficha de materiales. El tutor reunió al grupo para redistribuir las tareas.'),
    (11, N'mhuaman', N'seguridad', N'cerrada', N'baja', N'Patio del colegio', N'EST-2026-00094', N'Bancas en el acceso al patio', N'Después de la formación quedaron dos bancas en la entrada del patio. La subdirectora pidió al personal de apoyo que las devolviera al salón de usos múltiples.'),
    (12, N'rsalazar', N'disciplina', N'confirmada', N'normal', N'Aula', N'EST-2026-00052', N'Uso del turno de palabra en el debate', N'Durante el debate sobre el cuidado de los canales de riego, un estudiante respondió antes de que terminara su compañero. El director escuchó a los alumnos y recordó la función del moderador.');
DECLARE @numero INT = 1, @incidencia BIGINT, @version BIGINT;
DECLARE @fecha DATETIME2(6);
DECLARE @fechas TABLE (numero INT PRIMARY KEY, ocurrida DATETIME2(6));
INSERT INTO @fechas VALUES
    (1, '2026-11-16T15:30:00'), (2, '2026-11-16T14:10:00'),
    (3, '2026-11-17T16:00:00'), (4, '2026-11-18T15:15:00'),
    (5, '2026-11-19T16:20:00'), (6, '2026-11-20T14:00:00'),
    (7, '2026-11-23T14:30:00'), (8, '2026-11-24T15:10:00'),
    (9, '2026-11-25T17:00:00'), (10, '2026-11-26T14:45:00'),
    (11, '2026-11-27T13:20:00'), (12, '2026-11-27T16:10:00');
WHILE @numero <= 12
BEGIN
    SELECT @fecha = ocurrida FROM @fechas WHERE numero = @numero;
    INSERT INTO incidencias (id_registrador, id_rol_registrador, nombre_registrador, registrada_en, estado, prioridad, confidencialidad)
    SELECT u.id, u.id_rol, CONCAT(p.nombres, N' ', p.apellidos), @fecha, N'borrador', c.prioridad,
        CASE WHEN c.categoria IN (N'salud', N'proteccion_estudiantil') THEN N'restringida' ELSE N'interna' END
    FROM @casos c JOIN usuarios u ON u.nombre_usuario = c.usuario JOIN personas p ON p.id = u.id_persona
    WHERE c.numero = @numero;
    SET @incidencia = SCOPE_IDENTITY();
    INSERT INTO versiones_incidencia (id_incidencia, numero_version, estado_version, id_autor, creada_en, id_tipo, titulo, descripcion,
        ocurrida_en, lugar, id_reportante, condicion_reportante, nombre_reportante, gravedad_disciplinaria, ambito_convivencia,
        requiere_mediacion, sintomas_observados, requiere_atencion_inmediata, riesgo_identificado, riesgo_persistente, descripcion_dano,
        riesgo_inmediato, requiere_derivacion)
    SELECT @incidencia, 1, CASE WHEN c.estado = N'borrador' THEN N'borrador' ELSE N'confirmada' END, u.id,
        DATEADD(MINUTE, 5, @fecha), t.id, c.titulo,
        c.descripcion, @fecha, c.lugar,
        CASE WHEN c.categoria = N'seguridad' THEN personal.id ELSE alumno.id END,
        CASE WHEN c.categoria = N'seguridad' THEN N'personal' ELSE N'estudiante' END,
        CASE WHEN c.categoria = N'seguridad' THEN CONCAT(personal.nombres, N' ', personal.apellidos)
            ELSE CONCAT(alumno.nombres, N' ', alumno.apellidos) END,
        CASE WHEN c.categoria = N'disciplina' THEN N'por_evaluar' END,
        CASE WHEN c.categoria = N'convivencia' THEN N'presencial' END,
        CASE WHEN c.categoria = N'convivencia' THEN 1 END,
        CASE WHEN c.categoria = N'salud' THEN N'Mareo referido por el estudiante, sin diagnóstico.' END,
        CASE WHEN c.categoria = N'salud' THEN 1 END,
        CASE WHEN c.categoria = N'seguridad' THEN c.descripcion END,
        CASE WHEN c.categoria = N'seguridad' THEN 0 END,
        CASE WHEN c.categoria = N'bienes' THEN c.descripcion END,
        CASE WHEN c.categoria = N'proteccion_estudiantil' THEN 0 END,
        CASE WHEN c.categoria = N'proteccion_estudiantil' THEN 1 END
    FROM @casos c JOIN usuarios u ON u.nombre_usuario = c.usuario
    JOIN personas personal ON personal.id = u.id_persona
    JOIN tipos_incidencia t ON t.categoria = c.categoria AND t.nombre <> N'Otro hecho de la categoría'
    JOIN personas alumno ON alumno.codigo_interno = c.alumno WHERE c.numero = @numero;
    SET @version = SCOPE_IDENTITY();
    INSERT INTO involucrados (id_version, id_persona, id_matricula, participacion)
    SELECT @version, p.id, m.id,
        CASE WHEN c.categoria IN (N'convivencia', N'disciplina') THEN N'involucrado' ELSE N'afectado' END
    FROM @casos c JOIN personas p ON p.codigo_interno = c.alumno
    JOIN matriculas m ON m.id_estudiante = p.id WHERE c.numero = @numero AND c.categoria <> N'seguridad';
    IF @numero IN (1, 10)
        INSERT INTO involucrados (id_version, id_persona, id_matricula, participacion)
        SELECT @version, p.id, m.id, N'involucrado' FROM personas p
        JOIN matriculas m ON m.id_estudiante = p.id
        WHERE p.codigo_interno = CASE @numero WHEN 1 THEN N'EST-2026-00002' ELSE N'EST-2026-00083' END;
    UPDATE i SET id_version_vigente = @version, estado = c.estado,
        confirmada_en = CASE WHEN c.estado <> N'borrador' THEN DATEADD(MINUTE, 5, i.registrada_en) END
    FROM incidencias i JOIN @casos c ON c.numero = @numero WHERE i.id = @incidencia;
    INSERT INTO actuaciones (id_incidencia, id_autor, id_rol_autor, tipo, detalle, realizada_en, registrada_en, id_responsable, fecha_limite)
    SELECT i.id, i.id_registrador, i.id_rol_registrador, N'actuacion',
        CASE @numero
            WHEN 4 THEN N'El encargado secó el piso y ajustó el caño que goteaba. El coordinador revisará el lavadero antes del primer recreo de mañana.'
            WHEN 10 THEN N'El grupo acordó dividir la exposición en dos partes y completar juntos la ficha. El viernes 27 de noviembre, el tutor escuchará el ensayo de ambos estudiantes.'
            WHEN 11 THEN N'La subdirectora recorrió la entrada con el auxiliar después del traslado de las bancas. El acceso quedó libre y se dio por concluida la intervención.' END,
        DATEADD(MINUTE, 30, i.registrada_en), DATEADD(MINUTE, 35, i.registrada_en), i.id_registrador,
        CASE WHEN i.estado = N'en_seguimiento' THEN CONVERT(DATE, DATEADD(DAY, 1, i.registrada_en)) END
    FROM incidencias i WHERE i.id = @incidencia AND i.estado IN (N'en_seguimiento', N'cerrada');
    INSERT INTO historial (id_actor, id_rol_actor, ocurrido_en, accion, id_incidencia, id_version, motivo)
    SELECT id_registrador, id_rol_registrador, SYSUTCDATETIME(), N'registro_inicial_incidencia', id, @version,
        N'Registro inicial del expediente y su seguimiento.'
    FROM incidencias WHERE id = @incidencia;
    SET @numero += 1;
END;

-- FIN_CASOS

-- La inicialización de claves solo se admite una vez sobre esta instalación nueva.
INSERT INTO historial (id_actor, id_rol_actor, ocurrido_en, accion, motivo)
SELECT id, id_rol, SYSUTCDATETIME(), N'instalacion_salon_pendiente',
    N'Instalación de exposición: 7 cuentas inactivas, 99 alumnos, 33 aulas y 12 casos ficticios.'
FROM usuarios WHERE nombre_usuario = N'hugodp19';
COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
