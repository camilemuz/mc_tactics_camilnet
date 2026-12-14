/**
 * ============================================================================
 * MC-TACTICS: GOOGLE APPS SCRIPT -> CLOUD FIRESTORE (OPTIMIZADO POR LOTES)
 * Adaptado para la hoja: "📋 Registro Global"
 * ============================================================================
 *
 * Optimizaciones clave para evitar el límite diario de UrlFetchApp (20,000/día):
 * 1. ESCRITURA EN LOTE (:commit): Sube hasta 400 filas en UNA SOLA llamada HTTP
 *    en lugar de 1 llamada por fila (reduce el consumo de cuota en >99%).
 * 2. DETECCIÓN DE CAMBIOS (MD5): Si la hoja no cambió desde la última
 *    sincronización, el trigger programado hace 0 llamadas a UrlFetchApp.
 * 3. CERO DUPLICADOS: ID determinístico por (Fecha + Torneo + Jugador).
 * 4. TRIGGERS INSTALABLES EFICIENTES:
 *    - onEditTrigger: sincroniza solo la fila editada en "Registro Global".
 *    - Respaldo horario (cada 1 hora): solo envía lote si hubo cambios reales.
 */

// ── CONFIGURACIÓN DE TU HOJA Y PROYECTO ──────────────────────────────────────
const CONFIG = {
  PROJECT_ID: 'mc-tactics',
  COLLECTION: 'estadisticas_sheets',
  // Nombre exacto de tu pestaña en Google Sheets
  SHEET_NAME: '📋 Registro Global',
  // Fila donde están los encabezados de columnas (Fila 3: Nº, FECHA, RIVAL, etc.)
  HEADER_ROW: 3,
  // Fila de categorías superiores (Fila 2: ACCIONES POSITIVAS, RECUPERACIÓN, etc.)
  CATEGORY_ROW: 2,
  // Fila donde inician los datos de los jugadores (Fila 4 en Registro Global)
  START_ROW: 4,
  // Máximo de operaciones por lote Firestore :commit (límite oficial: 500)
  BATCH_SIZE: 400,
  // Clave en PropertiesService para evitar resincronizaciones sin cambios
  HASH_PROP_KEY: 'MC_TACTICS_LAST_SYNC_HASH_V3',
};

/**
 * Crea el menú en Google Sheets al abrir el documento.
 */
function onOpen() {
  const ui = SpreadsheetApp.getUi();
  ui.createMenu('⚽ MC-Tactics')
    .addItem('🚀 Sincronizar Todo a Firebase (1 llamada)', 'sincronizarTodoManual')
    .addItem('⚡ Activar Sincronización Automática (Eficiente)', 'instalarTriggersAutomaticos')
    .addItem('🧹 Limpiar BD y Resincronizar (Elimina duplicados antiguos)', 'limpiarColeccionYResincronizar')
    .addSeparator()
    .addItem('🔍 Probar Conexión con Firebase', 'probarConexion')
    .addItem('🛑 Detener Triggers Automáticos', 'eliminarTodosLosTriggers')
    .addToUi();
}

/**
 * Obtiene la pestaña de Registro Global de forma tolerante al emoji.
 */
function obtenerHojaRegistro(ss) {
  const directa = ss.getSheetByName(CONFIG.SHEET_NAME) || ss.getSheetByName('Registro Global');
  if (directa) return directa;
  const hojas = ss.getSheets();
  for (let i = 0; i < hojas.length; i++) {
    if (hojas[i].getName().toLowerCase().indexOf('registro global') >= 0) {
      return hojas[i];
    }
  }
  return null;
}

function esHojaRegistro(sheet) {
  if (!sheet) return false;
  const nombre = sheet.getName().toLowerCase();
  return nombre === CONFIG.SHEET_NAME.toLowerCase() || nombre.indexOf('registro global') >= 0;
}

/**
 * Trigger instalable al editar celdas: sincroniza SOLO la(s) fila(s) editada(s)
 * en UNA sola llamada :commit.
 * (Nota: se usa trigger instalable porque el simple onEdit no tiene permiso para UrlFetchApp.)
 */
