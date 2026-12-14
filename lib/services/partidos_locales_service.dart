import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum CampoStatScouting {
  pl,
  hc,
  ra,
  g,
  ce,
  gc,
  recupZi,
  recupZc,
  recupZf,
  perdZi,
  perdZc,
  perdZf,
  pi,
  fc,
  fr;

  String get key {
    switch (this) {
      case CampoStatScouting.pl:
        return 'pl';
      case CampoStatScouting.hc:
        return 'hc';
      case CampoStatScouting.ra:
        return 'ra';
      case CampoStatScouting.g:
        return 'g';
      case CampoStatScouting.ce:
        return 'ce';
      case CampoStatScouting.gc:
        return 'gc';
      case CampoStatScouting.recupZi:
        return 'recup_zi';
      case CampoStatScouting.recupZc:
        return 'recup_zc';
      case CampoStatScouting.recupZf:
        return 'recup_zf';
      case CampoStatScouting.perdZi:
        return 'perd_zi';
      case CampoStatScouting.perdZc:
        return 'perd_zc';
      case CampoStatScouting.perdZf:
        return 'perd_zf';
      case CampoStatScouting.pi:
        return 'pi';
      case CampoStatScouting.fc:
        return 'fc';
      case CampoStatScouting.fr:
        return 'fr';
    }
  }

  static CampoStatScouting? fromKey(String key) {
    final k = key.trim().toLowerCase();
    for (final c in CampoStatScouting.values) {
      if (c.key == k) return c;
    }
    return null;
  }

  String get corto {
    switch (this) {
      case CampoStatScouting.pl:
        return 'PL';
      case CampoStatScouting.hc:
        return 'HC';
      case CampoStatScouting.ra:
        return 'RA';
      case CampoStatScouting.g:
        return 'G';
      case CampoStatScouting.ce:
        return 'CE';
      case CampoStatScouting.gc:
        return 'GC';
      case CampoStatScouting.recupZi:
        return 'R.ZI';
      case CampoStatScouting.recupZc:
        return 'R.ZC';
      case CampoStatScouting.recupZf:
        return 'R.ZF';
      case CampoStatScouting.perdZi:
        return 'P.ZI';
      case CampoStatScouting.perdZc:
        return 'P.ZC';
      case CampoStatScouting.perdZf:
        return 'P.ZF';
      case CampoStatScouting.pi:
        return 'PI';
      case CampoStatScouting.fc:
        return 'FC';
      case CampoStatScouting.fr:
        return 'FR';
    }
  }

  String get nombre {
    switch (this) {
      case CampoStatScouting.pl:
        return 'Pase Largo';
      case CampoStatScouting.hc:
        return 'Habilitación Correcta';
      case CampoStatScouting.ra:
        return 'Remate al Arco';
      case CampoStatScouting.g:
        return 'Gol';
      case CampoStatScouting.ce:
        return 'Centro';
      case CampoStatScouting.gc:
        return 'Golpeo de Cabeza';
      case CampoStatScouting.recupZi:
        return 'Recuperación Zona Inicial';
      case CampoStatScouting.recupZc:
        return 'Recuperación Zona Creación';
      case CampoStatScouting.recupZf:
        return 'Recuperación Zona Finaliz.';
      case CampoStatScouting.perdZi:
        return 'Pérdida Zona Inicial';
      case CampoStatScouting.perdZc:
        return 'Pérdida Zona Creación';
      case CampoStatScouting.perdZf:
        return 'Pérdida Zona Finaliz.';
      case CampoStatScouting.pi:
        return 'Pase Incorrecto';
      case CampoStatScouting.fc:
        return 'Falta Cometida';
      case CampoStatScouting.fr:
        return 'Falta Recibida';
    }
  }

  bool get positivo {
    switch (this) {
      case CampoStatScouting.perdZi:
      case CampoStatScouting.perdZc:
      case CampoStatScouting.perdZf:
      case CampoStatScouting.pi:
      case CampoStatScouting.fc:
        return false;
      default:
        return true;
    }
  }
}

class TotalesFilaScouting {
  final int rb;
  final int pb;
  final int totalPos;
  final int totalNeg;
  final int indice;
  final int mj;

  const TotalesFilaScouting({
    required this.rb,
    required this.pb,
    required this.totalPos,
    required this.totalNeg,
    required this.indice,
    required this.mj,
  });
}

