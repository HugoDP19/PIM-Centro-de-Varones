import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, stat, unlink, rmdir } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { once } from 'node:events';
import { abrirDemo, claves } from '../src/sqlite.js';
import { transaccion } from '../src/consultas.js';
import { createApp } from '../src/app.js';

test('Paridad del adaptador SQLite', async (t) => {
  process.env.NODE_ENV = 'development';
  const carpeta = await mkdtemp(join(tmpdir(), 'sice-paridad-'));
  const archivo = join(carpeta, 'prueba.sqlite');
  const pool = await abrirDemo(archivo);
  const identidad = await stat(archivo);
  t.after(async () => {
    await pool.end();
    assert.equal((await stat(archivo)).ino, identidad.ino);
    await unlink(archivo);
    await rmdir(carpeta);
  });

  await t.test('BIGINT conserva todos los dígitos en consultas e inserciones', async () => {
    const id = '9223372036854775806';
    const db = await pool.getConnection();
    try {
      await db.beginTransaction();
      const [[persona]] = await db.execute(`INSERT INTO personas
        (id, codigo_interno, nombres, apellidos, es_personal, activo)
        VALUES (?, 'PARIDAD-BIGINT', 'Ana', 'Prueba', 0, 1) RETURNING id`, [id]);
      assert.equal(persona.id, id);
      const [[leida]] = await db.execute('SELECT id, activo FROM personas WHERE id = ?', [id]);
      assert.equal(leida.id, id);
      assert.equal(leida.activo, 1);
    } finally {
      await db.rollback();
      db.release();
    }
  });

  await t.test('las consultas transaccionales rechazan de forma asíncrona y permiten rollback', async () => {
    await transaccion(pool, async (db) => {
      await assert.rejects(db.execute('UPDATE usuarios SET activo = 9'), /CHECK/);
    });
  });

  await t.test('reabrir una base existente restaura la protección sin borrar registros', async () => {
    const [[antes]] = await pool.execute('SELECT count(*) AS cantidad FROM historial');
    await pool.execute('DROP TRIGGER conservar_auditoria');
    await pool.execute('ANALYZE');
    const segunda = await abrirDemo(archivo);
    try {
      await assert.rejects(segunda.execute('UPDATE historial SET motivo = NULL'), /protegido/);
      await assert.rejects(segunda.execute('DELETE FROM incidencias'), /protegido/);
      const [[despues]] = await segunda.execute('SELECT count(*) AS cantidad FROM historial');
      assert.equal(despues.cantidad, antes.cantidad);
    } finally {
      await segunda.end();
    }
  });

  await t.test('revocación y confirmación concurrentes conservan ambos órdenes de escritura', async () => {
    const origin = 'http://127.0.0.1:3000';
    const app = createApp({ pool, origin });
    let llegaron = 0;
    let avisar;
    // Observa la entrada HTTP antes de que la petición espere la conexión reservada.
    const { createServer } = await import('node:http');
    const server = createServer((req, res) => { llegaron++; avisar?.(); app(req, res); });
    server.listen(0, '127.0.0.1');
    await once(server, 'listening');
    const base = `http://127.0.0.1:${server.address().port}/api/`;
    let cookie;
    const pedir = (ruta, body) => fetch(base + ruta, {
      method: 'POST', headers: { Origin: origin, 'Content-Type': 'application/json', 'X-SICE-Request': '1', Cookie: cookie || '' },
      body: JSON.stringify(body)
    });
    const login = async () => {
      const r = await pedir('auth/login', { usuario: 'lramos', contrasena: claves.lramos });
      assert.equal(r.status, 200);
      cookie = r.headers.get('set-cookie').split(';')[0];
    };
    const esperarEntrada = (numero) => new Promise((resolve) => {
      const comprobar = () => { if (llegaron >= numero) { avisar = null; resolve(); } };
      avisar = comprobar;
      comprobar();
    });
    try {
      await login();
      const [[usuario]] = await pool.execute("SELECT id FROM usuarios WHERE nombre_usuario = 'lramos'");
      // Una revocación confirmada antes de liberar la conexión impide confirmar el borrador.
      const db = await pool.getConnection();
      let intento;
      try {
        await db.beginTransaction();
        const entrada = esperarEntrada(llegaron + 1);
        intento = pedir('incidencias/7/confirmar', {});
        await entrada;
        await db.execute('UPDATE usuarios SET activo = 0 WHERE id = ?', [usuario.id]);
        await db.execute('DELETE FROM sesiones WHERE id_usuario = ?', [usuario.id]);
        await db.commit();
      } finally {
        await db.rollback();
        db.release();
      }
      assert.equal((await intento).status, 401);
      const [[borrador]] = await pool.execute('SELECT estado FROM incidencias WHERE id = 7');
      assert.equal(borrador.estado, 'borrador');
      await pool.execute('UPDATE usuarios SET activo = 1 WHERE id = ?', [usuario.id]);
      await login();
      // Al obtener primero la transacción de confirmación, la revocación debe esperar su commit.
      const conectar = pool.getConnection.bind(pool);
      let liberarConfirmacion;
      let confirmarReservada;
      const reservada = new Promise((resolve) => { confirmarReservada = resolve; });
      const continuar = new Promise((resolve) => { liberarConfirmacion = resolve; });
      pool.getConnection = async () => {
        const conexion = await conectar();
        pool.getConnection = conectar;
        const commit = conexion.commit;
        conexion.commit = async () => { confirmarReservada(); await continuar; await commit(); };
        return conexion;
      };
      const confirmacion = pedir('incidencias/7/confirmar', {});
      await reservada;
      const desactivacion = transaccion(pool, async (conexion) => {
        await conexion.execute('UPDATE usuarios SET activo = 0 WHERE id = ?', [usuario.id]);
        await conexion.execute('DELETE FROM sesiones WHERE id_usuario = ?', [usuario.id]);
      });
      liberarConfirmacion();
      assert.equal((await confirmacion).status, 200);
      await desactivacion;
      const [[confirmada]] = await pool.execute('SELECT estado FROM incidencias WHERE id = 7');
      assert.equal(confirmada.estado, 'confirmada');
      assert.equal((await pedir('incidencias/7/actuaciones', {})).status, 401);
    } finally {
      await new Promise((resolve) => server.close(resolve));
    }
  });
});
