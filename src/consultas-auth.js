import { bloqueo, venceEn, vigenciaSesion } from './consultas.js';
import { resumir } from './seguridad.js';

const seleccionUsuario = (db, bloquear = false) => `
  SELECT u.id,
    u.id_persona,
    u.id_rol,
    u.nombre_usuario,
    u.contrasena_hash,
    u.activo,
    p.activo AS persona_activa,
    p.es_personal,
    CONCAT(p.nombres, ' ', p.apellidos) AS nombre,
    r.codigo AS rol
  FROM usuarios u ${bloquear ? bloqueo(db) : ''}
    JOIN personas p ON p.id = u.id_persona
    JOIN roles r ON r.id = u.id_rol
`;

export async function buscarUsuario(db, nombre, bloquear = false) {
  const [filas] = await db.execute(`${seleccionUsuario(db, bloquear)} WHERE u.nombre_usuario = ?`, [
    nombre
  ]);
  return filas[0];
}

// Carga permisos del rol; el servidor aplica además los límites institucionales.
export async function cargarPermisos(db, usuario) {
  const [filas] = await db.execute(
    `
      SELECT p.codigo
      FROM permisos p
        JOIN roles_permisos rp ON rp.id_permiso = p.id
      WHERE rp.id_rol = ?
      ORDER BY p.codigo
    `,
    [usuario.id_rol]
  );
  return { ...usuario, permisos: filas.map((fila) => fila.codigo) };
}

// Añade el evento de acceso al historial con el actor y rol que lo realizaron.
export async function registrarAcceso(db, usuario, accion) {
  await db.execute(
    `
      INSERT INTO historial (id_actor, id_rol_actor, ocurrido_en, accion, id_usuario_afectado)
      VALUES (?, ?, SYSUTCDATETIME(), ?, ?)
    `,
    [usuario.id, usuario.id_rol, accion, usuario.id]
  );
}

export async function limitarIntentos(db, ip, nombre) {
  // Conserva el límite de intentos aunque se reinicie el servidor.
  for (const [valor, limite] of [
    [`ip:${ip}`, 100],
    [`cuenta:${nombre.toLowerCase()}`, 10]
  ]) {
    const clave = resumir(valor);
    await db.execute(
      db.sqlite ? `
        INSERT INTO intentos_acceso (clave, cantidad, vence_en)
        VALUES (?, 1, ${venceEn(db, 15)})
        ON CONFLICT(clave) DO UPDATE SET
          cantidad = CASE WHEN vence_en <= SYSUTCDATETIME() THEN 1 ELSE cantidad + 1 END,
          vence_en = CASE WHEN vence_en <= SYSUTCDATETIME() THEN excluded.vence_en ELSE vence_en END
      ` : `
        MERGE intentos_acceso
        WITH (HOLDLOCK) AS destino USING (
            SELECT ? AS clave
          ) AS origen ON origen.clave = destino.clave
        WHEN MATCHED THEN
        UPDATE SET
          cantidad = CASE
            WHEN vence_en <= SYSUTCDATETIME() THEN 1
            ELSE cantidad + 1
          END,
          vence_en = CASE
            WHEN vence_en <= SYSUTCDATETIME() THEN DATEADD(MINUTE, 15, SYSUTCDATETIME())
            ELSE vence_en
          END
        WHEN NOT MATCHED THEN
        INSERT
          (clave, cantidad, vence_en)
        VALUES (origen.clave, 1, DATEADD(MINUTE, 15, SYSUTCDATETIME()));
      `,
      [clave]
    );
    const [[fila]] = await db.execute('SELECT cantidad FROM intentos_acceso WHERE clave = ?', [
      clave
    ]);
    if (fila.cantidad > limite) {
      return false;
    }
  }
  return true;
}

// Guarda las huellas de la sesión y su vencimiento.
export async function guardarSesion(db, usuario, token, anterior) {
  if (anterior) {
    await db.execute('DELETE FROM sesiones WHERE token_hash = ?', [resumir(anterior)]);
  }
  await db.execute(
    `
      INSERT INTO sesiones (
          token_hash,
          id_usuario,
          credencial_hash,
          creada_en,
          ultima_actividad_en,
          vence_en
        )
      VALUES (
          ?,
          ?,
          ?,
          SYSUTCDATETIME(),
          SYSUTCDATETIME(),
          ${venceEn(db, 480)}
        )
    `,
    [resumir(token), usuario.id, resumir(usuario.contrasena_hash)]
  );
  await db.execute('DELETE FROM intentos_acceso WHERE clave = ?', [
    resumir(`cuenta:${usuario.nombre_usuario.toLowerCase()}`)
  ]);
  await registrarAcceso(db, usuario, 'sesion_iniciada');
}

// Invalida sesiones vencidas, inactivas o con una clave anterior.
export async function buscarSesion(db, token) {
  const [filas] = await db.execute(
    `
      ${seleccionUsuario(db)}
      JOIN sesiones s ON s.id_usuario = u.id
      WHERE s.token_hash = ?
        AND ${vigenciaSesion(db)}
        AND u.activo = 1
        AND p.activo = 1
        AND p.es_personal = 1
    `,
    [resumir(token)]
  );
  if (!filas[0]) {
    await db.execute('DELETE FROM sesiones WHERE token_hash = ?', [resumir(token)]);
    return null;
  }
  await db.execute(
    'UPDATE sesiones SET ultima_actividad_en = SYSUTCDATETIME() WHERE token_hash = ?',
    [resumir(token)]
  );
  return cargarPermisos(db, filas[0]);
}

// Revoca el token concreto y deja evidencia del cierre de sesión.
export async function borrarSesion(db, token, usuario) {
  await db.execute('DELETE FROM sesiones WHERE token_hash = ?', [resumir(token)]);
  await registrarAcceso(db, usuario, 'sesion_cerrada');
}
