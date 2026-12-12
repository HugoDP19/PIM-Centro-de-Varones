import { mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { createApp } from './app.js';
import { abrirDemo } from './sqlite.js';

// Las claves son públicas. La demostración solo se sirve en esta computadora.
const host = '127.0.0.1';
const port = Number(process.env.PORT || 3000);
const origin = `http://${host}:${port}`;
process.env.NODE_ENV ??= 'development';
if (process.env.NODE_ENV !== 'development' || !Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error('Usa el entorno de desarrollo y un puerto local válido.');
}

const carpeta = new URL('../.local/', import.meta.url);
mkdirSync(carpeta, { recursive: true, mode: 0o700 });
const archivo = fileURLToPath(new URL('convivencia.sqlite', carpeta));
const pool = await abrirDemo(archivo);
const app = createApp({ pool, origin });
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
