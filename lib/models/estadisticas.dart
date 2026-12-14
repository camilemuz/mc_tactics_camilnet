import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'datos_demostracion.dart';
import '../services/partidos_locales_service.dart';

double _round2(double n) => (n * 100).roundToDouble() / 100;
double _round1(double n) => (n * 10).roundToDouble() / 10;

String _normalizarPosicionLinea(String pos) {
  final p = pos.trim().toUpperCase();
  if (p == 'POR' || p == 'ARQ') return 'ARQ';
  return p.isEmpty ? 'MED' : p;
}

enum RolUsuario { entrenador, jugador }

enum Tendencia { enAlza, estable, enBaja }

class Jugador {
  final String id;
  final String nombre;
  final String posicion; // 'DEL', 'MED', 'DEF', 'POR'
  final int dorsal;

  Jugador({
    required this.id,
    required this.nombre,
    required this.posicion,
    required this.dorsal,
  });
}

class PartidoFecha {
  final String id;
  final String nombre; // Ej: 'Fecha 1 vs Deportivo Sur'
  final String rival;
  final String torneo;
  final DateTime fecha;
  final int golesFavor;
  final int golesContra;

  PartidoFecha({
    required this.id,
    required this.nombre,
    required this.rival,
    required this.torneo,
    required this.fecha,
    this.golesFavor = 0,
    this.golesContra = 0,
  });

  bool get esVictoria => golesFavor > golesContra;
  bool get esEmpate => golesFavor == golesContra;
}

class ActuacionPartido {
  final String partidoId;
  final String jugadorId;
  final String posicion;
  final int minutosJugados;

  // Acciones positivas
  final int pl; // Pase largo
  final int hc; // Habilitación clave
  final int ra; // Remate al arco
  final int g;  // Gol
  final int ce; // Centro efectivo
  final int gc; // Golpeo de cabeza
  final int recupZi; // Recuperación en Zona Inicial (Defensiva)
  final int recupZc; // Recuperación en Zona de Creación (Medio)
  final int recupZf; // Recuperación en Zona de Finalización (Ataque)
  final int rb; // Recuperación de balón total (ZI + ZC + ZF)
  final int fr; // Falta recibida (Col U, no suma a acciones positivas directas)

  // Acciones negativas
  final int perdZi; // Pérdida en Zona Inicial
  final int perdZc; // Pérdida en Zona de Creación
  final int perdZf; // Pérdida en Zona de Finalización
  final int pb; // Pérdida de balón total (ZI + ZC + ZF)
  final int pi; // Pase incorrecto
  final int fc; // Falta cometida

  ActuacionPartido({
    required this.partidoId,
    required this.jugadorId,
    this.posicion = '',
    required this.minutosJugados,
    this.pl = 0,
    this.hc = 0,
    this.ra = 0,
    this.g = 0,
    this.ce = 0,
    this.gc = 0,
    this.recupZi = 0,
    this.recupZc = 0,
    this.recupZf = 0,
    int? rb,
    this.fr = 0,
    this.perdZi = 0,
    this.perdZc = 0,
    this.perdZf = 0,
    int? pb,
    this.pi = 0,
    this.fc = 0,
  })  : rb = rb ?? (recupZi + recupZc + recupZf),
        pb = pb ?? (perdZi + perdZc + perdZf);

  /// En Google Sheets, Col V (TOTAL ACCIONES +) es =SUM(G5:O5):
  /// PL + HC + RA + G + CE + GC + Recup_ZI + Recup_ZC + Recup_ZF
  int get totalPositivas => pl + hc + ra + g + ce + gc + rb;

  /// En Google Sheets, Col W (TOTAL ACCIONES -) es =SUM(P5:T5):
  /// Perd_ZI + Perd_ZC + Perd_ZF + PI + FC
  int get totalNegativas => pb + pi + fc;

  /// En Google Sheets, Col X (Índice de Rendimiento):
  /// = V - W
  int get indiceNeto => totalPositivas - totalNegativas;

  double get eficiencia => (totalPositivas + totalNegativas) > 0
      ? (totalPositivas / (totalPositivas + totalNegativas)) * 100
      : 0.0;

  double get indiceP90 => minutosJugados > 0
      ? _round2((indiceNeto / minutosJugados) * 90.0)
      : 0.0;
}

class EventoTactico {
  final String idJugador;
  final String tipoAccion;
  final bool esPositivo;
  final String fase; // 'Iniciación', 'Creación', 'Finalización'
  final double x;    // 0.0 a 1.0 (ancho)
  final double y;    // 0.0 a 1.0 (largo)
  final String torneo;
  final String partidoId;
  final DateTime fecha;

  EventoTactico({
    required this.idJugador,
    required this.tipoAccion,
    required this.esPositivo,
    required this.fase,
    required this.x,
    required this.y,
    required this.torneo,
    required this.partidoId,
    required this.fecha,
  });
}

class RegistroPartido {
  final Jugador jugador;
  final List<ActuacionPartido> actuaciones;
  final List<EventoTactico> accionesEnVivo;

  RegistroPartido({
    required this.jugador,
    List<ActuacionPartido>? actuaciones,
    List<EventoTactico>? accionesEnVivo,
  })  : actuaciones = actuaciones ?? [],
        accionesEnVivo = accionesEnVivo ?? [];

  int get partidosJugados => actuaciones.length;

  int get minutosJugados => actuaciones.fold(0, (acc, a) => acc + a.minutosJugados);

  double get promMinPart => partidosJugados > 0 ? minutosJugados / partidosJugados : 0.0;

  int get pl => actuaciones.fold(0, (acc, a) => acc + a.pl);
  int get hc => actuaciones.fold(0, (acc, a) => acc + a.hc);
  int get ra => actuaciones.fold(0, (acc, a) => acc + a.ra);
  int get g => actuaciones.fold(0, (acc, a) => acc + a.g);
  int get ce => actuaciones.fold(0, (acc, a) => acc + a.ce);
  int get gc => actuaciones.fold(0, (acc, a) => acc + a.gc);
  int get rb => actuaciones.fold(0, (acc, a) => acc + a.rb);
  int get fr => actuaciones.fold(0, (acc, a) => acc + a.fr);

  int get recupZi => actuaciones.fold(0, (acc, a) => acc + a.recupZi);
  int get recupZc => actuaciones.fold(0, (acc, a) => acc + a.recupZc);
  int get recupZf => actuaciones.fold(0, (acc, a) => acc + a.recupZf);

  int get perdZi => actuaciones.fold(0, (acc, a) => acc + a.perdZi);
  int get perdZc => actuaciones.fold(0, (acc, a) => acc + a.perdZc);
  int get perdZf => actuaciones.fold(0, (acc, a) => acc + a.perdZf);

  int get pb => actuaciones.fold(0, (acc, a) => acc + a.pb);
  int get pi => actuaciones.fold(0, (acc, a) => acc + a.pi);
  int get fc => actuaciones.fold(0, (acc, a) => acc + a.fc);

  /// En Google Sheets, Col V (TOTAL ACCIONES +) es =SUM(G5:O5):
  /// PL + HC + RA + G + CE + GC + Recup_ZI + Recup_ZC + Recup_ZF
  int get totalPositivas => actuaciones.fold(0, (acc, a) => acc + a.pl + a.hc + a.ra + a.g + a.ce + a.gc + a.rb);

  /// En Google Sheets, Col W (TOTAL ACCIONES -) es =SUM(P5:T5):
  /// Perd_ZI + Perd_ZC + Perd_ZF + PI + FC
  int get totalNegativas => actuaciones.fold(0, (acc, a) => acc + a.pb + a.pi + a.fc);
  int get indiceNeto => totalPositivas - totalNegativas;
  int get indice => indiceNeto;

