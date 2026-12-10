import { PDFDocument } from 'pdfkit';
import { fileURLToPath } from 'node:url';

const guinda = '#7a2638';
const fecha = (valor) =>
  valor
    ? new Intl.DateTimeFormat('es-PE', {
        timeZone: 'America/Lima',
        dateStyle: 'short',
        timeStyle: 'short'
      }).format(new Date(valor))
    : 'No precisada';
const nombreEstado = (valor) => valor.replaceAll('_', ' ');
const fechaCivil = (valor) =>
  new Intl.DateTimeFormat('es-PE', { timeZone: 'UTC', dateStyle: 'short' }).format(new Date(valor));

// Genera el PDF A4 desde los datos autorizados y lo devuelve en memoria, sin guardar archivos.
export function generarInforme(datos) {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({
      size: 'A4',
      margin: 48,
      bufferPages: true,
      compress: false,
      info: { Title: 'INFORME DE INCIDENCIA ESCOLAR', Author: 'I.E.P. N.° 20874 Centro de Varones' }
    });
    const partes = [];
    doc.on('data', (parte) => partes.push(parte));
    doc.on('error', reject);
    doc.on('end', () => resolve(Buffer.concat(partes)));
    const ancho = doc.page.width - 96;
    const limite = doc.page.height - 60;
    const codigo = `INC-${String(datos.incidencia.id).padStart(6, '0')}`;
    const emision = fecha(new Date());

    function cabecera() {
      doc.image(fileURLToPath(new URL('../image/images.jpg', import.meta.url)), 48, 35, {
        fit: [46, 58]
      });
      doc
        .font('Helvetica-Bold')
        .fontSize(10)
        .fillColor(guinda)
        .text('I.E.P. N.° 20874 CENTRO DE VARONES', 106, 40, {
          width: ancho - 58,
          lineBreak: false
        });
      doc
        .font('Helvetica')
        .fontSize(9)
        .fillColor('#444444')
        .text('San Vicente de Cañete · Entorno de demostración', 106, 57, { width: ancho - 58, lineBreak: false });
      doc.fontSize(8).text(`${codigo}  |  Emitido: ${emision}`, 106, 74, {
        width: ancho - 58,
        lineBreak: false
      });
      doc
        .moveTo(48, 104)
        .lineTo(48 + ancho, 104)
        .lineWidth(1)
        .strokeColor(guinda)
        .stroke();
      doc.x = 48;
      doc.y = 118;
    }
    function espacio(alto) {
      if (doc.y + alto > limite) {
        doc.addPage();
      }
    }
    // Mide el texto y divide las palabras que exceden el ancho disponible.
    function lineas(texto, anchoTexto, fuente = 'Helvetica', tamano = 10) {
      doc.font(fuente).fontSize(tamano);
      const resultado = [];
      for (const parrafo of String(texto ?? 'No registrado').split('\n')) {
        let linea = '';
        for (const palabra of parrafo.split(/\s+/)) {
          if (!palabra) {
            continue;
          }
          if (doc.widthOfString(`${linea} ${palabra}`.trim()) <= anchoTexto) {
            linea = `${linea} ${palabra}`.trim();
          } else {
            if (linea) {
              resultado.push(linea);
            }
            linea = '';
            for (const letra of palabra) {
              if (doc.widthOfString(linea + letra) > anchoTexto) {
                resultado.push(linea);
                linea = '';
              }
              linea += letra;
            }
          }
        }
        resultado.push(linea || '');
      }
      return resultado;
    }
    function parrafo(contenido, reservaFinal = 0) {
      const filas = lineas(contenido, ancho);
      for (const [indice, fila] of filas.entries()) {
        const restantes = filas.length - indice;
        if (reservaFinal && restantes <= 6 && doc.y + restantes * 14 + reservaFinal > limite) {
          doc.addPage();
        }
        espacio(14);
        const y = doc.y;
        doc
          .font('Helvetica')
          .fontSize(10)
          .fillColor('#222222')
          .text(fila, 48, y, { width: ancho, lineBreak: false });
        doc.y = y + 14;
      }
      doc.y += 7;
    }
    function seccion(titulo) {
      espacio(64);
      const y = doc.y;
      doc.moveTo(48, y + 24).lineTo(48 + ancho, y + 24)
        .lineWidth(0.6).strokeColor(guinda).stroke();
      doc
        .font('Helvetica-Bold')
        .fontSize(10)
        .fillColor(guinda)
        .text(titulo, 56, y + 7, { width: ancho - 16, lineBreak: false });
      doc.y = y + 32;
    }
    // Calcula la altura de las celdas y repite la cabecera al continuar la tabla en otra página.
    function tabla(encabezados, filas, proporciones) {
      const anchos = proporciones.map((p) => p * ancho);
      const fila = (valores, esCabecera = false) => {
        const textos = valores.map((v, i) =>
          lineas(v, anchos[i] - 14, esCabecera ? 'Helvetica-Bold' : 'Helvetica', 9)
        );
        const alto = Math.max(...textos.map((p) => p.length)) * 13 + 14;
        if (!esCabecera && doc.y + alto > limite) {
          doc.addPage();
          fila(encabezados, true);
        } else {
          espacio(alto);
        }
        const y = doc.y;
        let x = 48;
        if (esCabecera) {
          doc.rect(48, y, ancho, alto).fill('#f2f2f2');
        }
        doc.rect(48, y, ancho, alto).lineWidth(0.5).strokeColor('#b7b7b7').stroke();
        valores.forEach((_valor, indice) => {
          if (indice > 0) {
            doc.moveTo(x, y).lineTo(x, y + alto).stroke();
          }
          textos[indice].forEach((linea, posicion) =>
            doc
              .font(esCabecera ? 'Helvetica-Bold' : 'Helvetica')
              .fontSize(9)
              .fillColor('#222222')
              .text(linea, x + 7, y + 7 + posicion * 13, {
                width: anchos[indice] - 14,
                lineBreak: false
              })
          );
          x += anchos[indice];
        });
        doc.y = y + alto;
      };
      fila(encabezados, true);
      filas.forEach((valores) => fila(valores));
      doc.y += 12;
    }
    // Distribuye cada actuación con su autor y seguimiento, reservando espacio para las firmas.
    function actuaciones(filas, reserva = 0) {
      if (!filas.length) {
        parrafo('No hay registros en esta sección.', reserva);
        return;
      }
      for (const [indice, fila] of filas.entries()) {
        const columnas = [ancho * 0.25, ancho * 0.45, ancho * 0.3];
        const valores = [fecha(fila.realizada_en), fila.autor, fila.cargo_autor];
        const metadatos = valores.map((valor, i) =>
          lineas(valor, columnas[i] - 16, 'Helvetica', 9)
        );
        const altoCabecera = 28 + Math.max(...metadatos.map((texto) => texto.length)) * 12;
        const contenido = [];
        function agregar(texto, negrita = false) {
          for (const linea of lineas(
            texto,
            ancho - 20,
            negrita ? 'Helvetica-Bold' : 'Helvetica',
            10
          )) {
            contenido.push({ linea, negrita });
          }
        }
        agregar(fila.detalle);
        const mismoResponsable =
          fila.id_autor != null &&
          fila.id_responsable != null &&
          String(fila.id_autor) === String(fila.id_responsable);
        if ((fila.responsable && !mismoResponsable) || fila.fecha_limite) {
          agregar('Seguimiento', true);
          const seguimiento = [];
          if (fila.responsable) {
            const responsable = mismoResponsable
              ? 'A cargo de quien registra'
              : `Responsable del seguimiento: ${fila.responsable}`;
            seguimiento.push(responsable);
          }
          if (fila.fecha_limite) {
            seguimiento.push(`Plazo: ${fechaCivil(fila.fecha_limite)}`);
          }
          agregar(seguimiento.join(' · '));
        }
        const reservaFinal = indice === filas.length - 1 ? reserva : 0;
        const altoCompleto = altoCabecera + contenido.length * 14 + 20;
        // Mantener unidos los registros cortos; dividir únicamente los que exceden una página.
        if (altoCompleto + reservaFinal <= limite - 118) {
          espacio(altoCompleto + reservaFinal);
        } else {
          espacio(altoCabecera + 62);
        }
        let posicion = 0;
        while (posicion < contenido.length) {
          const y = doc.y;
          let x = 48;
          metadatos.forEach((texto, i) => {
            doc.rect(x, y, columnas[i], altoCabecera)
              .lineWidth(0.5).strokeColor('#b7b7b7').stroke();
            doc
              .font('Helvetica-Bold')
              .fontSize(8)
              .fillColor(guinda)
              .text(['Fecha y hora', 'Registrado por', 'Cargo'][i], x + 8, y + 7, {
                lineBreak: false
              });
            texto.forEach((linea, n) =>
              doc
                .font('Helvetica')
                .fontSize(9)
                .fillColor('#222222')
                .text(linea, x + 8, y + 22 + n * 12, { lineBreak: false })
            );
            x += columnas[i];
          });
          const restantes = contenido.length - posicion;
          let capacidad = Math.floor((limite - y - altoCabecera - 20) / 14);
          if (
            reservaFinal &&
            restantes <= capacidad &&
            altoCabecera + restantes * 14 + 20 + reservaFinal > limite - y
          ) {
            capacidad = Math.max(1, restantes - 6);
          }
          const cantidad = Math.min(restantes, capacidad);
          const alto = cantidad * 14 + 20;
          doc.rect(48, y + altoCabecera, ancho, alto)
            .lineWidth(0.5).strokeColor('#b7b7b7').stroke();
          for (let n = 0; n < cantidad; n++) {
            const { linea, negrita } = contenido[posicion + n];
            doc
              .font(negrita ? 'Helvetica-Bold' : 'Helvetica')
              .fontSize(10)
              .fillColor('#222222')
              .text(linea, 58, y + altoCabecera + 9 + n * 14, {
                width: ancho - 20,
                lineBreak: false
              });
          }
          posicion += cantidad;
          doc.y = y + altoCabecera + alto + 12;
          if (posicion < contenido.length) {
            doc.addPage();
            doc
              .font('Helvetica-Bold')
              .fontSize(9)
              .fillColor(guinda)
              .text('Continuación del registro', 48, doc.y, { lineBreak: false });
            doc.y += 18;
          }
        }
      }
    }
    try {
      doc.on('pageAdded', cabecera);
      cabecera();
      doc
        .font('Helvetica-Bold')
        .fontSize(15)
        .fillColor(guinda)
        .text('INFORME DE INCIDENCIA ESCOLAR', { align: 'center', width: ancho });
      doc.moveDown();
      // Organiza las siete secciones del informe usando la versión vigente y sus evidencias.
      const { incidencia, version } = datos;
      seccion('1. DATOS GENERALES');
      tabla(
        ['Dato', 'Registro'],
        [
          ['Código / estado', `${codigo} / ${nombreEstado(incidencia.estado)}`],
          ['Categoría / tipo', `${nombreEstado(version.categoria)} / ${version.tipo}`],
          ['Título', version.titulo],
          ['Fecha y hora del hecho', fecha(version.ocurrida_en)],
          ['Lugar', version.lugar || 'No precisado'],
          [
            'Prioridad / confidencialidad',
            `${incidencia.prioridad} / ${incidencia.confidencialidad}`
          ]
        ],
        [0.28, 0.72]
      );
      seccion('2. PERSONAS INVOLUCRADAS');
      if (datos.involucrados.length) {
        tabla(
          ['Nombre', 'Participación', 'Contexto escolar'],
          datos.involucrados.map((persona) => {
            let contexto = 'Persona adulta o externa';
            if (persona.nivel) {
              contexto =
                `${persona.nivel} · ${persona.grado}.º ` +
                `${persona.seccion} · ${persona.anio_lectivo}`;
            } else if (persona.es_estudiante) {
              contexto = 'Matrícula no precisada';
            }
            return [persona.nombre, persona.participacion, contexto];
          }),
          [0.43, 0.2, 0.37]
        );
      } else {
        parrafo('Sin estudiantes ni otras personas involucradas identificadas.');
      }
      seccion('3. REPORTANTE Y REGISTRADOR');
      tabla(
        ['Función', 'Identificación'],
        [
          ['Reportante', `${version.nombre_reportante} · ${version.condicion_reportante}`],
          ['Registrador', `${incidencia.nombre_registrador} · ${incidencia.cargo_registrador}`],
          ['Fecha de registro', fecha(incidencia.registrada_en)]
        ],
        [0.28, 0.72]
      );
      seccion('4. DESCRIPCIÓN DETALLADA');
      parrafo(version.descripcion);
      const campos = {
        ambito_convivencia: 'Ámbito',
        requiere_mediacion: 'Requiere mediación',
        gravedad_disciplinaria: 'Gravedad disciplinaria',
        norma_referida: 'Norma referida',
        sintomas_observados: 'Observaciones de salud',
        requiere_atencion_inmediata: 'Atención inmediata',
        riesgo_identificado: 'Riesgo observado',
        riesgo_persistente: 'Riesgo persistente',
        descripcion_dano: 'Afectación de bienes',
        monto_estimado: 'Importe estimado',
        moneda: 'Moneda',
        riesgo_inmediato: 'Riesgo inmediato',
        requiere_derivacion: 'Requiere derivación'
      };
      for (const [campo, etiqueta] of Object.entries(campos)) {
        if (version[campo] !== null && version[campo] !== undefined) {
          const booleano =
            campo.startsWith('requiere_') ||
            ['riesgo_inmediato', 'riesgo_persistente'].includes(campo);
          let valor = version[campo];
          if (booleano) {
            valor = valor ? 'Sí' : 'No';
          }
          parrafo(`${etiqueta}: ${valor}`);
        }
      }
      seccion('5. ACTUACIONES REALIZADAS');
      actuaciones(datos.actuaciones.filter((a) => a.tipo === 'actuacion'));
      const altoNombre =
        lineas(incidencia.nombre_registrador, ancho / 2 - 12, 'Helvetica', 9).length * 12;
      const reservaFirma = 145 + Math.max(0, altoNombre - 24);
      espacio(160);
      seccion('6. SEGUIMIENTO Y ESTADO');
      const ultima = datos.actuaciones.at(-1);
      tabla(
        ['Estado actual', 'Prioridad de atención', 'Versión vigente'],
        [
          [
            nombreEstado(incidencia.estado),
            incidencia.prioridad,
            `${version.numero_version}. Versiones anteriores conservadas.`
          ]
        ],
        [0.3, 0.3, 0.4]
      );
      if (ultima?.responsable) {
        parrafo(
          `Responsable de seguimiento: ${ultima.responsable}` +
            `${ultima.fecha_limite ? ` · Plazo: ${fechaCivil(ultima.fecha_limite)}` : ''}`
        );
      }
      // Reservar el encabezado junto a su contenido y las firmas cuando no hay observaciones.
      if (!datos.actuaciones.some((a) => a.tipo === 'observacion')) {
        espacio(reservaFirma + 38);
      }
      seccion('7. OBSERVACIONES AUTORIZADAS');
      actuaciones(
        datos.actuaciones.filter((a) => a.tipo === 'observacion'),
        reservaFirma
      );
      espacio(reservaFirma - 15);
      const y = doc.y + 22;
      doc
        .moveTo(56, y + 30)
        .lineTo(48 + ancho / 2 - 20, y + 30)
        .strokeColor('#777777')
        .lineWidth(0.6)
        .stroke();
      doc
        .font('Helvetica-Bold')
        .fontSize(9)
        .fillColor('#222222')
        .text('Firma del registrador', 48, y + 40, { width: ancho / 2 - 12, align: 'center' });
      doc
        .font('Helvetica')
        .fontSize(9)
        .text(incidencia.nombre_registrador, 48, y + 57, {
          width: ancho / 2 - 12,
          align: 'center'
        });
      doc.text(incidencia.cargo_registrador, 48, y + 57 + altoNombre + 9, {
        width: ancho / 2 - 12,
        align: 'center'
      });
      doc
        .roundedRect(48 + ancho / 2 + 14, y, ancho / 2 - 14, 105, 3)
        .strokeColor('#b6a7ac')
        .stroke();
      doc
        .font('Helvetica-Bold')
        .fontSize(9)
        .text('Sello del Director', 48 + ancho / 2 + 20, y + 77, {
          width: ancho / 2 - 26,
          align: 'center'
        });
      doc
        .font('Helvetica')
        .fontSize(8)
        .fillColor('#555555')
        .text('Espacio reservado para sello físico', 48 + ancho / 2 + 20, y + 91, {
          width: ancho / 2 - 26,
          align: 'center'
        });
      // Numera las páginas después de conocer la extensión completa del documento.
      const rango = doc.bufferedPageRange();
      for (let pagina = rango.start; pagina < rango.start + rango.count; pagina++) {
        doc.switchToPage(pagina);
        doc.page.margins.bottom = 0;
        doc
          .font('Helvetica')
          .fontSize(8)
          .fillColor('#666666')
          .text(`${codigo} · Página ${pagina + 1} de ${rango.count}`, 48, doc.page.height - 35, {
            width: ancho,
            align: 'right',
            lineBreak: false
          });
      }
      doc.end();
    } catch (error) {
      doc.destroy();
      reject(error);
    }
  });
}