function onEditTrigger(e) {
  try {
    if (!e || !e.range) return;
    const sheet = e.range.getSheet();
    if (!esHojaRegistro(sheet)) return;

    const startRow = Math.max(e.range.getRow(), CONFIG.START_ROW);
    const endRow = e.range.getLastRow();
    if (endRow < CONFIG.START_ROW) return;

    const numCols = sheet.getLastColumn();
    if (numCols === 0) return;

    const mapeo = obtenerMapeoColumnas(sheet);
    const numRows = endRow - startRow + 1;
    const matriz = sheet.getRange(startRow, 1, numRows, numCols).getValues();

    const docs = [];
    for (let i = 0; i < matriz.length; i++) {
      const obj = construirObjetoDesdeFila(mapeo, matriz[i]);
      if (!obj.jugador || !obj.fecha) continue;
      docs.push({
        docId: generarIdDocumento(obj.fecha, obj.torneo, obj.jugador),
        data: obj,
      });
    }

    if (docs.length > 0) {
      subirDocumentosEnLote(CONFIG.COLLECTION, docs);
      // Invalida hash para que el respaldo horario conozca el nuevo estado
      PropertiesService.getDocumentProperties().deleteProperty(CONFIG.HASH_PROP_KEY);
    }
  } catch (err) {
    console.error('Error en onEditTrigger:', err);
  }
}

/**
 * Sincroniza todas las filas desde la fila 5 hasta la última con datos en lotes (:commit).
 * 168-400 filas = 1 sola llamada UrlFetchApp.
 */
function sincronizarTodoManual() {
  const ui = SpreadsheetApp.getUi();
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const sheet = obtenerHojaRegistro(ss) || ss.getActiveSheet();

  try {
    const resultado = sincronizarHojaEnLote(sheet, true);
    if (resultado.subidos === 0) {
      ui.alert(
        'MC-Tactics',
        'No se encontraron filas válidas con Fecha y Jugador a partir de la fila ' + CONFIG.START_ROW + '.',
        ui.ButtonSet.OK
      );
      return;
    }

    ui.alert(
      '¡Sincronización Exitosa!',
      `Se subieron y actualizaron ${resultado.subidos} registros en Firebase usando solo ${resultado.llamadasHttp} llamada(s) HTTP.\n` +
      `Filas vacías omitidas: ${resultado.omitidos}.\n\n` +
      'Cero duplicados garantizados gracias a los IDs determinísticos.',
      ui.ButtonSet.OK
    );
  } catch (err) {
    ui.alert('Error al Sincronizar', err.message, ui.ButtonSet.OK);
  }
}

/**
 * Versión silenciosa para el trigger programado (cada 1 hora).
 * Hace 0 llamadas HTTP si la hoja no cambió desde la última sincronización.
 */
function sincronizarTodoSilencioso() {
  try {
    const ss = SpreadsheetApp.getActiveSpreadsheet();
    const sheet = obtenerHojaRegistro(ss);
    if (!sheet) return;
    sincronizarHojaEnLote(sheet, false);
  } catch (err) {
    console.error('Error en sincronizarTodoSilencioso:', err);
  }
}

/**
 * Núcleo de sincronización por lotes con deduplicación y detección de cambios (MD5).
 */
