import { once } from 'node:events';
import { createServer } from 'node:http';
import { createApp } from './app.js';
import { abrirBaseAplicacion } from './database.js';

// Valida la dirección del servicio antes de intentar abrir el puerto.
const port = Number(process.env.PORT || 3000);
const host = process.env.HOST || '127.0.0.1';
if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error('PORT debe ser un entero entre 1 y 65535.');
}
const produccion = process.env.NODE_ENV === 'production';
const origenLocal = puerto => `http://${host.includes(':') ? '[' + host + ']' : host}:${puerto}`;
let origin = process.env.APP_ORIGIN || origenLocal(port);
let pool;
try {
  const url = new URL(origin);
  if (url.origin !== origin || (produccion && url.protocol !== 'https:')) {
    throw new Error('APP_ORIGIN debe ser un origen válido; producción requiere HTTPS.');
  }
  // Comprueba la conexión y las columnas técnicas necesarias antes de aceptar peticiones.
  pool = await abrirBaseAplicacion(process.env, host);
  await pool.execute('SELECT 1');
  await pool.execute('SELECT token_hash FROM sesiones WHERE 1 = 0');
  await pool.execute('SELECT clave FROM intentos_acceso WHERE 1 = 0');
  await pool.execute('SELECT id_persona FROM involucrados WHERE 1 = 0');
  await pool.execute('SELECT id, id_solicitante, estado FROM autorizaciones_cuentas WHERE 1 = 0');
  // Solo datos técnicos caducados. Nunca se eliminan incidencias ni historial.
  await pool.execute('DELETE FROM sesiones WHERE vence_en <= SYSUTCDATETIME()');
  await pool.execute('DELETE FROM intentos_acceso WHERE vence_en <= SYSUTCDATETIME()');
  // Inicia HTTP solo después de validar la base y gestiona los errores de escucha.
  const server = createServer();
  async function escuchar(puerto) {
    server.listen(puerto, host);
    await once(server, 'listening');
  }
  try {
    await escuchar(port);
  } catch (error) {
    const usaDireccionPredeterminada = port === 3000 && origin === origenLocal(3000);
    if (error.code !== 'EADDRINUSE' || !pool.demo || !usaDireccionPredeterminada) throw error;
    await escuchar(0);
    origin = origenLocal(server.address().port);
  }
  server.on('request', createApp({
    pool,
    origin,
    produccion,
    proxyLocal: process.env.TRUST_PROXY_LOCAL === '1'
  }));
  console.log(`SICE-Local disponible en ${origin}${pool.demo ? ' (demo SQLite)' : ''}`);
  for (const signal of ['SIGINT', 'SIGTERM']) {
    process.once(signal, () =>
      server.close(async () => {
        await pool.end();
      })
    );
  }
} catch (error) {
  console.error(
    error.code
      ? `No se pudo iniciar SICE-Local (${error.code}).`
      : error.message
  );
  if (pool) {
    await pool.end();
  }
  process.exitCode = 1;
}
