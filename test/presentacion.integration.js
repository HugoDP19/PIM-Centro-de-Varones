import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { randomBytes, createHash } from 'node:crypto';
import { administrar } from '../scripts/administrar.js';
import { sqlActualizarPresentacion } from '../scripts/actualizar-presentacion.js';
import { generarAccesos, sqlInicializarAccesos } from '../scripts/inicializar-salon.js';
import { createDatabasePool } from '../src/database.js';

// Recrea solo en una base propia el estado anterior de la colección local.
async function esquemaAnterior(nombre) {
  let sql = await readFile(new URL('../database/schema.sql', import.meta.url), 'utf8');
  for (const bloque of ['APODERADOS', 'CASOS']) {
    sql = sql.replace(new RegExp('-- INICIO_' + bloque + '[\\s\\S]*?-- FIN_' + bloque), '');
  }
  sql = sql.replace('-- FIN_ALUMNOS', `UPDATE @alumnos SET
    nombres=CONCAT(LEFT(nombres,CHARINDEX(N' ',nombres)),CASE (CONVERT(INT,RIGHT(codigo,5))-1)/33
      WHEN 0 THEN N'Andrés' WHEN 1 THEN N'Gabriel' ELSE N'David' END),
    codigo=CONCAT(N'DEMO-',
    CASE nivel WHEN N'primaria' THEN N'P' ELSE N'S' END, grado,seccion,N'-',
    (CONVERT(INT,RIGHT(codigo,5))-1)%3+1);`);
  sql = sql.replaceAll("N'CV-'", "N'DEMO-PER-'");
  for (const [nuevo, anterior] of [
    ['Desacuerdo durante una actividad grupal', 'Desacuerdo por los turnos'],
    ['Incumplimiento de acuerdos durante una actividad escolar', 'Interrupcion durante la lectura'],
    ['Malestar durante la jornada', 'Malestar durante la clase'],
    ['Riesgo en un espacio del colegio', 'Baldosa suelta en el patio'],
    ['Daño o pérdida de material escolar', 'Material de aula deteriorado'],
    ['Solicitud de apoyo reservado', 'Solicitud de apoyo en tutoria']
  ]) sql = sql.replace(nuevo, anterior);
  sql = sql.replace('COMMIT TRANSACTION;', `
INSERT INTO tipos_incidencia (categoria,nombre,minimo_estudiantes,activo)
VALUES (N'disciplina',N'Otro hecho de la categoría',1,1);
INSERT INTO historial (id_actor,id_rol_actor,ocurrido_en,accion)
SELECT u.id,u.id_rol,SYSUTCDATETIME(),N'carga_alumno_ficticio'
FROM usuarios u CROSS JOIN estudiantes e WHERE u.nombre_usuario=N'hugodp19';
INSERT INTO historial (id_actor,id_rol_actor,ocurrido_en,accion)
SELECT id,id_rol,SYSUTCDATETIME(),N'provision_inicial_demo' FROM usuarios;
COMMIT TRANSACTION;`);
  return sql.replaceAll("N'SICE'", "N'" + nombre + "'").replaceAll('[SICE]', '[' + nombre + ']');
}

async function huella(pool, tablas) {
  const hash = createHash('sha256');
  for (const tabla of tablas) {
    assert.match(tabla, /^[a-z_]+$/);
    const [filas] = await pool.execute('SELECT * FROM [' + tabla + ']');
    hash.update(JSON.stringify([tabla, filas.map((f) => JSON.stringify(f)).sort()]));
  }
  return hash.digest('hex');
}