  double get plProm => partidosJugados > 0 ? _round2(pl / partidosJugados) : 0.0;
  double get hcProm => partidosJugados > 0 ? _round2(hc / partidosJugados) : 0.0;
  double get raProm => partidosJugados > 0 ? _round2(ra / partidosJugados) : 0.0;
  double get gProm  => partidosJugados > 0 ? _round2(g / partidosJugados) : 0.0;
  double get ceProm => partidosJugados > 0 ? _round2(ce / partidosJugados) : 0.0;
  double get gcProm => partidosJugados > 0 ? _round2(gc / partidosJugados) : 0.0;
  double get rbProm => partidosJugados > 0 ? _round2(rb / partidosJugados) : 0.0;
  double get frProm => partidosJugados > 0 ? _round2(fr / partidosJugados) : 0.0;

  double get pbProm => partidosJugados > 0 ? _round2(pb / partidosJugados) : 0.0;
  double get piProm => partidosJugados > 0 ? _round2(pi / partidosJugados) : 0.0;
  double get fcProm => partidosJugados > 0 ? _round2(fc / partidosJugados) : 0.0;

  // Exactos de 🎯 Perfil Individual y 🎖️ Constancia Individual (sin FR):
  double get accPosProm => partidosJugados > 0 ? _round2(totalPositivas / partidosJugados) : 0.0;
  double get accNegProm => partidosJugados > 0 ? _round2(totalNegativas / partidosJugados) : 0.0;
  double get indicePromRaw => partidosJugados > 0 ? indice / partidosJugados : 0.0;
  double get indiceProm => _round2(indicePromRaw);

  // Exactos de 🏆 Comparativa Plantel (Cols P, Q, O — incluyen FR):
  double get accPosPromPlantel => _round2(
      plProm + hcProm + raProm + gProm + ceProm + gcProm + rbProm + frProm);
  double get accNegPromPlantel => _round2(pbProm + piProm + fcProm);
  double get indicePromPlantel => _round2(accPosPromPlantel - accNegPromPlantel);

  double get eficiencia => (totalPositivas + totalNegativas) > 0
      ? (totalPositivas / (totalPositivas + totalNegativas)) * 100
      : 0.0;

  /// Exacto de Google Sheets 🏆 Comparativa Plantel Col V (y Perfil Individual):
  /// =ROUND((O * C) / S * 90, 2)
  double get indiceP90 => minutosJugados > 0
      ? _round2(((indicePromPlantel * partidosJugados) / minutosJugados) * 90.0)
      : 0.0;

  // Cálculo de constancia: % de partidos con índice neto > 0
  double get tasaConstancia {
    if (actuaciones.isEmpty) return 0.0;
    final partidosPositivos = actuaciones.where((a) => a.indiceNeto > 0).length;
    return (partidosPositivos / actuaciones.length) * 100;
  }

  // Cálculo de mejora: compara los últimos partidos con los iniciales
  double get deltaMejora {
    if (actuaciones.length < 2) return 0.0;
    final ultimas = actuaciones.sublist(actuaciones.length ~/ 2);
    final primeras = actuaciones.sublist(0, actuaciones.length ~/ 2);

    final promUltimas = ultimas.fold(0, (s, a) => s + a.indiceNeto) / ultimas.length;
    final promPrimeras = primeras.fold(0, (s, a) => s + a.indiceNeto) / primeras.length;

    return promUltimas - promPrimeras;
  }

  Tendencia get tendencia {
    if (deltaMejora > 1.0) return Tendencia.enAlza;
    if (deltaMejora < -1.0) return Tendencia.enBaja;
    return Tendencia.estable;
  }

  /// Nivel del Jugador según Google Sheets (Hoja Constancia Individual):
  /// =IF(PromedioIndice >= 8; "⭐⭐⭐ ÉLITE"; IF(PromedioIndice >= 4; "⭐⭐ BUENO"; "⭐ REGULAR"))
  String get nivelEficiencia {
    final prom = indicePromRaw;
    if (prom >= 8.0) return '⭐⭐⭐ ÉLITE';
    if (prom >= 4.0) return '⭐⭐ BUENO';
    return '⭐ REGULAR';
  }

  double porcentajeMinutos(int totalMinutosPlantel) {
    if (totalMinutosPlantel <= 0) return 0.0;
    return (minutosJugados / totalMinutosPlantel) * 100;
  }

  List<ParametroEstadistica> get parametrosDetallados {
    return [
      _calcularParametro('Pase Largo', true, (a) => a.pl),
      _calcularParametro('Habilitación Correcta', true, (a) => a.hc),
      _calcularParametro('Remate al Arco', true, (a) => a.ra),
      _calcularParametro('Goles', true, (a) => a.g),
      _calcularParametro('Centros', true, (a) => a.ce),
      _calcularParametro('Golpe de Cabeza', true, (a) => a.gc),
      _calcularParametro('Recuperación de Balón', true, (a) => a.rb),
      _calcularParametro('Pérdida de Balón', false, (a) => a.pb),
      _calcularParametro('Pase Incorrecto', false, (a) => a.pi),
      _calcularParametro('Faltas Cometidas', false, (a) => a.fc),
      _calcularParametro('Faltas Recibidas', true, (a) => a.fr),
    ];
  }

  ParametroEstadistica _calcularParametro(String nombre, bool esPositivo, int Function(ActuacionPartido) selector) {
    if (actuaciones.isEmpty) {
      return ParametroEstadistica(
        nombre: nombre,
        esPositivo: esPositivo,
        acumulado: 0,
        promedio: 0.0,
        maximo: 0,
        minimo: 0,
        partidosConAccion: 0,
        porcentajeActivo: 0.0,
        tendencia: '—',
      );
    }
    final valores = actuaciones.map(selector).toList();
    final acumulado = valores.fold(0, (acum, v) => acum + v);
    final promedio = _round2(acumulado / actuaciones.length);
    final maximo = valores.reduce((a, b) => a > b ? a : b);
    final minimo = valores.reduce((a, b) => a < b ? a : b);
    final partidosConAccion = valores.where((v) => v > 0).length;
    final porcentajeActivo = _round1((partidosConAccion / actuaciones.length) * 100);

    // Semáforos de tendencia exactos según Hoja 3 (Perfil Individual)
    String tendencia;
    if (promedio == 0) {
      tendencia = '—';
    } else if (esPositivo) {
      if (nombre.toLowerCase().contains('gol')) {
        if (promedio >= 0.75) {
          tendencia = '🟢 Alto';
        } else if (promedio >= 0.4) {
          tendencia = '🟡 Medio';
        } else {
          tendencia = '🔴 Bajo';
        }
      } else if (nombre.toLowerCase().contains('remate')) {
        if (promedio >= 2.5) {
          tendencia = '🟢 Alto';
        } else if (promedio >= 1.0) {
          tendencia = '🟡 Medio';
        } else {
          tendencia = '🔴 Bajo';
        }
      } else {
        if (promedio >= 3.0) {
          tendencia = '🟢 Alto';
        } else if (promedio >= 1.5) {
          tendencia = '🟡 Medio';
        } else {
          tendencia = '🔴 Bajo';
        }
      }
    } else {
      if (promedio <= 1.0) {
        tendencia = '🟢 Controlado';
      } else if (promedio <= 2.0) {
        tendencia = '🟡 Aceptable';
      } else {
        tendencia = '🔴 Alto';
      }
    }

    return ParametroEstadistica(
      nombre: nombre,
      esPositivo: esPositivo,
      acumulado: acumulado,
      promedio: promedio,
      maximo: maximo,
      minimo: minimo,
      partidosConAccion: partidosConAccion,
      porcentajeActivo: porcentajeActivo,
      tendencia: tendencia,
    );
  }

