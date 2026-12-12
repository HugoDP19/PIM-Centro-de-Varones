# SISTEMA WEB DE GESTIÓN DE CONVIVENCIA ESCOLAR PARA LA I.E.P. N.° 20874 “CENTRO DE VARONES” – CAÑETE.


Sistema de incidencias escolares de la **I.E.P. N.° 20874 Centro de Varones, San Vicente de Cañete**.

Entrega para exposición en el salón: Node.js, Express, SQL Server 2022, HTML/CSS, Bootstrap 5 y JavaScript vanilla. Se conserva el diseño blanco y guinda y el logo original.

El escudo original también identifica la pestaña del navegador, tanto en el acceso como en el panel. Para retomar el trabajo con otro asistente, compartir [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) junto con este README: contienen decisiones, cambios, pruebas, instalación y pendientes.

**Incluye 12 incidencias de prueba, 99 alumnos y las 7 cuentas solicitadas.** Los datos están en `database/schema.sql` y se cargan al instalar una base nueva. Descargar o actualizar el repositorio no modifica una base ya instalada.

La rama `main` conserva SQL Server y sus claves privadas. Para una exposición sin servidor de base de datos, usa la rama `demo-local` y las credenciales ficticias de su README. Los cambios de nombres, relatos y seguimientos solo afectan a instalaciones nuevas.

## Descargar en el instituto

En una carpeta nueva:

```powershell
git clone --branch main https://github.com/HugoDP19/PIM-Centro-de-Varones.git
cd PIM-Centro-de-Varones
```

Si ya tienes una copia sin cambios locales, usa `git switch main` y `git pull --ff-only origin main`. Después sigue la instalación de abajo. Si hay cambios locales o ramas divergentes, consérvalos y usa otra carpeta para una descarga limpia.

## Actualizar una SICE ya instalada en el instituto

Esta entrega no cambia tablas, columnas ni relaciones: actualizar el código no exige reinstalar ni migrar datos si `db:prepare` valida la estructura existente. No ejecutar `schema.sql` ni `db:initialize` sobre esa instalación.

1. Detener el servidor y conservar el .env y las claves locales. En SSMS, respaldar SICE con copia completa `COPY_ONLY`, checksum y verificación; guardar la copia fuera del repositorio, sin sobrescribir respaldos anteriores.
2. En la carpeta del proyecto, ejecutar `git status --short`. Si hay cambios propios, conservarlos antes de continuar; no usar reset, clean ni restauraciones forzadas. Con el árbol limpio:

```powershell
git switch main
git pull --ff-only origin main
npm.cmd ci --omit=dev
npm.cmd run db:check
npm.cmd run db:prepare
npm.cmd start
```

Ejecutar cada orden solo si terminó correctamente la anterior. Si la rama diverge o la comprobación SQL falla, detener la actualización y revisar las diferencias; no borrar la base ni forzar el esquema. La configuración existente debe mantener HOST en loopback; para LAN seguir [RED_LOCAL](docs/RED_LOCAL.md).

3. Comprobar acceso, consulta de expedientes existentes, estudiantes y descarga PDF con un rol autorizado. Los registros, cuentas y contraseñas se conservan. No copiar el .env de otra computadora.

Las migraciones de presentación se conservan para mantenimiento y se ejecutan **solo mediante** `node scripts/actualizar-presentacion.js`, con servidor detenido; el script valida el motor y hace respaldo antes de escribir:

| Opción | Instalación que admite |
| --- | --- |
| `--demostracion-local` | Colección antigua exactamente reconocida: 99 estudiantes, siete cuentas y evidencia de demostración, sin expedientes ni apoderados. |
| `--codigos-personal` | Demostración identificada, con las siete cuentas conocidas y códigos PER-/CV-; normaliza únicamente esos códigos, con auditoría. |

Ninguna es una migración general para datos reales o colecciones modificadas. Si no coincide el estado, conservar los datos y actualizar únicamente el código; no quitar las protecciones del script. Los códigos antiguos siguen identificando sus registros. El estado concreto de la base del instituto debe comprobarse allí; no se ha accedido a esa computadora.

## Instalar en la computadora del salón

Requisitos: Windows, Node.js 24 o superior, SQL Server 2022, SSMS y `sqlcmd`. SQL Server debe aceptar autenticación mixta y conexiones TCP en el puerto 1433. La cuenta de Windows que instala necesita permisos para crear bases, usuarios y logins; la aplicación usará después una cuenta SQL limitada.