function sincronizarHojaEnLote(sheet, forzar) {
  const ultimaFila = sheet.getLastRow();
  const ultimaCol = sheet.getLastColumn();

  if (ultimaFila < CONFIG.START_ROW || ultimaCol === 0) {
    return { subidos: 0, omitidos: 0, llamadasHttp: 0, sinCambios: true };
  }

  const mapeo = obtenerMapeoColumnas(sheet);
  const numFilas = ultimaFila - CONFIG.START_ROW + 1;
  const matrizDatos = sheet.getRange(CONFIG.START_ROW, 1, numFilas, ultimaCol).getValues();

  // Construir documentos preservando filas múltiples del mismo jugador en un mismo partido
  // (ej. si un jugador actuó en 2 posiciones distintas en la misma fecha)
  const mapaDocs = {};
  const contadorClaves = {};
  let omitidos = 0;

  for (let i = 0; i < matrizDatos.length; i++) {
    const obj = construirObjetoDesdeFila(mapeo, matrizDatos[i]);
    if (!obj.jugador || !obj.fecha) {
      omitidos++;
      continue;
    }
    const baseId = generarIdDocumento(obj.fecha, obj.torneo, obj.jugador);
    contadorClaves[baseId] = (contadorClaves[baseId] || 0) + 1;
    const docId = contadorClaves[baseId] === 1 ? baseId : `${baseId}__${contadorClaves[baseId]}`;
    mapaDocs[docId] = obj;
  }

  const docIds = Object.keys(mapaDocs).sort();
  if (docIds.length === 0) {
    return { subidos: 0, omitidos: omitidos, llamadasHttp: 0, sinCambios: true };
  }

  const docs = docIds.map(function(id) {
    return { docId: id, data: mapaDocs[id] };
  });

  // Calcular hash MD5 del contenido completo para evitar llamadas innecesarias
  const hashActual = calcularHashMd5(JSON.stringify(docs));
  const props = PropertiesService.getDocumentProperties();
  const hashAnterior = props.getProperty(CONFIG.HASH_PROP_KEY);

  if (!forzar && hashAnterior === hashActual) {
    return { subidos: 0, omitidos: omitidos, llamadasHttp: 0, sinCambios: true };
  }

  const llamadasHttp = subirDocumentosEnLote(CONFIG.COLLECTION, docs);

  // Limpiar documentos ISO huérfanos en Firestore (ej. nombres corregidos o filas borradas)
  const llamadasLimpieza = eliminarDocsIsoHuerfanos(CONFIG.COLLECTION, mapaDocs);
  props.setProperty(CONFIG.HASH_PROP_KEY, hashActual);

  return {
    subidos: docs.length,
    omitidos: omitidos,
    llamadasHttp: llamadasHttp + llamadasLimpieza,
    sinCambios: false,
  };
}

/**
 * Elimina de Firestore los documentos con prefijo YYYY-MM-DD_ que ya no existen en la hoja
 * (por ejemplo, si se corrigió un error de tipeo en el nombre de un jugador o se borró una fila).
 */
function eliminarDocsIsoHuerfanos(coleccion, mapaDocsValidos) {
  const headers = obtenerHeadersAuth();
  const isoRe = /^\d{4}-\d{2}-\d{2}_/;
  const deleteWrites = [];
  let pageToken = '';
  let llamadas = 0;

  do {
    let urlList = `https://firestore.googleapis.com/v1/projects/${CONFIG.PROJECT_ID}/databases/(default)/documents/${coleccion}?pageSize=300&mask.fieldPaths=__name__`;
    if (pageToken) {
      urlList += '&pageToken=' + encodeURIComponent(pageToken);
    }

    const resp = UrlFetchApp.fetch(urlList, {
      method: 'get',
      headers: headers,
      muteHttpExceptions: true,
    });
    llamadas++;
    if (resp.getResponseCode() !== 200) break;

    const data = JSON.parse(resp.getContentText());
    if (data.documents && data.documents.length > 0) {
      for (let i = 0; i < data.documents.length; i++) {
        const fullName = data.documents[i].name;
        const docId = fullName.substring(fullName.lastIndexOf('/') + 1);
        if (isoRe.test(docId) && !mapaDocsValidos[docId]) {
          deleteWrites.push({ delete: fullName });
        }
      }
    }
    pageToken = data.nextPageToken || '';
  } while (pageToken);

  if (deleteWrites.length > 0) {
    llamadas += ejecutarCommitFirestore(deleteWrites);
  }
  return llamadas;
}

function calcularHashMd5(texto) {
  const bytes = Utilities.computeDigest(Utilities.DigestAlgorithm.MD5, texto, Utilities.Charset.UTF_8);
  return bytes.map(function(b) {
    const hex = ((b < 0 ? b + 256 : b)).toString(16);
    return hex.length === 1 ? '0' + hex : hex;
  }).join('');
}

/**
 * Detecta dinámicamente las 28 columnas de la hoja considerando Fila 2 y Fila 3.
 * Mapea Recuperación ZI/ZC/ZF, Pérdida ZI/ZC/ZF, y Col AB (Minutos Jugados).
 */
