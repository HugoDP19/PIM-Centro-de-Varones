# SISTEMA WEB DE GESTIÓN DE CONVIVENCIA ESCOLAR PARA LA I.E.P. N.° 20874 “CENTRO DE VARONES” – CAÑETE.

## Rama demo-local

Esta rama sirve la demostración en la misma computadora mediante Node.js 24+, Express y SQLite integrado. Ver [inicio y credenciales](README.md). La rama main conserva SQL Server. Los scripts de SQL Server y sus datos privados quedan fuera del arranque de la demostración.

- `src/demo.js` escucha en 127.0.0.1 y abre `.local/convivencia.sqlite`. El esquema `database/demo.sql` corresponde solo a SQLite. Los datos ficticios se instalan en una transacción la primera vez. El marcador de aplicación y la versión impiden reutilizar una base ajena.
- `src/sqlite.js` gestiona la conexión, la reserva de escrituras y las claves ficticias. `src/consultas.js` reúne las diferencias de consultas. La autorización, la interfaz, el PDF y las validaciones son comunes a ambos motores.
- El aviso de demostración permanece en el acceso, el panel y los informes. No guardar datos reales, trasladar archivos privados ni publicar la base local. El diseño y los códigos de identificación se mantienen.
- Las pruebas de SQLite usan un archivo temporal propio. Ejecutar `npm test`. La verificación del 12 de diciembre de 2026 aprobó 18 pruebas, incluidos los seis roles, nueve PDF, permisos, historial, doble decisión, cambio de matrícula y persistencia. La instalación limpia con npm install y npm start, sin .env ni node_modules previos, se comprobó con Chrome a 1280, 1024 y 768 px. Los resultados de SQL Server se documentan en main.
- Conservar las diferencias entre motores descritas en el README y actualizar ambos esquemas cuando cambie el modelo.

### Paridad comprobada el 13 de diciembre de 2026

Comparación de `main` (`a352fbe`) con `demo-local` (`4a05ae0`) y correcciones locales posteriores. Interfaz, logo, autenticación, permisos y generación de PDF idénticos; los módulos de negocio solo cambian la importación del gestor transaccional. Se corrigió la lectura de identificadores BIGINT, se unificaron las opciones HTTPS/proxy con main y se aseguró la protección de auditoría al reabrir bases existentes. No se alteraron las 22 tablas ni los datos instalados.

En `main` pasaron 8/8 pruebas básicas y 92/92 de integración y Chrome. SICE quedó idéntica y el respaldo verificado se conserva fuera del proyecto. La suite común verifica los seis roles, validaciones, decisiones independientes, reserva, estudiantes, apoderados, concurrencia y PDF. SQLite comprueba por separado estructura, persistencia y los dos órdenes de revocación. Ver [paridad, límites y comandos](docs/PARIDAD_SQLITE.md).

### Publicación del 14 de diciembre de 2026

Se verificó el commit `057ada1` de la rama de entrega en un clon nuevo de GitHub. La instalación solo requirió `npm install` y `npm start`. Se comprobaron los siete accesos de los seis roles, la reserva, nueve PDF y la presentación en Chrome. Los datos y las contraseñas se conservaron tras reiniciar. En el clon pasaron 24/24 pruebas básicas y 79 de integración y Chrome, con 3 omisiones específicas de SQL Server y cero fallos. Las instrucciones de instalación corresponden a `demo-local`.

## Seguridad y reglas comunes

- Las prohibiciones institucionales prevalecen sobre permisos SQL configurables. Autorizar y validar cada acción en el servidor, parametrizar consultas y revalidar cuenta, sesión, credencial, rol y permisos dentro de las transacciones sensibles.
- SQLite reserva la escritura antes de consultar cuentas y expedientes. Una escritura termina antes de una desactivación efectiva o se rechaza después. Sin autoaprobación, suplencias inventadas ni eliminación física de incidencias, versiones o evidencia.
- Contraseñas con scrypt y sal individual; política de 8–12 caracteres con mayúscula, minúscula, número y signo. Tokens resumidos, sesiones revocables de ocho horas y treinta minutos de inactividad, cookies httpOnly/SameSite, protección de origen y límites de intentos. Escucha local; HTTPS mediante proxy local explícito, con cookie Secure. Producción mantiene bloqueadas las rutas de gestión, igual que main.
- Auditoría sin contraseñas, tokens ni hashes de cuentas. `.env` y `.env.escolar.local` son privados; solo `.env.example`, sin credenciales, se versiona. No imprimir secretos ni errores internos.
- Las rutas de gestión siguen bloqueadas con HTTP 503 en `NODE_ENV=production`, hasta la validación institucional pendiente. El funcionamiento de demostración usa `development`.

## Roles y gestión de cuentas

