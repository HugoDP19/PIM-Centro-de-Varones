import { DatabaseSync } from 'node:sqlite';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { leerSentencias } from '../database/preparar.js';
import { cargarColeccion, personalEscolar } from '../database/datos-ficticios.js';
import { resumir } from './seguridad.js';

const directorioLocal = fileURLToPath(new URL('../.local/', import.meta.url));
const ahora = "strftime('%Y-%m-%d %H:%M:%f', 'now')";

// Reutiliza restricciones e índices del esquema institucional, incluidas las FK circulares.
async function instalarEsquema(base) {
  const sentencias = await leerSentencias();
  const relaciones = new Map();
  for (const sql of sentencias.filter(s => s.startsWith('ALTER TABLE'))) {
    const [, tabla, clave] = sql.match(/^ALTER TABLE (\w+)\s+ADD (CONSTRAINT [\s\S]+)$/);
    relaciones.set(tabla, [...(relaciones.get(tabla) || []), clave]);
  }
  for (const sql of sentencias.filter(s => s.startsWith('CREATE'))) {
    if (!sql.startsWith('CREATE TABLE')) {
      base.exec(sql);
      continue;
    }
    const [, tabla] = sql.match(/^CREATE TABLE (\w+)/);
    const claves = relaciones.get(tabla) || [];
    const definicion = sql.replace(/BIGINT IDENTITY\(1,1\)/g, 'INTEGER')
      .replace(/DATETIME2\(6\)/g, 'DATETIME')
      .replace(/(\w+) (?:NVARCHAR|CHAR)\((\d+|MAX)\)/g, (_, columna, largo) =>
        columna + ' TEXT COLLATE NOCASE' + (largo === 'MAX' ? '' : ' CHECK(length(' + columna + ') <= ' + largo + ')'))
      .replace(/COLLATE Latin1_General_100_BIN2/g, 'COLLATE BINARY')
      .replace(/\)$/, (claves.length ? ',\n' + claves.join(',\n') : '') + ')');
    base.exec(definicion);
    for (const accion of ['UPDATE', 'DELETE']) {
      if (accion === 'UPDATE' && tabla !== 'historial') continue;
      if (accion === 'DELETE' && ['sesiones', 'intentos_acceso', 'roles_permisos'].includes(tabla)) continue;
      base.exec("CREATE TRIGGER proteger_" + tabla + "_" + accion + " BEFORE " + accion + " ON " + tabla +
        " BEGIN SELECT RAISE(ABORT, 'Operación no permitida'); END");
    }
  }
}

// Solo adapta sintaxis de consultas internas. Los valores siempre se vinculan por separado.
function consultaSQLite(texto) {
  let sql = texto.trim()
    .replace(/WITH\s*\(UPDLOCK,\s*HOLDLOCK\)/gi, '')
    .replace(/OFFSET\s+(\?|\d+)\s+ROWS\s+FETCH NEXT\s+(\d+)\s+ROWS ONLY/gi, 'LIMIT $2 OFFSET $1')
    .replace(/CAST\(DATEADD\(HOUR, -5, v\.ocurrida_en\) AS DATE\)/g, "date(v.ocurrida_en, '-5 hours')")
    .replace(/CAST\(\? AS DATE\)/g, 'date(?)')
    .replace(/DATEADD\((HOUR|MINUTE|SECOND), (-?\d+), SYSUTCDATETIME\(\)\)/gi,
      (_, unidad, n) => "strftime('%Y-%m-%d %H:%M:%f','now','" + n + ' ' + unidad + "s')")
    .replace(/SYSUTCDATETIME\(\)/g, ahora)
    .replace(/(CONCAT\(p\.nombres, ' ', p\.apellidos\)|\w+\.\w+) LIKE \? ESCAPE/g, 'plegar($1) LIKE plegar(?) ESCAPE');
  if (sql.includes('OUTPUT INSERTED.id')) sql = sql.replace('OUTPUT INSERTED.id', '') + ' RETURNING id';
  const top = sql.match(/^SELECT TOP \((\d+)\)/i);
  if (top) sql = sql.replace(top[0], 'SELECT') + ' LIMIT ' + top[1];
  return sql;
}

export async function abrirDemo(directorio = directorioLocal, claves) {
  mkdirSync(directorio, { recursive: true, mode: 0o700 });
  const base = new DatabaseSync(join(directorio, 'sice-demo.sqlite'));
  base.function('sha256', resumir);
  base.function('plegar', valor => valor?.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase() ?? null);
  async function ejecutar(texto, valores = []) {
    const consulta = base.prepare(consultaSQLite(texto));
    const parametros = valores.map(v => v instanceof Date ? v.toISOString().replace('T', ' ').slice(0, -1)
      : typeof v === 'boolean' ? Number(v) : v ?? null);
    try {
      const columnas = consulta.columns();
      if (!columnas.length) return [{ affectedRows: consulta.run(...parametros).changes }];
      consulta.setReadBigInts(true);
      const filas = consulta.all(...parametros);
      for (const fila of filas) {
        for (const { name, type, column } of columnas) {
          const valor = fila[name];
          if (typeof valor === 'bigint') fila[name] = type === 'BIGINT' || column === 'id' ? String(valor) : Number(valor);
          if (valor && type === 'DATE') fila[name] = new Date(String(valor).slice(0, 10) + 'T00:00:00Z');
          if (valor && type === 'DATETIME') fila[name] = new Date(valor.replace(' ', 'T') + 'Z');
        }
      }
      return [filas];
    } catch (error) {
      if ([1555, 2067].includes(error.errcode)) error.number = 2627;
      if ([275, 787].includes(error.errcode)) error.number = 547;
      throw error;
    }
  }

  try {
    base.exec('PRAGMA foreign_keys = ON; PRAGMA busy_timeout = 10000; BEGIN IMMEDIATE');
    const { user_version: version } = base.prepare('PRAGMA user_version').get();
    if (version === 0) {
      await instalarEsquema(base);
      const credenciales = claves || Object.fromEntries(personalEscolar.map(([rol]) => [rol.toUpperCase() + '_PASSWORD', 'DemoSice26!']));
      await cargarColeccion({ demo: true, execute: ejecutar }, credenciales);
      base.exec('PRAGMA user_version = 1');
    } else if (version !== 1) throw new Error('Versión de la base de demostración desconocida.');
    base.exec('COMMIT');
  } catch (error) {
    base.close();
    throw error;
  }

  // Una conexión por archivo en el proceso. Reserva la cola durante toda la transacción.
  let anterior = Promise.resolve();
  async function getConnection() {
    let release;
    const turno = anterior;
    anterior = new Promise(resolve => { release = resolve; });
    await turno;
    return { demo: true, execute: ejecutar, query: ejecutar, release,
      beginTransaction: async () => base.exec('BEGIN IMMEDIATE'),
      commit: async () => base.exec('COMMIT'),
      rollback: async () => { if (base.isTransaction) base.exec('ROLLBACK'); }
    };
  }
  async function execute(texto, valores) {
    const db = await getConnection();
    try { return await ejecutar(texto, valores); }
    finally { db.release(); }
  }
  return { demo: true, execute, query: execute, getConnection, async end() { await anterior; base.close(); } };
}
