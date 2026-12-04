import { Router } from 'express';
import { autorizar } from './autenticacion.js';
import { actorVigente } from './cuentas.js';
import {
  rechazar,
  tienePermiso,
  validarIdentificador,
  validarTexto,
  huellaRegistro
} from './seguridad.js';
import { transaccion } from './database.js';
import * as consultas from './consultas-incidencias.js';
import { generarInforme } from './informes.js';
import { rutasCambios } from './cambios-incidencias.js';

// Define los campos por categoría; los mínimos se comprueban al confirmar.
export const camposCategoria = {
  convivencia: ['ambito_convivencia', 'requiere_mediacion'],
  disciplina: ['gravedad_disciplinaria', 'norma_referida'],
  salud: ['sintomas_observados', 'requiere_atencion_inmediata'],
  seguridad: ['riesgo_identificado', 'riesgo_persistente'],
  bienes: ['descripcion_dano', 'monto_estimado', 'moneda'],
  proteccion_estudiantil: ['riesgo_inmediato', 'requiere_derivacion']
};
const camposEspecificos = Object.values(camposCategoria).flat();
const booleanos = [
  'requiere_mediacion',
  'requiere_atencion_inmediata',
  'riesgo_persistente',
  'riesgo_inmediato',
  'requiere_derivacion'
];
const obligatoriosAlConfirmar = {
  convivencia: ['ambito_convivencia', 'requiere_mediacion'],
  disciplina: ['gravedad_disciplinaria'],
  salud: ['sintomas_observados', 'requiere_atencion_inmediata'],
  seguridad: ['riesgo_identificado', 'riesgo_persistente'],
  bienes: ['descripcion_dano'],
  proteccion_estudiantil: ['riesgo_inmediato', 'requiere_derivacion']
};

// Convierte instantes con zona explícita y rechaza fechas inválidas o futuras.
function fechaHecho(valor) {
  if (valor === null || valor === '' || valor === undefined) {
    return null;
  }
  if (
    typeof valor !== 'string' ||
    !/^\d{4}-\d\d-\d\dT\d\d:\d\d(?::\d\d)?(?:\.\d{1,3})?(Z|[+-]\d\d:\d\d)$/.test(valor) ||
    !fechaCivilValida(valor.slice(0, 10)) ||
    Number(valor.slice(11, 13)) > 23
  ) {
    rechazar(400, 'Fecha y hora no válidas.');
  }
  const fecha = new Date(valor);
  if (!Number.isFinite(fecha.getTime()) || fecha.getTime() > Date.now() + 60000) {
    rechazar(400, 'La fecha del hecho debe ser válida y no estar en el futuro.');
  }
  return fecha;
}

function fechaCivilValida(valor) {
  if (typeof valor !== 'string' || !/^\d{4}-\d\d-\d\d$/.test(valor)) {
    return null;
  }
  const fecha = new Date(`${valor}T00:00:00Z`);
  return Number.isFinite(fecha.getTime()) && fecha.toISOString().slice(0, 10) === valor;
}

// Interpreta la fecha civil de Lima y valida los filtros antes de consultar SQL Server.
function filtrosListado(consulta) {
  const buscar = consulta.buscar ? validarTexto(consulta.buscar, 'búsqueda', 100) : '';
  const categoria = consulta.categoria || '';
  const estado = consulta.estado || '';
  if (typeof categoria !== 'string' || typeof estado !== 'string') {
    rechazar(400, 'Filtros de búsqueda no válidos.');
  }
  if (categoria && !Object.hasOwn(camposCategoria, categoria)) {
    rechazar(400, 'Categoría de búsqueda no válida.');
  }
  if (
    estado &&
    !['borrador', 'confirmada', 'en_seguimiento', 'cerrada', 'anulada'].includes(estado)
  ) {
    rechazar(400, 'Estado de búsqueda no válido.');
  }
  const filtros = { buscar, categoria, estado };
  const codigo = buscar.match(/^(?:INC-)?(\d{1,20})$/i);
  const fecha = buscar.match(/^(\d{2})\/(\d{2})\/(\d{4})$/);
  if (codigo) {
    filtros.codigo = validarIdentificador(String(BigInt(codigo[1])));
  } else if (fecha) {
    const civil = `${fecha[3]}-${fecha[2]}-${fecha[1]}`;
    if (!fechaCivilValida(civil)) {
      rechazar(400, 'La fecha del hecho debe ser válida y usar dd/mm/aaaa.');
    }
    filtros.desde = new Date(`${civil}T00:00:00-05:00`);
    filtros.hasta = new Date(filtros.desde.getTime() + 86400000);
  }
  return filtros;
}

