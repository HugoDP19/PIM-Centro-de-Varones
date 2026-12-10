import assert from 'node:assert/strict';
import { randomBytes, createHash } from 'node:crypto';
import { win32 } from 'node:path';
import { administrar } from '../scripts/administrar.js';
import { respaldarSice } from '../scripts/respaldo.js';
import { createDatabasePool } from '../src/database.js';
import { verificarEsquema } from '../scripts/preparar.js';

const literal = (valor) => "N'" + valor.replaceAll("'", "''") + "'";
const huella = (valor) => createHash('sha256').update(JSON.stringify(valor)).digest('hex');

async function estado(pool) {
  const [tablas] = await pool.execute('SELECT name FROM sys.tables ORDER BY name');
  const resultado = {};
  for (const { name } of tablas) {
    assert.match(name, /^[a-z_]+$/);
    const [filas] = await pool.execute('SELECT * FROM [' + name + ']');
    resultado[name] = huella(filas.map((fila) => JSON.stringify(fila)).sort());
  }
  return resultado;
}

// Restaura una copia real de SICE con nombres y archivos propios, sin REPLACE ni escrituras en el origen.
export async function verificarRespaldo(t) {
  await t.test('respaldo real, restauración aislada e integridad de las 22 tablas', async () => {
    const nombre = 'sice_test_' + randomBytes(8).toString('hex');
    const origen = createDatabasePool();
    let copia, identidad;
    const servidor = await administrar("SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128));");
    const consultaIdentidad = "SELECT CONCAT(database_id,'|',CONVERT(VARCHAR(33),create_date,126)) FROM sys.databases WHERE name=" + literal(nombre) + ';';
    try {
      const antes = await estado(origen);
      const respaldo = await respaldarSice();
      const archivos = JSON.parse(await administrar(`SELECT CAST((SELECT name,type,
        CASE type WHEN 0 THEN CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(260))
        ELSE CAST(SERVERPROPERTY('InstanceDefaultLogPath') AS NVARCHAR(260)) END directorio
        FROM sys.master_files WHERE database_id=DB_ID(N'SICE') ORDER BY file_id FOR JSON PATH) AS NVARCHAR(4000));`));
      assert.equal(archivos.length, 2);
      assert.deepEqual(archivos.map((a) => a.type), [0, 1]);
      const mover = archivos.map((archivo) => {
        assert.ok(win32.isAbsolute(archivo.directorio));
        const destino = win32.resolve(archivo.directorio, nombre + (archivo.type === 0 ? '.mdf' : '.ldf'));
        assert.equal(win32.dirname(destino), win32.resolve(archivo.directorio));
        return 'MOVE ' + literal(archivo.name) + ' TO ' + literal(destino);
      }).join(', ');
      await administrar(`IF DB_ID(${literal(nombre)}) IS NOT NULL THROW 51000, N'La base temporal ya existe.', 1;
        RESTORE DATABASE [${nombre}] FROM DISK=${literal(respaldo)} WITH ${mover}, CHECKSUM, RECOVERY;`);
      identidad = await administrar(consultaIdentidad);
      assert.ok(identidad);
      copia = createDatabasePool({ ...process.env, DB_NAME: nombre });
      assert.deepEqual(await verificarEsquema(copia), { tablas: 22, columnas: 225, clavesForaneas: 76, checks: 148 });
      assert.deepEqual(await estado(copia), antes, 'Todas las filas y columnas deben coincidir con el respaldo.');
      const permisos = "SELECT CONVERT(VARCHAR(64),HASHBYTES('SHA2_256',(SELECT class,major_id,minor_id,grantee_principal_id,grantor_principal_id,type,state FROM sys.database_permissions ORDER BY class,major_id,minor_id,grantee_principal_id,type FOR JSON PATH)),2);";
      assert.equal(huella(await administrar(permisos, nombre)), huella(await administrar(permisos, 'SICE')));
      assert.equal(await administrar('DBCC CHECKDB WITH NO_INFOMSGS, ALL_ERRORMSGS; DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, NO_INFOMSGS;', nombre), '');
      assert.deepEqual(await estado(origen), antes, 'El respaldo y la restauración no modifican SICE.');
      console.log('RESTAURACION ' + JSON.stringify({ respaldo, tablas: 22, datosIdenticos: true, permisosIdenticos: true, checkdb: 'sin errores' }));
    } finally {
      if (copia) await copia.end();
      await origen.end();
      if (identidad) {
        assert.match(nombre, /^sice_test_[a-f0-9]{16}$/);
        assert.equal(await administrar("SELECT CAST(SERVERPROPERTY('ServerName') AS NVARCHAR(128));"), servidor);
        assert.equal(await administrar(consultaIdentidad), identidad);
        await administrar('DROP DATABASE [' + nombre + '];');
      }
    }
  });
}
