# SISTEMA WEB DE GESTIÓN DE CONVIVENCIA ESCOLAR PARA LA I.E.P. N.° 20874 “CENTRO DE VARONES” – CAÑETE.

## Demostración local con SQLite

Necesitas Node.js 24 o superior con npm. Si usas Git, descarga la rama `demo-local` en una carpeta nueva.

```sh
git clone --single-branch --branch demo-local https://github.com/HugoDP19/PIM-Centro-de-Varones.git sice-demo
cd sice-demo
```

En la carpeta que contiene `package.json`, instala las dependencias y arranca el servidor con estos dos comandos.

```sh
npm install
npm start
```

Abre **http://127.0.0.1:3000** cuando la consola indique que el servicio está disponible. El primer inicio tarda unos segundos en proteger las contraseñas. En PowerShell puedes usar `npm.cmd` si el sistema bloquea `npm.ps1`.

No necesitas SQL Server, SSMS, un archivo `.env` ni variables de conexión. Por defecto, el servidor escucha únicamente en esta computadora y usa desarrollo. El aviso «Entorno de demostración» aparece en el acceso, el panel y los informes. Usa exclusivamente datos ficticios. Estas claves son públicas y solo sirven para esta colección.

Se conservan las opciones de red de `main`: `PORT`, `HOST` local, `APP_ORIGIN` y `TRUST_PROXY_LOCAL=1` para un proxy HTTPS local. La demo toma estas opciones del entorno del proceso, sin cargar archivos privados de SQL Server. No admite HTTP expuesto; las cookies usan Secure con origen HTTPS. En producción exige HTTPS y bloquea la gestión con HTTP 503, igual que `main`. Esto no habilita uso institucional ni convierte las claves ficticias en credenciales privadas.

### Cuentas iniciales

| Rol | Usuario | Contraseña ficticia | Qué puedes probar |
| --- | --- | --- | --- |
| Director | rsalazar | `Patio!26Sol` | Nueve expedientes, casos reservados, PDF y aprobaciones |
| Subdirector | mhuaman | `Valle!26Rio` | Evaluación independiente y segunda decisión |
| Coordinador de Tutoría | jparedes | `Aula!26Mar` | Siete casos internos, seguimiento, estudiantes y matrículas |
| Docente | lramos | `Tiza!26Sur` | Editar y confirmar el borrador INC-000007 |
| Auxiliar | ctorres | `Turno!26Luz` | Confirmar INC-000008 y registrar hechos |
| Administrador | hugodp19 | `Libro!26Sol` | Solicitar y ejecutar cambios de cuentas, sin acceso a expedientes |
| Docente adicional | rvega | `Clase!26Rio` | Confirmar INC-000009 o probar cambios de rol |

### Recorrido sugerido

1. Entra como Director. Consulta INC-000003, descarga su PDF y comprueba que el Coordinador no puede consultar ese caso reservado.
2. Con el Coordinador, busca `EST-2026-00001`. Revisa su apoderado y matrícula. También puedes registrar un alumno con código libre, asignarle un apoderado e iniciar una segunda matrícula en otra aula de 2026. La anterior conserva su historial.
3. Con Docente o Auxiliar, confirma el borrador propio. Registra una incidencia nueva, selecciona al reportante y añade los participantes que exige su categoría.
4. Con el Coordinador, añade una actuación a INC-000004, revisa los plazos y prueba el cierre y la reapertura. Las operaciones sensibles piden tu contraseña.
5. Con el Administrador, solicita cambiar el rol de `rvega` a Auxiliar. Cierra sesión y registra por separado las decisiones de Director y Subdirector. Vuelve al Administrador para ejecutar el cambio aprobado. La sesión anterior de la cuenta afectada queda revocada.

La instalación incluye 33 aulas, 99 estudiantes, 99 matrículas, 99 apoderados y 12 incidencias de las seis categorías. Conserva los códigos de personal `CV-usuario`, de estudiante `EST-2026-00001` a `EST-2026-00099`, de matrícula `MAT-000001` y de expediente `INC-000001`. Los documentos son sintéticos. No uses información de alumnos reales.