1. Usar el repositorio descargado o copiar `src/`, `public/`, `image/`, `database/`, `scripts/`, `package.json`, `package-lock.json`, `.env.example` y este README. No copiar los archivos privados `.env*` ni `node_modules/` de otra computadora. `test/` y `docs/` se conservan para comprobación y sustentación.
2. En SSMS, conectar al motor del salón con autenticación de Windows. Abrir **[database/schema.sql](database/schema.sql)** y ejecutar el archivo completo. Crea SICE si falta; solo instala sobre una base sin tablas. Si ya existe una instalación, se detiene sin borrarla. No ejecutar este esquema sobre la SICE actual del proyecto.
3. En PowerShell, dentro del proyecto:

```powershell
npm.cmd ci --omit=dev
npm.cmd run db:initialize -- --salon
npm.cmd run db:check
npm.cmd run db:prepare
npm.cmd start
```

Abrir **http://127.0.0.1:3000**. La inicialización genera `.env` con una cuenta SQL limitada y `.env.escolar.local` con las claves privadas de las siete cuentas. No sobrescribe archivos existentes. Las cuentas se crean inactivas en el SQL y se habilitan una sola vez mediante ese comando; no se usan contraseñas predeterminadas ni claves legibles en la base. Si falla la inicialización, conservar los archivos privados para diagnóstico antes de reintentar.

La instancia predeterminada es `tcp:127.0.0.1,1433`. Para otra computadora/puerto, establecer `DB_HOST` y `DB_PORT` en el entorno antes de inicializar; `DB_SETUP_SERVER` debe apuntar al mismo motor. `SQLCMD_PATH` permite indicar la ruta de `sqlcmd.exe` si no está en la ubicación habitual. La exposición funciona en `NODE_ENV=development`.