async function personaPermitida(conexion, identificador, usuario) {
  const idPersona = validarIdentificador(identificador);
  const persona = await consultas.personaVisible(conexion, usuario, idPersona);
  if (!persona) {
    rechazar(403, 'No puedes seleccionar esa identidad desde este acceso.');
  }
  return persona;
}

// Contrasta la condición declarada con la identidad permitida y sus perfiles reales.
async function validarReportante(conexion, cuerpo, usuario) {
  const reportante = await personaPermitida(conexion, cuerpo.id_reportante, usuario);
  const condicion = cuerpo.condicion_reportante;
  if (!['personal', 'estudiante', 'apoderado', 'externo'].includes(condicion)) {
    rechazar(400, 'La condición del reportante no coincide con su identidad.');
  }

  const perfiles = {
    personal: reportante.es_personal,
    estudiante: reportante.es_estudiante,
    apoderado: reportante.es_apoderado,
    externo: !reportante.es_personal && !reportante.es_estudiante && !reportante.es_apoderado
  };
  if (!perfiles[condicion]) {
    rechazar(400, 'La condición del reportante no coincide con su identidad.');
  }
  return {
    id_reportante: reportante.id,
    condicion_reportante: condicion,
    nombre_reportante: `${reportante.nombres} ${reportante.apellidos}`
  };
}

// Rechaza datos ajenos a la categoría y valida dominios, booleanos e importes.
function validarCamposCategoria(cuerpo, categoria) {
  const valores = {};
  for (const campo of camposEspecificos) {
    const valor = cuerpo[campo];
    const vacio = valor === undefined || valor === null || valor === '';
    if (!camposCategoria[categoria].includes(campo) && !vacio) {
      rechazar(400, 'Hay campos que no corresponden a la categoría seleccionada.');
    }
    if (vacio) {
      valores[campo] = null;
    } else {
      valores[campo] = validarValorCategoria(campo, valor);
    }
  }

  if (
    valores.gravedad_disciplinaria &&
    !['por_evaluar', 'leve', 'grave', 'muy_grave'].includes(valores.gravedad_disciplinaria)
  ) {
    rechazar(400, 'Gravedad disciplinaria no válida.');
  }
  if (
    valores.ambito_convivencia &&
    !['presencial', 'digital', 'mixto'].includes(valores.ambito_convivencia)
  ) {
    rechazar(400, 'Ámbito de convivencia no válido.');
  }
  const tieneImporte = valores.monto_estimado !== null;
  const tieneMoneda = valores.moneda !== null;
  if (tieneImporte !== tieneMoneda) {
    rechazar(400, 'El importe y su moneda deben completarse juntos.');
  }
  if (valores.moneda && !/^[A-Z]{3}$/.test(valores.moneda)) {
    rechazar(400, 'El importe y su moneda deben completarse juntos.');
  }
  return valores;
}

function validarValorCategoria(campo, valor) {
  if (booleanos.includes(campo)) {
    if (typeof valor !== 'boolean') {
      rechazar(400, `Indica sí o no en ${campo}.`);
    }
    return Number(valor);
  }

  if (campo === 'monto_estimado') {
    if (typeof valor !== 'number' || !Number.isFinite(valor)) {
      rechazar(400, 'El importe estimado no es válido; usa como máximo dos decimales.');
    }
    const fueraDeRango = valor < 0 || valor > 9999999999.99;
    const decimalesValidos = /^\d+(\.\d{1,2})?$/.test(String(valor));
    if (fueraDeRango || !decimalesValidos) {
      rechazar(400, 'El importe estimado no es válido; usa como máximo dos decimales.');
    }
    return valor;
  }

  const textoLargo = ['sintomas_observados', 'riesgo_identificado', 'descripcion_dano'];
  const maximo = textoLargo.includes(campo) ? 5000 : 100;
  return validarTexto(valor, campo, maximo);
}

