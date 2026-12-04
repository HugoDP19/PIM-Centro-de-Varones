import { access, writeFile } from 'node:fs/promises';
import { randomBytes } from 'node:crypto';
import { pathToFileURL } from 'node:url';
import { administrar } from './administrar.js';
import { leerSentencias } from './preparar.js';
import { crearHash, generarContrasena } from '../src/seguridad.js';

const cuentas = [
  ['rsalazar', 'DIRECTOR_PASSWORD'],
  ['mhuaman', 'SUBDIRECTOR_PASSWORD'],
  ['jparedes', 'COORDINADOR_TUTORIA_PASSWORD'],
  ['lramos', 'DOCENTE_PASSWORD'],
  ['ctorres', 'AUXILIAR_PASSWORD'],
  ['hugodp19', 'ADMINISTRADOR_PASSWORD'],
  ['rvega', 'RVEGA_PASSWORD']
];

// Genera las claves en memoria y una sal independiente para cada cuenta inicial.
export async function generarAccesos() {
  const claves = {};
  const usuarios = [];
  for (const [usuario, variable] of cuentas) {
    const clave = usuario === 'rvega' ? claves.ADMINISTRADOR_PASSWORD : generarContrasena();
    claves[variable] = clave;
    usuarios.push({ usuario, hash: await crearHash(clave) });
  }
  return {
    claves,
    usuarios,
    usuarioSql: 'sice_salon_' + randomBytes(8).toString('hex'),
    claveSql: generarContrasena()
  };
}