function obtenerMapeoColumnas(sheet) {
  const numCols = Math.max(sheet.getLastColumn(), 28);
  const headersFila3 = sheet.getRange(CONFIG.HEADER_ROW, 1, 1, numCols).getValues()[0];
  const headersFila2 = sheet.getRange(CONFIG.CATEGORY_ROW, 1, 1, numCols).getValues()[0];

  const m = {
    num: 0,                 // Col A: N°
    fecha: 1,               // Col B: FECHA
    rival: 2,               // Col C: RIVAL
    torneo: 3,              // Col D: TORNEO
    jugador: 4,             // Col E: JUGADOR
    pos: 5,                 // Col F: POS (ARQ, DEF, MED, DEL)
    pl: 6,                  // Col G: Pase Largo
    hc: 7,                  // Col H: Habilitación Correcta
    ra: 8,                  // Col I: Remate al Arco
    g: 9,                   // Col J: Goles
    ce: 10,                 // Col K: Centros
    gc: 11,                 // Col L: Golpeo Cabeza
    recupZi: 12,            // Col M: Recuperación ZI
    recupZc: 13,            // Col N: Recuperación ZC
    recupZf: 14,            // Col O: Recuperación ZF
    perdZi: 15,             // Col P: Pérdida ZI
    perdZc: 16,             // Col Q: Pérdida ZC
    perdZf: 17,             // Col R: Pérdida ZF
    pi: 18,                 // Col S: Pase Incorrecto
    fc: 19,                 // Col T: Faltas Cometidas
    fr: 20,                 // Col U: Faltas Recibidas
    totalPositivas: 21,     // Col V: TOTAL ACCIONES +
    totalNegativas: 22,     // Col W: TOTAL ACCIONES -
    indiceRendimiento: 23,  // Col X: ÍNDICE DE RENDIMIENTO
    duracion: 24,           // Col Y: Duración Partido (90)
    minEntrada: 25,         // Col Z: Min. Entrada
    minSalida: 26,          // Col AA: Min. Salida
    mj: 27,                 // Col AB: MINUTOS JUGADOS
    obs: 28
  };

  let categoriaActual = '';

  for (let c = 0; c < headersFila3.length; c++) {
    const catRaw = String(headersFila2[c] || '').trim().toUpperCase();
    if (catRaw !== '') categoriaActual = catRaw;

    const subRaw = String(headersFila3[c] || '').trim().toLowerCase();
    const subNorm = subRaw.normalize('NFD').replace(/[\u0300-\u036f]/g, '');

    if (subNorm === 'fecha') m.fecha = c;
    else if (subNorm === 'rival') m.rival = c;
    else if (subNorm === 'torneo') m.torneo = c;
    else if (subNorm === 'jugador' || subNorm === 'nombre') m.jugador = c;
    else if (subNorm === 'pos' || subNorm === 'posicion') m.pos = c;
    else if (subNorm.indexOf('pase largo') >= 0 || subNorm === 'pl') m.pl = c;
    else if (subNorm.indexOf('habilitaci') >= 0 || subNorm === 'hc') m.hc = c;
    else if (subNorm.indexOf('remate') >= 0 || subNorm === 'ra') m.ra = c;
    else if (subNorm === 'goles' || subNorm === 'gol' || subNorm === 'g') m.g = c;
    else if (subNorm.indexOf('centro') >= 0 || subNorm === 'ce') m.ce = c;
    else if (subNorm.indexOf('cabeza') >= 0 || subNorm === 'gc') m.gc = c;
    else if (subNorm === 'zi' && (categoriaActual.indexOf('RECUP') >= 0 || c === 12)) m.recupZi = c;
    else if (subNorm === 'zc' && (categoriaActual.indexOf('RECUP') >= 0 || c === 13)) m.recupZc = c;
    else if (subNorm === 'zf' && (categoriaActual.indexOf('RECUP') >= 0 || c === 14)) m.recupZf = c;
    else if (subNorm === 'zi' && (categoriaActual.indexOf('PERD') >= 0 || c === 15)) m.perdZi = c;
    else if (subNorm === 'zc' && (categoriaActual.indexOf('PERD') >= 0 || c === 16)) m.perdZc = c;
    else if (subNorm === 'zf' && (categoriaActual.indexOf('PERD') >= 0 || c === 17)) m.perdZf = c;
    else if (subNorm.indexOf('incorrecto') >= 0 || subNorm === 'pi') m.pi = c;
    else if (subNorm.indexOf('cometida') >= 0 || subNorm === 'fc') m.fc = c;
    else if (subNorm.indexOf('recibida') >= 0 || subNorm === 'fr') m.fr = c;
    else if (subNorm.indexOf('positiva') >= 0) m.totalPositivas = c;
    else if (subNorm.indexOf('negativa') >= 0) m.totalNegativas = c;
    else if (subNorm.indexOf('indice') >= 0 || subNorm.indexOf('rendimiento') >= 0) m.indiceRendimiento = c;
    else if (subNorm.indexOf('duracion') >= 0) m.duracion = c;
    else if (subNorm.indexOf('entrada') >= 0) m.minEntrada = c;
    else if (subNorm.indexOf('salida') >= 0) m.minSalida = c;
    else if (subNorm.indexOf('minutos jugados') >= 0 || subNorm === 'mj' || c === 27) m.mj = c;
    else if (subNorm.indexOf('observa') >= 0 || subNorm === 'obs') m.obs = c;
  }

  return m;
}

