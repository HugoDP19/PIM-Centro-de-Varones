-- Solo cambia los códigos de las siete identidades conocidas; conserva cuentas y claves numéricas.
SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM historial WHERE accion IN
    (N'actualizacion_presentacion_2026', N'instalacion_salon_completa'))
    THROW 51000, N'Se requiere una instalación de demostración identificada.', 1;
DECLARE @personal TABLE (usuario NVARCHAR(60) PRIMARY KEY);
INSERT INTO @personal VALUES (N'rsalazar'),(N'mhuaman'),(N'jparedes'),(N'lramos'),
    (N'ctorres'),(N'hugodp19'),(N'rvega');
IF (SELECT COUNT(*) FROM @personal listado JOIN usuarios u WITH (UPDLOCK,HOLDLOCK)
    ON u.nombre_usuario=listado.usuario JOIN personas p WITH (UPDLOCK,HOLDLOCK) ON p.id=u.id_persona
    WHERE p.es_personal=1 AND p.codigo_interno IN (N'PER-'+u.nombre_usuario,N'CV-'+u.nombre_usuario)) <> 7
    THROW 51000, N'Las identidades conocidas cambiaron; no se actualizan automáticamente.', 1;
INSERT INTO historial (id_actor,id_rol_actor,ocurrido_en,accion,id_persona,campo,valor_anterior,valor_nuevo,motivo)
SELECT actor.id,actor.id_rol,SYSUTCDATETIME(),N'codigo_personal_actualizado',p.id,N'codigo_interno',
    p.codigo_interno,N'CV-'+u.nombre_usuario,N'Normalización autorizada de códigos; se conserva la identidad.'
FROM @personal listado JOIN usuarios u ON u.nombre_usuario=listado.usuario
JOIN personas p ON p.id=u.id_persona CROSS JOIN usuarios actor
WHERE actor.nombre_usuario=N'hugodp19' AND p.codigo_interno=N'PER-'+u.nombre_usuario;
UPDATE p SET codigo_interno=N'CV-'+u.nombre_usuario
FROM @personal listado JOIN usuarios u ON u.nombre_usuario=listado.usuario
JOIN personas p ON p.id=u.id_persona WHERE p.codigo_interno=N'PER-'+u.nombre_usuario;
COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