// Solo habilita el lote inicial de exposición; nunca restablece cuentas de una instalación usada.
export async function sqlInicializarAccesos(accesos) {
  if (
    !/^sice_salon_[a-f0-9]{16}$/.test(accesos.usuarioSql) ||
    !/^[A-Za-z0-9!@#$%&*?]{12}$/.test(accesos.claveSql) ||
    accesos.usuarios.length !== cuentas.length ||
    accesos.usuarios.some(
      (u, i) =>
        u.usuario !== cuentas[i][0] ||
        !/^scrypt\$131072\$8\$1\$[a-f0-9]{32}\$[a-f0-9]{128}$/.test(u.hash)
    )
  ) {
    throw new Error('Los accesos de instalación no son válidos.');
  }
  const tablas = (await leerSentencias())
    .filter((s) => s.startsWith('CREATE TABLE'))
    .map((s) => s.match(/^CREATE TABLE (\w+)/)[1]);
  const login = accesos.usuarioSql;
  const permisos = tablas
    .filter((t) => t !== 'historial')
    .map((t) => `GRANT UPDATE ON dbo.[${t}] TO [${login}];`)
    .concat(
      ['sesiones', 'intentos_acceso', 'roles_permisos'].map(
        (t) => `GRANT DELETE ON dbo.[${t}] TO [${login}];`
      )
    )
    .join('\n');
  return `
SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRANSACTION;
DECLARE @bloqueo INT;
EXEC @bloqueo = sys.sp_getapplock @Resource=N'inicializacion_salon',
    @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=0;
IF @bloqueo < 0 THROW 51000, N'Otra inicialización está en curso.', 1;
IF (SELECT COUNT(*) FROM historial WHERE accion=N'instalacion_salon_pendiente') <> 1
    OR EXISTS (SELECT 1 FROM historial WHERE accion=N'instalacion_salon_completa')
    OR EXISTS (SELECT 1 FROM sesiones)
    OR (SELECT COUNT(*) FROM usuarios) <> 7
    OR EXISTS (SELECT 1 FROM usuarios WHERE activo<>0 OR contrasena_hash<>N'PENDIENTE_INICIALIZACION_SALON')
    THROW 51000, N'Esta base no es una instalación nueva de exposición pendiente.', 1;
DECLARE @credenciales NVARCHAR(MAX) = N'${JSON.stringify(accesos.usuarios)}';
IF EXISTS (SELECT 1 FROM usuarios u WHERE NOT EXISTS (
    SELECT 1 FROM OPENJSON(@credenciales) WITH (usuario NVARCHAR(60)) c WHERE c.usuario=u.nombre_usuario))
    THROW 51000, N'Las cuentas no coinciden con la instalación de exposición.', 1;
IF SUSER_ID(N'${login}') IS NOT NULL
    THROW 51000, N'La identidad técnica ya existe.', 1;
CREATE LOGIN [${login}] WITH PASSWORD=N'${accesos.claveSql}', CHECK_POLICY=ON, CHECK_EXPIRATION=OFF;
CREATE USER [${login}] FOR LOGIN [${login}];
GRANT SELECT, INSERT ON SCHEMA::dbo TO [${login}];
${permisos}
UPDATE u SET contrasena_hash=c.hash, activo=1
FROM usuarios u JOIN OPENJSON(@credenciales)
WITH (usuario NVARCHAR(60), hash NVARCHAR(255)) c ON c.usuario=u.nombre_usuario;
INSERT INTO historial (id_actor,id_rol_actor,ocurrido_en,accion,motivo)
SELECT id,id_rol,SYSUTCDATETIME(),N'instalacion_salon_completa',
    N'Provisión técnica inicial de siete cuentas ficticias para exposición. No es una aprobación institucional.'
FROM usuarios WHERE nombre_usuario=N'hugodp19';
COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;`;
}

async function exigirArchivoAusente(ruta) {
  try {
    await access(ruta);
  } catch (error) {
    if (error.code === 'ENOENT') {
      return;
    }
    throw error;
  }
  throw new Error('Ya existe configuración privada. La inicialización no la reemplaza.');
}

// Conserva las claves antes de aplicarlas; los archivos privados nunca se sobrescriben ni se imprimen.
async function inicializarSalon() {
  if (process.argv.slice(2).join(' ') !== '--salon') {
    throw new Error('Usa npm run db:initialize -- --salon solo para la exposición.');
  }
  const conexion = new URL('../.env', import.meta.url);
  const credenciales = new URL('../.env.escolar.local', import.meta.url);
  await exigirArchivoAusente(conexion);
  await exigirArchivoAusente(credenciales);
  const accesos = await generarAccesos();
  const host = process.env.DB_HOST || '127.0.0.1';
  const puerto = process.env.DB_PORT || '1433';
  if (
    !/^[A-Za-z0-9._-]+$/.test(host) ||
    !/^\d+$/.test(puerto) ||
    Number(puerto) < 1 ||
    Number(puerto) > 65535
  ) {
    throw new Error('Revisa DB_HOST y DB_PORT de la instalación.');
  }
  process.env.DB_SETUP_SERVER ||= `tcp:${host},${puerto}`;
  const sql = await sqlInicializarAccesos(accesos);
  await administrar(
    `IF NOT EXISTS (SELECT 1 FROM historial WHERE accion=N'instalacion_salon_pendiente')
    OR EXISTS (SELECT 1 FROM usuarios WHERE activo<>0 OR contrasena_hash<>N'PENDIENTE_INICIALIZACION_SALON')
    THROW 51000, N'La instalación no está pendiente.', 1;`,
    'SICE'
  );
  const configuracion = [
    'HOST=127.0.0.1',
    'PORT=3000',
    'NODE_ENV=development',
    'APP_ORIGIN=http://127.0.0.1:3000',
    'TRUST_PROXY_LOCAL=0',
    `DB_HOST=${host}`,
    `DB_PORT=${puerto}`,
    'DB_NAME=SICE',
    `DB_USER=${accesos.usuarioSql}`,
    `DB_PASSWORD="${accesos.claveSql}"`,
    'DB_ENCRYPT=true',
    'DB_TRUST_CERTIFICATE=true',
    ''
  ].join('\n');
  await writeFile(
    credenciales,
    Object.entries(accesos.claves)
      .map(([variable, clave]) => `${variable}="${clave}"`)
      .join('\n') + '\n',
    { flag: 'wx', mode: 0o600 }
  );
  await writeFile(conexion, configuracion, { flag: 'wx', mode: 0o600 });
  await administrar(sql, 'SICE');
  console.log(
    'Instalación inicializada. Conexión en .env y claves privadas en .env.escolar.local.'
  );
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  inicializarSalon().catch((error) => {
    console.error(
      error.detalle
        ? 'No se completó la inicialización SQL. Conserva los archivos privados y revisa la instalación antes de reintentar.'
        : error.message
    );
    process.exitCode = 1;
  });
}
