import { mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { createApp } from './app.js';
import { abrirDemo } from './sqlite.js';
import { configurarServidor } from './configuracion-servidor.js';

// Usa el mismo origen y proxy de main; las claves siguen siendo exclusivamente ficticias.
process.env.NODE_ENV ??= 'development';
const configuracion = configurarServidor();
const { host, port, origin } = configuracion;

const carpeta = new URL('../.local/', import.meta.url);
mkdirSync(carpeta, { recursive: true, mode: 0o700 });
const archivo = fileURLToPath(new URL('convivencia.sqlite', carpeta));
const pool = await abrirDemo(archivo);
const app = createApp({ pool, ...configuracion });
const server = app.listen(port, host);
server.once('listening', () => console.log(`Entorno de demostración disponible en ${origin}`));
server.once('error', async (error) => {
  console.error(`No se pudo abrir el puerto local (${error.code}).`);
  await pool.end();
  process.exitCode = 1;
});
for (const signal of ['SIGINT', 'SIGTERM']) {
  process.once(signal, () => server.close(() => pool.end()));
}
