USE [SICE];
GO

SELECT
    u.id AS id_usuario,
    u.nombre_usuario AS usuario,
    CONCAT(p.nombres, N' ', p.apellidos) AS nombre_completo,
    r.nombre AS rol,
    CASE u.activo WHEN 1 THEN N'Activo' ELSE N'Inactivo' END AS estado_cuenta
FROM dbo.usuarios AS u
INNER JOIN dbo.personas AS p ON p.id = u.id_persona
INNER JOIN dbo.roles AS r ON r.id = u.id_rol
ORDER BY r.nombre, p.apellidos, p.nombres;

SELECT
    e.codigo_estudiante AS codigo,
    CONCAT(p.nombres, N' ', p.apellidos) AS nombre_completo,
    CASE e.activo WHEN 1 THEN N'Activo' ELSE N'Inactivo' END AS estado_estudiante,
    a.anio_lectivo,
    a.nivel,
    a.grado,
    a.seccion,
    m.fecha_inicio AS inicio_matricula,
    m.fecha_fin AS fin_matricula
FROM dbo.estudiantes AS e
INNER JOIN dbo.personas AS p ON p.id = e.id_persona
LEFT JOIN dbo.matriculas AS m ON m.id_estudiante = e.id_persona
LEFT JOIN dbo.aulas AS a ON a.id = m.id_aula
ORDER BY a.anio_lectivo DESC, a.nivel, a.grado, a.seccion, p.apellidos, p.nombres;