String normalizePosicion(String pos) {
  final up = pos.trim().toUpperCase();
  if (up == 'POR' || up == 'ARQ' || up == 'GK') return 'ARQ';
  if (up == 'DEF' || up == 'DF' || up == 'LAT' || up == 'CEN') return 'DEF';
  if (up == 'DEL' || up == 'FWD' || up == 'EXT' || up == 'DC') return 'DEL';
  return 'MED';
}

class FilaScoutingPartido {
  final String id;
  final int dorsal;
  final String nombre;
  final String pos; // 'ARQ', 'DEF', 'MED', 'DEL'
  final bool titular;
  final bool enCancha;
  final int minEntrada;
  final int minSalida;
  final int pl;
  final int hc;
  final int ra;
  final int g;
  final int ce;
  final int gc;
  final int recupZi;
  final int recupZc;
  final int recupZf;
  final int perdZi;
  final int perdZc;
  final int perdZf;
  final int pi;
  final int fc;
  final int fr;
  final String obs;

  const FilaScoutingPartido({
    required this.id,
    required this.dorsal,
    required this.nombre,
    required this.pos,
    required this.titular,
    required this.enCancha,
    required this.minEntrada,
    required this.minSalida,
    this.pl = 0,
    this.hc = 0,
    this.ra = 0,
    this.g = 0,
    this.ce = 0,
    this.gc = 0,
    this.recupZi = 0,
    this.recupZc = 0,
    this.recupZf = 0,
    this.perdZi = 0,
    this.perdZc = 0,
    this.perdZf = 0,
    this.pi = 0,
    this.fc = 0,
    this.fr = 0,
    this.obs = '',
  });

  factory FilaScoutingPartido.vacia({
    required String nombre,
    required String pos,
    required int dorsal,
    required bool titular,
    int duracion = 90,
  }) {
    return FilaScoutingPartido(
      id: 'f_${DateTime.now().microsecondsSinceEpoch}_$dorsal',
      dorsal: dorsal,
      nombre: nombre.trim().toUpperCase(),
      pos: normalizePosicion(pos),
      titular: titular,
      enCancha: titular,
      minEntrada: titular ? 0 : duracion,
      minSalida: duracion,
    );
  }

  int getStat(CampoStatScouting campo) {
    switch (campo) {
      case CampoStatScouting.pl:
        return pl;
      case CampoStatScouting.hc:
        return hc;
      case CampoStatScouting.ra:
        return ra;
      case CampoStatScouting.g:
        return g;
      case CampoStatScouting.ce:
        return ce;
      case CampoStatScouting.gc:
        return gc;
      case CampoStatScouting.recupZi:
        return recupZi;
      case CampoStatScouting.recupZc:
        return recupZc;
      case CampoStatScouting.recupZf:
        return recupZf;
      case CampoStatScouting.perdZi:
        return perdZi;
      case CampoStatScouting.perdZc:
        return perdZc;
      case CampoStatScouting.perdZf:
        return perdZf;
      case CampoStatScouting.pi:
        return pi;
      case CampoStatScouting.fc:
        return fc;
      case CampoStatScouting.fr:
        return fr;
    }
  }

  FilaScoutingPartido withStatDelta(CampoStatScouting campo, int delta) {
    int clamp(int val) => (val + delta) < 0 ? 0 : (val + delta);
    switch (campo) {
      case CampoStatScouting.pl:
        return copyWith(pl: clamp(pl));
      case CampoStatScouting.hc:
        return copyWith(hc: clamp(hc));
      case CampoStatScouting.ra:
        return copyWith(ra: clamp(ra));
      case CampoStatScouting.g:
        return copyWith(g: clamp(g));
      case CampoStatScouting.ce:
        return copyWith(ce: clamp(ce));
      case CampoStatScouting.gc:
        return copyWith(gc: clamp(gc));
      case CampoStatScouting.recupZi:
        return copyWith(recupZi: clamp(recupZi));
      case CampoStatScouting.recupZc:
        return copyWith(recupZc: clamp(recupZc));
      case CampoStatScouting.recupZf:
        return copyWith(recupZf: clamp(recupZf));
      case CampoStatScouting.perdZi:
        return copyWith(perdZi: clamp(perdZi));
      case CampoStatScouting.perdZc:
        return copyWith(perdZc: clamp(perdZc));
      case CampoStatScouting.perdZf:
        return copyWith(perdZf: clamp(perdZf));
      case CampoStatScouting.pi:
        return copyWith(pi: clamp(pi));
      case CampoStatScouting.fc:
        return copyWith(fc: clamp(fc));
      case CampoStatScouting.fr:
        return copyWith(fr: clamp(fr));
    }
  }

