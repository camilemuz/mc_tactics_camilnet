import 'partidos_locales_service.dart';

class AccionVozInterpretada {
  final bool esCambio;
  final String? jugador;
  final CampoStatScouting? campo;
  final int cantidad;
  final String? sale;
  final String? entra;
  final int minuto;
  final String resumen;

  const AccionVozInterpretada.accion({
    required this.jugador,
    required this.campo,
    this.cantidad = 1,
    required this.minuto,
    required this.resumen,
  })  : esCambio = false,
        sale = null,
        entra = null;

  const AccionVozInterpretada.cambio({
    required this.sale,
    required this.entra,
    required this.minuto,
    required this.resumen,
  })  : esCambio = true,
        jugador = null,
        campo = null,
        cantidad = 0;
}

const Map<String, int> _kNumerosPalabra = {
  'uno': 1, 'un': 1, 'dos': 2, 'tres': 3, 'cuatro': 4, 'cinco': 5,
  'seis': 6, 'siete': 7, 'ocho': 8, 'nueve': 9, 'diez': 10,
  'once': 11, 'doce': 12, 'trece': 13, 'catorce': 14, 'quince': 15,
  'dieciseis': 16, 'diecisiete': 17, 'dieciocho': 18, 'diecinueve': 19,
  'veinte': 20, 'veintiuno': 21, 'veintidos': 22, 'veintitres': 23,
  'veinticuatro': 24, 'veinticinco': 25,
};

String normalizarTextoVoz(String s) {
  var out = s.toLowerCase();
  const acentos = {
    'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n',
  };
  acentos.forEach((k, v) => out = out.replaceAll(k, v));
  out = out.replaceAll(RegExp(r'[.,;:!?¿¡()]'), ' ');
  out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
  return out;
}

String _reemplazarNumerosEscritos(String texto) {
  return texto.split(' ').map((tok) {
    final n = _kNumerosPalabra[tok];
    return n != null ? '$n' : tok;
  }).join(' ');
}

FilaScoutingPartido? buscarJugadorEnLista(
  String token,
  List<FilaScoutingPartido> filas, {
  bool preferirEnCancha = true,
}) {
  final limpio = normalizarTextoVoz(token);
  if (limpio.isEmpty) return null;

  final ordenadas = List<FilaScoutingPartido>.from(filas);
  if (preferirEnCancha) {
    ordenadas.sort((a, b) => (b.enCancha ? 1 : 0).compareTo(a.enCancha ? 1 : 0));
  }

  if (RegExp(r'^\d{1,2}$').hasMatch(limpio)) {
    final dorsal = int.tryParse(limpio);
    if (dorsal != null) {
      for (final f in ordenadas) {
        if (f.dorsal == dorsal) return f;
      }
    }
  }

  for (final f in ordenadas) {
    if (normalizarTextoVoz(f.nombre) == limpio) return f;
  }

  if (limpio.length >= 3) {
    for (final f in ordenadas) {
      if (normalizarTextoVoz(f.nombre).startsWith(limpio)) return f;
    }
    for (final f in ordenadas) {
      final n = normalizarTextoVoz(f.nombre);
      if (n.contains(limpio) || limpio.contains(n)) return f;
    }
  }

  return null;
}

String _detectarZona(String texto, String pos) {
  if (RegExp(r'(zona inicial|\bzi\b|atras|defensa|salida|area propia|propia|abajo)').hasMatch(texto)) {
    return 'zi';
  }
  if (RegExp(r'(zona final|finalizacion|\bzf\b|arriba|ataque|presion alta|area rival|adelante)').hasMatch(texto)) {
    return 'zf';
  }
  if (RegExp(r'(zona creacion|creacion|\bzc\b|medio|mitad|centro|mediocampo)').hasMatch(texto)) {
    return 'zc';
  }
  if (pos == 'ARQ' || pos == 'DEF') return 'zi';
  if (pos == 'DEL') return 'zf';
  return 'zc';
}

