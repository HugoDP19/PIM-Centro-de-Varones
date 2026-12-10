import { randomBytes } from 'node:crypto';
import { administrar } from './administrar.js';

// El motor escribe fuera del repositorio; COPY_ONLY conserva la cadena de respaldos existente.
export async function respaldarSice() {
  const archivo = 'SICE_respaldo_' + randomBytes(8).toString('hex') + '.bak';
  const resultado = await administrar(`
DECLARE @directorio NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(260));
IF @directorio IS NULL THROW 51000, N'No se encontró el directorio de respaldos.', 1;
DECLARE @archivo NVARCHAR(400) = @directorio + N'\\${archivo}';
BACKUP DATABASE [SICE] TO DISK=@archivo WITH COPY_ONLY, CHECKSUM;
RESTORE VERIFYONLY FROM DISK=@archivo WITH CHECKSUM;
SELECT @archivo;`);
  return resultado.split(/\r?\n/).at(-1);
}