// Comprueba que la matrícula pertenezca al estudiante y cubra la fecha declarada del hecho.
async function validarMatricula(conexion, idMatricula, persona, ocurridaEn) {
  if (!idMatricula) {
    return;
  }
  const matricula = await consultas.matricula(conexion, idMatricula);
  if (
    !persona.es_estudiante ||
    !matricula ||
    String(matricula.id_estudiante) !== String(persona.id)
  ) {
    rechazar(400, 'La matrícula debe pertenecer al estudiante seleccionado.');
  }
  const dia = ocurridaEn?.toLocaleDateString('en-CA', { timeZone: 'America/Lima' });
  if (!dia) {
    return;
  }
  const inicio = matricula.fecha_inicio.toISOString().slice(0, 10);
  if (dia < inicio) {
    rechazar(400, 'La matrícula no corresponde a la fecha del hecho.');
  }
  if (matricula.fecha_fin && dia > matricula.fecha_fin.toISOString().slice(0, 10)) {
    rechazar(400, 'La matrícula no corresponde a la fecha del hecho.');
  }
}

async function validarInvolucrados(conexion, filas, usuario, ocurridaEn) {
  if (!Array.isArray(filas) || filas.length > 50) {
    rechazar(400, 'Revisa las personas involucradas.');
  }
  const involucrados = [];
  for (const fila of filas) {
    if (!fila || typeof fila !== 'object' || Array.isArray(fila)) {
      rechazar(400, 'Datos de participación no válidos.');
    }
    const permitidos = ['id_persona', 'id_matricula', 'participacion'];
    if (Object.keys(fila).some((campo) => !permitidos.includes(campo))) {
      rechazar(400, 'Datos de participación no válidos.');
    }
    const idPersona = validarIdentificador(fila.id_persona);
    if (involucrados.some((p) => p.id_persona === idPersona)) {
      rechazar(400, 'Una persona no puede repetirse en la misma versión.');
    }
    const persona = await personaPermitida(conexion, idPersona, usuario);
    if (!['afectado', 'testigo', 'involucrado'].includes(fila.participacion)) {
      rechazar(400, 'Participación no válida.');
    }
    const idMatricula = fila.id_matricula ? validarIdentificador(fila.id_matricula) : null;
    await validarMatricula(conexion, idMatricula, persona, ocurridaEn);
    involucrados.push({
      id_persona: idPersona,
      id_matricula: idMatricula,
      participacion: fila.participacion
    });
  }
  return involucrados;
}

// Centraliza las validaciones del registro y toma el ámbito de personas desde la sesión.
export async function validarRegistro(conexion, usuario, cuerpo) {
  const permitidos = [
    'id_tipo',
    'categoria_otro',
    'titulo',
    'descripcion',
    'ocurrida_en',
    'lugar',
    'id_reportante',
    'condicion_reportante',
    'prioridad',
    'confidencialidad',
    'contenido_sensible',
    'involucrados',
    ...camposEspecificos
  ];
  if (!cuerpo || Object.keys(cuerpo).some((campo) => !permitidos.includes(campo))) {
    rechazar(
      400,
      'La solicitud contiene campos no permitidos; la autoría se obtiene de la sesión.'
    );
  }
  if (
    cuerpo.categoria_otro !== undefined &&
    (cuerpo.id_tipo !== undefined || typeof cuerpo.categoria_otro !== 'string' ||
      !Object.hasOwn(camposCategoria, cuerpo.categoria_otro))
  ) {
    rechazar(400, 'Selecciona una categoría válida para describir otro hecho.');
  }
  const tipo = cuerpo.categoria_otro !== undefined
    ? await consultas.tipoGeneral(conexion, cuerpo.categoria_otro)
    : await consultas.tipoIncidencia(conexion, validarIdentificador(cuerpo.id_tipo));
  if (!tipo) {
    rechazar(400, 'Selecciona un tipo de incidencia activo.');
  }
  const reportante = await validarReportante(conexion, cuerpo, usuario);
  if (!['baja', 'normal', 'alta', 'urgente'].includes(cuerpo.prioridad)) {
    rechazar(400, 'Selecciona una prioridad válida.');
  }
  if (
    !['interna', 'restringida'].includes(cuerpo.confidencialidad) ||
    typeof cuerpo.contenido_sensible !== 'boolean'
  ) {
    rechazar(400, 'Indica la confidencialidad y si existe contenido sensible.');
  }
  const version = {
    id_tipo: tipo.id,
    titulo: validarTexto(cuerpo.titulo, 'título', 200),
    descripcion: validarTexto(cuerpo.descripcion, 'descripción', 20000),
    ocurrida_en: fechaHecho(cuerpo.ocurrida_en),
    lugar: cuerpo.lugar ? validarTexto(cuerpo.lugar, 'lugar', 255) : null,
    ...reportante,
    ...validarCamposCategoria(cuerpo, tipo.categoria)
  };
  const involucrados = await validarInvolucrados(
    conexion,
    cuerpo.involucrados,
    usuario,
    version.ocurrida_en
  );
  return {
    version,
    involucrados,
    prioridad: cuerpo.prioridad,
    confidencialidad:
      cuerpo.contenido_sensible || ['salud', 'proteccion_estudiantil'].includes(tipo.categoria)
        ? 'restringida'
        : cuerpo.confidencialidad
  };
}