CampoStatScouting? _detectarCampoLocal(String texto, String pos) {
  if (RegExp(r'(pase incorrecto|mal pase|pase errado|erro pase|pase mal|regalo pase|\bpi\b)').hasMatch(texto)) {
    return CampoStatScouting.pi;
  }
  if (RegExp(r'(pase largo|cambio de frente|pelotazo|\bpl\b)').hasMatch(texto)) {
    return CampoStatScouting.pl;
  }
  if (RegExp(r'(habilitacion|habilita|pase filtrado|pase clave|asistencia|\bhc\b)').hasMatch(texto)) {
    return CampoStatScouting.hc;
  }
  if (RegExp(r'(falta recibida|le hicieron falta|lo bajaron|foul a favor|recibe falta|\bfr\b)').hasMatch(texto)) {
    return CampoStatScouting.fr;
  }
  if (RegExp(r'(falta cometida|hizo falta|comete falta|infraccion|foul cometido|\bfalta\b|\bfc\b)').hasMatch(texto)) {
    return CampoStatScouting.fc;
  }
  if (RegExp(r'(golpeo de cabeza|cabezazo|cabecea|cabeza|gano de arriba|\bgc\b)').hasMatch(texto)) {
    return CampoStatScouting.gc;
  }
  if (RegExp(r'(remate|tiro al arco|disparo|pateo al arco|patea al arco|\bra\b)').hasMatch(texto)) {
    return CampoStatScouting.ra;
  }
  if (RegExp(r'(\bgol\b|anoto|convirtio|golazo)').hasMatch(texto)) {
    return CampoStatScouting.g;
  }
  if (RegExp(r'(centro|centra|\bce\b)').hasMatch(texto)) {
    return CampoStatScouting.ce;
  }
  if (RegExp(r'(recupera|recuperacion|robo|roba|quito|quita|intercepta|corta|corte)').hasMatch(texto)) {
    final z = _detectarZona(texto, pos);
    if (z == 'zi') return CampoStatScouting.recupZi;
    if (z == 'zf') return CampoStatScouting.recupZf;
    return CampoStatScouting.recupZc;
  }
  if (RegExp(r'(perdida|perdio|pierde|la pierde|regala)').hasMatch(texto)) {
    final z = _detectarZona(texto, pos);
    if (z == 'zi') return CampoStatScouting.perdZi;
    if (z == 'zf') return CampoStatScouting.perdZf;
    return CampoStatScouting.perdZc;
  }
  return null;
}

