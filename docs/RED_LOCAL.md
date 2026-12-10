# Preparación de red local segura

La demostración continúa en `development`. No se abre el puerto de Node a la LAN ni se cambia la configuración privada actual. Las rutas de gestión siguen bloqueadas en `production`.

## Topología preparada

Navegador del personal → HTTPS en un proxy de la misma computadora → HTTP por loopback a Node → SQL Server. El proxy debe conservar Host y sobrescribir `X-Forwarded-Proto` y `X-Forwarded-For`, sin aceptar los valores que envíe el cliente. Express solo confía en conexiones proxy desde loopback. Véase [Express detrás de proxies](https://expressjs.com/en/guide/behind-proxies.html).

Configuración de ejemplo, sin credenciales:

```dotenv
HOST=127.0.0.1
PORT=3000
NODE_ENV=development
APP_ORIGIN=https://sice.interno
TRUST_PROXY_LOCAL=1
DB_HOST=127.0.0.1
DB_PORT=1433
DB_NAME=SICE
DB_USER=
DB_PASSWORD=
DB_ENCRYPT=true
DB_TRUST_CERTIFICATE=false
```

`sice.interno` es un ejemplo, no un nombre ya configurado. Se necesita un nombre resuelto por los equipos autorizados y un certificado confiable que lo incluya. `DB_TRUST_CERTIFICATE=false` requiere además que el certificado de SQL Server sea confiable y coincida con el host elegido; no cambiarlo sin preparar ese certificado.

Configurar el proxy HTTPS ya aprobado por el responsable de la red; upstream exclusivo `http://127.0.0.1:3000`, certificado válido para el nombre local, HTTP sin autenticación que redirija a HTTPS o permanezca cerrado y límite de solicitudes compatible con 64 KiB. No instalar servicios ni cambiar firewall/certificados automáticamente. En el firewall, el responsable permitirá solo HTTPS desde la subred autorizada, sin publicar 3000 ni SQL Server a equipos innecesarios.

Cuando `APP_ORIGIN` usa HTTPS, la aplicación exige conexión segura, incluso en demostración; utiliza `__Host-sice_session`, `Secure`, `httpOnly` y `SameSite=Strict`. Un encabezado HTTPS desde un proxy no confiable no autoriza el acceso. Las escrituras siguen exigiendo el origen exacto y `X-SICE-Request: 1`.

El arranque rechaza HOST fuera de loopback, origen HTTP de red y HTTPS sin `TRUST_PROXY_LOCAL=1`. Esto prepara la configuración; no demuestra una conexión entre dos equipos ni la instalación de certificados.

## Motor instalado y compatibilidad

Inspección real: SQL Server **16.0.1000.6, Developer Edition (64-bit)**, compatibilidad de SICE **160**. El esquema y las consultas usan características de SQL Server 2022, entre ellas `IS NOT DISTINCT FROM`; no se promete compatibilidad con SQL Server 2019 ni motores alternativos. La edición instalada permite la demostración y pruebas; su documentación distingue Developer de una edición para producción. [Ediciones de SQL Server 2022](https://learn.microsoft.com/sql/sql-server/editions-and-components-of-sql-server-2022).

Quedan pendientes el mantenimiento del motor por su administrador, los certificados, DNS y firewall reales, una prueba desde otro equipo autorizado y la decisión institucional sobre producción. Las pruebas automatizadas validan las cabeceras y cookies, sin presentar una simulación de proxy como un despliegue TLS real.