// Devuelve el mismo rechazo para un expediente inexistente o fuera del alcance del usuario.
async function obtener(db, usuario, id, bloquear = false) {
  const incidencia = await consultas.buscarIncidencia(
    db,
    usuario,
    validarIdentificador(id),
    bloquear
  );
  if (!incidencia) {
    rechazar(404, 'Expediente no disponible para este acceso.');
  }
  return incidencia;
}

// Exige reportante y tipo activos, campos mínimos y la cantidad de estudiantes requerida.
async function validarConfirmacion(db, datos) {
  if (!(await consultas.tipoIncidencia(db, datos.version.id_tipo))) {
    rechazar(400, 'El tipo de incidencia ya no está activo.');
  }
  const reportante = await consultas.persona(db, datos.version.id_reportante);
  if (!reportante?.activo) {
    rechazar(400, 'Revisa la identidad del reportante antes de confirmar.');
  }
  for (const campo of obligatoriosAlConfirmar[datos.version.categoria]) {
    if (datos.version[campo] === null || datos.version[campo] === '') {
      rechazar(400, `Completa el campo ${campo} antes de confirmar.`);
    }
  }
  if (
    datos.involucrados.filter((p) => p.es_estudiante).length <
    Number(datos.version.minimo_estudiantes)
  ) {
    rechazar(
      400,
      `Agrega al menos ${datos.version.minimo_estudiantes} estudiante(s) en Personas involucradas ` +
        'antes de confirmar. Seleccionar al reportante no lo añade como participante.'
    );
  }
}

async function auditarInvolucrados(db, usuario, incidencia, version, filas, accion) {
  for (const fila of filas) {
    await consultas.auditar(db, usuario, incidencia, accion, {
      id_version: version,
      id_persona: fila.id_persona,
      id_matricula: fila.id_matricula,
      campo: 'participacion',
      ...(accion === 'involucrado_retirado'
        ? { valor_anterior: fila.participacion }
        : { valor_nuevo: fila.participacion })
    });
  }
}

