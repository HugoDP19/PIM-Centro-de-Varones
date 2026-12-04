import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { once } from 'node:events';
import { randomBytes, createHash } from 'node:crypto';
import { administrar } from '../scripts/administrar.js';
import { generarAccesos, sqlInicializarAccesos } from '../scripts/inicializar-salon.js';
import { verificarEsquema } from '../scripts/preparar.js';
import { createDatabasePool } from '../src/database.js';
import { createApp } from '../src/app.js';

async function huellaDatos(pool) {
  const [tablas] = await pool.execute('SELECT name FROM sys.tables ORDER BY name');
  const resumen = createHash('sha256');
  for (const { name } of tablas) {
    const [filas] = await pool.execute('SELECT * FROM [' + name + ']');
    resumen.update(JSON.stringify([name, filas.map((f) => JSON.stringify(f)).sort()]));
  }
  return resumen.digest('hex');
}

// Prueba el SQL entregable completo, sin cargar los fixtures de la suite funcional.
export async function verificarInstalacion(t) {
  await t.test('instalación de salón desde cero, protección y accesos reales', async (t) => {
    const nombre = 'sice_test_' + randomBytes(8).toString('hex');
    const servidor = await administrar(
      "SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128));"
    );
    const accesos = await generarAccesos();
    let identidad, pool, server;
    try {
      await administrar('CREATE DATABASE [' + nombre + '] COLLATE Latin1_General_100_CI_AI_SC;');
      identidad = await administrar(
        "SELECT CONCAT(database_id,'|',CONVERT(VARCHAR(33),create_date,126)) FROM sys.databases WHERE name=N'" +
          nombre +
          "';"
      );
      const esquema = (await readFile(new URL('../database/schema.sql', import.meta.url), 'utf8'))
        .replaceAll("N'SICE'", "N'" + nombre + "'")
        .replaceAll('[SICE]', '[' + nombre + ']');
      await administrar(esquema);
      const inicializacion = await sqlInicializarAccesos(accesos);
      await administrar(inicializacion, nombre);
      pool = createDatabasePool({
        ...process.env,
        DB_NAME: nombre,
        DB_USER: accesos.usuarioSql,
        DB_PASSWORD: accesos.claveSql
      });

      await t.test('22 tablas y datos de exposición completos', async () => {
        assert.deepEqual(await verificarEsquema(pool), {
          tablas: 22,
          columnas: 225,
          clavesForaneas: 76,
          checks: 148
        });
        const [[totales]] = await pool.execute(`SELECT
          (SELECT COUNT(*) FROM usuarios WHERE activo=1) AS usuarios,
          (SELECT COUNT(*) FROM estudiantes) AS alumnos,
          (SELECT COUNT(*) FROM aulas) AS aulas,
          (SELECT COUNT(*) FROM incidencias) AS incidencias,
          (SELECT COUNT(*) FROM incidencias WHERE estado='borrador') AS borradores,
          (SELECT COUNT(*) FROM autorizaciones_cuentas) AS autorizaciones`);
        assert.deepEqual(totales, {
          usuarios: 7,
          alumnos: 99,
          aulas: 33,
          incidencias: 12,
          borradores: 3,
          autorizaciones: 0
        });
        const [estados] = await pool.execute(
          'SELECT estado, COUNT(*) AS cantidad FROM incidencias GROUP BY estado'
        );
        assert.deepEqual(Object.fromEntries(estados.map((fila) => [fila.estado, fila.cantidad])), {
          confirmada: 6,
          borrador: 3,
          en_seguimiento: 2,
          cerrada: 1
        });
        const [aulas] = await pool.execute(
          'SELECT id_aula,COUNT(*) AS cantidad FROM matriculas GROUP BY id_aula'
        );
        assert.equal(aulas.length, 33);
        assert.ok(aulas.every((a) => a.cantidad === 3));
        const [alumnos] = await pool.execute('SELECT * FROM dbo.v_estudiantes');
        assert.equal(alumnos.length, 99);
        const alumno = alumnos.find((a) => a.codigo_estudiante === 'DEMO-P1B-2');
        assert.equal(alumno.nombres, 'Nicolás Andrés');
        assert.equal(alumno.apellidos, 'Chávez Castillo');
        assert.equal(
          await administrar("SELECT N'Nicolás Andrés Chávez';", nombre),
          'Nicolás Andrés Chávez'
        );
        assert.equal(new Set(alumnos.map((a) => a.nombres + ' ' + a.apellidos)).size, 99);
        assert.equal(new Set(alumnos.map((a) => a.apellidos)).size, 99);
        assert.equal(new Set(alumnos.map((a) => a.numero_documento)).size, 99);
        assert.ok(
          alumnos.every(
            (a) =>
              a.tipo_documento === 'DNI' &&
              a.pais_documento === 'PE' &&
              /^\d{8}$/.test(a.numero_documento)
          )
        );
        assert.equal(
          await administrar('DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, NO_INFOMSGS;', nombre),
          ''
        );
      });

      await t.test('repetir esquema o inicialización no cambia los datos', async () => {
        const antes = await huellaDatos(pool);
        await assert.rejects(administrar(esquema));
        await assert.rejects(administrar(inicializacion, nombre));
        assert.equal(await huellaDatos(pool), antes);
      });

      await t.test('conexión de aplicación sin DDL ni modificación de historial', async () => {
        await assert.rejects(pool.execute('CREATE TABLE no_permitida (id INT)'));
        await assert.rejects(pool.execute('UPDATE historial SET motivo=motivo WHERE 1=0'));
        await assert.rejects(pool.execute('DELETE FROM incidencias WHERE 1=0'));
      });

      const origin = 'http://127.0.0.1:3000';
      server = createApp({ pool, origin }).listen(0, '127.0.0.1');
      await once(server, 'listening');
      const base = `http://127.0.0.1:${server.address().port}/api/`;
      const cookies = {};
      const peticion = (ruta, usuario, metodo = 'GET', cuerpo) =>
        fetch(base + ruta, {
          method: metodo,
          headers: {
            Cookie: cookies[usuario] || '',
            Origin: origin,
            'Content-Type': 'application/json',
            'X-SICE-Request': '1'
          },
          body: cuerpo === undefined ? undefined : JSON.stringify(cuerpo)
        });

      await t.test('las siete cuentas entran y respetan los seis roles', async () => {
        const casosVisibles = {
          rsalazar: 9,
          mhuaman: 9,
          jparedes: 7,
          lramos: 2,
          ctorres: 2,
          rvega: 2
        };
        const roles = [
          'director',
          'subdirector',
          'coordinador_tutoria',
          'docente',
          'auxiliar',
          'administrador',
          'docente'
        ];
        for (const [i, { usuario }] of accesos.usuarios.entries()) {
          const login = await peticion('auth/login', usuario, 'POST', {
            usuario,
            contrasena: Object.values(accesos.claves)[i]
          });
          assert.equal(login.status, 200, usuario);
          assert.equal((await login.json()).usuario.rol, roles[i]);
          cookies[usuario] = login.headers.get('set-cookie').split(';')[0];
          const lista = await peticion('incidencias', usuario);
          assert.equal(lista.status, usuario === 'hugodp19' ? 403 : 200);
          if (usuario !== 'hugodp19') {
            assert.equal((await lista.json()).paginacion.total, casosVisibles[usuario], usuario);
          }
        }
      });

      await t.test('director ve nueve casos y exporta las seis categorías', async () => {
        const busqueda = await peticion('estudiantes?buscar=90000001', 'rsalazar');
        assert.equal(busqueda.status, 200);
        const encontrado = await busqueda.json();
        assert.equal(encontrado.estudiantes.length, 1);
        assert.equal(encontrado.estudiantes[0].numero_documento, '90000001');
        const lista = await (await peticion('incidencias', 'rsalazar')).json();
        assert.equal(lista.paginacion.total, 9);
        const [casos] = await pool.execute(`SELECT i.id,t.categoria FROM incidencias i
          JOIN versiones_incidencia v ON v.id=i.id_version_vigente
          JOIN tipos_incidencia t ON t.id=v.id_tipo WHERE i.estado<>'borrador'`);
        assert.equal(new Set(casos.map((c) => c.categoria)).size, 6);
        for (const caso of casos) {
          const pdf = await peticion(`incidencias/${caso.id}/pdf`, 'rsalazar');
          assert.equal(pdf.status, 200);
          assert.equal(
            Buffer.from(await pdf.arrayBuffer())
              .subarray(0, 5)
              .toString(),
            '%PDF-'
          );
        }
        const [[cuenta]] = await pool.execute(`SELECT COUNT(*) AS cantidad FROM incidencias i
          JOIN usuarios u ON u.id=i.id_registrador WHERE u.nombre_usuario='hugodp19'`);
        assert.equal(cuenta.cantidad, 0);
      });

      await t.test('cada propietario puede completar su borrador de exposición', async () => {
        for (const usuario of ['lramos', 'ctorres', 'rvega']) {
          const lista = await (await peticion('incidencias', usuario)).json();
          const borrador = lista.incidencias.find((i) => i.estado === 'borrador');
          assert.ok(borrador, usuario);
          const confirmacion = await peticion(
            `incidencias/${borrador.id}/confirmar`,
            usuario,
            'POST',
            {}
          );
          assert.equal(confirmacion.status, 200, usuario);
        }
      });
    } finally {
      if (server) {
        await new Promise((resolve) => server.close(resolve));
      }
      if (pool) {
        await pool.end();
      }
      if (identidad) {
        assert.match(nombre, /^sice_test_[a-f0-9]{16}$/);
        assert.equal(
          await administrar("SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128));"),
          servidor
        );
        assert.equal(
          await administrar(
            "SELECT CONCAT(database_id,'|',CONVERT(VARCHAR(33),create_date,126)) FROM sys.databases WHERE name=N'" +
              nombre +
              "';"
          ),
          identidad
        );
        await administrar('DROP DATABASE [' + nombre + '];');
        await administrar(
          "IF SUSER_ID(N'" +
            accesos.usuarioSql +
            "') IS NOT NULL DROP LOGIN [" +
            accesos.usuarioSql +
            '];'
        );
      }
    }
  });
}