/**
 * Convierte los datos de una fila en un objeto JSON limpio y tipado para Firestore.
 */
function construirObjetoDesdeFila(m, row) {
  function getNum(idx) {
    if (idx === undefined || idx < 0 || idx >= row.length) return 0;
    const val = row[idx];
    const n = parseInt(val, 10);
    return isNaN(n) ? 0 : n;
  }

  function getStr(idx, defVal) {
    if (idx === undefined || idx < 0 || idx >= row.length) return defVal;
    const val = row[idx];
    if (val === undefined || val === null) return defVal;
    return String(val).trim();
  }

  let rawFecha = row[m.fecha];
  let fechaStr = '';
  if (rawFecha instanceof Date) {
    const y = rawFecha.getFullYear();
    const mes = String(rawFecha.getMonth() + 1).padStart(2, '0');
    const dia = String(rawFecha.getDate()).padStart(2, '0');
    fechaStr = `${y}-${mes}-${dia}`;
  } else {
    fechaStr = String(rawFecha || '').trim();
  }

  const recupZi = getNum(m.recupZi);
  const recupZc = getNum(m.recupZc);
  const recupZf = getNum(m.recupZf);
  const totalRb = recupZi + recupZc + recupZf;

  const perdZi = getNum(m.perdZi);
  const perdZc = getNum(m.perdZc);
  const perdZf = getNum(m.perdZf);
  const totalPb = perdZi + perdZc + perdZf;

  let minutosJugados = getNum(m.mj);
  const minSalida = getNum(m.minSalida);
  const minEntrada = getNum(m.minEntrada);
  const duracion = getNum(m.duracion) || 90;

  if (minutosJugados <= 0) {
    if (minSalida > 0) {
      minutosJugados = minSalida - minEntrada;
    } else {
      minutosJugados = duracion - minEntrada;
    }
  }

  return {
    fecha: fechaStr,
    rival: getStr(m.rival, 'Rival'),
    torneo: getStr(m.torneo, 'Torneo'),
    jugador: getStr(m.jugador, '').toUpperCase(),
    pos: getStr(m.pos, 'MED').toUpperCase(),
    pl: getNum(m.pl),
    hc: getNum(m.hc),
    ra: getNum(m.ra),
    g:  getNum(m.g),
    ce: getNum(m.ce),
    gc: getNum(m.gc),
    recup_zi: recupZi,
    recup_zc: recupZc,
    recup_zf: recupZf,
    rb: totalRb,
    perd_zi: perdZi,
    perd_zc: perdZc,
    perd_zf: perdZf,
    pb: totalPb,
    pi: getNum(m.pi),
    fc: getNum(m.fc),
    fr: getNum(m.fr),
    total_positivas: getNum(m.totalPositivas),
    total_negativas: getNum(m.totalNegativas),
    indice_rendimiento: getNum(m.indiceRendimiento),
    duracion: duracion,
    min_entrada: minEntrada,
    min_salida: minSalida,
    mj: minutosJugados,
    obs: getStr(m.obs, '')
  };
}

