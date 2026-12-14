// Ambos motores conservan las mismas condiciones de red y bloqueo de producción.
export function configurarServidor(entorno = process.env) {
  const port = Number(entorno.PORT || 3000);
  const host = entorno.HOST || '127.0.0.1';
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('PORT debe ser un entero entre 1 y 65535.');
  }
  const produccion = entorno.NODE_ENV === 'production';
  const origin = entorno.APP_ORIGIN || `http://${host}:${port}`;
  const url = new URL(origin);
  if (url.origin !== origin || !['http:', 'https:'].includes(url.protocol) ||
      (produccion && url.protocol !== 'https:')) {
    throw new Error('APP_ORIGIN debe ser un origen válido; producción requiere HTTPS.');
  }
  if (!['127.0.0.1', 'localhost', '::1'].includes(host) ||
      (url.protocol === 'http:' && !['127.0.0.1', 'localhost', '[::1]'].includes(url.hostname)) ||
      (url.protocol === 'https:' && entorno.TRUST_PROXY_LOCAL !== '1')) {
    throw new Error('Usa HOST local; para la red configura APP_ORIGIN HTTPS y TRUST_PROXY_LOCAL=1.');
  }
  return { port, host, origin, produccion, proxyLocal: entorno.TRUST_PROXY_LOCAL === '1' };
}