  Map<String, double> get radarStats {
    return {
      'Pase Largo': pl.toDouble(),
      'Habilitación': hc.toDouble(),
      'Remate': ra.toDouble(),
      'Centros': ce.toDouble(),
      'Golpe Cab.': gc.toDouble(),
      'Recuperación': rb.toDouble(),
      'Pérd. Balón': pb.toDouble(),
      'Pase Incorr.': pi.toDouble(),
      'F. Cometidas': fc.toDouble(),
      'F. Recibidas': fr.toDouble(),
    };
  }
}


class MotorEstadisticas extends ChangeNotifier {
  RolUsuario rolActual = RolUsuario.entrenador;
  String? idJugadorSesion; // Si es rol jugador, id del jugador conectado

  List<PartidoFecha> partidos = [];
  List<RegistroPartido> registros = [];
  List<EventoTactico> eventosGlobales = [];

  bool conectadoAFirebase = false;
  List<Map<String, dynamic>> _docsFirestoreRaw = [];
  List<PartidoGuardadoLocal> partidosLocales = [];
  StreamSubscription<QuerySnapshot>? _subscripcionSheets;
  StreamSubscription<QuerySnapshot>? _subscripcionEventos;

  MotorEstadisticas() {
    cargarDatosDemostracion();
    _cargarPartidosLocales();
    iniciarSincronizacionFirebase();
  }

  Future<void> _cargarPartidosLocales() async {
    partidosLocales = await PartidosLocalesService.cargar();
    if (_docsFirestoreRaw.isNotEmpty || partidosLocales.isNotEmpty) {
      _reprocesarDatosCombinados();
    } else {
      notifyListeners();
    }
  }

  Future<void> guardarPartidoLocal(PartidoGuardadoLocal partido) async {
    partidosLocales = await PartidosLocalesService.guardar(partido);
    _reprocesarDatosCombinados();
  }

  Future<void> eliminarPartidoLocal(String id) async {
    partidosLocales = await PartidosLocalesService.eliminar(id);
    if (_docsFirestoreRaw.isEmpty && partidosLocales.isEmpty) {
      cargarDatosDemostracion();
      notifyListeners();
    } else {
      _reprocesarDatosCombinados();
    }
  }

  bool estaPartidoSincronizado(PartidoGuardadoLocal partido) {
    if (_docsFirestoreRaw.isEmpty) return false;
    final targetClave = '${partido.fecha}|${partido.torneo.trim().toLowerCase()}';
    for (final m in _docsFirestoreRaw) {
      final torneo = (m['torneo'] ?? 'Torneo').toString().trim().toLowerCase();
      final dt = _parsearFecha(m['fecha']);
      if (dt == null) continue;
      final fechaISO = '${dt.year.toString().padLeft(4, '0')}-'
          '${dt.month.toString().padLeft(2, '0')}-'
          '${dt.day.toString().padLeft(2, '0')}';
      if ('$fechaISO|$torneo' == targetClave) return true;
    }
    return false;
  }

  void _reprocesarDatosCombinados() {
    if (_docsFirestoreRaw.isEmpty && partidosLocales.isEmpty) return;

    final clavesFirestore = <String>{};
    for (final m in _docsFirestoreRaw) {
      final jugador = (m['jugador'] ?? m['nombre'] ?? '').toString().trim().toLowerCase();
      final torneo = (m['torneo'] ?? 'Torneo').toString().trim().toLowerCase();
      final dt = _parsearFecha(m['fecha']);
      if (jugador.isEmpty || dt == null) continue;
      final fechaISO = '${dt.year.toString().padLeft(4, '0')}-'
          '${dt.month.toString().padLeft(2, '0')}-'
          '${dt.day.toString().padLeft(2, '0')}';
      clavesFirestore.add('$fechaISO|$torneo|$jugador');
    }

    final combinados = <Map<String, dynamic>>[..._docsFirestoreRaw];
    for (final p in partidosLocales) {
      for (final filaMap in p.toFirestoreStyleMaps()) {
        final jugador = (filaMap['jugador'] ?? '').toString().trim().toLowerCase();
        final torneo = (filaMap['torneo'] ?? 'Torneo').toString().trim().toLowerCase();
        final clave = '${p.fecha}|$torneo|$jugador';
        if (!clavesFirestore.contains(clave)) {
          combinados.add(filaMap);
        }
      }
    }

    _procesarMapasDesdeFuente(combinados, hayFirestore: _docsFirestoreRaw.isNotEmpty);
  }