  TotalesFilaScouting calcularTotales(int duracionPartido) {
    final rb = recupZi + recupZc + recupZf;
    final pb = perdZi + perdZc + perdZf;
    final totalPos = pl + hc + ra + g + ce + gc + rb;
    final totalNeg = pb + pi + fc;
    final indice = totalPos - totalNeg;
    final salidaEfectiva = minSalida > 0 ? minSalida : (duracionPartido > 0 ? duracionPartido : 90);
    final mj = (salidaEfectiva - minEntrada) < 0 ? 0 : (salidaEfectiva - minEntrada);
    return TotalesFilaScouting(
      rb: rb,
      pb: pb,
      totalPos: totalPos,
      totalNeg: totalNeg,
      indice: indice,
      mj: mj,
    );
  }

  FilaScoutingPartido copyWith({
    String? id,
    int? dorsal,
    String? nombre,
    String? pos,
    bool? titular,
    bool? enCancha,
    int? minEntrada,
    int? minSalida,
    int? pl,
    int? hc,
    int? ra,
    int? g,
    int? ce,
    int? gc,
    int? recupZi,
    int? recupZc,
    int? recupZf,
    int? perdZi,
    int? perdZc,
    int? perdZf,
    int? pi,
    int? fc,
    int? fr,
    String? obs,
  }) {
    return FilaScoutingPartido(
      id: id ?? this.id,
      dorsal: dorsal ?? this.dorsal,
      nombre: nombre ?? this.nombre,
      pos: pos ?? this.pos,
      titular: titular ?? this.titular,
      enCancha: enCancha ?? this.enCancha,
      minEntrada: minEntrada ?? this.minEntrada,
      minSalida: minSalida ?? this.minSalida,
      pl: pl ?? this.pl,
      hc: hc ?? this.hc,
      ra: ra ?? this.ra,
      g: g ?? this.g,
      ce: ce ?? this.ce,
      gc: gc ?? this.gc,
      recupZi: recupZi ?? this.recupZi,
      recupZc: recupZc ?? this.recupZc,
      recupZf: recupZf ?? this.recupZf,
      perdZi: perdZi ?? this.perdZi,
      perdZc: perdZc ?? this.perdZc,
      perdZf: perdZf ?? this.perdZf,
      pi: pi ?? this.pi,
      fc: fc ?? this.fc,
      fr: fr ?? this.fr,
      obs: obs ?? this.obs,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'dorsal': dorsal,
        'nombre': nombre,
        'pos': pos,
        'titular': titular,
        'enCancha': enCancha,
        'min_entrada': minEntrada,
        'min_salida': minSalida,
        'pl': pl,
        'hc': hc,
        'ra': ra,
        'g': g,
        'ce': ce,
        'gc': gc,
        'recup_zi': recupZi,
        'recup_zc': recupZc,
        'recup_zf': recupZf,
        'perd_zi': perdZi,
        'perd_zc': perdZc,
        'perd_zf': perdZf,
        'pi': pi,
        'fc': fc,
        'fr': fr,
        'obs': obs,
      };

  factory FilaScoutingPartido.fromMap(Map<String, dynamic> m) {
    int i(String k, [int def = 0]) =>
        (m[k] as num?)?.toInt() ?? int.tryParse(m[k]?.toString() ?? '') ?? def;
    return FilaScoutingPartido(
      id: m['id']?.toString() ?? 'f_${DateTime.now().microsecondsSinceEpoch}',
      dorsal: i('dorsal', 1),
      nombre: m['nombre']?.toString() ?? '',
      pos: normalizePosicion(m['pos']?.toString() ?? 'MED'),
      titular: m['titular'] == true,
      enCancha: m['enCancha'] == true,
      minEntrada: i('min_entrada'),
      minSalida: i('min_salida', 90),
      pl: i('pl'),
      hc: i('hc'),
      ra: i('ra'),
      g: i('g'),
      ce: i('ce'),
      gc: i('gc'),
      recupZi: i('recup_zi'),
      recupZc: i('recup_zc'),
      recupZf: i('recup_zf'),
      perdZi: i('perd_zi'),
      perdZc: i('perd_zc'),
      perdZf: i('perd_zf'),
      pi: i('pi'),
      fc: i('fc'),
      fr: i('fr'),
      obs: m['obs']?.toString() ?? '',
    );
  }
}

class PartidoGuardadoLocal {
  final String id;
  final String fecha; // YYYY-MM-DD
  final String rival;
  final String torneo;
  final int duracion;
  final int golesFavor;
  final int golesContra;
  final String origen; // 'foto' | 'voz' | 'manual'
  final String creadoEn;
  final List<FilaScoutingPartido> filas;