export function rutasIncidencias(pool) {
  const router = Router();
  router.use((req, _res, next) => {
    if (req.usuario.rol === 'administrador') {
      rechazar(403, 'El Administrador no tiene acceso a expedientes.');
    }
    next();
  });
  router.get('/catalogos', autorizar('incidencias.registrar'), async (req, res) =>
    res.json(await consultas.catalogos(pool, req.usuario))
  );
  router.get('/personas', autorizar('incidencias.registrar'), async (req, res) => {
    const buscar = req.query.buscar
      ? validarTexto(req.query.buscar, 'búsqueda de personas', 100)
      : '';
    const pagina = req.query.pagina ?? '1';
    if (typeof pagina !== 'string' || !/^[1-9]\d{0,6}$/.test(pagina)) {
      rechazar(400, 'Selecciona una página válida.');
    }
    const id = req.query.id === undefined ? undefined : validarIdentificador(req.query.id);
    const idAula = req.query.id_aula === undefined
      ? undefined : validarIdentificador(req.query.id_aula);
    const perfil = req.query.perfil;
    if (perfil !== undefined && !['usuarios', 'estudiantes', 'otras'].includes(perfil)) {
      rechazar(400, 'Selecciona un tipo de persona válido.');
    }
    res.json(
      await consultas.buscarPersonas(pool, req.usuario, {
        buscar, pagina: Number(pagina), id, idAula, perfil
      })
    );
  });
  router.get('/', autorizar('incidencias.consultar'), async (req, res) => {
    const filtros = filtrosListado(req.query);
    const pagina = req.query.pagina ?? '1';
    if (typeof pagina !== 'string' || !/^[1-9]\d{0,6}$/.test(pagina)) {
      rechazar(400, 'Selecciona una página válida.');
    }
    // Contar y leer con la misma instantánea y el mismo alcance de autorización.
    res.json(
      await transaccion(pool, (db) =>
        consultas.listarIncidencias(db, req.usuario, { ...filtros, pagina: Number(pagina) })
      )
    );
  });
  // Registra borrador, versión, participantes y auditoría dentro de la misma transacción.
  router.post('/', autorizar('incidencias.registrar'), async (req, res) => {
    const clave = req.get('X-SICE-Operation');
    if (!/^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/.test(clave || '')) {
      rechazar(400, 'Falta una referencia válida de registro. Vuelve a abrir el formulario.');
    }
    const huella = huellaRegistro(req.body || {});
    const resultado = await transaccion(pool, async (db) => {
      const usuario = await actorVigente(db, req.usuario, 'incidencias.registrar', req.tokenSesion);
      const previo = await consultas.registroPrevio(db, usuario, clave);
      if (previo) {
        if (previo.huella !== huella) {
          rechazar(
            409,
            'La referencia de registro ya corresponde a otros datos. Inicia un nuevo registro.'
          );
        }
        return { id: previo.id, estado: previo.estado, existente: true };
      }
      const datos = await validarRegistro(db, usuario, req.body);
      const id = await consultas.insertar(db, 'incidencias', {
        id_registrador: usuario.id,
        id_rol_registrador: usuario.id_rol,
        nombre_registrador: usuario.nombre,
        registrada_en: new Date(),
        estado: 'borrador',
        prioridad: datos.prioridad,
        confidencialidad: datos.confidencialidad
      });
      const version = await consultas.insertar(db, 'versiones_incidencia', {
        ...datos.version,
        id_incidencia: id,
        numero_version: 1,
        estado_version: 'borrador',
        id_autor: usuario.id,
        creada_en: new Date()
      });
      await consultas.insertarInvolucrados(db, version, datos.involucrados);
      await consultas.fijarEstado(db, id, { id_version_vigente: version });
      await consultas.auditar(db, usuario, id, 'incidencia_creada', {
        id_version: version,
        campo: 'operacion_registro',
        valor_anterior: huella,
        valor_nuevo: clave
      });
      await auditarInvolucrados(
        db,
        usuario,
        id,
        version,
        datos.involucrados,
        'involucrado_agregado'
      );
      return { id, estado: 'borrador', existente: false };
    });
    res.status(resultado.existente ? 200 : 201).json(resultado);
  });
  router.get('/:id/pdf', autorizar('incidencias.exportar'), async (req, res) => {
    if (!tienePermiso(req.usuario, 'incidencias.consultar')) {
      rechazar(403, 'No tienes permiso de consulta.');
    }
    const resultado = await transaccion(pool, async (db) => {
      req.usuario = await actorVigente(db, req.usuario, 'incidencias.exportar', req.tokenSesion);
      if (!tienePermiso(req.usuario, 'incidencias.consultar')) {
        rechazar(403, 'No tienes permiso de consulta.');
      }
      const incidencia = await obtener(db, req.usuario, req.params.id, true);
      if (incidencia.estado === 'borrador') {
        rechazar(409, 'Confirma el expediente antes de generar su informe.');
      }
      const datos = await consultas.detalleIncidencia(db, incidencia);
      const pdf = await generarInforme(datos);
      await consultas.auditar(db, req.usuario, incidencia.id, 'informe_exportado');
      return { datos, pdf };
    });
    res.set({
      'Content-Type': 'application/pdf',
      'Content-Disposition': `attachment; filename="INC-${resultado.datos.incidencia.id}.pdf"`
    });
    res.send(resultado.pdf);
  });
  router.get('/:id', autorizar('incidencias.consultar'), async (req, res) => {
    const datos = await transaccion(pool, async (db) => {
      req.usuario = await actorVigente(db, req.usuario, 'incidencias.consultar', req.tokenSesion);
      const incidencia = await obtener(db, req.usuario, req.params.id, true);
      const datos = await consultas.detalleIncidencia(db, incidencia);
      if (incidencia.confidencialidad === 'restringida') {
        await consultas.auditar(db, req.usuario, incidencia.id, 'expediente_consultado');
      }
      return datos;
    });
    res.json(datos);
  });
  // Cada edición propia añade una versión y conserva los hechos y participantes anteriores.
  router.put('/:id/borrador', autorizar('incidencias.registrar'), async (req, res) => {
    await transaccion(pool, async (db) => {
      req.usuario = await actorVigente(db, req.usuario, 'incidencias.registrar', req.tokenSesion);
      const incidencia = await obtener(db, req.usuario, req.params.id, true);
      if (
        incidencia.estado !== 'borrador' ||
        String(incidencia.id_registrador) !== String(req.usuario.id)
      ) {
        rechazar(
          409,
          'Solo puedes editar tus borradores. Los hechos confirmados requieren una solicitud.'
        );
      }
      const datos = await validarRegistro(db, req.usuario, req.body);
      const anterior = await consultas.detalleIncidencia(db, incidencia);
      for (const [campo, valor] of Object.entries(datos.version)) {
        const previo = anterior.version[campo];
        if (String(previo ?? '') !== String(valor ?? '')) {
          await consultas.auditar(db, req.usuario, incidencia.id, 'borrador_editado', {
            id_version: anterior.version.id,
            campo,
            valor_anterior: previo === null ? null : String(previo),
            valor_nuevo: valor === null ? null : String(valor)
          });
        }
      }
      const version = await consultas.insertar(db, 'versiones_incidencia', {
        ...datos.version,
        id_incidencia: incidencia.id,
        numero_version: await consultas.numeroVersion(db, incidencia.id),
        estado_version: 'borrador',
        id_autor: req.usuario.id,
        creada_en: new Date()
      });
      await consultas.insertarInvolucrados(db, version, datos.involucrados);
      await auditarInvolucrados(
        db,
        req.usuario,
        incidencia.id,
        version,
        datos.involucrados,
        'involucrado_agregado'
      );
      const operativos = {
        id_version_vigente: version,
        prioridad: datos.prioridad,
        confidencialidad:
          incidencia.confidencialidad === 'restringida' ? 'restringida' : datos.confidencialidad
      };
      for (const [campo, valor] of Object.entries(operativos)) {
        if (incidencia[campo] !== valor) {
          await consultas.auditar(db, req.usuario, incidencia.id, 'borrador_editado', {
            campo,
            valor_anterior: incidencia[campo],
            valor_nuevo: valor
          });
        }
      }
      await consultas.fijarEstado(db, incidencia.id, operativos);
    });
    res.json({ estado: 'borrador' });
  });
  // Confirma el borrador propio; entrega solo constancia si la reserva impide leerlo.
  router.post('/:id/confirmar', autorizar('incidencias.registrar'), async (req, res) => {
    const resultado = await transaccion(pool, async (db) => {
      req.usuario = await actorVigente(db, req.usuario, 'incidencias.registrar', req.tokenSesion);
      const incidencia = await obtener(db, req.usuario, req.params.id, true);
      if (
        incidencia.estado !== 'borrador' ||
        String(incidencia.id_registrador) !== String(req.usuario.id)
      ) {
        rechazar(409, 'La confirmación solo admite un borrador propio.');
      }
      const datos = await consultas.detalleIncidencia(db, incidencia);
      await validarConfirmacion(db, datos);
      await consultas.editarVersion(db, datos.version.id, { estado_version: 'confirmada' });
      await consultas.fijarEstado(db, incidencia.id, {
        estado: 'confirmada',
        confirmada_en: new Date()
      });
      await consultas.auditar(db, req.usuario, incidencia.id, 'incidencia_confirmada', {
        id_version: datos.version.id
      });
      return {
        id: incidencia.id,
        estado: 'confirmada',
        acceso:
          incidencia.confidencialidad === 'interna' ||
          tienePermiso(req.usuario, 'incidencias.restringidas')
      };
    });
    res.json(resultado);
  });
  // Añade seguimiento y eleva la reserva cuando incorpora contenido sensible.
  router.post('/:id/actuaciones', autorizar('incidencias.seguimiento'), async (req, res) => {
    if (!tienePermiso(req.usuario, 'incidencias.consultar')) {
      rechazar(403, 'No tienes permiso de consulta para este seguimiento.');
    }
    const resultado = await transaccion(pool, async (db) => {
      req.usuario = await actorVigente(db, req.usuario, 'incidencias.seguimiento', req.tokenSesion);
      if (!tienePermiso(req.usuario, 'incidencias.consultar')) {
        rechazar(403, 'No tienes permiso de consulta.');
      }
      const incidencia = await obtener(db, req.usuario, req.params.id, true);
      if (!['confirmada', 'en_seguimiento'].includes(incidencia.estado)) {
        rechazar(409, 'El expediente no admite seguimiento ordinario en su estado actual.');
      }
      const cuerpo = req.body || {};
      if (
        Object.keys(cuerpo).some(
          (c) =>
            ![
              'tipo',
              'detalle',
              'id_responsable',
              'fecha_limite',
              'realizada_en',
              'id_actuacion_corregida',
              'contenido_sensible'
            ].includes(c)
        )
      ) {
        rechazar(400, 'Campos de seguimiento no permitidos.');
      }
      if (typeof cuerpo.contenido_sensible !== 'boolean') {
        rechazar(400, 'Indica si el seguimiento contiene información sensible.');
      }
      if (!['actuacion', 'observacion'].includes(cuerpo.tipo)) {
        rechazar(400, 'Selecciona actuación u observación.');
      }
      if (cuerpo.contenido_sensible && incidencia.confidencialidad !== 'restringida') {
        await consultas.fijarEstado(db, incidencia.id, { confidencialidad: 'restringida' });
        await consultas.auditar(db, req.usuario, incidencia.id, 'confidencialidad_elevada', {
          campo: 'confidencialidad',
          valor_anterior: 'interna',
          valor_nuevo: 'restringida'
        });
        incidencia.confidencialidad = 'restringida';
      }
      const responsable = cuerpo.id_responsable
        ? validarIdentificador(cuerpo.id_responsable)
        : req.usuario.id;
      if (!(await consultas.responsableDelCaso(db, responsable, incidencia))) {
        rechazar(400, 'El responsable debe estar habilitado para este expediente.');
      }
      const correccion = cuerpo.id_actuacion_corregida
        ? validarIdentificador(cuerpo.id_actuacion_corregida)
        : null;
      if (correccion && !(await consultas.actuacionDelCaso(db, correccion, incidencia.id))) {
        rechazar(400, 'La actuación corregida debe pertenecer al expediente.');
      }
      if (cuerpo.fecha_limite && !fechaCivilValida(cuerpo.fecha_limite)) {
        rechazar(400, 'Fecha límite no válida.');
      }
      const id = await consultas.insertar(db, 'actuaciones', {
        id_incidencia: incidencia.id,
        id_autor: req.usuario.id,
        id_rol_autor: req.usuario.id_rol,
        tipo: cuerpo.tipo,
        detalle: validarTexto(cuerpo.detalle, 'detalle', 10000),
        realizada_en: fechaHecho(cuerpo.realizada_en) || new Date(),
        registrada_en: new Date(),
        id_responsable: responsable,
        fecha_limite: cuerpo.fecha_limite || null,
        id_actuacion_corregida: correccion
      });
      await consultas.auditar(db, req.usuario, incidencia.id, 'seguimiento_agregado', {
        id_actuacion: id
      });
      if (incidencia.estado === 'confirmada') {
        await consultas.fijarEstado(db, incidencia.id, { estado: 'en_seguimiento' });
        await consultas.auditar(db, req.usuario, incidencia.id, 'estado_actualizado', {
          campo: 'estado',
          valor_anterior: 'confirmada',
          valor_nuevo: 'en_seguimiento'
        });
      }
      return {
        id,
        acceso:
          incidencia.confidencialidad === 'interna' ||
          tienePermiso(req.usuario, 'incidencias.restringidas')
      };
    });
    res.status(201).json(resultado);
  });
  router.use(rutasCambios(pool, { obtener, validarRegistro, validarConfirmacion }));
  router.use((_req, _res) =>
    rechazar(405, 'Esta operación no está habilitada. Los hechos confirmados se conservan.')
  );
  return router;
}