Los scripts administrativos usan archivos Unicode temporales para conservar las tildes y los eliminan al terminar; se evita la conversión de caracteres de la consola. Referencia: [entrada y salida Unicode de sqlcmd](https://learn.microsoft.com/en-us/sql/tools/sqlcmd/sqlcmd-utility?view=sql-server-ver16).

## Datos incluidos

Todos son **ficticios y exclusivos de la exposición**, año escolar 2026. Se instalan una sola vez; el servidor no carga datos al arrancar.

- 7 cuentas, 6 roles y 15 permisos.
- 99 alumnos: tres por cada sección A/B/C de primaria 1.º–6.º y secundaria 1.º–5.º; 33 aulas, 99 matrículas y 99 apoderados ficticios vinculados como padres.
- Nombres completos variados y 99 DNI ficticios de ocho dígitos, exclusivamente para pruebas; no representan documentos verificados ni un rango oficial reservado.
- 12 incidencias con relatos escolares naturales: 6 confirmadas, 3 borradores, 2 en seguimiento y 1 cerrada. Cubren las seis categorías y todas las prioridades; fechas lectivas de noviembre de 2026, responsables y plazos coherentes.
- Códigos internos de personal `CV-usuario`, estables aunque cambie el acceso. Códigos de estudiantes `EST-2026-00001` a `EST-2026-00099`; matrículas `MAT-000001` y expedientes `INC-000001` derivados de sus IDs, sin renumerar relaciones. El aviso general «Entorno de demostración» aparece en acceso, panel y PDF, sin etiquetas repetidas en los registros.
- Apoderados con nombres inventados y apellidos coherentes con sus hijos; documentos y contactos omitidos para no incorporar datos reales. Las altas desde los formularios mantienen sus validaciones habituales.
- Salud y Protección estudiantil restringidas. Autoría, participantes y evidencia de carga ficticia conservadas. Sin aprobaciones institucionales inventadas.

| Usuario | Persona ficticia | Rol | Clave en archivo privado |
| --- | --- | --- | --- |
| rsalazar | Ricardo Alberto Salazar Mendoza | Director | DIRECTOR_PASSWORD |
| mhuaman | María Elena Huamán Rojas | Subdirector | SUBDIRECTOR_PASSWORD |
| jparedes | José Luis Paredes Díaz | Coordinador de Tutoría | COORDINADOR_TUTORIA_PASSWORD |
| lramos | Lucía Patricia Ramos Vega | Docente | DOCENTE_PASSWORD |
| ctorres | Carlos Enrique Torres Castillo | Auxiliar | AUXILIAR_PASSWORD |
| hugodp19 | Hugo Vargas | Administrador | ADMINISTRADOR_PASSWORD |
| rvega | Roberto Andrés Vega López | Docente | RVEGA_PASSWORD |

Por la preferencia solicitada, Hugo y rvega reciben la misma clave inicial, con hashes scrypt y sales independientes. Las claves del archivo pueden quedar desactualizadas después de un restablecimiento; la base no permite recuperarlas en texto.

El Director verá nueve casos al instalar. Los tres borradores pertenecen a lramos, ctorres y rvega: cada propietario puede completarlos y confirmarlos. Solo el Administrador gestiona cuentas y ejecuta cambios autorizados; no tiene acceso a expedientes. Director y Subdirector ven «Aprobaciones de cuentas» para aprobar o rechazar solicitudes, sin acciones administrativas.

### Incidencias listas para probar

| Estado inicial | Cantidad | Qué probar |
| --- | --- | --- |
| Confirmada | 6 | Una de cada categoría; consultar detalle, prioridad y PDF. |
| Borrador | 3 | Completar y confirmar con lramos, ctorres o rvega, según su propietario. |
| En seguimiento | 2 | Agregar actuaciones y revisar el historial con jparedes. |
| Cerrada | 1 | Consultar la conclusión y probar reapertura con una autoridad. |

Sin filtros, al terminar la instalación: rsalazar y mhuaman ven **9 casos** cada uno; jparedes ve **7**; lramos, ctorres y rvega ven **2** cada uno. Los borradores ajenos y los casos restringidos respetan los permisos; hugodp19 no accede a incidencias. Estos números cambian al crear o confirmar nuevos casos.

Si no aparecen casos, comprueba que la conexión apunte a la nueva SICE instalada con este esquema y que hayas iniciado sesión con una cuenta operativa. En SSMS puedes verificar la carga con `SELECT estado, COUNT(*) AS cantidad FROM SICE.dbo.incidencias GROUP BY estado;`. Ejecutar `npm start` o `git pull` no carga casos. Si ya existe una SICE con tablas, no la borres ni vuelvas a ejecutar el esquema: conserva esa instalación y prepara la demostración en otra instancia SQL Server vacía.

### Actualización de la colección local anterior

`node scripts/actualizar-presentacion.js --demostracion-local`, con el servidor detenido, solo acepta SICE en desarrollo, los 99 alumnos y 7 usuarios conocidos, su evidencia de carga ficticia y ausencia de expedientes/apoderados. Primero crea un respaldo `COPY_ONLY` con checksum en el directorio de respaldos de SQL Server y ejecuta `RESTORE VERIFYONLY`; después actualiza en transacción, conservando IDs, claves, permisos e historial. Rechaza identidades distintas y segundas ejecuciones. No es una migración para instalaciones reales ni ejecuta `schema.sql` sobre tablas existentes.

La normalización posterior usa `node scripts/actualizar-presentacion.js --codigos-personal`: respalda primero y cambia únicamente los siete códigos conocidos `PER-usuario` a `CV-usuario`, con auditoría y sin renumerar personas. Repetirla sobre códigos ya normalizados no cambia datos. No renombra el código cuando después se edita el nombre de acceso.

## Recorrido para demostrar el sistema

1. Entrar como Director y consultar los casos, filtros, prioridades, detalle y PDF.
2. Entrar como lramos, ctorres o rvega; completar su borrador y confirmar. Crear también una incidencia nueva.
3. Seleccionar reportante usuario o estudiante; para alumnos usar nivel, grado y sección. Elegir participantes sin repetir personas.
4. Añadir seguimiento y revisar los plazos. Cerrar o reabrir con un rol autorizado y reautenticación.
5. Entrar con otra cuenta para comprobar que borradores ajenos y casos restringidos no se muestran fuera del permiso.
6. Probar estudiantes y apoderados con Director/Subdirector/Coordinador; cuentas con Administrador y aprobación independiente de las autoridades.

Un estudiante comunica hechos, pero el personal registra con su sesión. El reportante no se añade automáticamente como participante. «Describir otro hecho» permite texto libre dentro de la categoría; las versiones anteriores siguen disponibles en el detalle.

En fichas de estudiantes y apoderados, el DNI exige exactamente 8 dígitos y el celular exactamente 9, sin letras, espacios internos ni prefijo. El formulario limita escritura y pegado; el servidor también rechaza valores inválidos. Al registrar o editar un apoderado, «Celular:» es obligatorio y «Correo (opcional)» puede quedar vacío. El celular propio del estudiante es opcional. Carnet de extranjería y pasaporte conservan su formato alfanumérico.

## Consultar nombres en SSMS

En la interfaz, los documentos peruanos se muestran sin el sufijo «(PE)»; el país emisor se conserva en la base.

«Nuevo estudiante» está junto al título de Estudiantes y apoderados, antes del buscador; al pulsarlo, abre el registro y lleva al campo Nombres.

Los nombres y documentos se guardan en `personas`; los identificadores mantienen las relaciones. En **SICE > Vistas > dbo.v_estudiantes** puedes ver código, nombres, apellidos y documento juntos, sin duplicarlos en las tablas. Actualiza el Explorador de objetos si la vista no aparece. Estas consultas son de solo lectura:

```sql
USE SICE;
SELECT codigo_estudiante, nombres, apellidos, tipo_documento, numero_documento
FROM dbo.v_estudiantes
ORDER BY apellidos, nombres;

SELECT u.nombre_usuario AS usuario,
       CONCAT(p.nombres, N' ', p.apellidos) AS nombre_completo,
       r.nombre AS rol, u.activo
FROM usuarios u
JOIN personas p ON p.id = u.id_persona
JOIN roles r ON r.id = u.id_rol
ORDER BY r.nombre, p.apellidos;

SELECT e.codigo_estudiante AS codigo,
       CONCAT(p.nombres, N' ', p.apellidos) AS nombre_completo,
       a.anio_lectivo, a.nivel, a.grado, a.seccion
FROM estudiantes e
JOIN personas p ON p.id = e.id_persona
LEFT JOIN matriculas m ON m.id_estudiante = e.id_persona
LEFT JOIN aulas a ON a.id = m.id_aula
ORDER BY a.nivel, a.grado, a.seccion, p.apellidos;
```

La segunda consulta incluye matrículas históricas; un alumno puede aparecer varias veces cuando tenga más de una.

## Organización y pruebas

- `public/`: interfaz; `src/`: servidor y consultas.
- `database/schema.sql`: único SQL de instalación, estructura y datos de salón.
- `scripts/`: inicialización de claves, verificación y administración técnica.
- `test/`: pruebas aisladas de seguridad, seis roles, navegador e instalación nueva.
- `docs/`: [modelo](docs/DISENO.md) y [reglas funcionales](docs/REGLAS_FUNCIONALES.md).

Mantener funciones con responsabilidades claras, sangría de dos espacios en JavaScript, condiciones y bucles con llaves y comentarios breves por bloques importantes. Conservar el orden de preparación, acciones, comprobaciones y limpieza en las pruebas; no comentar cada instrucción.

Para desarrollar y comprobar desde el repositorio completo:

```powershell
npm.cmd ci
npm.cmd test
node test/interfaz-browser.js
```

La última orden incluye SQL Server, Chrome y la instalación desde cero. Requiere permisos de Windows para crear y retirar bases temporales propias. Compara SICE antes/después: pausar el servidor principal durante esa suite y volver a iniciarlo al terminar. No guarda capturas ni PDF. No publicar `.env*` privados, respaldos, capturas ni `node_modules/`; únicamente `.env.example` sirve de plantilla sin credenciales. `npm run test:sqlserver` ejecuta la variante sin navegador.

Verificación del 12 de diciembre de 2026 en SQL Server 17 y Chrome (con SQLCMD_PATH y DB_SETUP_SERVER de la instancia local). Se repitieron las 8 pruebas básicas y las 92 de integración con éxito.

Revisión del 10 de diciembre de 2026: **8/8 pruebas básicas y 92/92 de integración/Chrome aprobadas**, sin fallos ni omisiones. Incluye seis roles, estudiantes/apoderados, PDF, instalación desde cero, migraciones y restauración aislada con datos/permisos idénticos. SICE permaneció intacta; CHECKDB y CHECKCONSTRAINTS no detectaron errores. npm audit de producción informó cero vulnerabilidades conocidas. Se revisaron Git y los archivos publicables: las capturas y archivos privados quedan excluidos; `.env.example` no contiene credenciales. Detalles, pendientes institucionales y revisión de limpieza en [RESULTADOS.md](RESULTADOS.md). Publicación autorizada mediante commits separados y Pull Request; impresión física y validación en el instituto pendientes.
