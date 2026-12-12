-- Esquema local de SQLite. Se instala una sola vez en una base vacía.
CREATE TABLE personas (
    id INTEGER NOT NULL,
    codigo_interno TEXT COLLATE NOCASE NOT NULL,
    nombres TEXT NOT NULL,
    apellidos TEXT NOT NULL,
    tipo_documento TEXT NULL,
    numero_documento TEXT COLLATE NOCASE NULL,
    pais_documento TEXT NULL,
    es_personal INTEGER NOT NULL,
    telefono TEXT NULL,
    correo TEXT NULL,
    activo INTEGER NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_personas_codigo UNIQUE (codigo_interno),

    CONSTRAINT ck_personas_documento CHECK (
        (pais_documento IS NULL AND tipo_documento IS NULL AND numero_documento IS NULL)
        OR (pais_documento IS NOT NULL AND tipo_documento IS NOT NULL AND numero_documento IS NOT NULL)
    ),
    CONSTRAINT ck_personas_booleanos CHECK (es_personal IN (0, 1) AND activo IN (0, 1)),
    CONSTRAINT ck_personas_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807)
) STRICT;

CREATE TABLE roles (
    id INTEGER NOT NULL,
    codigo TEXT NOT NULL,
    nombre TEXT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_roles_codigo UNIQUE (codigo),
    CONSTRAINT uq_roles_nombre UNIQUE (nombre),

    CONSTRAINT ck_roles_codigo CHECK (codigo IN (
        'director', 'subdirector', 'coordinador_tutoria', 'docente', 'auxiliar', 'administrador'
    )),
    CONSTRAINT ck_roles_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807)
) STRICT;

CREATE TABLE usuarios (
    id INTEGER NOT NULL,
    id_persona INTEGER NOT NULL,
    id_rol INTEGER NOT NULL,
    nombre_usuario TEXT COLLATE NOCASE NOT NULL,
    contrasena_hash TEXT NOT NULL,
    activo INTEGER NOT NULL,
    creado_en TEXT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_usuarios_persona UNIQUE (id_persona),
    CONSTRAINT uq_usuarios_nombre UNIQUE (nombre_usuario),
    CONSTRAINT ck_usuarios_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_usuarios_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_usuarios_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_usuarios_id_rol_rango CHECK (id_rol BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_usuarios_persona FOREIGN KEY (id_persona) REFERENCES personas (id),
    CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol) REFERENCES roles (id)
) STRICT;

CREATE TABLE permisos (
    id INTEGER NOT NULL,
    codigo TEXT NOT NULL,
    descripcion TEXT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_permisos_codigo UNIQUE (codigo),
    CONSTRAINT ck_permisos_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807)
) STRICT;