AccionVozInterpretada? _parsearClausulaSimple(
  String textoClausula,
  List<FilaScoutingPartido> filas,
  int minutoActual,
) {
  final norm = _reemplazarNumerosEscritos(normalizarTextoVoz(textoClausula));
  if (norm.isEmpty) return null;

  final cambioSaleEntra = RegExp(
    r'(?:cambio\s+)?sale\s+(?:el\s+|numero\s+)?([a-z0-9]+)\s+(?:y\s+)?entra\s+(?:el\s+|numero\s+)?([a-z0-9]+)',
  ).firstMatch(norm);
  if (cambioSaleEntra != null) {
    final saleJ = buscarJugadorEnLista(cambioSaleEntra.group(1)!, filas, preferirEnCancha: true);
    final entraJ = buscarJugadorEnLista(cambioSaleEntra.group(2)!, filas, preferirEnCancha: false);
    if (saleJ != null && entraJ != null && saleJ.id != entraJ.id) {
      final minMatch = RegExp(r'minuto\s+(\d{1,3})').firstMatch(norm);
      final min = minMatch != null ? (int.tryParse(minMatch.group(1)!) ?? minutoActual) : minutoActual;
      return AccionVozInterpretada.cambio(
        sale: saleJ.nombre,
        entra: entraJ.nombre,
        minuto: min,
        resumen: "Cambio min $min': sale ${saleJ.nombre}, entra ${entraJ.nombre}",
      );
    }
    return null;
  }

  final cambioEntraPor = RegExp(
    r'(?:cambio\s+)?entra\s+(?:el\s+|numero\s+)?([a-z0-9]+)\s+por\s+(?:el\s+|numero\s+)?([a-z0-9]+)',
  ).firstMatch(norm);
  if (cambioEntraPor != null) {
    final entraJ = buscarJugadorEnLista(cambioEntraPor.group(1)!, filas, preferirEnCancha: false);
    final saleJ = buscarJugadorEnLista(cambioEntraPor.group(2)!, filas, preferirEnCancha: true);
    if (saleJ != null && entraJ != null && saleJ.id != entraJ.id) {
      final minMatch = RegExp(r'minuto\s+(\d{1,3})').firstMatch(norm);
      final min = minMatch != null ? (int.tryParse(minMatch.group(1)!) ?? minutoActual) : minutoActual;
      return AccionVozInterpretada.cambio(
        sale: saleJ.nombre,
        entra: entraJ.nombre,
        minuto: min,
        resumen: "Cambio min $min': sale ${saleJ.nombre}, entra ${entraJ.nombre}",
      );
    }
    return null;
  }

  final palabras = norm.split(' ');
  FilaScoutingPartido? jugadorEncontrado;

  final dorsalMatch = RegExp(r'^(?:el\s+|la\s+|numero\s+|dorsal\s+|#)?(\d{1,2})\b').firstMatch(norm);
  if (dorsalMatch != null) {
    jugadorEncontrado = buscarJugadorEnLista(dorsalMatch.group(1)!, filas, preferirEnCancha: true);
  }

  if (jugadorEncontrado == null) {
    final ordenadas = List<FilaScoutingPartido>.from(filas)
      ..sort((a, b) => (b.enCancha ? 1 : 0).compareTo(a.enCancha ? 1 : 0));
    for (final fila in ordenadas) {
      final nombreNorm = normalizarTextoVoz(fila.nombre);
      if (nombreNorm.length < 3) continue;
      if (norm.contains(nombreNorm)) {
        jugadorEncontrado = fila;
        break;
      }
      final primerToken = nombreNorm.split(' ').first;
      if (primerToken.length >= 4 && palabras.contains(primerToken)) {
        jugadorEncontrado = fila;
        break;
      }
    }
  }

  if (jugadorEncontrado == null) {
    final anyDorsal = RegExp(r'\b(?:del|de|el|numero|dorsal|#)\s+(\d{1,2})\b').firstMatch(norm);
    if (anyDorsal != null) {
      jugadorEncontrado = buscarJugadorEnLista(anyDorsal.group(1)!, filas, preferirEnCancha: true);
    }
  }

  if (jugadorEncontrado == null) return null;

  final campo = _detectarCampoLocal(norm, jugadorEncontrado.pos);
  if (campo == null) return null;

  return AccionVozInterpretada.accion(
    jugador: jugadorEncontrado.nombre,
    campo: campo,
    cantidad: 1,
    minuto: minutoActual,
    resumen: '#${jugadorEncontrado.dorsal} ${jugadorEncontrado.nombre} · ${campo.nombre} (+1)',
  );
}

List<AccionVozInterpretada> parsearVozRapidoLocal(
  String textoOriginal,
  List<FilaScoutingPartido> filas,
  int minutoActual,
) {
  final limpio = textoOriginal.trim();
  if (limpio.isEmpty) return [];

  final partes = limpio
      .split(RegExp(r'[,;]+|\s+y\s+(?!entra\b)', caseSensitive: false))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();

  final resultado = <AccionVozInterpretada>[];
  for (final parte in partes) {
    final parsed = _parsearClausulaSimple(parte, filas, minutoActual);
    if (parsed == null) {
      // Si alguna parte no se entendió al 100%, devolver vacío para permitir respaldo con Gemini si está configurado
      return [];
    }
    resultado.add(parsed);
  }
  return resultado;
}