/**
 * Genera un ID determinístico y seguro para el documento en Firestore.
 */
function generarIdDocumento(fecha, torneo, jugador) {
  function sanitizar(str) {
    return String(str || '')
      .toLowerCase()
      .trim()
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .replace(/[^a-z0-9_-]/g, '_')
      .replace(/_+/g, '_')
      .replace(/^_|_$/g, '');
  }

  const f = sanitizar(fecha);
  const t = sanitizar(torneo);
  const j = sanitizar(jugador);

  return `${f}_${t}_${j}`;
}

function convertirObjetoACamposFirestore(data) {
  const fields = {};
  for (const key in data) {
    const val = data[key];
    if (typeof val === 'number') {
      fields[key] = { integerValue: String(Math.round(val)) };
    } else if (typeof val === 'boolean') {
      fields[key] = { booleanValue: val };
    } else {
      fields[key] = { stringValue: String(val) };
    }
  }
  return fields;
}

function obtenerHeadersAuth() {
  const token = ScriptApp.getOAuthToken();
  if (!token) {
    throw new Error('No se pudo obtener token OAuth. Verifica appsscript.json y reautoriza el script.');
  }
  return { Authorization: 'Bearer ' + token };
}

/**
 * Ejecuta un commit por lotes en Firestore REST API (hasta 400 operaciones por 1 llamada HTTP).
 */
function ejecutarCommitFirestore(writes) {
  const url = `https://firestore.googleapis.com/v1/projects/${CONFIG.PROJECT_ID}/databases/(default)/documents:commit`;
  const headers = obtenerHeadersAuth();
  let llamadas = 0;

  for (let i = 0; i < writes.length; i += CONFIG.BATCH_SIZE) {
    const chunk = writes.slice(i, i + CONFIG.BATCH_SIZE);
    const resp = UrlFetchApp.fetch(url, {
      method: 'post',
      contentType: 'application/json',
      payload: JSON.stringify({ writes: chunk }),
      headers: headers,
      muteHttpExceptions: true,
    });

    llamadas++;
    const code = resp.getResponseCode();
    if (code !== 200) {
      throw new Error(`Error Firestore HTTP ${code}: ${resp.getContentText()}`);
    }
  }

  return llamadas;
}

/**
 * Sube una lista de documentos [{ docId, data }] en lotes (:commit).
 */
function subirDocumentosEnLote(coleccion, docs) {
  const baseDocPath = `projects/${CONFIG.PROJECT_ID}/databases/(default)/documents/${coleccion}`;
  const writes = docs.map(function(item) {
    return {
      update: {
        name: `${baseDocPath}/${item.docId}`,
        fields: convertirObjetoACamposFirestore(item.data),
      },
    };
  });
  return ejecutarCommitFirestore(writes);
}

/**
 * Prueba la conexión real con Firebase Firestore (escribe y borra un doc temporal en 1 sola llamada).
 */
function probarConexion() {
  const ui = SpreadsheetApp.getUi();
  try {
    const testPath = `projects/${CONFIG.PROJECT_ID}/databases/(default)/documents/${CONFIG.COLLECTION}/_test_conexion`;
    ejecutarCommitFirestore([
      {
        update: {
          name: testPath,
          fields: convertirObjetoACamposFirestore({
            mensaje: 'Conexión verificada exitosamente',
            fecha: new Date().toISOString(),
          }),
        },
      },
      {
        delete: testPath,
      },
    ]);
    ui.alert(
      '¡Conexión Exitosa!',
      'Tu Google Sheets está conectado con Firestore (mc-tactics) con permisos IAM válidos y escritura por lotes activa.',
      ui.ButtonSet.OK
    );
  } catch (e) {
    ui.alert(
      'Error de Conexión',
      e.message + '\n\nSi el error es HTTP 403, revisa que appsscript.json incluya "https://www.googleapis.com/auth/datastore" y vuelve a autorizar.',
      ui.ButtonSet.OK
    );
  }
}

/**
 * Elimina todos los triggers del proyecto actual (útil para frenar triggers antiguos que consumían cuota).
 */