  void iniciarSincronizacionFirebase() {
    try {
      _subscripcionSheets = FirebaseFirestore.instance
          .collection('estadisticas_sheets')
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          final isoDocIdRe = RegExp(r'^\d{4}-\d{2}-\d{2}_');
          final hayDocsIso = snapshot.docs.any((d) => isoDocIdRe.hasMatch(d.id));
          final docsFiltrados = hayDocsIso
              ? snapshot.docs.where((d) => isoDocIdRe.hasMatch(d.id)).toList()
              : snapshot.docs;
          _docsFirestoreRaw = docsFiltrados
              .map((d) => Map<String, dynamic>.from(d.data() as Map))
              .toList();
          _reprocesarDatosCombinados();
        }
      }, onError: (_) {});

      _subscripcionEventos = FirebaseFirestore.instance
          .collectionGroup('eventos')
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          _procesarEventosDesdeFirestore(snapshot.docs);
        }
      }, onError: (_) {});
    } catch (_) {}
  }

  /// Parsea fechas en formato JavaScript/Google Sheets, ISO 8601 o DD/MM/YYYY.
  /// Ejemplo: "Fri Jun 05 2026 00:00:00 GMT-0400 (hora de Bolivia)" → DateTime(2026, 6, 5)
  static DateTime? _parsearFecha(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    final str = raw.toString().trim();
    if (str.isEmpty) return null;

    // 1. ISO directo: "2026-06-05" o similar
    final iso = DateTime.tryParse(str);
    if (iso != null) return iso;

    // 2. Formato JS: "Fri Jun 05 2026 00:00:00 GMT-0400 ..."
    final matchJs = RegExp(r'([A-Za-z]{3})\s+(\d{1,2})\s+(\d{4})').firstMatch(str);
    if (matchJs != null) {
      const meses = {
        'jan': 1, 'ene': 1, 'feb': 2, 'mar': 3,
        'apr': 4, 'abr': 4, 'may': 5, 'jun': 6,
        'jul': 7, 'aug': 8, 'ago': 8, 'sep': 9,
        'set': 9, 'oct': 10, 'nov': 11, 'dec': 12, 'dic': 12,
      };
      final mes = meses[matchJs.group(1)!.toLowerCase()];
      final dia = int.tryParse(matchJs.group(2)!);
      final anio = int.tryParse(matchJs.group(3)!);
      if (mes != null && dia != null && anio != null) {
        return DateTime(anio, mes, dia);
      }
    }

    // 3. DD/MM/YYYY o DD-MM-YYYY
    final matchDmy = RegExp(r'^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})').firstMatch(str);
    if (matchDmy != null) {
      final dia = int.tryParse(matchDmy.group(1)!);
      final mes = int.tryParse(matchDmy.group(2)!);
      final anio = int.tryParse(matchDmy.group(3)!);
      if (dia != null && mes != null && anio != null) {
        return DateTime(anio, mes, dia);
      }
    }

    return null;
  }

  static String _formatearFechaCorta(DateTime dt) {
    const meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${dt.day} ${meses[dt.month - 1]}';
  }

  static String _determinarRival(DateTime dt, String torneo) {
    final mes = dt.month;
    final dia = dt.day;
    if (mes == 5 && dia == 22) return '31 de Octubre';
    if (mes == 6 && dia == 5) return 'Litoral';
    if (mes == 6 && dia == 12) return 'Amistoso Deportivo';
    if (mes == 6 && dia == 20) return 'Hermanos Torrez';
    if (mes == 7 && dia == 1) return 'Chaco';
    if (mes == 7 && dia == 8) return 'Hiska';
    if (mes == 7 && dia == 15) return 'Fatic';
    if (mes == 7 && dia == 18) return 'Deportivo Fancesa';
    if (mes == 8 && dia == 1) return 'El Tejar';
    if (mes == 8 && dia == 9) return '16 de Julio';
    if (mes == 8 && dia == 15) return 'White Star';
    return 'Rival';
  }

  void _procesarMapasDesdeFuente(List<Map<String, dynamic>> docsFiltrados, {bool hayFirestore = true}) {
    // ── FASE 1: Agrupar filas por (fechaISO, torneo) ──────────────────────────
    // Cada combinación fecha+torneo → un partido real.
    // Usamos una clave estable: "YYYY-MM-DD|TORNEO"
    final Map<String, _GrupoPartido> grupos = {};

    for (final map in docsFiltrados) {
      final nombre = (map['jugador'] ?? map['nombre'] ?? '').toString().trim();
      if (nombre.isEmpty) continue;

      final pos = (map['pos'] ?? map['posicion'] ?? 'MED').toString().trim();
      final torneo = (map['torneo'] ?? 'Torneo').toString().trim();
      final rivalRaw = (map['rival'] ?? '').toString().trim();
      final fechaDt = _parsearFecha(map['fecha']);
      if (fechaDt == null) continue;

      final fechaISO = '${fechaDt.year.toString().padLeft(4, '0')}-'
          '${fechaDt.month.toString().padLeft(2, '0')}-'
          '${fechaDt.day.toString().padLeft(2, '0')}';
      final clavePartido = '$fechaISO|$torneo';

      final grupo = grupos.putIfAbsent(
        clavePartido,
        () => _GrupoPartido(
          fechaDt: fechaDt,
          fechaISO: fechaISO,
          torneo: torneo,
          rival: rivalRaw,
        ),
      );
      if (grupo.rival.isEmpty && rivalRaw.isNotEmpty) {
        grupo.rival = rivalRaw;
      }

      int mj = int.tryParse(map['mj']?.toString() ?? '0') ?? 0;
      final int pl = int.tryParse(map['pl']?.toString() ?? '0') ?? 0;
      final int hc = int.tryParse(map['hc']?.toString() ?? '0') ?? 0;
      final int ra = int.tryParse(map['ra']?.toString() ?? '0') ?? 0;
      final int g  = int.tryParse(map['g']?.toString()  ?? '0') ?? 0;
      final int ce = int.tryParse(map['ce']?.toString() ?? '0') ?? 0;
      final int gc = int.tryParse(map['gc']?.toString() ?? '0') ?? 0;

      final int recupZi = int.tryParse(map['recup_zi']?.toString() ?? '0') ?? 0;
      final int recupZc = int.tryParse(map['recup_zc']?.toString() ?? '0') ?? 0;
      final int recupZf = int.tryParse(map['recup_zf']?.toString() ?? '0') ?? 0;
      final int rawRb = int.tryParse(map['rb']?.toString() ?? '0') ?? 0;
      final int rb = (recupZi + recupZc + recupZf) > 0 ? (recupZi + recupZc + recupZf) : rawRb;

      final int perdZi = int.tryParse(map['perd_zi']?.toString() ?? '0') ?? 0;
      final int perdZc = int.tryParse(map['perd_zc']?.toString() ?? '0') ?? 0;
      final int perdZf = int.tryParse(map['perd_zf']?.toString() ?? '0') ?? 0;
      final int rawPb = int.tryParse(map['pb']?.toString() ?? '0') ?? 0;
      final int pb = (perdZi + perdZc + perdZf) > 0 ? (perdZi + perdZc + perdZf) : rawPb;

      final int fr = int.tryParse(map['fr']?.toString() ?? '0') ?? 0;
      final int pi = int.tryParse(map['pi']?.toString() ?? '0') ?? 0;
      final int fc = int.tryParse(map['fc']?.toString() ?? '0') ?? 0;

      if (mj <= 0) {
        final minSalida = int.tryParse(map['min_salida']?.toString() ?? '');
        final minEntrada = int.tryParse(map['min_entrada']?.toString() ?? '0') ?? 0;
        final duracionRaw = int.tryParse(map['duracion']?.toString() ?? '0') ?? 0;
        final duracion = duracionRaw > 0 ? duracionRaw : 90;
        if (minSalida != null && minSalida > 0) {
          mj = (minSalida - minEntrada).clamp(0, 150);
        } else {
          mj = (duracion - minEntrada).clamp(0, 150);
        }
      }

      final filaNueva = _FilaJugador(
        nombre: nombre,
        pos: pos,
        mj: mj, pl: pl, hc: hc, ra: ra, g: g, ce: ce,
        gc: gc, rb: rb, fr: fr, pb: pb, pi: pi, fc: fc,
        recupZi: recupZi, recupZc: recupZc, recupZf: recupZf,
        perdZi: perdZi, perdZc: perdZc, perdZf: perdZf,
      );

      final idxExistente = grupos[clavePartido]!.jugadores.indexWhere(
        (j) => j.nombre.toLowerCase() == nombre.toLowerCase(),
      );
      if (idxExistente >= 0) {
        grupos[clavePartido]!.jugadores[idxExistente] = filaNueva;
      } else {
        grupos[clavePartido]!.jugadores.add(filaNueva);
      }
    }

    if (grupos.isEmpty) return;

    // ── FASE 2: Ordenar partidos cronológicamente y generar IDs y nombres ─────
    final listaGrupos = grupos.entries.toList()
      ..sort((a, b) => a.value.fechaDt.compareTo(b.value.fechaDt));

    final Map<String, PartidoFecha> nuevosPartidos = {};
    int numFecha = 1;
    for (final entry in listaGrupos) {
      final g = entry.value;
      final clavePartido = entry.key;
      final partidoId = 'fecha_${g.fechaISO}_${g.torneo.replaceAll(' ', '_')}';
      final fechaCorta = _formatearFechaCorta(g.fechaDt);

      // Marcador real: suma de goles individuales (Registro Global no almacena goles en contra por fila)
      int golesFavor = 0;
      for (final f in g.jugadores) {
        golesFavor += f.g;
      }

      final rival = (g.rival.isNotEmpty && g.rival.toLowerCase() != 'rival')
          ? g.rival
          : _determinarRival(g.fechaDt, g.torneo);
      nuevosPartidos[clavePartido] = PartidoFecha(
        id: partidoId,
        nombre: 'Fecha $numFecha vs $rival ($fechaCorta)',
        rival: rival,
        torneo: g.torneo,
        fecha: g.fechaDt,
        golesFavor: golesFavor,
        golesContra: 0,
      );
      // Guardamos el partidoId en el grupo para la fase 3
      g.partidoId = partidoId;
      numFecha++;
    }


    // ── FASE 3: Construir RegistroPartido por jugador ─────────────────────────
    final Map<String, RegistroPartido> agrupado = {};
    int dorsalSecuencia = 1;

    for (final entry in listaGrupos) {
      final g = entry.value;
      final partidoId = g.partidoId!;

      for (final fila in g.jugadores) {
        if (!agrupado.containsKey(fila.nombre)) {
          agrupado[fila.nombre] = RegistroPartido(
            jugador: Jugador(
              id: fila.nombre,
              nombre: fila.nombre,
              posicion: fila.pos,
              dorsal: dorsalSecuencia++,
            ),
          );
        }

        final yaExisteAct = agrupado[fila.nombre]!.actuaciones.any((a) => a.partidoId == partidoId);
        if (!yaExisteAct) {
          agrupado[fila.nombre]!.actuaciones.add(ActuacionPartido(
            partidoId: partidoId,
            jugadorId: fila.nombre,
            posicion: fila.pos.trim().toUpperCase(),
            minutosJugados: fila.mj,
            pl: fila.pl, hc: fila.hc, ra: fila.ra, g: fila.g,
            ce: fila.ce, gc: fila.gc, rb: fila.rb, fr: fila.fr,
            pb: fila.pb, pi: fila.pi, fc: fila.fc,
            recupZi: fila.recupZi, recupZc: fila.recupZc, recupZf: fila.recupZf,
            perdZi: fila.perdZi, perdZc: fila.perdZc, perdZf: fila.perdZf,
          ));
        }
      }
    }

    // Las actuaciones ya están en orden cronológico porque iteramos listaGrupos
    // que está ordenada por fecha.

    if (agrupado.isNotEmpty) {
      registros = agrupado.values.toList()
        ..sort((a, b) => b.indice.compareTo(a.indice)); // Orden por rendimiento
      partidos = nuevosPartidos.values.toList(); // Ya en orden cronológico
      if (hayFirestore) {
        conectadoAFirebase = true;
      }
      if (idJugadorSesion == null || !registros.any((r) => r.jugador.id == idJugadorSesion)) {
        idJugadorSesion = registros.first.jugador.id;
      }
      notifyListeners();
    }
  }


  void _procesarEventosDesdeFirestore(List<QueryDocumentSnapshot> docs) {
    List<EventoTactico> nuevosEventos = [];
    for (var doc in docs) {
      final map = doc.data() as Map<String, dynamic>;
      nuevosEventos.add(
        EventoTactico(
          idJugador: (map['idJugador'] ?? '').toString(),
          tipoAccion: (map['tipoAccion'] ?? 'Acción').toString(),
          esPositivo: map['esPositivo'] == true,
          fase: (map['fase'] ?? 'Creación').toString(),
          x: (map['x'] as num?)?.toDouble() ?? 0.5,
          y: (map['y'] as num?)?.toDouble() ?? 0.5,
          torneo: (map['torneo'] ?? 'Torneo').toString(),
          partidoId: (map['partidoId'] ?? 'p1').toString(),
          fecha: DateTime.now(),
        ),
      );
    }
    if (nuevosEventos.isNotEmpty) {
      eventosGlobales = nuevosEventos;
      for (var reg in registros) {
        reg.accionesEnVivo.clear();
        reg.accionesEnVivo.addAll(
          nuevosEventos.where((e) => e.idJugador == reg.jugador.id || e.idJugador == reg.jugador.nombre),
        );
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscripcionSheets?.cancel();
    _subscripcionEventos?.cancel();
    super.dispose();
  }

  void cambiarRol(RolUsuario nuevoRol, {String? jugadorId}) {
    rolActual = nuevoRol;
    idJugadorSesion = jugadorId ?? (registros.isNotEmpty ? registros.first.jugador.id : null);
    notifyListeners();
  }

  RegistroPartido? get registroJugadorSesion {
    if (idJugadorSesion == null) {
      return registros.isNotEmpty ? registros.first : null;
    }
    return registros.firstWhere(
      (r) => r.jugador.id == idJugadorSesion,
      orElse: () => registros.first,
    );
  }

  // --- RENDIMIENTO COLECTIVO & CALC_INSIGHTS (HOJA 12) ---
  int get totalMinutosEquipo => registros.fold(0, (s, r) => s + r.minutosJugados);
  int get totalPositivasEquipo => registros.fold(0, (s, r) => s + r.totalPositivas);
  int get totalNegativasEquipo => registros.fold(0, (s, r) => s + r.totalNegativas);
  int get indiceNetoEquipo => totalPositivasEquipo - totalNegativasEquipo;

  double get eficienciaColectiva => (totalPositivasEquipo + totalNegativasEquipo) > 0
      ? (totalPositivasEquipo / (totalPositivasEquipo + totalNegativasEquipo)) * 100
      : 0.0;

  // Calc_Insights 1: Efectividad Ofensiva
  int get totalRematesEquipo => registros.fold(0, (s, r) => s + r.ra);
  int get totalGolesEquipo => registros.fold(0, (s, r) => s + r.g);
  double get efectividadTiroEquipo => totalRematesEquipo > 0
      ? (totalGolesEquipo / totalRematesEquipo) * 100
      : 0.0;

  // Calc_Insights 2: Balance de Posesión
  int get totalRecuperacionesEquipo => registros.fold(0, (s, r) => s + r.rb);
  int get totalPerdidasEquipo => registros.fold(0, (s, r) => s + r.pb);
  double get ratioRecuperacionesEquipo => (totalRecuperacionesEquipo + totalPerdidasEquipo) > 0
      ? (totalRecuperacionesEquipo / (totalRecuperacionesEquipo + totalPerdidasEquipo)) * 100
      : 0.0;
  double get ratioRecupPerdidaEquipo => totalPerdidasEquipo > 0
      ? totalRecuperacionesEquipo / totalPerdidasEquipo
      : 0.0;

  // Calc_Insights 3: Perfil de Juego Agrupado
  int get totalAccionesAtaque => registros.fold(0, (s, r) => s + r.pl + r.hc + r.ra + r.g + r.ce + r.gc);
  int get totalAccionesDefensa => totalRecuperacionesEquipo;
  int get totalErroresEquipo => registros.fold(0, (s, r) => s + r.pb + r.pi + r.fc);

  double get constanciaColectiva {
    if (registros.isEmpty) return 0.0;
    final sumaConstancias = registros.fold(0.0, (s, r) => s + r.tasaConstancia);
    return sumaConstancias / registros.length;
  }

  Tendencia get tendenciaColectiva {
    final jugadoresEnAlza = registros.where((r) => r.tendencia == Tendencia.enAlza).length;
    final jugadoresEnBaja = registros.where((r) => r.tendencia == Tendencia.enBaja).length;
    if (jugadoresEnAlza > jugadoresEnBaja) return Tendencia.enAlza;
    if (jugadoresEnBaja > jugadoresEnAlza) return Tendencia.enBaja;
    return Tendencia.estable;
  }

  Iterable<ActuacionPartido> _filtrarActuaciones(
    List<ActuacionPartido> actuaciones, {
    String? partidoId,
    String? torneo,
  }) {
    if (partidoId != null && partidoId != 'todos') {
      return actuaciones.where((a) => a.partidoId == partidoId);
    }
    if (torneo != null && torneo.isNotEmpty && torneo != 'Todos') {
      final idsTorneo = partidos
          .where((p) => p.torneo.toLowerCase() == torneo.toLowerCase())
          .map((p) => p.id)
          .toSet();
      return actuaciones.where((a) => idsTorneo.contains(a.partidoId));
    }
    return actuaciones;
  }

  // --- RANKING TOP 10 ---
  List<Map<String, dynamic>> obtenerTop10({String? partidoId, String? torneo}) {
    List<Map<String, dynamic>> ranking = [];
    final filtrarPorTorneo = (partidoId == null || partidoId == 'todos') &&
        torneo != null &&
        torneo.isNotEmpty &&
        torneo != 'Todos';

    for (var reg in registros) {
      if (partidoId != null && partidoId != 'todos') {
        final actuacion = reg.actuaciones.where((a) => a.partidoId == partidoId).firstOrNull;
        if (actuacion != null && actuacion.minutosJugados > 0) {
          ranking.add({
            'jugador': reg.jugador,
            'minutos': actuacion.minutosJugados,
            'indiceNeto': actuacion.indiceNeto,
            'eficiencia': actuacion.eficiencia,
            'indiceP90': actuacion.indiceP90,
            'positivas': actuacion.totalPositivas,
            'negativas': actuacion.totalNegativas,
            'goles': actuacion.g,
            'recuperaciones': actuacion.rb,
          });
        }
      } else if (filtrarPorTorneo) {
        final acts = _filtrarActuaciones(reg.actuaciones, torneo: torneo).toList();
        if (acts.isNotEmpty) {
          final regTorneo = RegistroPartido(jugador: reg.jugador, actuaciones: acts);
          if (regTorneo.minutosJugados > 0) {
            ranking.add({
              'jugador': reg.jugador,
              'minutos': regTorneo.minutosJugados,
              'indiceNeto': regTorneo.indice,
              'eficiencia': regTorneo.eficiencia,
              'indiceP90': regTorneo.indiceP90,
              'positivas': regTorneo.totalPositivas,
              'negativas': regTorneo.totalNegativas,
              'goles': regTorneo.g,
              'recuperaciones': regTorneo.rb,
            });
          }
        }
      } else {
        if (reg.minutosJugados > 0) {
          ranking.add({
            'jugador': reg.jugador,
            'minutos': reg.minutosJugados,
            'indiceNeto': reg.indice,
            'eficiencia': reg.eficiencia,
            'indiceP90': reg.indiceP90,
            'positivas': reg.totalPositivas,
            'negativas': reg.totalNegativas,
            'goles': reg.g,
            'recuperaciones': reg.rb,
          });
        }
      }
    }

    ranking.sort((a, b) {
      final compIndice = (b['indiceNeto'] as int).compareTo(a['indiceNeto'] as int);
      if (compIndice != 0) return compIndice;
      return (b['eficiencia'] as double).compareTo(a['eficiencia'] as double);
    });

    return ranking.take(10).toList();
  }

  // --- MÉTODOS PARA ANÁLISIS DE GOOGLE SHEETS & TÁCTICO ---

  int get totalRegistros => registros.fold(0, (acc, r) => acc + r.partidosJugados);
  int get cantidadJugadoresDistintos => registros.length;
  double get indicePromedioPlantel => totalRegistros > 0
      ? _round2(indiceNetoEquipo / totalRegistros)
      : 0.0;

  List<String> get torneosDisponibles {
    final setTorneos = <String>{};
    for (var p in partidos) {
      if (p.torneo.isNotEmpty) setTorneos.add(p.torneo);
    }
    return ['Todos', ...setTorneos];
  }

  List<PartidoFecha> partidosFiltrados({String? torneo}) {
    if (torneo == null || torneo.isEmpty || torneo == 'Todos') {
      return partidos;
    }
    return partidos.where((p) => p.torneo.toLowerCase() == torneo.toLowerCase()).toList();
  }

  List<String> obtenerGoleadoresPartido(String partidoId) {
    final goleadores = <String>[];
    for (var reg in registros) {
      final act = reg.actuaciones.where((a) => a.partidoId == partidoId).firstOrNull;
      if (act != null && act.g > 0) {
        goleadores.add('${reg.jugador.nombre} (${act.g})');
      }
    }
    return goleadores;
  }

  String get parametroMasActivo {
    final stats = obtenerEstadisticasGlobales();
    if (stats.isEmpty) return 'Pase Largo';
    stats.sort((a, b) => b.totalAcumulado.compareTo(a.totalAcumulado));
    return stats.first.parametro;
  }

  List<ParametroGlobal> obtenerEstadisticasGlobales() {
    final todasActuaciones = <ActuacionPartido>[];
    for (var reg in registros) {
      todasActuaciones.addAll(reg.actuaciones);
    }
    final totalRegs = todasActuaciones.length;

    ParametroGlobal calcular(String param, bool esPositivo, int Function(ActuacionPartido) selector) {
      if (totalRegs == 0) {
        return ParametroGlobal(
          parametro: param,
          esPositivo: esPositivo,
          totalAcumulado: 0,
          promPorRegistro: 0.0,
          maxEnUnPartido: 0,
          registrosConAccion: 0,
          porcentajeActivo: 0.0,
          evaluacionEquipo: 'Sin datos',
        );
      }
      final valores = todasActuaciones.map(selector).toList();
      final total = valores.fold(0, (acum, v) => acum + v);
      final prom = _round2(total / totalRegs);
      final maxVal = valores.reduce((a, b) => a > b ? a : b);
      final regsConAccion = valores.where((v) => v > 0).length;
      final pctActivo = _round1((regsConAccion / totalRegs) * 100);

      String evaluacion;
      if (prom == 0) {
        evaluacion = '—';
      } else if (esPositivo) {
        if (prom >= 3.0) {
          evaluacion = '🟢 Alto volumen';
        } else if (prom >= 1.5) {
          evaluacion = '🟡 Volumen medio';
        } else {
          evaluacion = '🔴 Bajo volumen';
        }
      } else {
        if (prom <= 1.0) {
          evaluacion = '🟢 Bien controlado';
        } else if (prom <= 2.0) {
          evaluacion = '🟡 Aceptable';
        } else {
          evaluacion = '🔴 Frecuencia alta';
        }
      }

      return ParametroGlobal(
        parametro: param,
        esPositivo: esPositivo,
        totalAcumulado: total,
        promPorRegistro: prom,
        maxEnUnPartido: maxVal,
        registrosConAccion: regsConAccion,
        porcentajeActivo: pctActivo,
        evaluacionEquipo: evaluacion,
      );
    }

    return [
      calcular('Pase Largo', true, (a) => a.pl),
      calcular('Habilitación Correcta', true, (a) => a.hc),
      calcular('Remate al Arco', true, (a) => a.ra),
      calcular('Goles', true, (a) => a.g),
      calcular('Centros', true, (a) => a.ce),
      calcular('Golpeo de Cabeza', true, (a) => a.gc),
      calcular('Recuperación de Balón', true, (a) => a.rb),
      calcular('Pérdida de Balón', false, (a) => a.pb),
      calcular('Pase Incorrecto', false, (a) => a.pi),
      calcular('Faltas Cometidas', false, (a) => a.fc),
      calcular('Faltas Recibidas', true, (a) => a.fr),
    ];
  }

  List<MetricasDefensivasLinea> metricasDefensivasPorLinea({String? partidoId, String? torneo}) {
    const lineasConfig = [
      {'linea': 'Portero', 'pos': 'POR'},
      {'linea': 'Defensa', 'pos': 'DEF'},
      {'linea': 'Mediocampo', 'pos': 'MED'},
      {'linea': 'Delantera', 'pos': 'DEL'},
    ];

    List<MetricasDefensivasLinea> resultado = [];

    for (var cfg in lineasConfig) {
      final pos = cfg['pos']!;
      final posNorm = _normalizarPosicionLinea(pos);
      final linea = cfg['linea']!;
      final jugLine = <RegistroPartido>[];

      int recup = 0;
      int perd = 0;
      int passInc = 0;
      int faltas = 0;

      for (var r in registros) {
        final acts = _filtrarActuaciones(
          r.actuaciones,
          partidoId: partidoId,
          torneo: torneo,
        ).where((a) {
          final aPos = _normalizarPosicionLinea(
            a.posicion.isNotEmpty ? a.posicion : r.jugador.posicion,
          );
          return aPos == posNorm;
        }).toList();

        if (acts.isNotEmpty) {
          jugLine.add(RegistroPartido(jugador: r.jugador, actuaciones: acts));
          for (var a in acts) {
            recup += a.rb;
            perd += a.pb;
            passInc += a.pi;
            faltas += a.fc;
          }
        }
      }

      final balance = recup - perd;
      final ratio = perd > 0 ? (recup / perd) : 0.0;

      resultado.add(MetricasDefensivasLinea(
        linea: linea,
        posicionCodigo: pos,
        jugadoresCantidad: jugLine.length,
        recuperaciones: recup,
        perdidasBalon: perd,
        pasesIncorrectos: passInc,
        faltasCometidas: faltas,
        balanceDefensivo: balance,
        ratioRecupPerd: ratio,
        jugadores: jugLine,
      ));
    }

    return resultado;
  }

  List<MetricasOfensivasLinea> metricasOfensivasPorLinea({String? partidoId, String? torneo}) {
    const lineasConfig = [
      {'linea': 'Portero', 'pos': 'POR'},
      {'linea': 'Defensa', 'pos': 'DEF'},
      {'linea': 'Mediocampo', 'pos': 'MED'},
      {'linea': 'Delantera', 'pos': 'DEL'},
    ];

    List<MetricasOfensivasLinea> resultado = [];

    for (var cfg in lineasConfig) {
      final pos = cfg['pos']!;
      final posNorm = _normalizarPosicionLinea(pos);
      final linea = cfg['linea']!;
      final jugLine = <RegistroPartido>[];

      int pl = 0;
      int hc = 0;
      int ce = 0;
      int ra = 0;
      int g = 0;

      for (var r in registros) {
        final acts = _filtrarActuaciones(
          r.actuaciones,
          partidoId: partidoId,
          torneo: torneo,
        ).where((a) {
          final aPos = _normalizarPosicionLinea(
            a.posicion.isNotEmpty ? a.posicion : r.jugador.posicion,
          );
          return aPos == posNorm;
        }).toList();

        if (acts.isNotEmpty) {
          jugLine.add(RegistroPartido(jugador: r.jugador, actuaciones: acts));
          for (var a in acts) {
            pl += a.pl;
            hc += a.hc;
            ce += a.ce;
            ra += a.ra;
            g += a.g;
          }
        }
      }

      final conversion = ra > 0 ? (g / ra) * 100 : 0.0;

      resultado.add(MetricasOfensivasLinea(
        linea: linea,
        posicionCodigo: pos,
        jugadoresCantidad: jugLine.length,
        pasesLargos: pl,
        habilitaciones: hc,
        centros: ce,
        remates: ra,
        goles: g,
        conversionRatio: conversion,
        jugadores: jugLine,
      ));
    }

    return resultado;
  }

  List<MetricasZonaTactica> metricasPorZona({String? partidoId, String? torneo}) {
    int recupZI = 0, recupZC = 0, recupZF = 0;
    int perdZI = 0, perdZC = 0, perdZF = 0;

    for (var r in registros) {
      final acts = _filtrarActuaciones(
        r.actuaciones,
        partidoId: partidoId,
        torneo: torneo,
      );

      for (var a in acts) {
        recupZI += a.recupZi;
        recupZC += a.recupZc;
        recupZF += a.recupZf;
        perdZI += a.perdZi;
        perdZC += a.perdZc;
        perdZF += a.perdZf;
      }
    }

    if ((recupZI + recupZC + recupZF) == 0 && (perdZI + perdZC + perdZF) == 0) {
      final def = metricasDefensivasPorLinea(partidoId: partidoId, torneo: torneo);
      recupZI = def[0].recuperaciones + def[1].recuperaciones;
      perdZI = def[0].perdidasBalon + def[1].perdidasBalon;
      recupZC = def[2].recuperaciones;
      perdZC = def[2].perdidasBalon;
      recupZF = def[3].recuperaciones;
      perdZF = def[3].perdidasBalon;
    }

    final int recupTotal = recupZI + recupZC + recupZF;

    // Diagnósticos exactos de Google Sheets:
    final ratioZI = perdZI > 0 ? (recupZI / perdZI) : (recupZI > 0 ? recupZI.toDouble() : 0.0);
    String diagZI;
    if (recupZI == 0 && perdZI == 0) {
      diagZI = 'Sin datos';
    } else if (perdZI == 0) {
      diagZI = '🟢 Salida Impecable';
    } else if (ratioZI >= 2.0) {
      diagZI = '🟢 Salida Muy Segura';
    } else if (ratioZI >= 1.0) {
      diagZI = '🟡 Salida Sólida';
    } else {
      diagZI = '🔴 Riesgo en Salida';
    }

    final ratioZC = perdZC > 0 ? (recupZC / perdZC) : (recupZC > 0 ? recupZC.toDouble() : 0.0);
    String diagZC;
    if (recupZC == 0 && perdZC == 0) {
      diagZC = 'Sin datos';
    } else if (perdZC == 0) {
      diagZC = '🟢 Control Absoluto';
    } else if (ratioZC >= 1.5) {
      diagZC = '🟢 Dominio Central';
    } else if (ratioZC >= 1.0) {
      diagZC = '🟡 Medio Equilibrado';
    } else {
      diagZC = '🔴 Pérdidas en Progresión';
    }

    final ratioZF = perdZF > 0 ? (recupZF / perdZF) : (recupZF > 0 ? recupZF.toDouble() : 0.0);
    String diagZF;
    if (recupZF == 0 && perdZF == 0) {
      diagZF = 'Sin datos';
    } else if (recupZF >= 5) {
      diagZF = '🟢 Presión Alta Asfixiante';
    } else if (recupZF >= 2) {
      diagZF = '🟡 Presión Alta Positiva';
    } else {
      diagZF = '🔴 Sin Recuperación Alta';
    }

    return [
      MetricasZonaTactica(
        zona: 'Zona Inicial (ZI)',
        codigo: 'ZI',
        recuperaciones: recupZI,
        perdidas: perdZI,
        balanceZonal: recupZI - perdZI,
        ratioRecPerd: ratioZI,
        porcentajeRecuperaciones: recupTotal > 0 ? (recupZI / recupTotal) * 100 : 0.0,
        diagnosticoTactico: diagZI,
      ),
      MetricasZonaTactica(
        zona: 'Zona de Creación (ZC)',
        codigo: 'ZC',
        recuperaciones: recupZC,
        perdidas: perdZC,
        balanceZonal: recupZC - perdZC,
        ratioRecPerd: ratioZC,
        porcentajeRecuperaciones: recupTotal > 0 ? (recupZC / recupTotal) * 100 : 0.0,
        diagnosticoTactico: diagZC,
      ),
      MetricasZonaTactica(
        zona: 'Zona de Finalización (ZF)',
        codigo: 'ZF',
        recuperaciones: recupZF,
        perdidas: perdZF,
        balanceZonal: recupZF - perdZF,
        ratioRecPerd: ratioZF,
        porcentajeRecuperaciones: recupTotal > 0 ? (recupZF / recupTotal) * 100 : 0.0,
        diagnosticoTactico: diagZF,
      ),
    ];
  }

  /// Filas resumen exactas de Google Sheets 🧠 Análisis Táctico (R27 y R28):
  /// TOTAL EQUIPO y PRESIÓN ALTA / SALIDA.
  List<MetricasZonaTactica> resumenZonasTacticas(List<MetricasZonaTactica> zonas) {
    final zi = zonas.where((z) => z.codigo == 'ZI').firstOrNull;
    final zf = zonas.where((z) => z.codigo == 'ZF').firstOrNull;

    final int recupTotal = zonas.fold(0, (s, z) => s + z.recuperaciones);
    final int perdTotal = zonas.fold(0, (s, z) => s + z.perdidas);
    final double ratioTotal = perdTotal > 0 ? recupTotal / perdTotal : 0.0;
    final String diagTotal;
    if (recupTotal == 0 && perdTotal == 0) {
      diagTotal = 'Sin datos';
    } else if (ratioTotal >= 1.5) {
      diagTotal = '🟢 Dominio Táctico Alto';
    } else if (ratioTotal >= 1.0) {
      diagTotal = '🟡 Balance Positivo';
    } else {
      diagTotal = '🔴 Balance Favorable al Rival';
    }

    final int recupPres = zf?.recuperaciones ?? 0;
    final int perdSalida = zi?.perdidas ?? 0;
    final double ratioPres = perdSalida > 0
        ? recupPres / perdSalida
        : (recupPres > 0 ? recupPres.toDouble() : 0.0);
    final String diagPres;
    if (recupPres == 0 && perdSalida == 0) {
      diagPres = 'Sin datos';
    } else if (ratioPres >= 1.5) {
      diagPres = '🟢 Presión Dominante';
    } else if (ratioPres >= 1.0) {
      diagPres = '🟡 Estructura Sólida';
    } else {
      diagPres = '🔴 Vulnerable en Salida';
    }

    return [
      MetricasZonaTactica(
        zona: 'TOTAL EQUIPO',
        codigo: 'TOTAL',
        recuperaciones: recupTotal,
        perdidas: perdTotal,
        balanceZonal: recupTotal - perdTotal,
        ratioRecPerd: ratioTotal,
        porcentajeRecuperaciones: recupTotal > 0 ? 100.0 : 0.0,
        diagnosticoTactico: diagTotal,
      ),
      MetricasZonaTactica(
        zona: 'PRESIÓN ALTA / SALIDA',
        codigo: 'PRESION',
        recuperaciones: recupPres,
        perdidas: perdSalida,
        balanceZonal: recupPres - perdSalida,
        ratioRecPerd: ratioPres,
        porcentajeRecuperaciones: recupTotal > 0 ? (recupPres / recupTotal) * 100 : 0.0,
        diagnosticoTactico: diagPres,
      ),
    ];
  }


  // --- DATOS DE DEMOSTRACIÓN (ROBUSTOS & PROFESIONALES) ---
  void cargarDatosDemostracion() {
    partidos = generarPartidosDemostracion();
    final listaJugadores = generarPlantelDemostracion();
    registros = generarRegistrosDemostracion(listaJugadores);

    // Por defecto seleccionar CHURA o MAICOL GIL
    final chura = registros.where((r) => r.jugador.nombre.toUpperCase() == 'CHURA').firstOrNull;
    idJugadorSesion = chura?.jugador.id ?? listaJugadores.first.id;

    eventosGlobales = [
      EventoTactico(idJugador: 'j_chura', tipoAccion: 'Recuperación', esPositivo: true, fase: 'Creación', x: 0.50, y: 0.52, torneo: 'Torneo Apertura', partidoId: 'p10', fecha: DateTime.now()),
      EventoTactico(idJugador: 'j_mg', tipoAccion: 'Remate', esPositivo: true, fase: 'Finalización', x: 0.85, y: 0.48, torneo: 'Torneo Apertura', partidoId: 'p10', fecha: DateTime.now()),
      EventoTactico(idJugador: 'j_mg', tipoAccion: 'Gol', esPositivo: true, fase: 'Finalización', x: 0.92, y: 0.50, torneo: 'Torneo Apertura', partidoId: 'p10', fecha: DateTime.now()),
      EventoTactico(idJugador: 'j_chura', tipoAccion: 'Pase Clave', esPositivo: true, fase: 'Finalización', x: 0.72, y: 0.50, torneo: 'Torneo Apertura', partidoId: 'p10', fecha: DateTime.now()),
      EventoTactico(idJugador: 'j_def1', tipoAccion: 'Recuperación', esPositivo: true, fase: 'Iniciación', x: 0.20, y: 0.20, torneo: 'Torneo Apertura', partidoId: 'p10', fecha: DateTime.now()),
    ];

    for (var reg in registros) {
      reg.accionesEnVivo.clear();
      reg.accionesEnVivo.addAll(
        eventosGlobales.where((e) => e.idJugador == reg.jugador.id || e.idJugador == reg.jugador.nombre),
      );
    }

    notifyListeners();
  }
}


// ── Clases auxiliares privadas para la agrupación de partidos ─────────────────

/// Representa un partido real agrupado por fecha+torneo durante el parseo de Firestore.
class _GrupoPartido {
  final DateTime fechaDt;
  final String fechaISO;
  final String torneo;
  String rival;
  String? partidoId; // Se asigna en la Fase 2
  final List<_FilaJugador> jugadores = [];

  _GrupoPartido({
    required this.fechaDt,
    required this.fechaISO,
    required this.torneo,
    this.rival = '',
  });
}

/// Representa una fila individual de jugador desde Firestore/Google Sheets.
class _FilaJugador {
  final String nombre;
  final String pos;
  final int mj, pl, hc, ra, g, ce, gc, rb, fr, pb, pi, fc;
  final int recupZi, recupZc, recupZf, perdZi, perdZc, perdZf;

  _FilaJugador({
    required this.nombre,
    required this.pos,
    required this.mj,
    required this.pl,
    required this.hc,
    required this.ra,
    required this.g,
    required this.ce,
    required this.gc,
    required this.rb,
    required this.fr,
    required this.pb,
    required this.pi,
    required this.fc,
    this.recupZi = 0,
    this.recupZc = 0,
    this.recupZf = 0,
    this.perdZi = 0,
    this.perdZc = 0,
    this.perdZf = 0,
  });
}

// ── Modelos de datos para análisis táctico y estadísticas globales ────────────

class ParametroEstadistica {
  final String nombre;
  final bool esPositivo;
  final int acumulado;
  final double promedio;
  final int maximo;
  final int minimo;
  final int partidosConAccion;
  final double porcentajeActivo;
  final String tendencia;

  ParametroEstadistica({
    required this.nombre,
    required this.esPositivo,
    required this.acumulado,
    required this.promedio,
    required this.maximo,
    required this.minimo,
    required this.partidosConAccion,
    required this.porcentajeActivo,
    required this.tendencia,
  });
}

class ParametroGlobal {
  final String parametro;
  final bool esPositivo;
  final int totalAcumulado;
  final double promPorRegistro;
  final int maxEnUnPartido;
  final int registrosConAccion;
  final double porcentajeActivo;
  final String evaluacionEquipo;

  ParametroGlobal({
    required this.parametro,
    required this.esPositivo,
    required this.totalAcumulado,
    required this.promPorRegistro,
    required this.maxEnUnPartido,
    required this.registrosConAccion,
    required this.porcentajeActivo,
    required this.evaluacionEquipo,
  });
}

class MetricasDefensivasLinea {
  final String linea;
  final String posicionCodigo;
  final int jugadoresCantidad;
  final int recuperaciones;
  final int perdidasBalon;
  final int pasesIncorrectos;
  final int faltasCometidas;
  final int balanceDefensivo;
  final double ratioRecupPerd;
  final List<RegistroPartido> jugadores;

  MetricasDefensivasLinea({
    required this.linea,
    required this.posicionCodigo,
    required this.jugadoresCantidad,
    required this.recuperaciones,
    required this.perdidasBalon,
    required this.pasesIncorrectos,
    required this.faltasCometidas,
    required this.balanceDefensivo,
    required this.ratioRecupPerd,
    required this.jugadores,
  });
}

class MetricasOfensivasLinea {
  final String linea;
  final String posicionCodigo;
  final int jugadoresCantidad;
  final int pasesLargos;
  final int habilitaciones;
  final int centros;
  final int remates;
  final int goles;
  final double conversionRatio;
  final List<RegistroPartido> jugadores;

  MetricasOfensivasLinea({
    required this.linea,
    required this.posicionCodigo,
    required this.jugadoresCantidad,
    required this.pasesLargos,
    required this.habilitaciones,
    required this.centros,
    required this.remates,
    required this.goles,
    required this.conversionRatio,
    required this.jugadores,
  });
}

class MetricasZonaTactica {
  final String zona;
  final String codigo;
  final int recuperaciones;
  final int perdidas;
  final int balanceZonal;
  final double ratioRecPerd;
  final double porcentajeRecuperaciones;
  final String diagnosticoTactico;

  MetricasZonaTactica({
    required this.zona,
    required this.codigo,
    required this.recuperaciones,
    required this.perdidas,
    required this.balanceZonal,
    required this.ratioRecPerd,
    required this.porcentajeRecuperaciones,
    required this.diagnosticoTactico,
  });
}

