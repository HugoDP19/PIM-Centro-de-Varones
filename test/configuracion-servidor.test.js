import test from 'node:test';
import assert from 'node:assert/strict';
import { configurarServidor } from '../src/configuracion-servidor.js';

test('ambos motores admiten origen HTTPS y proxy local con las mismas restricciones', () => {
  assert.deepEqual(configurarServidor({}), {
    host: '127.0.0.1', port: 3000, origin: 'http://127.0.0.1:3000', produccion: false, proxyLocal: false
  });
  const https = { APP_ORIGIN: 'https://sice.example', TRUST_PROXY_LOCAL: '1', PORT: '3040' };
  assert.deepEqual(configurarServidor(https), {
    host: '127.0.0.1', port: 3040, origin: https.APP_ORIGIN, produccion: false, proxyLocal: true
  });
  assert.equal(configurarServidor({ ...https, NODE_ENV: 'production' }).produccion, true);
  for (const entorno of [
    { HOST: '0.0.0.0' }, { APP_ORIGIN: 'http://sice.example' },
    { APP_ORIGIN: 'https://sice.example' }, { NODE_ENV: 'production' },
    { PORT: '0' }, { PORT: '65536' }, { APP_ORIGIN: 'http://127.0.0.1/ruta' }
  ]) {
    assert.throws(() => configurarServidor(entorno));
  }
});
