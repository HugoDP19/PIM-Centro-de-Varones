import { DatabaseSync } from 'node:sqlite';
import { readFileSync } from 'node:fs';
import { crearHash, resumir } from './seguridad.js';

// Accesos públicos exclusivos de la colección local.
export const claves = {
  rsalazar: 'Patio!26Sol',
  mhuaman: 'Valle!26Rio',
  jparedes: 'Aula!26Mar',
  lramos: 'Tiza!26Sur',
  ctorres: 'Turno!26Luz',
  hugodp19: 'Libro!26Sol',
  rvega: 'Clase!26Rio'
};

// Impide borrar expedientes o modificar auditoría desde la conexión de la aplicación.
function protegerHistorial(db) {
  const tablas = db.prepare("SELECT name FROM sqlite_schema WHERE type = 'table' AND name NOT GLOB 'sqlite_*'").all();
  for (const { name } of tablas) {
    if (['sesiones', 'intentos_acceso', 'roles_permisos'].includes(name)) {
      continue;
    }
    if (!/^[a-z_]+$/.test(name)) {
      throw new Error('Tabla inesperada en el esquema local.');
    }
    db.exec(`CREATE TRIGGER IF NOT EXISTS conservar_${name} BEFORE DELETE ON ${name}
      BEGIN SELECT RAISE(ABORT, 'Registro protegido'); END`);
  }
  db.exec(`CREATE TRIGGER IF NOT EXISTS conservar_auditoria BEFORE UPDATE ON historial
    BEGIN SELECT RAISE(ABORT, 'Registro protegido'); END`);
}

// Instala todo junto y conserva los cambios del usuario en los siguientes arranques.
async function instalar(db) {
  db.exec('BEGIN IMMEDIATE');
  try {
    const { user_version: version } = db.prepare('PRAGMA user_version').get();
    if (version === 0 && !db.prepare('SELECT 1 FROM sqlite_schema LIMIT 1').get()) {
      db.exec(readFileSync(new URL('../database/demo.sql', import.meta.url), 'utf8'));
      const activar = db.prepare(
        'UPDATE usuarios SET contrasena_hash = ?, activo = 1 WHERE nombre_usuario = ?'
      );
      for (const [usuario, clave] of Object.entries(claves)) {
        if (activar.run(await crearHash(clave), usuario).changes !== 1) {
          throw new Error('Falta una cuenta de la colección inicial.');
        }
      }
      db.exec(`INSERT INTO historial (id_actor, id_rol_actor, ocurrido_en, accion, id_usuario_afectado)
        SELECT id, id_rol, SYSUTCDATETIME(), 'provision_inicial', id FROM usuarios;
        PRAGMA application_id = 1397310277;
        PRAGMA user_version = 1;`);
    } else if (version !== 1 || db.prepare('PRAGMA application_id').get().application_id !== 1397310277) {
      throw new Error('El archivo no corresponde a esta versión de la demostración.');
    }
    protegerHistorial(db);
    if (db.prepare('PRAGMA foreign_key_check').get()) {
      throw new Error('Hay relaciones incompletas en la base local.');
    }
    db.exec(`DELETE FROM sesiones WHERE vence_en <= SYSUTCDATETIME();
      DELETE FROM intentos_acceso WHERE vence_en <= SYSUTCDATETIME();
      COMMIT`);
  } catch (error) {
    if (db.isTransaction) {
      db.exec('ROLLBACK');
    }
    throw error;
  }
}

// Mantiene el formato de fechas e identificadores que esperan las rutas.
function convertirFila(fila) {
  for (const [campo, valor] of Object.entries(fila)) {
    if (valor === null) {
      continue;
    }
    if (/(_en$|^fecha_|^vigente_)/.test(campo)) {
      fila[campo] = new Date(valor);
    } else if (/^id($|_)/.test(campo)) {
      fila[campo] = String(valor);
    } else if (typeof valor === 'bigint') {
      fila[campo] = valor >= BigInt(Number.MIN_SAFE_INTEGER) && valor <= BigInt(Number.MAX_SAFE_INTEGER)
        ? Number(valor) : String(valor);
    }
  }
  return fila;
}

function parametro(valor) {
  if (valor instanceof Date) {
    return valor.toISOString();
  }
  if (typeof valor === 'boolean') {
    return Number(valor);
  }
  return valor ?? null;
}

export async function abrirDemo(archivo) {
  const db = new DatabaseSync(archivo, { enableForeignKeyConstraints: true });
  db.function('SYSUTCDATETIME', () => new Date().toISOString());
  db.function('sha256', resumir);
  db.function('normalizar', (texto) =>
    texto == null ? null : texto.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase()
  );
  try {
    await instalar(db);
  } catch (error) {
    db.close();
    throw error;
  }

  function ejecutar(sql, valores = []) {
    const sentencia = db.prepare(sql);
    sentencia.setReadBigInts(true);
    const parametros = valores.map(parametro);
    if (sentencia.columns().length) {
      return [sentencia.all(...parametros).map(convertirFila)];
    }
    return [{ affectedRows: Number(sentencia.run(...parametros).changes) }];
  }

  // Reserva la conexión hasta terminar la transacción, incluso si hay peticiones simultáneas.
  let cola = Promise.resolve();
  async function reservar() {
    const anterior = cola;
    let liberar;
    cola = new Promise((resolve) => {
      liberar = resolve;
    });
    await anterior;
    return liberar;
  }

  return {
    sqlite: true,
    async execute(sql, valores) {
      const liberar = await reservar();
      try {
        return ejecutar(sql, valores);
      } finally {
        liberar();
      }
    },
    async getConnection() {
      const release = await reservar();
      return {
        sqlite: true,
        execute: async (sql, valores) => ejecutar(sql, valores),
        beginTransaction: () => db.exec('BEGIN IMMEDIATE'),
        commit: () => db.exec('COMMIT'),
        rollback() {
          if (db.isTransaction) {
            db.exec('ROLLBACK');
          }
        },
        release
      };
    },
    async end() {
      await cola;
      db.close();
    }
  };
}
