import { basename } from 'node:path';
import { abrirDemo } from '../src/sqlite.js';
import { createApp } from '../src/app.js';

const archivo = process.env.TEST_SQLITE_FILE || '';
if (!/^sice_test_[a-f0-9]{16}\.sqlite$/.test(basename(archivo))) {
  throw new Error('Se requiere una base temporal propia.');
}
const pool = await abrirDemo(archivo);
const server = createApp({ pool, origin: process.env.APP_ORIGIN }).listen(Number(process.env.PORT), '127.0.0.1');
server.once('listening', () => console.log('SICE-Local disponible'));
process.once('SIGTERM', () => server.close(() => pool.end()));
