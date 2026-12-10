import 'dotenv/config';
import { readFile } from 'node:fs/promises';
import { pathToFileURL } from 'node:url';
import { administrar } from './administrar.js';
import { respaldarSice } from './respaldo.js';
import { createDatabasePool } from '../src/database.js';
import { verificarEsquema } from './preparar.js';

// Reutiliza únicamente los datos delimitados del instalador, nunca su DDL.
export async function sqlActualizarPresentacion() {
  const esquema = await readFile(new URL('../database/schema.sql', import.meta.url), 'utf8');
  let actualizacion = await readFile(
    new URL('../database/actualizar-presentacion.sql', import.meta.url), 'utf8'
  );
  for (const nombre of ['PERSONAL', 'ALUMNOS', 'APODERADOS', 'CASOS']) {
    const bloques = esquema.split('-- INICIO_' + nombre);
    if (bloques.length !== 2 || bloques[1].split('-- FIN_' + nombre).length !== 2) {
      throw new Error('No se encontró un bloque único de datos: ' + nombre);
    }
    actualizacion = actualizacion.replace('-- DATOS_' + nombre, bloques[1].split('-- FIN_' + nombre)[0]);
  }
  return actualizacion;
}

// Respalda en el directorio privado de SQL Server y comprueba la copia antes de escribir.
async function actualizarPresentacion() {
  const modo = process.argv.slice(2).join(' ');
  if (!['--demostracion-local', '--codigos-personal'].includes(modo) ||
      process.env.NODE_ENV !== 'development' || process.env.DB_NAME?.toLowerCase() !== 'sice' ||
      !['localhost', '127.0.0.1'].includes(process.env.DB_HOST)) {
    throw new Error('Usa --demostracion-local o --codigos-personal exclusivamente con SICE local en desarrollo.');
  }
  const pool = createDatabasePool();
  try {
    await verificarEsquema(pool);
    const [[{ servidor }]] = await pool.execute(
      "SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128)) AS servidor"
    );
    const servidorAdmin = await administrar("SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128));");
    if (servidor !== servidorAdmin) throw new Error('Las conexiones apuntan a servidores diferentes.');
    console.log('Respaldo verificado: ' + await respaldarSice());
    const consulta = modo === '--codigos-personal'
      ? await readFile(new URL('../database/actualizar-codigos-personal.sql', import.meta.url), 'utf8')
      : await sqlActualizarPresentacion();
    await administrar(consulta, 'SICE');
    console.log('Actualización completada: ' + modo);
  } finally {
    await pool.end();
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  actualizarPresentacion().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  });
}