  const PartidoGuardadoLocal({
    required this.id,
    required this.fecha,
    required this.rival,
    required this.torneo,
    required this.duracion,
    required this.golesFavor,
    required this.golesContra,
    required this.origen,
    required this.creadoEn,
    required this.filas,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fecha': fecha,
        'rival': rival,
        'torneo': torneo,
        'duracion': duracion,
        'golesFavor': golesFavor,
        'golesContra': golesContra,
        'origen': origen,
        'creadoEn': creadoEn,
        'filas': filas.map((f) => f.toMap()).toList(),
      };

  factory PartidoGuardadoLocal.fromMap(Map<String, dynamic> m) {
    final rawFilas = (m['filas'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .map((e) => FilaScoutingPartido.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    return PartidoGuardadoLocal(
      id: m['id']?.toString() ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
      fecha: m['fecha']?.toString() ?? '',
      rival: m['rival']?.toString() ?? 'Rival',
      torneo: m['torneo']?.toString() ?? 'Torneo',
      duracion: (m['duracion'] as num?)?.toInt() ?? 90,
      golesFavor: (m['golesFavor'] as num?)?.toInt() ?? 0,
      golesContra: (m['golesContra'] as num?)?.toInt() ?? 0,
      origen: m['origen']?.toString() ?? 'manual',
      creadoEn: m['creadoEn']?.toString() ?? DateTime.now().toIso8601String(),
      filas: rawFilas,
    );
  }

  /// Convierte filas activas al formato exacto de Firestore (`estadisticas_sheets`)
  List<Map<String, dynamic>> toFirestoreStyleMaps() {
    final out = <Map<String, dynamic>>[];
    for (final f in filas) {
      final nombre = f.nombre.trim();
      if (nombre.isEmpty) continue;
      final tot = f.calcularTotales(duracion);
      final tuvoAcciones = tot.totalPos > 0 || tot.totalNeg > 0 || f.fr > 0;
      if (tot.mj <= 0 && !tuvoAcciones) continue;

      out.add({
        'fecha': fecha,
        'rival': rival,
        'torneo': torneo,
        'jugador': nombre,
        'pos': f.pos,
        'duracion': duracion,
        'min_entrada': f.minEntrada,
        'min_salida': f.minSalida,
        'mj': tot.mj,
        'pl': f.pl,
        'hc': f.hc,
        'ra': f.ra,
        'g': f.g,
        'ce': f.ce,
        'gc': f.gc,
        'recup_zi': f.recupZi,
        'recup_zc': f.recupZc,
        'recup_zf': f.recupZf,
        'rb': tot.rb,
        'perd_zi': f.perdZi,
        'perd_zc': f.perdZc,
        'perd_zf': f.perdZf,
        'pb': tot.pb,
        'pi': f.pi,
        'fc': f.fc,
        'fr': f.fr,
        'obs': f.obs,
      });
    }
    return out;
  }
}

class PartidosLocalesService {
  static const String _storageKey = 'mc_tactics_partidos_locales_v1';
  static const String _geminiKeyPref = 'mc_tactics_gemini_api_key_v1';
  static const String _proxyUrlPref = 'mc_tactics_scouting_proxy_url_v1';

  static const String envGeminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String envScoutingProxyUrl = String.fromEnvironment('SCOUTING_API_URL');

  static Future<String> cargarGeminiApiKey() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_geminiKeyPref)?.trim() ?? '';
      if (saved.isNotEmpty) return saved;
    } catch (_) {}
    return envGeminiApiKey.trim();
  }

  static Future<void> guardarGeminiApiKey(String apiKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final limpio = apiKey.trim();
      if (limpio.isEmpty) {
        await prefs.remove(_geminiKeyPref);
      } else {
        await prefs.setString(_geminiKeyPref, limpio);
      }
    } catch (_) {}
  }

