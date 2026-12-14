# Paridad funcional entre main y demo-local

Revisión del 13 de diciembre de 2026 y validación de publicación del 14 de diciembre. Base comparada: `main`/`origin/main` en `a352fbe`, `origin/demo-local` en `4a05ae0`. Correcciones publicadas en `entrega/paridad-demo-local-20261214` mediante commits separados y PR hacia `demo-local`. La copia principal y sus documentos locales se conservaron; main no se modifica.

## Comparación y correcciones

| Área | Comprobación |
| --- | --- |
| Interfaz | `public/` e `image/` idénticos a main: HTML, CSS, JavaScript, logo, formularios y navegación. Chrome a 1280, 1024 y 768 px, sin desbordes en los recorridos comprobados. |
| Seguridad y permisos | `autenticacion.js` y `seguridad.js` idénticos. Seis roles, Administrador sin expedientes, restricciones por autor/reserva/conflicto, sesiones, scrypt, CSRF, reautenticación y límites de intentos comprobados. |
| Negocio | Incidencias, cambios, cuentas y estudiantes conservan el código de main, salvo la importación de transacciones. Se probaron las seis categorías, mínimos, borradores/versiones, seguimiento, cierre/reapertura, rectificación y anulación lógica. |
| Cuentas | Primera decisión, doble decisión, desacuerdo, independencia, continuidad, vencimiento, ejecución única y revocación de sesiones comprobados. |
| Gestión escolar | Documentos, nombres, teléfono, duplicados, reserva, matrículas históricas, apoderado principal y conservación de identidades comprobados por API y navegador. |
| PDF | `informes.js` idéntico. Permisos, autoría histórica, contenido extenso, paginación y descarga desde botones comprobados en memoria. |
| Modelo | 22 tablas, 225 columnas y 76 FK. Los nombres de las 148 restricciones CHECK y de los índices coinciden con main; se mantienen las relaciones compuestas y la vista `v_estudiantes`. Los tipos nativos no son equivalentes, según el apartado siguiente. |

No se encontraron pantallas, rutas ni acciones de negocio eliminadas. Las consultas distintas adaptan bloqueos, paginación, búsqueda, fechas, hashes y retorno de IDs al motor. Se corrigieron estos problemas:

1. **BIGINT:** la lectura mediante `Number` fallaba con IDs válidos mayores que el entero seguro de JavaScript. Se leen con `BigInt` y se devuelven como cadenas, conservando los dígitos. Regresión comprobada con `9223372036854775806` en inserción y consulta, con rollback.
2. **HTTPS y origen:** el arranque SQLite ignoraba `HOST`, `APP_ORIGIN` y `TRUST_PROXY_LOCAL`. Ambos arranques usan ahora `configuracion-servidor.js`, conservando escucha local, proxy HTTPS explícito, cookie Secure y bloqueo de gestión en producción. SQLite toma las opciones del entorno; no carga `.env` privados de SQL Server.
3. **Contrato transaccional:** las consultas de una transacción SQLite lanzaban excepciones síncronas, mientras SQL Server devuelve promesas rechazadas. El adaptador ofrece ahora el mismo contrato asíncrono.
4. **Auditoría existente:** se aseguran los disparadores al abrir una colección reconocida, también si ya existe. La prueba retira un disparador en su archivo aislado y comprueba que la reapertura restaura la protección sin borrar filas. No se reinstala el esquema ni se modifican contraseñas existentes.

## Pruebas ejecutadas

Entorno: Windows, Node.js 26.13.0, SQL Server 2022 (versión principal 16), SQLite integrado y Chrome local. Las escrituras se hicieron únicamente en recursos temporales propios; SICE se comparó antes/después y quedó idéntica. No se guardaron capturas, PDF ni registros temporales en el proyecto.

La prueba original conserva un respaldo verificado en el directorio Backup de SQL Server, fuera del repositorio. La restauración aislada confirmó datos y permisos idénticos e integridad sin errores; se retiró la base restaurada.

| Rama y comando | Resultado |
| --- | --- |
| main: `npm.cmd test` | 8/8 aprobadas |
| main: `node test/interfaz-browser.js` | 92/92 aprobadas; incluye instalación, migración, respaldo y restauración aislada |
| demo-local: `npm.cmd test` | 24/24 aprobadas |
| demo-local: `npm.cmd run test:sqlite:browser` | 82 registradas: 79 aprobadas, 3 omitidas, 0 fallos |