function eliminarTodosLosTriggers() {
  const ui = SpreadsheetApp.getUi();
  const triggers = ScriptApp.getProjectTriggers();
  for (let i = 0; i < triggers.length; i++) {
    ScriptApp.deleteTrigger(triggers[i]);
  }
  ui.alert(
    'Triggers Eliminados',
    `Se eliminaron ${triggers.length} trigger(s) automático(s) de este proyecto.`,
    ui.ButtonSet.OK
  );
}

/**
 * Instala triggers eficientes que consumen menos del 1% de la cuota diaria de UrlFetchApp.
 */
function instalarTriggersAutomaticos() {
  const ui = SpreadsheetApp.getUi();
  const ss = SpreadsheetApp.getActiveSpreadsheet();

  // Limpiar TODOS los triggers anteriores (incluyendo los antiguos cada 15 min / onChange)
  const triggers = ScriptApp.getProjectTriggers();
  for (let i = 0; i < triggers.length; i++) {
    ScriptApp.deleteTrigger(triggers[i]);
  }

  // 1. Trigger instalable al editar celdas en "Registro Global" (solo sube la fila editada)
  ScriptApp.newTrigger('onEditTrigger')
    .forSpreadsheet(ss)
    .onEdit()
    .create();

  // 2. Respaldo horario: 0 llamadas HTTP si no hubo cambios; 1 sola llamada :commit si hubo cambios
  ScriptApp.newTrigger('sincronizarTodoSilencioso')
    .timeBased()
    .everyHours(1)
    .create();

  ui.alert(
    'Sincronización Automática Activada (Modo Eficiente)',
    'Se limpiaron los triggers antiguos y quedaron activos:\n\n' +
    '1. Al editar una fila en "Registro Global" (onEditTrigger): 1 llamada HTTP.\n' +
    '2. Respaldo cada 1 hora: 0 llamadas si no hubo cambios, 1 llamada en lote si hubo cambios.\n\n' +
    'Esto evita agotar la cuota diaria de UrlFetchApp.',
    ui.ButtonSet.OK
  );
}

/**
 * Limpia documentos antiguos mal formateados (como ARTURO_109 / HONGO_167) y sube todo en lotes.
 * Usa ~3 llamadas HTTP en total en lugar de cientos.
 */
function limpiarColeccionYResincronizar() {
  const ui = SpreadsheetApp.getUi();
  const respuesta = ui.alert(
    'Limpiar y Resincronizar',
    '¿Deseas limpiar los registros antiguos en Firebase y subir toda la hoja limpia con IDs sin duplicados?',
    ui.ButtonSet.YES_NO
  );

  if (respuesta !== ui.Button.YES) return;

  try {
    const headers = obtenerHeadersAuth();
    const deleteWrites = [];
    let pageToken = '';

    // 1. Listar todos los documentos existentes (con paginación)
    do {
      let urlList = `https://firestore.googleapis.com/v1/projects/${CONFIG.PROJECT_ID}/databases/(default)/documents/${CONFIG.COLLECTION}?pageSize=300&mask.fieldPaths=__name__`;
      if (pageToken) {
        urlList += '&pageToken=' + encodeURIComponent(pageToken);
      }

      const resp = UrlFetchApp.fetch(urlList, {
        method: 'get',
        headers: headers,
        muteHttpExceptions: true,
      });

      const code = resp.getResponseCode();
      if (code !== 200) {
        throw new Error(`Error listando documentos (HTTP ${code}): ${resp.getContentText()}`);
      }

      const data = JSON.parse(resp.getContentText());
      if (data.documents && data.documents.length > 0) {
        for (let i = 0; i < data.documents.length; i++) {
          deleteWrites.push({ delete: data.documents[i].name });
        }
      }
      pageToken = data.nextPageToken || '';
    } while (pageToken);

    // 2. Eliminar todos en 1 solo lote (:commit)
    if (deleteWrites.length > 0) {
      ejecutarCommitFirestore(deleteWrites);
    }

    // 3. Limpiar hash y subir toda la hoja en 1 solo lote (:commit)
    PropertiesService.getDocumentProperties().deleteProperty(CONFIG.HASH_PROP_KEY);
    sincronizarTodoManual();
  } catch (err) {
    ui.alert('Error', err.message, ui.ButtonSet.OK);
  }
}