- Director/Subdirector consultan expedientes internos y restringidos con permiso; Coordinador de Tutoría, internos; Docente/Auxiliar, internos propios por registrador. Ser reportante o participante no concede lectura. Cada rol operativo ve solo sus borradores.
- Administrador gestiona exclusivamente cuentas/permisos: no accede a expedientes, estudiantes, historial escolar ni PDF. Solo él solicita y ejecuta cambios de cuentas. Director/Subdirector ven «Aprobaciones de cuentas» y únicamente aprueban o rechazan; los otros roles no acceden al módulo.
- Administrador puede crear cuentas operativas inactivas de personal existente y editar su nombre de acceso. Activación es independiente; cuentas de autoridad/Administrador requieren autorización. No cambia identidades escolares.
- Activación/desactivación/restablecimiento se resuelven con la primera decisión válida. Cambios de rol/permisos y creación de autoridades/Administrador requieren ambas decisiones: ambas aprueban, aprobada; Director rechaza, rechazada tras registrar ambas; Director aprueba y Subdirector rechaza, desacuerdo bloqueado.
- Operación exacta y vigente durante 24 horas, fundamento, reautenticación, declaración de independencia y ejecución única. Sin cambios propios ni permisos del propio rol; quien decide no ejecuta. Conservar una cuenta activa de cada autoridad y Administrador y sus permisos esenciales; cambios de cuentas/permisos revocan sesiones.
- Si falta autoridad independiente o existe conflicto, se bloquea. Administrador no sustituye autoridades. Solicitudes antiguas de autoridades no se continúan bajo la política actual de gestión exclusiva del Administrador.

## Incidencias, seguimiento y PDF

- Seis categorías: convivencia, disciplina, salud, seguridad, bienes y protección estudiantil. Al confirmar: tipo, título, descripción, prioridad, confidencialidad y reportante; requisitos específicos y mínimo de estudiantes dependen del tipo y se validan en backend. No inventar datos desconocidos.
- Reportante comienza con usuarios activos; para estudiantes se eligen nivel, grado y sección. El personal registra con su sesión aunque el hecho lo comunique un estudiante. Autoría, fechas e identidad/rol históricos se conservan automáticamente.
- «Describir otro hecho» permite relato libre dentro de la categoría, sin crear tipos arbitrarios ni eludir mínimos o reserva. No se muestra la opción interna duplicada. Lugares escolares simplificados; matrícula del participante representa el aula histórica cuando se conoce.
- Involucrados admite estudiantes y testigos adultos registrados, sin repetir personas aunque cambie su participación. El reportante no se añade automáticamente. Buscar/escribir un nombre no crea una persona; búsquedas paginadas y selección conservada al editar.
- Borradores propios se editan mediante nuevas versiones. Hechos confirmados no se editan directamente; seguimiento por adición y correcciones enlazadas, con responsable y plazo civil visibles. Reintentos con UUID y mismo contenido no duplican; reutilizarlo con contenido distinto devuelve 409.
- Salud y Protección son restringidas; violencia, testigos confidenciales y sensibilidad declarada protegen todo el expediente, versiones y actuaciones. No hay clasificador narrativo automático ni acceso parcial. Al perder acceso tras confirmar/aportar, el registrador recibe solo constancia, sin contenido ni PDF.
- Rectificación/anulación exige motivo, versión base y decisión independiente por cuenta y persona. D/SD evalúan y deciden; CT puede revisar internos sin aprobar. Resolución documental limitada a errores materiales de título/lugar o duplicados comprobados; hechos, participantes, clasificación o reducción de reserva requieren revisión formal aún bloqueada. Una propuesta sensible protege inmediatamente el expediente.
- D/SD/CT pueden cerrar/reabrir dentro de su ámbito con motivo y reautenticación. Cerrar requiere revisión de actuaciones/plazos y ausencia de solicitudes pendientes; añade conclusión. No se reabren anuladas ni se borran casos.
- PDF exige autorización propia, excluye borradores y contenido fuera del ámbito; identifica al registrador histórico, no al descargador. No se guardan PDF permanentes ni se simulan firmas electrónicas.

## Estudiantes, matrícula y apoderados

- Gestión exclusiva de D/SD/CT mediante `estudiantes.crear`, con reautenticación en escrituras y reserva también en fichas, búsquedas, contadores y apoderados compartidos. Alta inicial atómica; código único e inmutable, aula activa y año lectivo coherente.
- «Nuevo estudiante» está junto al título y lleva al formulario/campo Nombres. Selección dependiente de nivel/grado/sección. Nombres admiten letras Unicode, tildes, espacios, apóstrofes y guiones; no números ni símbolos ajenos.
- Documento opcional: DNI peruano de ocho dígitos, carnet/pasaporte con formatos propios o código provisional. País/tipo/número únicos; no se consulta identidad oficial ni se fusionan homónimos. Se omite «(PE)» visualmente, conservando el país en SQL.
- Al registrar/editar apoderado, «Celular:» es obligatorio y exige nueve dígitos, sin letras ni prefijo; «Correo (opcional)» puede quedar vacío. Celular propio del estudiante opcional. Interfaz y servidor validan; escritura/pegado inválidos se rechazan sin truncar identificadores. No se rellenan contactos antiguos ni se alteró la asociación de personas existentes.
- Un adulto puede representar a varios alumnos; asociarlo no crea cuenta. Personal existente se vincula antes de poder editarlo mediante estas rutas. Identidades con expedientes/cuentas/revisiones no se reescriben; contacto editable y nacimiento histórico protegido.
- Nueva matrícula o sustitución del principal conserva IDs/filas anteriores y finaliza su vigencia el día previo. Sin superposición, sustituciones en el mismo día ni cierre de matrícula que deje fuera hechos históricos. Todo cambio se audita.