La suite SQLite reutiliza las mismas aserciones funcionales de main. Solo cambian la preparación de la base temporal, la representación UTC de sus fixtures y las consultas de prueba dependientes del dialecto. `npm run test:sqlite` ejecuta esa suite sin navegador; no debe sumarse como cobertura adicional.

El 14 de diciembre se clonó desde GitHub el commit `057ada1`, que contiene las tres correcciones de código/pruebas; el commit de documentación posterior no altera la aplicación. Antes de instalar se confirmó ausencia de `.env`, `node_modules` y `.local`. `npm install` instaló 157 paquetes y reportó cero vulnerabilidades; `npm start` creó la colección y atendió en `http://127.0.0.1:3000`. Se repitieron 24/24 básicas y 79 pruebas de integración/Chrome, con las mismas tres omisiones.

La instalación real del clon permitió los siete accesos y seis roles con los totales previstos (D/SD: 9, CT: 7, DO/AU/DO adicional: 2, AD sin expedientes), bloqueó lectura reservada indebida y produjo nueve PDF válidos en memoria. Chrome verificó presentación, fichas, matrícula y apoderado a 1280, 1024 y 768 px. Un segundo `npm start`, después de detener el proceso anterior, conservó cuentas, hashes de contraseña y todas las tablas de negocio. La suite completa comprobó además registros, confirmación, seguimiento, decisiones, cierre/reapertura y gestión escolar. Los archivos de comprobación e instalación se mantuvieron en un directorio temporal fuera del proyecto; no se publican.

Las tres omisiones explícitas son: inspección de versión/catálogo de SQL Server, interrupción de su conexión TCP y observación de bloqueos mediante sus vistas administrativas. SQLite comprueba estructura/persistencia y orden de revocación mediante pruebas propias; no tiene una conexión TCP al motor. Los grupos de instalación administrativa, migración y respaldo/restauración SQL Server tampoco se invocan en la suite SQLite: son los otros diez resultados de diferencia entre 92 y 82, incluidos sus grupos contenedores. Su equivalente local de primera instalación, reapertura y preservación se comprueba en `demo.test.js`.

## Diferencias nativas y límites

- **Concurrencia:** SQLite admite un escritor por archivo. La cola de conexión y `BEGIN IMMEDIATE` preservan atomicidad, idempotencia y el orden entre escritura y revocación; no reproducen los bloqueos por fila ni la concurrencia y diagnóstico del servidor. La prueba cubre una instancia de la aplicación, no carga entre varios procesos. [Aislamiento de SQLite](https://www.sqlite.org/isolation.html).
- **Permisos del motor:** no existen logins de servidor, autenticación Windows ni `GRANT`/`REVOKE`. Se conserva íntegramente la autorización de aplicación; disparadores protegen auditoría y borrado desde sus consultas. El propietario del archivo puede alterar el esquema fuera de la aplicación, por lo que no equivale a la cuenta SQL limitada. [Funciones SQL omitidas](https://www.sqlite.org/omitted.html).
- **Tipos y ordenación:** SQLite usa tablas STRICT con INTEGER, TEXT y REAL, sin equivalencia nativa a todas las longitudes NVARCHAR, DATETIME2(6), DATE y DECIMAL. Las validaciones HTTP siguen siendo las mismas; la garantía ante SQL arbitrario externo es distinta. Los instantes tienen milisegundos y los importes usan coma flotante con validación de dos decimales. Las búsquedas normalizan tildes y mayúsculas, pero el orden y todas las equivalencias Unicode de `Latin1_General_100_CI_AI_SC` no se reproducen exactamente. Estas diferencias podrían requerir otra representación o intercalación específica, no quitar validaciones del servidor. [Tipos y colaciones](https://www.sqlite.org/datatype3.html), [coma flotante](https://www.sqlite.org/floatingpoint.html).
- **Administración:** no se pueden ejecutar ni intercambiar los scripts T-SQL de instalación, logins, migraciones, BACKUP/RESTORE, CHECKDB y permisos. No hay conversión automática entre `.bak` y `.sqlite`, ni se añadió un sistema de respaldo SQLite. Conservar el archivo con el servicio detenido es una operación diferente del procedimiento SQL Server.

Las restricciones institucionales pendientes de main también permanecen: revisión formal y reducción de reserva no habilitadas, ausencia de firmas electrónicas y validación institucional pendiente. Las pruebas respaldan la paridad de los recorridos cubiertos; no certifican equivalencia absoluta de motores ni habilitan producción institucional.
