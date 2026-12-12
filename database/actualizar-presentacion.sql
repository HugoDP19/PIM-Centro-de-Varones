-- Se ejecuta exclusivamente desde scripts/actualizar-presentacion.js, después del respaldo.
-- Actualización única de la colección local conocida; nunca de una instalación institucional.
SET XACT_ABORT ON;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
BEGIN TRY
BEGIN TRANSACTION;
DECLARE @bloqueo INT;
EXEC @bloqueo = sys.sp_getapplock @Resource=N'actualizacion_presentacion',
    @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=0;
IF @bloqueo < 0 THROW 51000, N'Otra actualización está en curso.', 1;

-- DATOS_PERSONAL
-- DATOS_ALUMNOS
-- Reconstruye los segundos nombres de la colección original para cotejar cada identidad.
UPDATE @alumnos SET nombres = LEFT(nombres, CHARINDEX(N' ', nombres)) +
    CASE WHEN codigo <= N'EST-2026-00033' THEN N'Andrés'
         WHEN codigo <= N'EST-2026-00066' THEN N'Gabriel' ELSE N'David' END;

IF (SELECT COUNT(*) FROM personas WITH (TABLOCKX)) <> 106
    OR (SELECT COUNT(*) FROM estudiantes WITH (TABLOCKX)) <> 99
    OR (SELECT COUNT(*) FROM usuarios WITH (TABLOCKX)) <> 7
    OR (SELECT COUNT(*) FROM aulas WITH (TABLOCKX)) <> 33
    OR (SELECT COUNT(*) FROM matriculas WITH (TABLOCKX)) <> 99
    OR EXISTS (SELECT 1 FROM incidencias WITH (TABLOCKX))
    OR EXISTS (SELECT 1 FROM estudiantes_apoderados WITH (TABLOCKX))
    OR EXISTS (SELECT 1 FROM historial WHERE accion=N'actualizacion_presentacion_2026')
    OR (SELECT COUNT(*) FROM historial WHERE accion=N'carga_alumno_ficticio') <> 99
    OR (SELECT COUNT(*) FROM historial WHERE accion=N'provision_inicial_demo') <> 7
    THROW 51000, N'La base no coincide con la colección local de demostración pendiente.', 1;

DECLARE @equivalencias TABLE (anterior NVARCHAR(30) PRIMARY KEY, nuevo NVARCHAR(30), id BIGINT);
INSERT INTO @equivalencias
SELECT CONCAT(N'DEMO-', CASE a.nivel WHEN N'primaria' THEN N'P' ELSE N'S' END,
    a.grado, a.seccion, N'-', (CONVERT(INT, RIGHT(a.codigo, 5)) - 1) % 3 + 1), a.codigo, p.id
FROM @alumnos a JOIN personas p ON p.codigo_interno = CONCAT(N'DEMO-',
    CASE a.nivel WHEN N'primaria' THEN N'P' ELSE N'S' END,
    a.grado, a.seccion, N'-', (CONVERT(INT, RIGHT(a.codigo, 5)) - 1) % 3 + 1)
JOIN estudiantes e ON e.id_persona=p.id AND e.codigo_estudiante=p.codigo_interno
JOIN matriculas m ON m.id_estudiante=p.id AND m.fecha_inicio='20260302' AND m.fecha_fin IS NULL
JOIN aulas aula ON aula.id=m.id_aula AND aula.anio_lectivo=2026 AND aula.activo=1
    AND aula.nivel=a.nivel AND aula.grado=a.grado AND aula.seccion=a.seccion
WHERE p.nombres=a.nombres AND p.apellidos=a.apellidos AND p.numero_documento=a.dni
    AND p.tipo_documento=N'DNI' AND p.pais_documento='PE' AND p.es_personal=0;
IF (SELECT COUNT(*) FROM @equivalencias) <> 99
    OR (SELECT COUNT(*) FROM @personal inicial JOIN usuarios u ON u.nombre_usuario=inicial.usuario
        JOIN roles r ON r.id=u.id_rol AND r.codigo=inicial.rol
        JOIN personas p ON p.id=u.id_persona AND p.nombres=inicial.nombres AND p.apellidos=inicial.apellidos
        WHERE p.codigo_interno LIKE N'DEMO-PER-%' AND p.es_personal=1) <> 7
    THROW 51000, N'Las identidades o matrículas cambiaron; no se aplicará la actualización.', 1;

DECLARE @tipos TABLE (categoria NVARCHAR(30), anterior NVARCHAR(100), nuevo NVARCHAR(100), minimo INT);
INSERT INTO @tipos VALUES
    (N'convivencia', N'Desacuerdo por los turnos', N'Desacuerdo durante una actividad grupal', 1),
    (N'disciplina', N'Interrupcion durante la lectura', N'Incumplimiento de acuerdos durante una actividad escolar', 1),
    (N'salud', N'Malestar durante la clase', N'Malestar durante la jornada', 1),
    (N'seguridad', N'Baldosa suelta en el patio', N'Riesgo en un espacio del colegio', 0),
    (N'bienes', N'Material de aula deteriorado', N'Daño o pérdida de material escolar', 1),
    (N'proteccion_estudiantil', N'Solicitud de apoyo en tutoria', N'Solicitud de apoyo reservado', 1);
IF (SELECT COUNT(*) FROM tipos_incidencia WITH (TABLOCKX)) <> 7
    OR (SELECT COUNT(*) FROM tipos_incidencia t JOIN @tipos esperado
        ON t.categoria=esperado.categoria AND t.nombre=esperado.anterior
        AND t.minimo_estudiantes=esperado.minimo AND t.activo=1) <> 6
    OR NOT EXISTS (SELECT 1 FROM tipos_incidencia WHERE categoria=N'disciplina'
        AND nombre=N'Otro hecho de la categoría' AND minimo_estudiantes=1 AND activo=1)
    THROW 51000, N'El catálogo local cambió; no se aplicará la actualización.', 1;

UPDATE p SET codigo_interno=e.nuevo FROM personas p JOIN @equivalencias e ON e.id=p.id;
UPDATE estudiante SET codigo_estudiante=e.nuevo
FROM estudiantes estudiante JOIN @equivalencias e ON e.id=estudiante.id_persona;
UPDATE p SET codigo_interno=N'CV-' + u.nombre_usuario
FROM personas p JOIN usuarios u ON u.id_persona=p.id;
UPDATE t SET nombre=esperado.nuevo
FROM tipos_incidencia t JOIN @tipos esperado ON t.categoria=esperado.categoria AND t.nombre=esperado.anterior;

-- DATOS_APODERADOS
-- DATOS_CASOS

INSERT INTO historial (id_actor, id_rol_actor, ocurrido_en, accion, motivo, valor_anterior, valor_nuevo)
SELECT id, id_rol, SYSUTCDATETIME(), N'actualizacion_presentacion_2026',
    N'Actualización autorizada del entorno de demostración, con respaldo previo. Identidades y relatos inventados; no son hechos institucionales.',
    (SELECT anterior, id FROM @equivalencias ORDER BY id FOR JSON PATH),
    (SELECT nuevo, id FROM @equivalencias ORDER BY id FOR JSON PATH)
FROM usuarios WHERE nombre_usuario=N'hugodp19';
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, NO_INFOMSGS;
COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
