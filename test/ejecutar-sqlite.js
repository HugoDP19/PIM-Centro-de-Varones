import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const suite = fileURLToPath(new URL('./desarrollo.integration.js', import.meta.url));
const proceso = spawn(process.execPath, ['--test', suite], {
  env: { ...process.env, TEST_SQLITE: '1', TEST_BROWSER: process.argv.includes('--browser') ? '1' : '0' },
  stdio: 'inherit', windowsHide: true
});
proceso.once('error', () => { process.exitCode = 1; });
proceso.once('exit', (codigo) => { process.exitCode = codigo ?? 1; });
