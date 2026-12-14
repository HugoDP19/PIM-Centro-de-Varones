import assert from 'node:assert/strict';
import { DatabaseSync } from 'node:sqlite';
import { mkdtemp, readFile, stat, unlink, rmdir } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { randomBytes } from 'node:crypto';
import { abrirDemo } from '../src/sqlite.js';
import { cargarColeccion } from './datos.js';
import { transaccion } from '../src/consultas.js';

export async function crearCopiaSQLite(claves) {
  const nombre = 'sice_test_' + randomBytes(8).toString('hex');
  const carpeta = await mkdtemp(join(tmpdir(), nombre + '-'));
  const archivo = join(carpeta, nombre + '.sqlite');
  const db = new DatabaseSync(archivo);
  try {
    const esquema = await readFile(new URL('../database/demo.sql', import.meta.url), 'utf8');
    db.exec(esquema.slice(0, esquema.indexOf('INSERT INTO roles ')));
    db.exec('PRAGMA application_id = 1397310277; PRAGMA user_version = 1;');
  } finally {
    db.close();
  }
  const identidad = await stat(archivo);
  const abrir = async () => {
    const pool = await abrirDemo(archivo);
    pool.basePrueba = nombre;
    const adaptar = (conexion) => {
      const ejecutar = conexion.execute.bind(conexion);
      conexion.execute = async (sql, valores = []) => ejecutar(sql, valores.map((valor) =>
        typeof valor === 'string' && /^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/.test(valor)
          ? new Date(valor.replace(' ', 'T') + 'Z') : valor
      ));
      conexion.query = conexion.execute;
      return conexion;
    };
    const conectar = pool.getConnection.bind(pool);
    pool.getConnection = async () => adaptar(Object.assign(await conectar(), { basePrueba: nombre }));
    return adaptar(pool);
  };
  const pool = await abrir();
  try {
    await transaccion(pool, async (conexion) => {
      assert.deepEqual(await cargarColeccion(conexion, claves), { cargadas: 24, existentes: 0 });
      assert.deepEqual(await cargarColeccion(conexion, claves), { cargadas: 0, existentes: 24 });
    });
  } finally {
    await pool.end();
  }
  return {
    nombre, archivo, abrir,
    entorno: { TEST_SQLITE_FILE: archivo },
    async eliminar() {
      const actual = await stat(archivo);
      assert.equal(actual.ino, identidad.ino);
      assert.equal(actual.dev, identidad.dev);
      const comprobacion = new DatabaseSync(archivo, { readOnly: true });
      try {
        assert.equal(comprobacion.prepare('PRAGMA application_id').get().application_id, 1397310277);
      } finally {
        comprobacion.close();
      }
      await unlink(archivo);
      await rmdir(carpeta);
    }
  };
}
