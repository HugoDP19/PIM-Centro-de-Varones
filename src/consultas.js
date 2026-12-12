// Revierte la operación completa si falla algún paso.
export async function transaccion(pool, operacion) {
  const db = await pool.getConnection();
  try {
    await db.beginTransaction();
    const resultado = await operacion(db);
    await db.commit();
    return resultado;
  } catch (error) {
    await db.rollback();
    throw error;
  } finally {
    db.release();
  }
}

// SQL Server reserva filas. SQLite ya reservó la escritura al iniciar la transacción.
export function bloqueo(db) {
  return db.sqlite ? '' : 'WITH (UPDLOCK, HOLDLOCK)';
}

// Los límites son constantes del servidor. El desplazamiento se envía por separado.
export function paginar(db, cantidad, desde = '?') {
  return db.sqlite
    ? `LIMIT ${cantidad} OFFSET ${desde}`
    : `OFFSET ${desde} ROWS FETCH NEXT ${cantidad} ROWS ONLY`;
}

// Busca nombres con o sin tildes. El texto buscado siempre es un parámetro.
export function contiene(db, campo) {
  return db.sqlite
    ? `normalizar(${campo}) LIKE normalizar(?) ESCAPE '!'`
    : `${campo} LIKE ? ESCAPE '!'`;
}

export function venceEn(db, minutos) {
  return db.sqlite
    ? `strftime('%Y-%m-%dT%H:%M:%fZ', 'now', '${minutos} minutes')`
    : `DATEADD(MINUTE, ${minutos}, SYSUTCDATETIME())`;
}

// Si cambia la contraseña, la huella anterior deja de validar la sesión.
export function vigenciaSesion(db) {
  const huella = db.sqlite
    ? 'sha256(u.contrasena_hash)'
    : "LOWER(CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', CONVERT(VARCHAR(255), u.contrasena_hash)), 2))";
  return `s.vence_en > SYSUTCDATETIME()
        AND s.ultima_actividad_en > ${venceEn(db, -30)}
        AND s.credencial_hash = ${huella}`;
}