  static Future<String> cargarProxyUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_proxyUrlPref)?.trim() ?? '';
      if (saved.isNotEmpty) return saved;
    } catch (_) {}
    return envScoutingProxyUrl.trim();
  }

  static Future<void> guardarProxyUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final limpio = url.trim().replaceAll(RegExp(r'/+$'), '');
      if (limpio.isEmpty) {
        await prefs.remove(_proxyUrlPref);
      } else {
        await prefs.setString(_proxyUrlPref, limpio);
      }
    } catch (_) {}
  }

  static Future<List<PartidoGuardadoLocal>> cargar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => PartidoGuardadoLocal.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<PartidoGuardadoLocal>> guardar(PartidoGuardadoLocal partido) async {
    final actuales = await cargar();
    final idx = actuales.indexWhere((p) => p.id == partido.id);
    final siguientes = idx >= 0
        ? [for (int i = 0; i < actuales.length; i++) i == idx ? partido : actuales[i]]
        : [partido, ...actuales];
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(siguientes.map((p) => p.toMap()).toList()));
    } catch (_) {}
    return siguientes;
  }

  static Future<List<PartidoGuardadoLocal>> eliminar(String id) async {
    final siguientes = (await cargar()).where((p) => p.id != id).toList();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(siguientes.map((p) => p.toMap()).toList()));
    } catch (_) {}
    return siguientes;
  }

  static String _formatearFechaDMY(String fechaISO) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(fechaISO.trim());
    if (m == null) return fechaISO;
    return '${m.group(3)}/${m.group(2)}/${m.group(1)}';
  }

  static String _limpiarCeldaTSV(String valor) {
    return valor.replaceAll(RegExp(r'[\t\r\n]+'), ' ').trim();
  }

  /// Genera filas TSV con el orden EXACTO de columnas A..AC (29 columnas) o B..U
  /// de "📋 Registro Global" para pegar en Google Sheets con Ctrl+V.
  static String generarTSVRegistroGlobal(
    PartidoGuardadoLocal partido, {
    bool soloDatosBU = false,
  }) {
    final fechaDMY = _formatearFechaDMY(partido.fecha);
    final activas = partido.filas.where((f) {
      final tot = f.calcularTotales(partido.duracion);
      return f.nombre.trim().isNotEmpty &&
          (tot.mj > 0 || tot.totalPos > 0 || tot.totalNeg > 0 || f.fr > 0);
    }).toList();

    final lineas = <String>[];
    for (int idx = 0; idx < activas.length; idx++) {
      final f = activas[idx];
      final tot = f.calcularTotales(partido.duracion);
      if (soloDatosBU) {
        lineas.add([
          fechaDMY,
          _limpiarCeldaTSV(partido.rival),
          _limpiarCeldaTSV(partido.torneo),
          _limpiarCeldaTSV(f.nombre),
          f.pos,
          f.pl,
          f.hc,
          f.ra,
          f.g,
          f.ce,
          f.gc,
          f.recupZi,
          f.recupZc,
          f.recupZf,
          f.perdZi,
          f.perdZc,
          f.perdZf,
          f.pi,
          f.fc,
          f.fr,
        ].join('\t'));
      } else {
        lineas.add([
          idx + 1,
          fechaDMY,
          _limpiarCeldaTSV(partido.rival),
          _limpiarCeldaTSV(partido.torneo),
          _limpiarCeldaTSV(f.nombre),
          f.pos,
          f.pl,
          f.hc,
          f.ra,
          f.g,
          f.ce,
          f.gc,
          f.recupZi,
          f.recupZc,
          f.recupZf,
          f.perdZi,
          f.perdZc,
          f.perdZf,
          f.pi,
          f.fc,
          f.fr,
          tot.totalPos,
          tot.totalNeg,
          tot.indice,
          partido.duracion,
          f.minEntrada,
          f.minSalida,
          tot.mj,
          _limpiarCeldaTSV(f.obs),
        ].join('\t'));
      }
    }
    return lineas.join('\n');
  }

  static String generarCSVRegistroGlobal(PartidoGuardadoLocal partido) {
    const headers = [
      'N°', 'FECHA', 'RIVAL', 'TORNEO', 'JUGADOR', 'POS.',
      'PL', 'HC', 'RA', 'G', 'CE', 'GC',
      'Recup_ZI', 'Recup_ZC', 'Recup_ZF',
      'Perd_ZI', 'Perd_ZC', 'Perd_ZF',
      'PI', 'FC', 'FR',
      'TOTAL+', 'TOTAL-', 'INDICE',
      'DURACION', 'MIN_ENTRADA', 'MIN_SALIDA', 'MJ', 'OBSERVACIONES',
    ];

    String esc(Object v) {
      final s = v.toString();
      if (s.contains(',') || s.contains('"') || s.contains('\n')) {
        return '"${s.replaceAll('"', '""')}"';
      }
      return s;
    }

    final fechaDMY = _formatearFechaDMY(partido.fecha);
    final activas = partido.filas.where((f) {
      final tot = f.calcularTotales(partido.duracion);
      return f.nombre.trim().isNotEmpty &&
          (tot.mj > 0 || tot.totalPos > 0 || tot.totalNeg > 0 || f.fr > 0);
    }).toList();

    final rows = <String>[headers.join(',')];
    for (int idx = 0; idx < activas.length; idx++) {
      final f = activas[idx];
      final tot = f.calcularTotales(partido.duracion);
      rows.add([
        idx + 1,
        fechaDMY,
        partido.rival,
        partido.torneo,
        f.nombre,
        f.pos,
        f.pl,
        f.hc,
        f.ra,
        f.g,
        f.ce,
        f.gc,
        f.recupZi,
        f.recupZc,
        f.recupZf,
        f.perdZi,
        f.perdZc,
        f.perdZf,
        f.pi,
        f.fc,
        f.fr,
        tot.totalPos,
        tot.totalNeg,
        tot.indice,
        partido.duracion,
        f.minEntrada,
        f.minSalida,
        tot.mj,
        f.obs,
      ].map(esc).join(','));
    }
    return rows.join('\n');
  }

  static const String _kDefaultSheetsWebhookUrl =
      'https://script.google.com/macros/s/AKfycbyG5V9MWfmLD961-qrvi1MiXC_1e90iuw9cT1sX70Pz-CpFILyWs-yRdnnx6k_GZhCc/exec';

  static Future<String> cargarSheetsWebhookUrl() async {
    const envUrl = String.fromEnvironment('SHEETS_WEBHOOK_URL');
    if (envUrl.isNotEmpty) return envUrl;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('mc_tactics_sheets_webhook_url');
    if (saved != null && saved.trim().isNotEmpty) return saved.trim();
    return _kDefaultSheetsWebhookUrl;
  }

  static Future<({bool ok, int agregados, String? error})> enviarPartidoAGoogleSheets(
    PartidoGuardadoLocal partido,
  ) async {
    final rows = partido.toFirestoreStyleMaps();
    if (rows.isEmpty) {
      return (ok: false, agregados: 0, error: 'Sin jugadores activos para enviar.');
    }
    final url = await cargarSheetsWebhookUrl();
    try {
      final resp = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'text/plain; charset=utf-8'},
            body: jsonEncode({'rows': rows}),
          )
          .timeout(const Duration(seconds: 25));

      if (resp.statusCode == 200 || resp.statusCode == 302) {
        if (resp.body.trim().startsWith('{')) {
          final json = jsonDecode(resp.body) as Map<String, dynamic>;
          if (json['ok'] == true) {
            final agr = (json['agregados'] as num?)?.toInt() ?? rows.length;
            return (ok: true, agregados: agr, error: null);
          }
          return (ok: false, agregados: 0, error: json['error']?.toString() ?? 'Error desconocido');
        }
        return (ok: true, agregados: rows.length, error: null);
      }
      return (ok: false, agregados: 0, error: 'HTTP ${resp.statusCode}');
    } catch (e) {
      return (ok: false, agregados: 0, error: e.toString());
    }
  }
}