export async function verificarActualizacionPresentacion(t) {
  await t.test('actualización única de la colección anterior con conservación y rollback', async () => {
    const nombre = 'sice_test_' + randomBytes(8).toString('hex');
    const accesos = await generarAccesos();
    const servidor = await administrar("SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128));");
    let identidad, pool;
    try {
      await administrar('CREATE DATABASE [' + nombre + '] COLLATE Latin1_General_100_CI_AI_SC;');
      identidad = await administrar("SELECT CONCAT(database_id,'|',CONVERT(VARCHAR(33),create_date,126)) FROM sys.databases WHERE name=N'" + nombre + "';");
      await administrar(await esquemaAnterior(nombre));
      await administrar(await sqlInicializarAccesos(accesos), nombre);
      pool = createDatabasePool({ ...process.env, DB_NAME: nombre, DB_USER: accesos.usuarioSql, DB_PASSWORD: accesos.claveSql });
      const [tablas] = await pool.execute('SELECT name FROM sys.tables ORDER BY name');
      const todas = tablas.map((t) => t.name);
      const protegidas = todas.filter((t) => !['personas', 'estudiantes', 'estudiantes_apoderados',
        'tipos_incidencia', 'incidencias', 'versiones_incidencia', 'involucrados', 'actuaciones', 'historial'].includes(t));
      const antes = await huella(pool, todas);
      const preservadas = await huella(pool, protegidas);
      const [historial] = await pool.execute('SELECT * FROM historial ORDER BY id');
      const sql = await sqlActualizarPresentacion();
      await assert.rejects(administrar(sql.replace('DECLARE @casos TABLE', "THROW 51000, N'Interrupción controlada de prueba.', 1; DECLARE @casos TABLE"), nombre));
      assert.equal(await huella(pool, todas), antes, 'Una interrupción debe revertir también códigos y apoderados.');
      await pool.execute("UPDATE personas SET nombres=N'Identidad cambiada' WHERE codigo_interno=N'DEMO-P1A-1'");
      const modificada = await huella(pool, todas);
      await assert.rejects(administrar(sql, nombre));
      assert.equal(await huella(pool, todas), modificada);
      await pool.execute("UPDATE personas SET nombres=N'Diego Andrés' WHERE codigo_interno=N'DEMO-P1A-1'");
      await administrar(sql, nombre);
      assert.equal(await huella(pool, protegidas), preservadas);
      const [historialConservado] = await pool.execute('SELECT * FROM historial WHERE id <= ? ORDER BY id', [historial.at(-1).id]);
      assert.deepEqual(historialConservado, historial);
      const [[cantidades]] = await pool.execute(`SELECT (SELECT COUNT(*) FROM estudiantes) alumnos,
        (SELECT COUNT(*) FROM estudiantes_apoderados) apoderados, (SELECT COUNT(*) FROM incidencias) incidencias,
        (SELECT COUNT(*) FROM personas WHERE codigo_interno LIKE 'DEMO-%') etiquetas`);
      assert.deepEqual(cantidades, { alumnos: 99, apoderados: 99, incidencias: 12, etiquetas: 0 });
      const despues = await huella(pool, todas);
      await assert.rejects(administrar(sql, nombre));
      assert.equal(await huella(pool, todas), despues);
      const normalizar = await readFile(new URL('../database/actualizar-codigos-personal.sql', import.meta.url), 'utf8');
      await pool.execute("UPDATE personas SET codigo_interno=REPLACE(codigo_interno,'CV-','PER-') WHERE es_personal=1");
      await administrar(normalizar, nombre);
      const [codigos] = await pool.execute('SELECT p.codigo_interno,u.nombre_usuario FROM usuarios u JOIN personas p ON p.id=u.id_persona');
      assert.ok(codigos.every((p) => p.codigo_interno === 'CV-' + p.nombre_usuario));
      assert.equal(await huella(pool, protegidas), preservadas);
      const normalizada = await huella(pool, todas);
      await administrar(normalizar, nombre);
      assert.equal(await huella(pool, todas), normalizada, 'Repetir la normalización no agrega auditoría ni cambia códigos.');
      assert.equal(await administrar('DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, NO_INFOMSGS;', nombre), '');
    } finally {
      if (pool) await pool.end();
      if (identidad) {
        assert.match(nombre, /^sice_test_[a-f0-9]{16}$/);
        assert.equal(await administrar("SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128));"), servidor);
        assert.equal(await administrar("SELECT CONCAT(database_id,'|',CONVERT(VARCHAR(33),create_date,126)) FROM sys.databases WHERE name=N'" + nombre + "';"), identidad);
        await administrar('DROP DATABASE [' + nombre + '];');
        await administrar("IF SUSER_ID(N'" + accesos.usuarioSql + "') IS NOT NULL DROP LOGIN [" + accesos.usuarioSql + '];');
      }
    }
  });
}