### Persistencia y diferencias con main

- El primer inicio crea `.local/convivencia.sqlite`. Los cambios y las contraseñas modificadas persisten. Para volver al estado inicial, detén el servidor con Ctrl+C y guarda la carpeta `.local` con otro nombre fuera del proyecto. El próximo inicio crea una colección nueva. No publiques ese archivo, archivos privados, respaldos ni `node_modules`.
- La rama `main` mantiene SQL Server y su propia instalación. El inicio de esta rama usa `src/demo.js` y `database/demo.sql`. No ejecuta el instalador, las migraciones ni los comandos administrativos de SQL Server. No transfiere datos entre motores.
- Las rutas y la interfaz son comunes. SQLite conserva 22 tablas, 225 columnas, 76 claves foráneas, 148 restricciones CHECK, los permisos, las versiones y la auditoría. Mantiene scrypt con sal individual, límites de intentos, sesiones revocables, cookies HttpOnly y validación de origen.
- SQLite procesa las operaciones de una conexión por turnos y reserva la escritura con `BEGIN IMMEDIATE`. Está pensado para una sola computadora. No reproduce los bloqueos por fila, las cuentas de servidor, los permisos del motor ni los respaldos de SQL Server. Los disparadores protegen el historial y limitan el borrado. Quien controla el archivo local puede modificarlo fuera de la aplicación.
- Los instantes se guardan como texto UTC con milisegundos y las fechas civiles como año, mes y día. Los importes usan `REAL` con validación de dos decimales en el servidor. Las búsquedas normalizan tildes y mayúsculas. El orden alfabético y la comparación Unicode pueden diferir de la intercalación de SQL Server.
- Los identificadores de 64 bits se leen sin perder dígitos. Al abrir una colección existente se conservan sus datos y se aseguran los disparadores de protección, sin reinstalar el esquema.
- La revisión formal sin procedimiento institucional definido sigue bloqueada. Consulta las [reglas funcionales](docs/REGLAS_FUNCIONALES.md) y la [matriz de permisos](docs/MATRIZ_PERMISOS.md).

### Pruebas

Ejecuta `npm test` para comprobar seguridad, instalación ficticia, seis roles, PDF, persistencia, BIGINT y revocación concurrente en bases temporales. `npm run test:sqlite` reutiliza las pruebas funcionales de `main`; `npm run test:sqlite:browser` añade el mismo recorrido en Chrome, sin guardar capturas ni PDF. Chrome debe estar instalado o indicado mediante `CHROME_PATH`. Las pruebas no modifican tu colección ni necesitan SQL Server.

El 14 de diciembre de 2026 se verificó una instalación limpia desde GitHub en el commit `057ada1`. Bastaron `npm install` y `npm start`, sin `.env`, dependencias copiadas, base previa ni configuración de SQL Server. Se comprobaron las siete cuentas de los seis roles, sus permisos, nueve PDF en memoria, las fichas de estudiantes, las matrículas y los apoderados. Chrome mostró la interfaz a 1280, 1024 y 768 px. Al reiniciar se conservaron los datos y las contraseñas.

| Entorno verificado | Básicas aprobadas | Integración y Chrome | Fallos |
| --- | ---: | --- | ---: |
| SQLite, clon limpio del 14 de diciembre | 24/24 | 79 aprobadas y 3 omitidas | 0 |
| SQL Server, `main` del 13 de diciembre | 8/8 | 92/92 aprobadas | 0 |

SQLite omite tres comprobaciones propias de SQL Server sobre el catálogo, la conexión TCP y los bloqueos. Tiene pruebas propias de estructura, persistencia y revocación concurrente. Los procedimientos administrativos de instalación, migración y respaldo de SQL Server solo se probaron en `main`. SICE permaneció intacta. Consulta el [detalle de la comparación](docs/PARIDAD_SQLITE.md).
