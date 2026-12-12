import test from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { randomUUID } from 'node:crypto';
import { mkdtemp, unlink, rmdir } from 'node:fs/promises';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { getDocument } from 'pdfjs-dist/legacy/build/pdf.mjs';
import { createApp } from '../src/app.js';
import { abrirDemo, claves } from '../src/sqlite.js';
import { transaccion } from '../src/consultas.js';

test('SQLite local con datos ficticios y los seis roles', async (t) => {
  process.env.NODE_ENV = 'development';
  const carpeta = await mkdtemp(join(tmpdir(), 'sice-local-'));
  const archivo = join(carpeta, 'escolar.sqlite');
  let pool = await abrirDemo(archivo);
  const origin = 'http://127.0.0.1:3000';
  const server = createApp({ pool, origin }).listen(0, '127.0.0.1');
  await once(server, 'listening');
  t.after(async () => {
    await new Promise((resolve) => server.close(resolve));
    await pool.end();
    await unlink(archivo);
    await rmdir(carpeta);
  });
  const base = `http://127.0.0.1:${server.address().port}`;
  const cookies = {};
  const pedir = (ruta, usuario, cuerpo, cabeceras = {}) => fetch(base + '/api/' + ruta, {
    method: cuerpo ? 'POST' : 'GET',
    headers: {
      Origin: origin, 'Content-Type': 'application/json', 'X-SICE-Request': '1',
      Cookie: cookies[usuario] || '', ...cabeceras
    },
    body: cuerpo ? JSON.stringify(cuerpo) : undefined
  });
  async function datos(ruta, usuario, cuerpo, estado = 200) {
    const respuesta = await pedir(ruta, usuario, cuerpo);
    const json = await respuesta.json();
    assert.equal(respuesta.status, estado, ruta + ' ' + (json.error || ''));
    return json;
  }

  await t.test('estructura, relaciones y reversión de una escritura inválida', async () => {
    const [[totales]] = await pool.execute(`SELECT
      (SELECT count(*) FROM sqlite_schema WHERE type='table') AS tablas,
      (SELECT count(*) FROM estudiantes) AS alumnos,
      (SELECT count(*) FROM estudiantes_apoderados) AS apoderados,
      (SELECT count(*) FROM matriculas) AS matriculas,
      (SELECT count(*) FROM actuaciones) AS actuaciones`);
    assert.deepEqual({ ...totales }, { tablas: 22, alumnos: 99, apoderados: 99, matriculas: 99, actuaciones: 3 });
    await assert.rejects(transaccion(pool, async (db) => {
      await db.execute('UPDATE usuarios SET activo = 0');
      await db.execute('UPDATE usuarios SET id_rol = 999');
    }), /FOREIGN KEY/);
    await assert.rejects(pool.execute('UPDATE usuarios SET activo = 3'), /CHECK/);
    await assert.rejects(pool.execute('UPDATE historial SET motivo = NULL'), /protegido/);
    await assert.rejects(pool.execute('DELETE FROM incidencias'), /protegido/);
    const [[estructura]] = await pool.execute(`SELECT
      (SELECT count(*) FROM sqlite_schema s, pragma_table_info(s.name) WHERE s.type='table') AS columnas,
      (SELECT count(*) FROM (SELECT s.name, fk.id FROM sqlite_schema s, pragma_foreign_key_list(s.name) fk
       WHERE s.type='table' GROUP BY s.name, fk.id)) AS relaciones`);
    assert.equal(estructura.columnas, 225);
    assert.equal(estructura.relaciones, 76);
    assert.deepEqual(await pool.execute('PRAGMA foreign_key_check'), [[]]);
  });

  await t.test('accesos, visibilidad, reserva y protección de origen', async () => {
    const visibilidad = {
      rsalazar: ['director', 9], mhuaman: ['subdirector', 9], jparedes: ['coordinador_tutoria', 7],
      lramos: ['docente', 2], ctorres: ['auxiliar', 2], rvega: ['docente', 2], hugodp19: ['administrador', 0]
    };
    for (const [usuario, [rol, total]] of Object.entries(visibilidad)) {
      const login = await pedir('auth/login', usuario, { usuario, contrasena: claves[usuario] });
      assert.equal(login.status, 200, usuario);
      assert.equal((await login.json()).usuario.rol, rol);
      const cookie = login.headers.get('set-cookie');
      assert.match(cookie, /HttpOnly.*SameSite=Strict/i);
      cookies[usuario] = cookie.split(';')[0];
      if (total) {
        assert.equal((await datos('incidencias', usuario)).paginacion.total, total);
      }
    }
    await datos('incidencias', 'hugodp19', null, 403);
    await datos('estudiantes', 'lramos', null, 403);
    await datos('incidencias/3', 'jparedes', null, 404);
    await datos('incidencias/3/pdf', 'hugodp19', null, 403);
    assert.equal((await pedir('auth/logout', 'lramos', {}, { Origin: 'http://otro.example' })).status, 403);
  });

  await t.test('nueve informes autorizados, con identificación institucional', async () => {
    const { incidencias } = await datos('incidencias', 'rsalazar');
    assert.equal(incidencias.length, 9);
    for (const caso of incidencias) {
      const informe = await pedir('incidencias/' + caso.id + '/pdf', 'rsalazar');
      assert.equal(informe.status, 200);
      const carga = getDocument({ data: new Uint8Array(await informe.arrayBuffer()), useSystemFonts: true });
      try {
        const pdf = await carga.promise;
        const pagina = await pdf.getPage(1);
        const texto = (await pagina.getTextContent()).items.map((i) => i.str).join(' ');
        assert.match(texto, /Entorno de demostración/);
        assert.match(texto, /I\.E\.P\. N\.° 20874/);
        assert.ok(texto.includes('INC-' + caso.id.padStart(6, '0')));
      } finally {
        await carga.destroy();
      }
    }
  });

  await t.test('estudiante, apoderado, duplicados y matrícula anterior', async () => {
    const usuario = 'jparedes';
    const contrasena = claves[usuario];
    const encontrados = await datos('estudiantes?buscar=Nicolas%20Andres', usuario);
    assert.equal(encontrados.estudiantes[0].codigo_estudiante, 'EST-2026-00005');
    const aulas = await datos('estudiantes/aulas', usuario);
    const alta = {
      nombres: 'Andrés Martín', apellidos: 'Quispe León', codigo_estudiante: 'EST-2026-00100',
      id_aula: aulas[0].id, fecha_inicio: '2026-03-02', contrasena
    };
    await datos('estudiantes', usuario, { ...alta, contrasena: 'incorrecta' }, 403);
    const estudiante = await datos('estudiantes', usuario, alta, 201);
    await datos('estudiantes', usuario, alta, 409);
    const adulto = await datos('estudiantes/apoderados', usuario, {
      nombres: 'Ana Lucía', apellidos: 'León Ñaupari', telefono: '900000000', contrasena
    }, 201);
    const ficha = 'estudiantes/' + estudiante.id;
    await datos(ficha + '/apoderado-principal', usuario, {
      id_apoderado: adulto.id, vinculo: 'madre', vigente_desde: '2026-03-02', contrasena
    }, 201);
    await datos(ficha + '/matriculas', usuario, {
      id_aula: aulas[1].id, fecha_inicio: '2026-04-01', contrasena
    }, 201);
    const detalle = await datos(ficha, usuario);
    assert.equal(detalle.apoderados[0].id, adulto.id);
    assert.equal(detalle.matriculas.length, 2);
    assert.equal(detalle.matriculas[1].fecha_fin.slice(0, 10), '2026-03-31');
  });

  await t.test('registro simultáneo, confirmación y seguimiento', async () => {
    const usuario = 'lramos';
    const catalogos = await datos('incidencias/catalogos', usuario);
    const cuerpo = {
      categoria_otro: 'seguridad', titulo: 'Paso obstruido junto al aula',
      descripcion: 'El grupo encontró cajas en el corredor y avisó al auxiliar.',
      prioridad: 'normal', confidencialidad: 'interna', contenido_sensible: false,
      riesgo_identificado: 'Paso estrecho', riesgo_persistente: false, involucrados: [],
      condicion_reportante: 'personal', id_reportante: catalogos.usuarios[0].id
    };
    const cabeceras = { 'X-SICE-Operation': randomUUID() };
    const crear = () => pedir('incidencias', usuario, cuerpo, cabeceras);
    const respuestas = await Promise.all([crear(), crear()]);
    assert.deepEqual(respuestas.map((r) => r.status).sort(), [200, 201]);
    const [a, b] = await Promise.all(respuestas.map((r) => r.json()));
    assert.equal(a.id, b.id);
    const ruta = 'incidencias/' + a.id;
    await datos(ruta + '/pdf', usuario, null, 409);
    await datos(ruta + '/confirmar', usuario, {});
    await datos(ruta + '/actuaciones', 'jparedes', {
      tipo: 'actuacion', detalle: 'El auxiliar trasladó las cajas al almacén.',
      contenido_sensible: false, fecha_limite: '2026-12-18'
    }, 201);
    const detalle = await datos(ruta, 'rsalazar');
    assert.equal(detalle.incidencia.estado, 'en_seguimiento');
    assert.equal(detalle.actuaciones.length, 1);

    // Una autoridad distinta verifica la rectificación antes de cambiar el título.
    const solicitud = await datos(ruta + '/solicitudes', 'rsalazar', {
      tipo: 'rectificacion', justificacion: 'Precisar la ubicación en el título.',
      propuesta: { ...cuerpo, titulo: 'Paso obstruido en el corredor' }, contrasena: claves.rsalazar
    }, 201);
    const cambio = ruta + '/solicitudes/' + solicitud.id;
    const decision = {
      fundamento: 'Se revisó el texto original.', sin_conflicto: true, contrasena: claves.mhuaman
    };
    await datos(cambio + '/evaluar', 'rsalazar', {
      ...decision, requiere_revision: false, contrasena: claves.rsalazar
    }, 403);
    await datos(cambio + '/evaluar', 'mhuaman', { ...decision, requiere_revision: false });
    await datos(cambio + '/decidir', 'mhuaman', { ...decision, decision: 'aprobar' });
    assert.equal((await datos(ruta, usuario)).versiones.length, 2);
    for (const autor of ['lramos', 'ctorres', 'rvega']) {
      const { incidencias } = await datos('incidencias', autor);
      const borrador = incidencias.find((fila) => fila.estado === 'borrador');
      await datos('incidencias/' + borrador.id + '/confirmar', autor, {});
    }
  });

  await t.test('cierre, reapertura y conservación de las actuaciones', async () => {
    const ruta = 'incidencias/4';
    for (const accion of ['cerrar', 'reabrir']) {
      await datos(ruta + '/estado', 'jparedes', {
        accion, seguimiento_revisado: true, contrasena: claves.jparedes,
        motivo: accion === 'cerrar' ? 'El patio quedó seco.' : 'El caño vuelve a gotear.'
      });
    }
    const detalle = await datos(ruta, 'rsalazar');
    assert.equal(detalle.incidencia.estado, 'en_seguimiento');
    assert.equal(detalle.actuaciones.length, 3);
  });

  await t.test('doble autorización, ejecución única y revocación de sesión', async () => {
    const admin = 'hugodp19';
    const { usuarios, roles } = await datos('cuentas/catalogos', admin);
    const cambio = {
      tipo: 'cambiar_rol', id_usuario_objetivo: usuarios.find((u) => u.nombre_usuario === 'rvega').id,
      id_rol_objetivo: roles.find((r) => r.codigo === 'auxiliar').id,
      motivo: 'Apoyo en el turno de la tarde.'
    };
    const ruta = 'cuentas/autorizaciones';
    const { id } = await datos(ruta, admin, cambio, 201);
    assert.equal((await datos(ruta, admin, cambio)).id, id);
    const ejecutar = ruta + '/' + id + '/ejecutar';
    for (const usuario of ['rsalazar', 'mhuaman']) {
      await datos(ejecutar, admin, {}, 409);
      await datos(ruta + '/' + id + '/decidir', usuario, {
        decision: 'aprobar', fundamento: 'Se revisó el horario de apoyo.',
        sin_conflicto: true, contrasena: claves[usuario]
      });
    }
    await datos(ejecutar, admin, {});
    await datos(ejecutar, admin, {}, 409);
    await datos('auth/sesion', 'rvega', null, 401);
  });

  await t.test('caducidad, límites de intentos y cierre de sesión', async () => {
    const { limitarIntentos } = await import('../src/consultas-auth.js');
    for (let i = 1; i <= 11; i++) {
      assert.equal(await limitarIntentos(pool, 'local', 'alvarez'), i <= 10);
    }
    assert.equal((await pedir('auth/logout', 'ctorres', {})).status, 204);
    await datos('auth/sesion', 'ctorres', null, 401);
    await pool.execute("UPDATE sesiones SET ultima_actividad_en = '2000-01-01T00:00:00.000Z'");
    await datos('auth/sesion', 'rsalazar', null, 401);
  });

  await t.test('la base conserva los cambios al volver a abrirla', async () => {
    await pool.end();
    pool = await abrirDemo(archivo);
    const [[fila]] = await pool.execute('SELECT count(*) AS cantidad FROM incidencias');
    assert.equal(fila.cantidad, 13);
    assert.deepEqual(await pool.execute('PRAGMA foreign_key_check'), [[]]);
  });
});
