import { createApp } from './app.js';
import { createDatabasePool } from './database.js';
import { configurarServidor } from './configuracion-servidor.js';

// Valida la dirección del servicio antes de intentar abrir el puerto.
let pool;
try {
  const configuracion = configurarServidor();
  const { port, host, origin } = configuracion;
  // Verifica las tablas necesarias antes de aceptar solicitudes.
  pool = createDatabasePool();
  await pool.execute('SELECT 1');
  await pool.execute('SELECT TOP (0) token_hash FROM sesiones');
  await pool.execute('SELECT TOP (0) clave FROM intentos_acceso');
  await pool.execute('SELECT TOP (0) id_persona FROM involucrados');
  await pool.execute('SELECT TOP (0) id, id_solicitante, estado FROM autorizaciones_cuentas');
  // Solo datos técnicos caducados. Nunca se eliminan incidencias ni historial.
  await pool.execute('DELETE FROM sesiones WHERE vence_en <= SYSUTCDATETIME()');
  await pool.execute('DELETE FROM intentos_acceso WHERE vence_en <= SYSUTCDATETIME()');
  // Abre el servicio cuando la base está lista.
  const app = createApp({ pool, ...configuracion });
  const server = app.listen(port, host);
  server.once('listening', () => console.log(`SICE-Local disponible en ${origin}`));
  server.on('error', async (error) => {
    console.error(`No se pudo iniciar el servidor (${error.code || 'ERROR'}).`);
    await pool.end();
    process.exitCode = 1;
  });
  // Al detener el proceso, termina la escucha y cierra las conexiones de SQL Server.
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
      ? `No se pudo iniciar SICE-Local: comprueba la base de datos y el esquema (${error.code}).`
      : error.message
  );
  if (pool) {
    await pool.end();
  }
  process.exitCode = 1;
}