CREATE TABLE roles_permisos (
    id_rol INTEGER NOT NULL,
    id_permiso INTEGER NOT NULL,
    PRIMARY KEY (id_rol, id_permiso),
    CONSTRAINT ck_roles_permisos_id_rol_rango CHECK (id_rol BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_roles_permisos_id_permiso_rango CHECK (id_permiso BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_roles_permisos_rol FOREIGN KEY (id_rol) REFERENCES roles (id),
    CONSTRAINT fk_roles_permisos_permiso FOREIGN KEY (id_permiso) REFERENCES permisos (id)
) STRICT;

CREATE TABLE estudiantes (
    id_persona INTEGER NOT NULL,
    codigo_estudiante TEXT COLLATE NOCASE NOT NULL,
    fecha_nacimiento TEXT NULL,
    activo INTEGER NOT NULL,
    PRIMARY KEY (id_persona),
    CONSTRAINT uq_estudiantes_codigo UNIQUE (codigo_estudiante),
    CONSTRAINT ck_estudiantes_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_estudiantes_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_estudiantes_persona FOREIGN KEY (id_persona) REFERENCES personas (id)
) STRICT;

CREATE TABLE estudiantes_apoderados (
    id INTEGER NOT NULL,
    id_estudiante INTEGER NOT NULL,
    id_apoderado INTEGER NOT NULL,
    vinculo TEXT NOT NULL,
    es_principal INTEGER NOT NULL,
    vigente_desde TEXT NOT NULL,
    vigente_hasta TEXT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_apoderados_periodo UNIQUE (id_estudiante, id_apoderado, vigente_desde),
    CONSTRAINT ck_apoderados_personas CHECK (id_estudiante <> id_apoderado),
    CONSTRAINT ck_apoderados_principal CHECK (es_principal IN (0, 1)),
    CONSTRAINT ck_apoderados_periodo CHECK (vigente_hasta IS NULL OR vigente_hasta >= vigente_desde),
    CONSTRAINT ck_estudiantes_apoderados_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_estudiantes_apoderados_id_estudiante_rango CHECK (id_estudiante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_estudiantes_apoderados_id_apoderado_rango CHECK (id_apoderado BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_apoderados_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_persona),
    CONSTRAINT fk_apoderados_persona FOREIGN KEY (id_apoderado) REFERENCES personas (id)
) STRICT;

CREATE TABLE aulas (
    id INTEGER NOT NULL,
    anio_lectivo INTEGER NOT NULL,
    nivel TEXT NOT NULL,
    grado INTEGER NOT NULL,
    seccion TEXT NOT NULL,
    activo INTEGER NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_aulas_grupo UNIQUE (anio_lectivo, nivel, grado, seccion),
    CONSTRAINT ck_aulas_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_aulas_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_aulas_anio_lectivo_rango CHECK (anio_lectivo BETWEEN 0 AND 65535),
    CONSTRAINT ck_aulas_grado_rango CHECK (grado BETWEEN 0 AND 255)
) STRICT;

CREATE TABLE matriculas (
    id INTEGER NOT NULL,
    id_estudiante INTEGER NOT NULL,
    id_aula INTEGER NOT NULL,
    fecha_inicio TEXT NOT NULL,
    fecha_fin TEXT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_matriculas_inicio UNIQUE (id_estudiante, fecha_inicio),
    CONSTRAINT uq_matriculas_estudiante_id UNIQUE (id_estudiante, id),
    CONSTRAINT ck_matriculas_periodo CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT ck_matriculas_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_matriculas_id_estudiante_rango CHECK (id_estudiante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_matriculas_id_aula_rango CHECK (id_aula BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_matriculas_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_persona),
    CONSTRAINT fk_matriculas_aula FOREIGN KEY (id_aula) REFERENCES aulas (id)
) STRICT;

CREATE TABLE tipos_incidencia (
    id INTEGER NOT NULL,
    categoria TEXT NOT NULL,
    nombre TEXT NOT NULL,
    minimo_estudiantes INTEGER NOT NULL,
    activo INTEGER NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_tipos_categoria_nombre UNIQUE (categoria, nombre),
    CONSTRAINT ck_tipos_categoria CHECK (categoria IN (
        'convivencia', 'disciplina', 'salud', 'seguridad', 'bienes', 'proteccion_estudiantil'
    )),
    CONSTRAINT ck_tipos_activo CHECK (activo IN (0, 1)),
    CONSTRAINT ck_tipos_incidencia_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_tipos_incidencia_minimo_estudiantes_rango CHECK (minimo_estudiantes BETWEEN 0 AND 65535)
) STRICT;

CREATE TABLE incidencias (
    id INTEGER NOT NULL,
    id_registrador INTEGER NOT NULL,
    id_rol_registrador INTEGER NOT NULL,
    nombre_registrador TEXT NOT NULL,
    registrada_en TEXT NOT NULL,
    confirmada_en TEXT NULL,
    estado TEXT NOT NULL,
    prioridad TEXT NOT NULL,
    confidencialidad TEXT NOT NULL,
    id_version_vigente INTEGER NULL,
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
    CONSTRAINT ck_incidencias_id_version_vigente_rango CHECK (id_version_vigente BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_incidencias_registrador FOREIGN KEY (id_registrador) REFERENCES usuarios (id),
    CONSTRAINT fk_incidencias_rol FOREIGN KEY (id_rol_registrador) REFERENCES roles (id),
    CONSTRAINT fk_incidencias_version_vigente FOREIGN KEY (id, id_version_vigente) REFERENCES versiones_incidencia (id_incidencia, id)
) STRICT;

CREATE TABLE versiones_incidencia (
    id INTEGER NOT NULL,
    id_incidencia INTEGER NOT NULL,
    numero_version INTEGER NOT NULL,
    estado_version TEXT NOT NULL,
    id_autor INTEGER NOT NULL,
    creada_en TEXT NOT NULL,
    id_tipo INTEGER NOT NULL,
    titulo TEXT NOT NULL,
    descripcion TEXT NOT NULL,
    ocurrida_en TEXT NULL,
    lugar TEXT NULL,
    id_reportante INTEGER NOT NULL,
    condicion_reportante TEXT NOT NULL,
    nombre_reportante TEXT NOT NULL,
    gravedad_disciplinaria TEXT NULL,
    ambito_convivencia TEXT NULL,
    requiere_mediacion INTEGER NULL,
    norma_referida TEXT NULL,
    sintomas_observados TEXT NULL,
    requiere_atencion_inmediata INTEGER NULL,
    riesgo_identificado TEXT NULL,
    riesgo_persistente INTEGER NULL,
    descripcion_dano TEXT NULL,
    monto_estimado REAL NULL,
    moneda TEXT NULL,
    riesgo_inmediato INTEGER NULL,
    requiere_derivacion INTEGER NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_versiones_numero UNIQUE (id_incidencia, numero_version),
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
    CONSTRAINT ck_versiones_incidencia_id_reportante_rango CHECK (id_reportante BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_versiones_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id),
    CONSTRAINT fk_versiones_autor FOREIGN KEY (id_autor) REFERENCES usuarios (id),
    CONSTRAINT fk_versiones_tipo FOREIGN KEY (id_tipo) REFERENCES tipos_incidencia (id),
    CONSTRAINT fk_versiones_reportante FOREIGN KEY (id_reportante) REFERENCES personas (id)
) STRICT;

CREATE TABLE involucrados (
    id_version INTEGER NOT NULL,
    id_persona INTEGER NOT NULL,
    id_matricula INTEGER NULL,
    participacion TEXT NOT NULL,
    PRIMARY KEY (id_version, id_persona),
    CONSTRAINT ck_involucrados_participacion CHECK (participacion IN ('afectado', 'testigo', 'involucrado')),
    CONSTRAINT ck_involucrados_id_version_rango CHECK (id_version BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_involucrados_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_involucrados_id_matricula_rango CHECK (id_matricula BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_involucrados_version FOREIGN KEY (id_version) REFERENCES versiones_incidencia (id),
    CONSTRAINT fk_involucrados_persona FOREIGN KEY (id_persona) REFERENCES personas (id),
    CONSTRAINT fk_involucrados_persona_matricula FOREIGN KEY (id_persona, id_matricula) REFERENCES matriculas (id_estudiante, id)
) STRICT;

CREATE TABLE actuaciones (
    id INTEGER NOT NULL,
    id_incidencia INTEGER NOT NULL,
    id_autor INTEGER NOT NULL,
    id_rol_autor INTEGER NOT NULL,
    tipo TEXT NOT NULL,
    detalle TEXT NOT NULL,
    realizada_en TEXT NOT NULL,
    registrada_en TEXT NOT NULL,
    id_responsable INTEGER NULL,
    fecha_limite TEXT NULL,
    id_actuacion_corregida INTEGER NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_actuaciones_incidencia_id UNIQUE (id_incidencia, id),
    CONSTRAINT ck_actuaciones_tipo CHECK (tipo IN ('actuacion', 'observacion')),
    CONSTRAINT ck_actuaciones_id_rango CHECK (id BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_incidencia_rango CHECK (id_incidencia BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_autor_rango CHECK (id_autor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_rol_autor_rango CHECK (id_rol_autor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_responsable_rango CHECK (id_responsable BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_actuaciones_id_actuacion_corregida_rango CHECK (id_actuacion_corregida BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_actuaciones_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id),
    CONSTRAINT fk_actuaciones_autor FOREIGN KEY (id_autor) REFERENCES usuarios (id),
    CONSTRAINT fk_actuaciones_rol FOREIGN KEY (id_rol_autor) REFERENCES roles (id),
    CONSTRAINT fk_actuaciones_responsable FOREIGN KEY (id_responsable) REFERENCES usuarios (id),
    CONSTRAINT fk_actuaciones_correccion FOREIGN KEY (id_incidencia, id_actuacion_corregida) REFERENCES actuaciones (id_incidencia, id)
) STRICT;

CREATE TABLE solicitudes_cambio (
    id INTEGER NOT NULL,
    id_incidencia INTEGER NOT NULL,
    id_solicitante INTEGER NOT NULL,
    id_rol_solicitante INTEGER NOT NULL,
    tipo TEXT NOT NULL,
    justificacion TEXT NOT NULL,
    creada_en TEXT NOT NULL,
    estado TEXT NOT NULL,
    id_version_base INTEGER NOT NULL,
    id_version_propuesta INTEGER NULL,
    confidencialidad_propuesta TEXT NULL,
    motivo_anulacion TEXT NULL,
    id_incidencia_duplicada INTEGER NULL,
    id_evaluador INTEGER NULL,
    evaluada_en TEXT NULL,
    requiere_revision INTEGER NULL,
    fundamento_revision TEXT NULL,
    id_revision_resolutiva INTEGER NULL,
    id_decisor INTEGER NULL,
    id_rol_decisor INTEGER NULL,
    fundamento_decision TEXT NULL,
    decidida_en TEXT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_solicitudes_incidencia_id UNIQUE (id_incidencia, id),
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
    CONSTRAINT ck_solicitudes_cambio_id_rol_decisor_rango CHECK (id_rol_decisor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_solicitudes_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id),
    CONSTRAINT fk_solicitudes_solicitante FOREIGN KEY (id_solicitante) REFERENCES usuarios (id),
    CONSTRAINT fk_solicitudes_rol_solicitante FOREIGN KEY (id_rol_solicitante) REFERENCES roles (id),
    CONSTRAINT fk_solicitudes_base FOREIGN KEY (id_incidencia, id_version_base) REFERENCES versiones_incidencia (id_incidencia, id),
    CONSTRAINT fk_solicitudes_propuesta FOREIGN KEY (id_incidencia, id_version_propuesta) REFERENCES versiones_incidencia (id_incidencia, id),
    CONSTRAINT fk_solicitudes_duplicada FOREIGN KEY (id_incidencia_duplicada) REFERENCES incidencias (id),
    CONSTRAINT fk_solicitudes_evaluador FOREIGN KEY (id_evaluador) REFERENCES usuarios (id),
    CONSTRAINT fk_solicitudes_decisor FOREIGN KEY (id_decisor) REFERENCES usuarios (id),
    CONSTRAINT fk_solicitudes_rol_decisor FOREIGN KEY (id_rol_decisor) REFERENCES roles (id),
    CONSTRAINT fk_solicitudes_revision_resolutiva FOREIGN KEY (id_incidencia, id_revision_resolutiva) REFERENCES revisiones (id_incidencia, id)
) STRICT;

CREATE TABLE revisiones (
    id INTEGER NOT NULL,
    id_incidencia INTEGER NOT NULL,
    id_solicitud INTEGER NULL,
    id_responsable INTEGER NOT NULL,
    motivo TEXT NOT NULL,
    abierta_en TEXT NOT NULL,
    cerrada_en TEXT NULL,
    estado TEXT NOT NULL,
    requiere_reunion INTEGER NOT NULL,
    hubo_reunion INTEGER NOT NULL,
    reunion_en TEXT NULL,
    requiere_acta INTEGER NOT NULL,
    fundamento_acta TEXT NOT NULL,
    acta TEXT NULL,
    id_emisor_acta INTEGER NULL,
    acta_emitida_en TEXT NULL,
    conclusion TEXT NULL,
    id_revision_anterior INTEGER NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_revisiones_incidencia_id UNIQUE (id_incidencia, id),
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
    CONSTRAINT ck_revisiones_id_revision_anterior_rango CHECK (id_revision_anterior BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_revisiones_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id),
    CONSTRAINT fk_revisiones_solicitud FOREIGN KEY (id_incidencia, id_solicitud) REFERENCES solicitudes_cambio (id_incidencia, id),
    CONSTRAINT fk_revisiones_responsable FOREIGN KEY (id_responsable) REFERENCES usuarios (id),
    CONSTRAINT fk_revisiones_emisor FOREIGN KEY (id_emisor_acta) REFERENCES usuarios (id),
    CONSTRAINT fk_revisiones_anterior FOREIGN KEY (id_incidencia, id_revision_anterior) REFERENCES revisiones (id_incidencia, id)
) STRICT;

CREATE TABLE participantes_revision (
    id_revision INTEGER NOT NULL,
    id_persona INTEGER NOT NULL,
    funcion TEXT NOT NULL,
    asistencia TEXT NOT NULL,
    intervencion TEXT NULL,
    nombre_participante TEXT NOT NULL,
    PRIMARY KEY (id_revision, id_persona),
    CONSTRAINT ck_participantes_asistencia CHECK (asistencia IN ('pendiente', 'asistio', 'ausente')),
    CONSTRAINT ck_participantes_revision_id_revision_rango CHECK (id_revision BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT ck_participantes_revision_id_persona_rango CHECK (id_persona BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_participantes_revision FOREIGN KEY (id_revision) REFERENCES revisiones (id),
    CONSTRAINT fk_participantes_persona FOREIGN KEY (id_persona) REFERENCES personas (id)
) STRICT;

CREATE TABLE conflictos_interes (
    id INTEGER NOT NULL,
    id_incidencia INTEGER NOT NULL,
    id_usuario_afectado INTEGER NOT NULL,
    id_declarante INTEGER NOT NULL,
    motivo TEXT NOT NULL,
    declarado_en TEXT NOT NULL,
    estado TEXT NOT NULL,
    id_resolutor INTEGER NULL,
    resuelto_en TEXT NULL,
    fundamento_resolucion TEXT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_conflictos_incidencia_id UNIQUE (id_incidencia, id),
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
    CONSTRAINT ck_conflictos_interes_id_resolutor_rango CHECK (id_resolutor BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_conflictos_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id),
    CONSTRAINT fk_conflictos_usuario FOREIGN KEY (id_usuario_afectado) REFERENCES usuarios (id),
    CONSTRAINT fk_conflictos_declarante FOREIGN KEY (id_declarante) REFERENCES usuarios (id),
    CONSTRAINT fk_conflictos_resolutor FOREIGN KEY (id_resolutor) REFERENCES usuarios (id)
) STRICT;

CREATE TABLE historial (
    id INTEGER NOT NULL,
    id_actor INTEGER NOT NULL,
    id_rol_actor INTEGER NOT NULL,
    ocurrido_en TEXT NOT NULL,
    accion TEXT NOT NULL,
    id_incidencia INTEGER NULL,
    id_persona INTEGER NULL,
    id_usuario_afectado INTEGER NULL,
    id_rol_afectado INTEGER NULL,
    id_permiso INTEGER NULL,
    id_vinculo_apoderado INTEGER NULL,
    id_aula INTEGER NULL,
    id_matricula INTEGER NULL,
    id_tipo_incidencia INTEGER NULL,
    id_version INTEGER NULL,
    id_estudiante INTEGER NULL,
    id_actuacion INTEGER NULL,
    id_solicitud INTEGER NULL,
    id_revision INTEGER NULL,
    id_conflicto INTEGER NULL,
    id_rol_anterior INTEGER NULL,
    id_rol_nuevo INTEGER NULL,
    campo TEXT NULL,
    valor_anterior TEXT NULL,
    valor_nuevo TEXT NULL,
    motivo TEXT NULL,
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
    CONSTRAINT ck_historial_id_rol_nuevo_rango CHECK (id_rol_nuevo BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_historial_actor FOREIGN KEY (id_actor) REFERENCES usuarios (id),
    CONSTRAINT fk_historial_rol_actor FOREIGN KEY (id_rol_actor) REFERENCES roles (id),
    CONSTRAINT fk_historial_incidencia FOREIGN KEY (id_incidencia) REFERENCES incidencias (id),
    CONSTRAINT fk_historial_persona FOREIGN KEY (id_persona) REFERENCES personas (id),
    CONSTRAINT fk_historial_usuario FOREIGN KEY (id_usuario_afectado) REFERENCES usuarios (id),
    CONSTRAINT fk_historial_rol FOREIGN KEY (id_rol_afectado) REFERENCES roles (id),
    CONSTRAINT fk_historial_permiso FOREIGN KEY (id_permiso) REFERENCES permisos (id),
    CONSTRAINT fk_historial_apoderado FOREIGN KEY (id_vinculo_apoderado) REFERENCES estudiantes_apoderados (id),
    CONSTRAINT fk_historial_aula FOREIGN KEY (id_aula) REFERENCES aulas (id),
    CONSTRAINT fk_historial_matricula FOREIGN KEY (id_matricula) REFERENCES matriculas (id),
    CONSTRAINT fk_historial_tipo FOREIGN KEY (id_tipo_incidencia) REFERENCES tipos_incidencia (id),
    CONSTRAINT fk_historial_version FOREIGN KEY (id_version) REFERENCES versiones_incidencia (id),
    CONSTRAINT fk_historial_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiantes (id_persona),
    CONSTRAINT fk_historial_actuacion FOREIGN KEY (id_actuacion) REFERENCES actuaciones (id),
    CONSTRAINT fk_historial_solicitud FOREIGN KEY (id_solicitud) REFERENCES solicitudes_cambio (id),
    CONSTRAINT fk_historial_revision FOREIGN KEY (id_revision) REFERENCES revisiones (id),
    CONSTRAINT fk_historial_conflicto FOREIGN KEY (id_conflicto) REFERENCES conflictos_interes (id),
    CONSTRAINT fk_historial_rol_anterior FOREIGN KEY (id_rol_anterior) REFERENCES roles (id),
    CONSTRAINT fk_historial_rol_nuevo FOREIGN KEY (id_rol_nuevo) REFERENCES roles (id)
) STRICT;

CREATE TABLE sesiones (
    token_hash TEXT NOT NULL,
    id_usuario INTEGER NOT NULL,
    credencial_hash TEXT NOT NULL,
    creada_en TEXT NOT NULL,
    ultima_actividad_en TEXT NOT NULL,
    vence_en TEXT NOT NULL,
    PRIMARY KEY (token_hash),
    CONSTRAINT ck_sesiones_id_usuario_rango CHECK (id_usuario BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_sesiones_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id)
) STRICT;

CREATE TABLE intentos_acceso (
    clave TEXT NOT NULL,
    cantidad INTEGER NOT NULL,
    vence_en TEXT NOT NULL,
    PRIMARY KEY (clave),
    CONSTRAINT ck_intentos_acceso_cantidad_rango CHECK (cantidad BETWEEN 0 AND 4294967295)
) STRICT;

CREATE TABLE autorizaciones_cuentas (
    id INTEGER NOT NULL,
    tipo TEXT NOT NULL,
    id_usuario_objetivo INTEGER NULL,
    id_persona INTEGER NULL,
    id_rol_objetivo INTEGER NULL,
    id_permiso INTEGER NULL,
    nombre_usuario TEXT COLLATE NOCASE NULL,
    activo INTEGER NULL,
    huella_objetivo TEXT NULL,
    id_autorizante INTEGER NULL,
    id_rol_autorizante INTEGER NULL,
    motivo TEXT NOT NULL,
    autorizada_en TEXT NULL,
    vence_en TEXT NOT NULL,
    id_ejecutor INTEGER NULL,
    ejecutada_en TEXT NULL,
    id_solicitante INTEGER NULL,
    id_rol_solicitante INTEGER NULL,
    solicitada_en TEXT NULL,
    estado TEXT NOT NULL DEFAULT 'legado',
    revision_doble INTEGER NOT NULL DEFAULT 0,
    id_decisor_director INTEGER NULL,
    decision_director TEXT NULL,
    fundamento_director TEXT NULL,
    decidida_director_en TEXT NULL,
    id_decisor_subdirector INTEGER NULL,
    decision_subdirector TEXT NULL,
    fundamento_subdirector TEXT NULL,
    decidida_subdirector_en TEXT NULL,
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
    CONSTRAINT ck_autorizaciones_cuentas_id_decisor_subdirector_rango CHECK (id_decisor_subdirector BETWEEN 0 AND 9223372036854775807),
    CONSTRAINT fk_autcuenta_usuario FOREIGN KEY (id_usuario_objetivo) REFERENCES usuarios (id),
    CONSTRAINT fk_autcuenta_persona FOREIGN KEY (id_persona) REFERENCES personas (id),
    CONSTRAINT fk_autcuenta_rol FOREIGN KEY (id_rol_objetivo) REFERENCES roles (id),
    CONSTRAINT fk_autcuenta_permiso FOREIGN KEY (id_permiso) REFERENCES permisos (id),
    CONSTRAINT fk_autcuenta_autor FOREIGN KEY (id_autorizante) REFERENCES usuarios (id),
    CONSTRAINT fk_autcuenta_rol_autor FOREIGN KEY (id_rol_autorizante) REFERENCES roles (id),
    CONSTRAINT fk_autcuenta_ejecutor FOREIGN KEY (id_ejecutor) REFERENCES usuarios (id),
    CONSTRAINT fk_autcuenta_solicitante FOREIGN KEY (id_solicitante) REFERENCES usuarios (id),
    CONSTRAINT fk_autcuenta_rol_solicitante FOREIGN KEY (id_rol_solicitante) REFERENCES roles (id),
    CONSTRAINT fk_autcuenta_decisor_d FOREIGN KEY (id_decisor_director) REFERENCES usuarios (id),
    CONSTRAINT fk_autcuenta_decisor_sd FOREIGN KEY (id_decisor_subdirector) REFERENCES usuarios (id)
) STRICT;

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

CREATE VIEW v_estudiantes AS
SELECT e.id_persona, e.codigo_estudiante, p.nombres, p.apellidos,
       p.tipo_documento, p.numero_documento, p.pais_documento,
       e.fecha_nacimiento, e.activo
FROM estudiantes e
JOIN personas p ON p.id = e.id_persona;

INSERT INTO roles (codigo, nombre) VALUES
    ('director', 'Director'),
    ('subdirector', 'Subdirector'),
    ('coordinador_tutoria', 'Coordinador de Tutoría'),
    ('docente', 'Docente'),
    ('auxiliar', 'Auxiliar'),
    ('administrador', 'Administrador');
INSERT INTO permisos (codigo, descripcion) VALUES
    ('sesion.consultar', 'Acción institucional: sesion.consultar'),
    ('cuentas.consultar', 'Acción institucional: cuentas.consultar'),
    ('cuentas.administrar', 'Acción institucional: cuentas.administrar'),
    ('cuentas.autorizar', 'Acción institucional: cuentas.autorizar'),
    ('cuentas.solicitar', 'Acción institucional: cuentas.solicitar'),
    ('cuentas.ejecutar', 'Acción institucional: cuentas.ejecutar'),
    ('incidencias.registrar', 'Acción institucional: incidencias.registrar'),
    ('incidencias.consultar', 'Acción institucional: incidencias.consultar'),
    ('incidencias.seguimiento', 'Acción institucional: incidencias.seguimiento'),
    ('incidencias.solicitar', 'Acción institucional: incidencias.solicitar'),
    ('incidencias.resolver', 'Acción institucional: incidencias.resolver'),
    ('incidencias.cerrar', 'Acción institucional: incidencias.cerrar'),
    ('estudiantes.crear', 'Acción institucional: estudiantes.crear'),
    ('incidencias.exportar', 'Acción institucional: incidencias.exportar'),
    ('incidencias.restringidas', 'Acción institucional: incidencias.restringidas');
WITH autorizados(rol, permiso) AS (VALUES
    ('director', 'sesion.consultar'),
    ('subdirector', 'sesion.consultar'),
    ('coordinador_tutoria', 'sesion.consultar'),
    ('docente', 'sesion.consultar'),
    ('auxiliar', 'sesion.consultar'),
    ('administrador', 'sesion.consultar'),
    ('director', 'cuentas.consultar'),
    ('subdirector', 'cuentas.consultar'),
    ('administrador', 'cuentas.consultar'),
    ('administrador', 'cuentas.administrar'),
    ('director', 'cuentas.autorizar'),
    ('subdirector', 'cuentas.autorizar'),
    ('administrador', 'cuentas.solicitar'),
    ('administrador', 'cuentas.ejecutar'),
    ('director', 'incidencias.registrar'),
    ('subdirector', 'incidencias.registrar'),
    ('coordinador_tutoria', 'incidencias.registrar'),
    ('docente', 'incidencias.registrar'),
    ('auxiliar', 'incidencias.registrar'),
    ('director', 'incidencias.consultar'),
    ('subdirector', 'incidencias.consultar'),
    ('coordinador_tutoria', 'incidencias.consultar'),
    ('docente', 'incidencias.consultar'),
    ('auxiliar', 'incidencias.consultar'),
    ('director', 'incidencias.seguimiento'),
    ('subdirector', 'incidencias.seguimiento'),
    ('coordinador_tutoria', 'incidencias.seguimiento'),
    ('docente', 'incidencias.seguimiento'),
    ('auxiliar', 'incidencias.seguimiento'),
    ('director', 'incidencias.solicitar'),
    ('subdirector', 'incidencias.solicitar'),
    ('coordinador_tutoria', 'incidencias.solicitar'),
    ('docente', 'incidencias.solicitar'),
    ('auxiliar', 'incidencias.solicitar'),
    ('director', 'incidencias.resolver'),
    ('subdirector', 'incidencias.resolver'),
    ('director', 'incidencias.cerrar'),
    ('subdirector', 'incidencias.cerrar'),
    ('coordinador_tutoria', 'incidencias.cerrar'),
    ('director', 'estudiantes.crear'),
    ('subdirector', 'estudiantes.crear'),
    ('coordinador_tutoria', 'estudiantes.crear'),
    ('director', 'incidencias.exportar'),
    ('subdirector', 'incidencias.exportar'),
    ('coordinador_tutoria', 'incidencias.exportar'),
    ('docente', 'incidencias.exportar'),
    ('auxiliar', 'incidencias.exportar'),
    ('director', 'incidencias.restringidas'),
    ('subdirector', 'incidencias.restringidas')
)
INSERT INTO roles_permisos (id_rol, id_permiso)
SELECT r.id, p.id FROM autorizados
JOIN roles r ON r.codigo = autorizados.rol
JOIN permisos p ON p.codigo = autorizados.permiso;

WITH tipos(categoria, nombre, minimo) AS (VALUES
    ('convivencia', 'Desacuerdo durante una actividad grupal', 1),
    ('disciplina', 'Incumplimiento de acuerdos durante una actividad escolar', 1),
    ('salud', 'Malestar durante la jornada', 1),
    ('seguridad', 'Riesgo en un espacio del colegio', 0),
    ('bienes', 'Daño o pérdida de material escolar', 1),
    ('proteccion_estudiantil', 'Solicitud de apoyo reservado', 1)
)
INSERT INTO tipos_incidencia (categoria, nombre, minimo_estudiantes, activo)
SELECT categoria, nombre, minimo, 1 FROM tipos;

-- Los accesos se activan con hashes individuales antes de confirmar la instalación.
CREATE TEMP TABLE personal (usuario, nombres, apellidos, rol);
INSERT INTO personal VALUES
    ('rsalazar', 'Ricardo Alberto', 'Salazar Mendoza', 'director'),
    ('mhuaman', 'María Elena', 'Huamán Rojas', 'subdirector'),
    ('jparedes', 'José Luis', 'Paredes Díaz', 'coordinador_tutoria'),
    ('lramos', 'Lucía Patricia', 'Ramos Vega', 'docente'),
    ('ctorres', 'Carlos Enrique', 'Torres Castillo', 'auxiliar'),
    ('hugodp19', 'Hugo', 'Vargas', 'administrador'),
    ('rvega', 'Roberto Andrés', 'Vega López', 'docente');
INSERT INTO personas (codigo_interno, nombres, apellidos, es_personal, activo)
SELECT 'CV-' || usuario, nombres, apellidos, 1, 1 FROM personal;
INSERT INTO usuarios (id_persona, id_rol, nombre_usuario, contrasena_hash, activo, creado_en)
SELECT p.id, r.id, inicial.usuario, '', 0, SYSUTCDATETIME()
FROM personal inicial
JOIN personas p ON p.codigo_interno = 'CV-' || inicial.usuario
JOIN roles r ON r.codigo = inicial.rol;

WITH niveles(nivel, maximo) AS (VALUES ('primaria', 6), ('secundaria', 5)),
     grados(grado) AS (VALUES (1), (2), (3), (4), (5), (6)),
     secciones(seccion) AS (VALUES ('A'), ('B'), ('C'))
INSERT INTO aulas (anio_lectivo, nivel, grado, seccion, activo)
SELECT 2026, nivel, grado, seccion, 1
FROM niveles CROSS JOIN grados CROSS JOIN secciones
WHERE grado <= maximo;

CREATE TEMP TABLE alumnos (codigo, nombres, apellidos, nivel, grado, seccion, dni);
INSERT INTO alumnos VALUES
    ('EST-2026-00001', 'Diego Andrés', 'Quispe Soto', 'primaria', 1, 'A', '90000001'),
    ('EST-2026-00002', 'Mateo José', 'Torres Navarro', 'primaria', 1, 'A', '90000002'),
    ('EST-2026-00003', 'Lucas Alonso', 'Vargas Flores', 'primaria', 1, 'A', '90000003'),
    ('EST-2026-00004', 'Adrián Matías', 'Cárdenas Salazar', 'primaria', 1, 'B', '90000004'),
    ('EST-2026-00005', 'Nicolás Andrés', 'Chávez Castillo', 'primaria', 1, 'B', '90000005'),
    ('EST-2026-00006', 'Joaquín Renato', 'Mendoza Medina', 'primaria', 1, 'B', '90000006'),
    ('EST-2026-00007', 'Samuel Elías', 'Rojas López', 'primaria', 1, 'C', '90000007'),
    ('EST-2026-00008', 'Leonardo Jesús', 'Soto Ramos', 'primaria', 1, 'C', '90000008'),
    ('EST-2026-00009', 'Thiago Gabriel', 'Navarro Díaz', 'primaria', 1, 'C', '90000009'),
    ('EST-2026-00010', 'Pablo Enrique', 'Flores Huamán', 'primaria', 2, 'A', '90000010'),
    ('EST-2026-00011', 'Denilson Javier', 'Salazar Paredes', 'primaria', 2, 'A', '90000011'),
    ('EST-2026-00012', 'Bruno Miguel', 'Castillo Vega', 'primaria', 2, 'A', '90000012'),
    ('EST-2026-00013', 'Santiago Daniel', 'Medina Trillo', 'primaria', 2, 'B', '90000013'),
    ('EST-2026-00014', 'Sebastián Luis', 'López Barzola', 'primaria', 2, 'B', '90000014'),
    ('EST-2026-00015', 'Alejandro Raúl', 'Ramos García', 'primaria', 2, 'B', '90000015'),
    ('EST-2026-00016', 'Emiliano André', 'Díaz Gutiérrez', 'primaria', 2, 'C', '90000016'),
    ('EST-2026-00017', 'Tomás Emilio', 'Huamán Reyes', 'primaria', 2, 'C', '90000017'),
    ('EST-2026-00018', 'Daniel Santiago', 'Paredes Morales', 'primaria', 2, 'C', '90000018'),
    ('EST-2026-00019', 'Rafael Eduardo', 'Vega Aguilar', 'primaria', 3, 'A', '90000019'),
    ('EST-2026-00020', 'Benjamín Martín', 'Trillo Romero', 'primaria', 3, 'A', '90000020'),
    ('EST-2026-00021', 'Esteban Sebastián', 'Barzola Cruz', 'primaria', 3, 'A', '90000021'),
    ('EST-2026-00022', 'Ignacio Manuel', 'García Sánchez', 'primaria', 3, 'B', '90000022'),
    ('EST-2026-00023', 'Felipe Antonio', 'Gutiérrez Herrera', 'primaria', 3, 'B', '90000023'),
    ('EST-2026-00024', 'Franco Alejandro', 'Reyes Espinoza', 'primaria', 3, 'B', '90000024'),
    ('EST-2026-00025', 'Óscar Joaquín', 'Morales Carrillo', 'primaria', 3, 'C', '90000025'),
    ('EST-2026-00026', 'Ángel Rodrigo', 'Aguilar Valdez', 'primaria', 3, 'C', '90000026'),
    ('EST-2026-00027', 'Iván Emmanuel', 'Romero Quispe', 'primaria', 3, 'C', '90000027'),
    ('EST-2026-00028', 'Alonso Josué', 'Cruz Torres', 'primaria', 4, 'A', '90000028'),
    ('EST-2026-00029', 'José Carlos', 'Sánchez Vargas', 'primaria', 4, 'A', '90000029'),
    ('EST-2026-00030', 'Luis Felipe', 'Herrera Cárdenas', 'primaria', 4, 'A', '90000030'),
    ('EST-2026-00031', 'Carlos Alberto', 'Espinoza Chávez', 'primaria', 4, 'B', '90000031'),
    ('EST-2026-00032', 'Juan Pablo', 'Carrillo Mendoza', 'primaria', 4, 'B', '90000032'),
    ('EST-2026-00033', 'Pedro Jesús', 'Valdez Rojas', 'primaria', 4, 'B', '90000033'),
    ('EST-2026-00034', 'Diego Gabriel', 'Quispe Huamán', 'primaria', 4, 'C', '90000034'),
    ('EST-2026-00035', 'Mateo Alejandro', 'Torres Paredes', 'primaria', 4, 'C', '90000035'),
    ('EST-2026-00036', 'Lucas Emiliano', 'Vargas Vega', 'primaria', 4, 'C', '90000036'),
    ('EST-2026-00037', 'Adrián Isaac', 'Cárdenas Trillo', 'primaria', 5, 'A', '90000037'),
    ('EST-2026-00038', 'Nicolás Esteban', 'Chávez Barzola', 'primaria', 5, 'A', '90000038'),
    ('EST-2026-00039', 'Joaquín Mauricio', 'Mendoza García', 'primaria', 5, 'A', '90000039'),
    ('EST-2026-00040', 'Samuel Adrián', 'Rojas Gutiérrez', 'primaria', 5, 'B', '90000040'),
    ('EST-2026-00041', 'Leonardo Andrés', 'Soto Reyes', 'primaria', 5, 'B', '90000041'),
    ('EST-2026-00042', 'Thiago Leonel', 'Navarro Morales', 'primaria', 5, 'B', '90000042'),
    ('EST-2026-00043', 'Pablo César', 'Flores Aguilar', 'primaria', 5, 'C', '90000043'),
    ('EST-2026-00044', 'Denilson Joel', 'Salazar Romero', 'primaria', 5, 'C', '90000044'),
    ('EST-2026-00045', 'Bruno Antonio', 'Castillo Cruz', 'primaria', 5, 'C', '90000045'),
    ('EST-2026-00046', 'Santiago Gael', 'Medina Sánchez', 'primaria', 6, 'A', '90000046'),
    ('EST-2026-00047', 'Sebastián Nicolás', 'López Herrera', 'primaria', 6, 'A', '90000047'),
    ('EST-2026-00048', 'Alejandro Rafael', 'Ramos Espinoza', 'primaria', 6, 'A', '90000048'),
    ('EST-2026-00049', 'Emiliano Arturo', 'Díaz Carrillo', 'primaria', 6, 'B', '90000049'),
    ('EST-2026-00050', 'Tomás Andrés', 'Huamán Valdez', 'primaria', 6, 'B', '90000050'),
    ('EST-2026-00051', 'Daniel Salvador', 'Paredes Quispe', 'primaria', 6, 'B', '90000051'),
    ('EST-2026-00052', 'Rafael Luis', 'Vega Torres', 'primaria', 6, 'C', '90000052'),
    ('EST-2026-00053', 'Benjamín Ignacio', 'Trillo Vargas', 'primaria', 6, 'C', '90000053'),
    ('EST-2026-00054', 'Esteban Luciano', 'Barzola Cárdenas', 'primaria', 6, 'C', '90000054'),
    ('EST-2026-00055', 'Ignacio Jesús', 'García Chávez', 'secundaria', 1, 'A', '90000055'),
    ('EST-2026-00056', 'Felipe Eduardo', 'Gutiérrez Mendoza', 'secundaria', 1, 'A', '90000056'),
    ('EST-2026-00057', 'Franco Javier', 'Reyes Rojas', 'secundaria', 1, 'A', '90000057'),
    ('EST-2026-00058', 'Óscar David', 'Morales Soto', 'secundaria', 1, 'B', '90000058'),
    ('EST-2026-00059', 'Ángel Sebastián', 'Aguilar Navarro', 'secundaria', 1, 'B', '90000059'),
    ('EST-2026-00060', 'Iván Ángel', 'Romero Flores', 'secundaria', 1, 'B', '90000060'),
    ('EST-2026-00061', 'Alonso Mateo', 'Cruz Salazar', 'secundaria', 1, 'C', '90000061'),
    ('EST-2026-00062', 'José Miguel', 'Sánchez Castillo', 'secundaria', 1, 'C', '90000062'),
    ('EST-2026-00063', 'Luis Fernando', 'Herrera Medina', 'secundaria', 1, 'C', '90000063'),
    ('EST-2026-00064', 'Carlos Enrique', 'Espinoza López', 'secundaria', 2, 'A', '90000064'),
    ('EST-2026-00065', 'Juan Diego', 'Carrillo Ramos', 'secundaria', 2, 'A', '90000065'),
    ('EST-2026-00066', 'Pedro Martín', 'Valdez Díaz', 'secundaria', 2, 'A', '90000066'),
    ('EST-2026-00067', 'Diego Renzo', 'Quispe Aguilar', 'secundaria', 2, 'B', '90000067'),
    ('EST-2026-00068', 'Mateo Rafael', 'Torres Romero', 'secundaria', 2, 'B', '90000068'),
    ('EST-2026-00069', 'Lucas Sebastián', 'Vargas Cruz', 'secundaria', 2, 'B', '90000069'),
    ('EST-2026-00070', 'Adrián José', 'Cárdenas Sánchez', 'secundaria', 2, 'C', '90000070'),
    ('EST-2026-00071', 'Nicolás Alonso', 'Chávez Herrera', 'secundaria', 2, 'C', '90000071'),
    ('EST-2026-00072', 'Joaquín Gabriel', 'Mendoza Espinoza', 'secundaria', 2, 'C', '90000072'),
    ('EST-2026-00073', 'Samuel Mateo', 'Rojas Carrillo', 'secundaria', 3, 'A', '90000073'),
    ('EST-2026-00074', 'Leonardo Fabián', 'Soto Valdez', 'secundaria', 3, 'A', '90000074'),
    ('EST-2026-00075', 'Thiago Benjamín', 'Navarro Quispe', 'secundaria', 3, 'A', '90000075'),
    ('EST-2026-00076', 'Pablo Andrés', 'Flores Torres', 'secundaria', 3, 'B', '90000076'),
    ('EST-2026-00077', 'Denilson André', 'Salazar Vargas', 'secundaria', 3, 'B', '90000077'),
    ('EST-2026-00078', 'Bruno Joaquín', 'Castillo Cárdenas', 'secundaria', 3, 'B', '90000078'),
    ('EST-2026-00079', 'Santiago David', 'Medina Chávez', 'secundaria', 3, 'C', '90000079'),
    ('EST-2026-00080', 'Sebastián Elías', 'López Mendoza', 'secundaria', 3, 'C', '90000080'),
    ('EST-2026-00081', 'Alejandro Diego', 'Ramos Rojas', 'secundaria', 3, 'C', '90000081'),
    ('EST-2026-00082', 'Emiliano Luis', 'Díaz Soto', 'secundaria', 4, 'A', '90000082'),
    ('EST-2026-00083', 'Tomás Eduardo', 'Huamán Navarro', 'secundaria', 4, 'A', '90000083'),
    ('EST-2026-00084', 'Daniel Alejandro', 'Paredes Flores', 'secundaria', 4, 'A', '90000084'),
    ('EST-2026-00085', 'Rafael Jesús', 'Vega Salazar', 'secundaria', 4, 'B', '90000085'),
    ('EST-2026-00086', 'Benjamín Daniel', 'Trillo Castillo', 'secundaria', 4, 'B', '90000086'),
    ('EST-2026-00087', 'Esteban Gabriel', 'Barzola Medina', 'secundaria', 4, 'B', '90000087'),
    ('EST-2026-00088', 'Ignacio Emilio', 'García López', 'secundaria', 4, 'C', '90000088'),
    ('EST-2026-00089', 'Felipe Arturo', 'Gutiérrez Ramos', 'secundaria', 4, 'C', '90000089'),
    ('EST-2026-00090', 'Franco Javier', 'Reyes Díaz', 'secundaria', 4, 'C', '90000090'),
    ('EST-2026-00091', 'Óscar Julián', 'Morales Huamán', 'secundaria', 5, 'A', '90000091'),
    ('EST-2026-00092', 'Ángel Matías', 'Aguilar Paredes', 'secundaria', 5, 'A', '90000092'),
    ('EST-2026-00093', 'Iván Manuel', 'Romero Vega', 'secundaria', 5, 'A', '90000093'),
    ('EST-2026-00094', 'Alonso Ricardo', 'Cruz Trillo', 'secundaria', 5, 'B', '90000094'),
    ('EST-2026-00095', 'José Antonio', 'Sánchez Barzola', 'secundaria', 5, 'B', '90000095'),
    ('EST-2026-00096', 'Luis Ángel', 'Herrera García', 'secundaria', 5, 'B', '90000096'),
    ('EST-2026-00097', 'Carlos Eduardo', 'Espinoza Gutiérrez', 'secundaria', 5, 'C', '90000097'),
    ('EST-2026-00098', 'Juan Francisco', 'Carrillo Reyes', 'secundaria', 5, 'C', '90000098'),
    ('EST-2026-00099', 'Pedro Luis', 'Valdez Morales', 'secundaria', 5, 'C', '90000099');
-- DNI inventados para la demostración; no son documentos verificados ni un rango reservado.
INSERT INTO personas (codigo_interno, nombres, apellidos, es_personal, activo, tipo_documento, numero_documento, pais_documento)
SELECT codigo, nombres, apellidos, 0, 1, 'DNI', dni, 'PE' FROM alumnos;
INSERT INTO estudiantes (id_persona, codigo_estudiante, activo)
SELECT p.id, a.codigo, 1 FROM alumnos a JOIN personas p ON p.codigo_interno = a.codigo;
INSERT INTO matriculas (id_estudiante, id_aula, fecha_inicio)
SELECT p.id, aula.id, '2026-03-02'
FROM alumnos a JOIN personas p ON p.codigo_interno = a.codigo
JOIN aulas aula ON aula.nivel = a.nivel AND aula.grado = a.grado AND aula.seccion = a.seccion AND aula.anio_lectivo = 2026;

-- Identidades inventadas; se omiten documentos y contactos para evitar datos reales.
INSERT INTO personas (codigo_interno, nombres, apellidos, es_personal, activo)
SELECT REPLACE(a.codigo, 'EST-', 'APO-'),
    CASE (CAST(substr(a.codigo, -5) AS INTEGER) - 1) % 11
        WHEN 0 THEN 'Jorge Luis' WHEN 1 THEN 'Miguel Ángel' WHEN 2 THEN 'Luis Alberto'
        WHEN 3 THEN 'César Augusto' WHEN 4 THEN 'Víctor Manuel' WHEN 5 THEN 'Julio César'
        WHEN 6 THEN 'Óscar Eduardo' WHEN 7 THEN 'Edgar Raúl' WHEN 8 THEN 'Fernando José'
        WHEN 9 THEN 'Rubén Darío' ELSE 'Manuel Antonio' END,
    substr(a.apellidos, 1, instr(a.apellidos, ' ')) ||
    CASE (CAST(substr(a.codigo, -5) AS INTEGER) - 1) / 11
        WHEN 0 THEN 'Palomino' WHEN 1 THEN 'Gutiérrez' WHEN 2 THEN 'Carrasco'
        WHEN 3 THEN 'Villanueva' WHEN 4 THEN 'Benavides' WHEN 5 THEN 'Salcedo'
        WHEN 6 THEN 'Zambrano' WHEN 7 THEN 'Escobar' ELSE 'León' END, 0, 1
FROM alumnos a;
INSERT INTO estudiantes_apoderados (id_estudiante, id_apoderado, vinculo, es_principal, vigente_desde)
SELECT estudiante.id, apoderado.id, 'padre', 1, m.fecha_inicio
FROM alumnos a JOIN personas estudiante ON estudiante.codigo_interno = a.codigo
JOIN personas apoderado ON apoderado.codigo_interno = REPLACE(a.codigo, 'EST-', 'APO-')
JOIN matriculas m ON m.id_estudiante = estudiante.id;

-- Cada caso inicial tiene una versión y conserva el código asociado a su número.
CREATE TEMP TABLE casos (numero INTEGER PRIMARY KEY, usuario, categoria, estado, prioridad, lugar, alumno, titulo, descripcion);
INSERT INTO casos VALUES
    (1, 'lramos', 'convivencia', 'confirmada', 'normal', 'Patio del colegio', 'EST-2026-00001', 'Turnos en la losa deportiva', 'Durante el recreo, dos compañeros querían iniciar el siguiente partido. La docente escuchó a ambos y les pidió revisar el orden anotado por los delegados.'),
    (2, 'ctorres', 'disciplina', 'confirmada', 'baja', 'Aula', 'EST-2026-00013', 'Conversaciones durante la lectura', 'Mientras un compañero leía una leyenda de Cañete, un alumno interrumpió varias veces para contar el final. El auxiliar le propuso anotar sus comentarios para compartirlos después.'),
    (3, 'mhuaman', 'salud', 'confirmada', 'alta', 'Aula', 'EST-2026-00025', 'Mareo al volver del recreo', 'Al regresar al aula, un estudiante dijo que se sentía mareado. La subdirectora lo acompañó a un lugar tranquilo y coordinó con su familia la atención.'),
    (4, 'jparedes', 'seguridad', 'en_seguimiento', 'alta', 'Patio del colegio', 'EST-2026-00028', 'Agua junto al lavadero del patio', 'Al terminar el recreo, el personal de turno encontró un charco en el paso hacia las aulas de primaria. Desvió el tránsito y avisó al encargado de mantenimiento.'),
    (5, 'rvega', 'bienes', 'confirmada', 'normal', 'Biblioteca', 'EST-2026-00058', 'Cuaderno de Ciencia y Tecnología extraviado', 'Un alumno volvió a la biblioteca por su cuaderno de campo sobre los cultivos del valle. El docente revisó con él la mesa de consulta y preguntó en recepción.'),
    (6, 'rsalazar', 'proteccion_estudiantil', 'confirmada', 'urgente', 'Dirección', 'EST-2026-00070', 'Solicitud de orientación individual', 'Un estudiante pidió conversar a solas con el director al terminar la formación. El director lo atendió en privado y coordinó una entrevista con el responsable de tutoría.'),
    (7, 'lramos', 'disciplina', 'borrador', 'normal', 'Aula', 'EST-2026-00037', 'Salida del aula durante la clase de Arte', 'Un alumno salió a buscar cartulina mientras su equipo preparaba un mural. La docente conversará con él para precisar si avisó antes de salir.'),
    (8, 'ctorres', 'seguridad', 'borrador', 'alta', 'Pasillo', 'EST-2026-00049', 'Cajas frente a la escalera', 'Al pasar por el pabellón de primaria, el auxiliar encontró dos cajas de libros en el pasillo. Indicó otra ruta al grupo y solicitó el traslado de las cajas.'),
    (9, 'rvega', 'bienes', 'borrador', 'baja', 'Aula', 'EST-2026-00079', 'Falta una regla del juego de geometría', 'Al recoger los materiales, un estudiante notó que faltaba una regla de su estuche. El docente consultará al grupo que utilizó las mismas mesas en la hora anterior.'),
    (10, 'jparedes', 'convivencia', 'en_seguimiento', 'normal', 'Aula', 'EST-2026-00082', 'Reparto de tareas para la feria escolar', 'Dos integrantes del equipo querían exponer la maqueta del río Cañete y ninguno había preparado la ficha de materiales. El tutor reunió al grupo para redistribuir las tareas.'),
    (11, 'mhuaman', 'seguridad', 'cerrada', 'baja', 'Patio del colegio', 'EST-2026-00094', 'Bancas en el acceso al patio', 'Después de la formación quedaron dos bancas en la entrada del patio. La subdirectora pidió al personal de apoyo que las devolviera al salón de usos múltiples.'),
    (12, 'rsalazar', 'disciplina', 'confirmada', 'normal', 'Aula', 'EST-2026-00052', 'Uso del turno de palabra en el debate', 'Durante el debate sobre el cuidado de los canales de riego, un estudiante respondió antes de que terminara su compañero. El director escuchó a los alumnos y recordó la función del moderador.');
CREATE TEMP TABLE fechas (numero INTEGER PRIMARY KEY, ocurrida);
INSERT INTO fechas VALUES
    (1, '2026-11-16T15:30:00.000Z'), (2, '2026-11-16T14:10:00.000Z'),
    (3, '2026-11-17T16:00:00.000Z'), (4, '2026-11-18T15:15:00.000Z'),
    (5, '2026-11-19T16:20:00.000Z'), (6, '2026-11-20T14:00:00.000Z'),
    (7, '2026-11-23T14:30:00.000Z'), (8, '2026-11-24T15:10:00.000Z'),
    (9, '2026-11-25T17:00:00.000Z'), (10, '2026-11-26T14:45:00.000Z'),
    (11, '2026-11-27T13:20:00.000Z'), (12, '2026-11-27T16:10:00.000Z');

INSERT INTO incidencias (id, id_registrador, id_rol_registrador, nombre_registrador, registrada_en, estado, prioridad, confidencialidad)
SELECT c.numero, u.id, u.id_rol, concat(p.nombres, ' ', p.apellidos), f.ocurrida, 'borrador', c.prioridad,
    CASE WHEN c.categoria IN ('salud', 'proteccion_estudiantil') THEN 'restringida' ELSE 'interna' END
FROM casos c JOIN usuarios u ON u.nombre_usuario = c.usuario JOIN personas p ON p.id = u.id_persona
JOIN fechas f ON f.numero = c.numero;

INSERT INTO versiones_incidencia (id, id_incidencia, numero_version, estado_version, id_autor, creada_en, id_tipo, titulo, descripcion,
    ocurrida_en, lugar, id_reportante, condicion_reportante, nombre_reportante, gravedad_disciplinaria, ambito_convivencia,
    requiere_mediacion, sintomas_observados, requiere_atencion_inmediata, riesgo_identificado, riesgo_persistente, descripcion_dano,
    riesgo_inmediato, requiere_derivacion)
SELECT c.numero, c.numero, 1, CASE WHEN c.estado = 'borrador' THEN 'borrador' ELSE 'confirmada' END, u.id,
    strftime('%Y-%m-%dT%H:%M:%fZ', f.ocurrida, '+5 minutes'), t.id, c.titulo,
    c.descripcion, f.ocurrida, c.lugar,
    CASE WHEN c.categoria = 'seguridad' THEN personal.id ELSE alumno.id END,
    CASE WHEN c.categoria = 'seguridad' THEN 'personal' ELSE 'estudiante' END,
    CASE WHEN c.categoria = 'seguridad' THEN CONCAT(personal.nombres, ' ', personal.apellidos)
        ELSE CONCAT(alumno.nombres, ' ', alumno.apellidos) END,
    CASE WHEN c.categoria = 'disciplina' THEN 'por_evaluar' END,
    CASE WHEN c.categoria = 'convivencia' THEN 'presencial' END,
    CASE WHEN c.categoria = 'convivencia' THEN 1 END,
    CASE WHEN c.categoria = 'salud' THEN 'Mareo referido por el estudiante, sin diagnóstico.' END,
    CASE WHEN c.categoria = 'salud' THEN 1 END,
    CASE WHEN c.categoria = 'seguridad' THEN c.descripcion END,
    CASE WHEN c.categoria = 'seguridad' THEN 0 END,
    CASE WHEN c.categoria = 'bienes' THEN c.descripcion END,
    CASE WHEN c.categoria = 'proteccion_estudiantil' THEN 0 END,
    CASE WHEN c.categoria = 'proteccion_estudiantil' THEN 1 END
FROM casos c JOIN fechas f ON f.numero = c.numero JOIN usuarios u ON u.nombre_usuario = c.usuario
JOIN personas personal ON personal.id = u.id_persona
JOIN tipos_incidencia t ON t.categoria = c.categoria AND t.nombre <> 'Otro hecho de la categoría'
JOIN personas alumno ON alumno.codigo_interno = c.alumno;

INSERT INTO involucrados (id_version, id_persona, id_matricula, participacion)
SELECT c.numero, p.id, m.id,
    CASE WHEN c.categoria IN ('convivencia', 'disciplina') THEN 'involucrado' ELSE 'afectado' END
FROM casos c JOIN personas p ON p.codigo_interno = c.alumno
JOIN matriculas m ON m.id_estudiante = p.id WHERE c.categoria <> 'seguridad';
INSERT INTO involucrados (id_version, id_persona, id_matricula, participacion)
SELECT CASE p.codigo_interno WHEN 'EST-2026-00002' THEN 1 ELSE 10 END, p.id, m.id, 'involucrado'
FROM personas p JOIN matriculas m ON m.id_estudiante = p.id
WHERE p.codigo_interno IN ('EST-2026-00002', 'EST-2026-00083');

UPDATE incidencias AS i SET id_version_vigente = c.numero, estado = c.estado,
    confirmada_en = CASE WHEN c.estado <> 'borrador' THEN v.creada_en END
FROM casos c JOIN versiones_incidencia v ON v.id = c.numero WHERE i.id = c.numero;

INSERT INTO actuaciones (id_incidencia, id_autor, id_rol_autor, tipo, detalle, realizada_en, registrada_en, id_responsable, fecha_limite)
SELECT i.id, i.id_registrador, i.id_rol_registrador, 'actuacion',
    CASE i.id
        WHEN 4 THEN 'El encargado secó el piso y ajustó el caño que goteaba. El coordinador revisará el lavadero antes del primer recreo de mañana.'
        WHEN 10 THEN 'El grupo acordó dividir la exposición en dos partes y completar juntos la ficha. El viernes 27 de noviembre, el tutor escuchará el ensayo de ambos estudiantes.'
        WHEN 11 THEN 'La subdirectora recorrió la entrada con el auxiliar después del traslado de las bancas. El acceso quedó libre y se dio por concluida la intervención.' END,
    strftime('%Y-%m-%dT%H:%M:%fZ', i.registrada_en, '+30 minutes'), strftime('%Y-%m-%dT%H:%M:%fZ', i.registrada_en, '+35 minutes'), i.id_registrador,
    CASE WHEN i.estado = 'en_seguimiento' THEN date(i.registrada_en, '+1 day') END
FROM incidencias i WHERE i.estado IN ('en_seguimiento', 'cerrada');
INSERT INTO historial (id_actor, id_rol_actor, ocurrido_en, accion, id_incidencia, id_version, motivo)
SELECT id_registrador, id_rol_registrador, SYSUTCDATETIME(), 'registro_inicial_incidencia', id, id_version_vigente,
    'Registro inicial del expediente y su seguimiento.'
FROM incidencias;

DROP TABLE fechas;
DROP TABLE casos;
DROP TABLE alumnos;
DROP TABLE personal;
