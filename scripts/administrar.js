import { spawn } from 'node:child_process';
import { mkdtemp, writeFile, readFile, unlink, rmdir } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

// Usa autenticación de Windows solo para instalación y bases temporales locales.
export async function administrar(texto, base = 'master') {
  if (!/^(master|SICE|sice_test_[a-f0-9]{16})$/i.test(base)) {
    throw new Error('Base administrativa no autorizada.');
  }
  const executable =
    process.env.SQLCMD_PATH ||
    'C:/Program Files/Microsoft SQL Server/Client SDK/ODBC/170/Tools/Binn/SQLCMD.EXE';
  const directorio = await mkdtemp(join(tmpdir(), 'sice-sql-'));
  const entrada = join(directorio, 'entrada.sql');
  const salida = join(directorio, 'salida.txt');
  try {
    // Los archivos Unicode evitan la conversión OEM de la entrada/salida de consola de sqlcmd.
    await writeFile(
      entrada,
      '\ufeffSET NOCOUNT ON; SET QUOTED_IDENTIFIER ON;\n' + texto + '\nGO\n',
      {
        encoding: 'utf16le',
        flag: 'wx',
        mode: 0o600
      }
    );
    await ejecutarArchivo(executable, base, entrada, salida);
    return (await readFile(salida, 'utf16le')).replace(/^\ufeff/, '').trim();
  } finally {
    for (const archivo of [entrada, salida]) {
      await unlink(archivo).catch((error) => {
        if (error.code !== 'ENOENT') throw error;
      });
    }
    await rmdir(directorio);
  }
}

function ejecutarArchivo(executable, base, entrada, salida) {
  return new Promise((resolve, reject) => {
    const proceso = spawn(
      executable,
      [
        '-S',
        process.env.DB_SETUP_SERVER || 'localhost',
        '-E',
        '-C',
        '-b',
        '-x',
        '-W',
        '-h',
        '-1',
        '-w',
        '65535',
        '-i',
        entrada,
        '-o',
        salida,
        '-u',
        '-d',
        base
      ],
      { windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] }
    );
    let mensajes = '';
    let errores = '';
    proceso.stdout.on('data', (datos) => {
      mensajes += datos.toString('utf8');
    });
    proceso.stderr.on('data', (datos) => {
      errores += datos.toString('utf8');
    });
    proceso.once('error', () =>
      reject(new Error('No se pudo ejecutar sqlcmd para la administración local.'))
    );
    proceso.once('close', async (codigo) => {
      if (codigo === 0) {
        resolve();
      } else {
        reject(
          Object.assign(new Error('La operación administrativa SQL Server falló.'), {
            detalle: (await readFile(salida, 'utf16le').catch(() => '')) + mensajes + errores
          })
        );
      }
    });
  });
}
