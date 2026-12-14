import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'partidos_locales_service.dart';
import 'voz_parser_local.dart';

class ResultadoEscaneoHoja {
  final String fecha;
  final String rival;
  final String torneo;
  final int duracion;
  final int golesFavor;
  final int golesContra;
  final String notasLectura;
  final List<FilaScoutingPartido> jugadores;

  const ResultadoEscaneoHoja({
    required this.fecha,
    required this.rival,
    required this.torneo,
    required this.duracion,
    required this.golesFavor,
    required this.golesContra,
    required this.notasLectura,
    required this.jugadores,
  });
}

class GeminiScoutingService {
  static const String _modelId = 'gemini-2.5-flash';

  static Uri _endpoint(String apiKey) => Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$_modelId:generateContent?key=${Uri.encodeQueryComponent(apiKey.trim())}',
      );

  static String _normalizeDateISO(dynamic raw) {
    final s = (raw ?? '').toString().trim();
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return s;
    final dmy = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})$').firstMatch(s);
    if (dmy != null) {
      final day = dmy.group(1)!.padLeft(2, '0');
      final month = dmy.group(2)!.padLeft(2, '0');
      final yRaw = dmy.group(3)!;
      final year = yRaw.length == 2 ? '20$yRaw' : yRaw;
      return '$year-$month-$day';
    }
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static int _clampInt(dynamic value, int min, int max, [int fallback = 0]) {
    final n = value is num ? value.round() : int.tryParse(value?.toString() ?? '');
    if (n == null) return fallback;
    if (n < min) return min;
    if (n > max) return max;
    return n;
  }

  /// MODO FOTO: Escanea la hoja impresa "📋 Scouting Partido" con sistema de cuadraditos de 5 líneas (truco).
  static Future<ResultadoEscaneoHoja> escanearHoja({
    required String apiKey,
    String proxyBaseUrl = '',
    required Uint8List imageBytes,
    required String mimeType,
    required List<Map<String, String>> plantel,
  }) async {
    final proxy = proxyBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (proxy.isEmpty && apiKey.trim().isEmpty) {
      throw Exception(
        'Configura tu GEMINI_API_KEY (--dart-define o botón 🔑) o una URL de backend proxy para escanear fotos.',
      );
    }

    Map<String, dynamic> parsed;
    if (proxy.isNotEmpty) {
      final resp = await http.post(
        Uri.parse('$proxy/api/scouting/escanear-hoja'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'imageBase64': base64Encode(imageBytes),
          'mimeType': mimeType == 'image/jpg' ? 'image/jpeg' : mimeType,
          'jugadoresPlantel': plantel,
        }),
      );
      if (resp.statusCode != 200) {
        throw Exception('Error Proxy (HTTP ${resp.statusCode}): ${_extraerError(resp.body)}');
      }
      parsed = jsonDecode(resp.body) as Map<String, dynamic>;
    } else {
      final rosterContext = plantel.isNotEmpty
          ? 'Plantel oficial del club MC Emprender (usa estos nombres exactos y posiciones si la letra a mano se parece): ${plantel.map((p) => '${p['nombre']} (${p['pos']})').join(', ')}.'
          : 'Club: MC Emprender.';

      final prompt = '''Eres un analista de fútbol experto en digitalizar la hoja impresa "📋 Scouting Partido" del club MC Emprender.
Analiza la foto de la hoja de papel con anotaciones manuales.

CÓMO ANOTA EL ENTRENADOR EN CADA CASILLA (MUY IMPORTANTE — SISTEMA DE CUADRADITOS DE 5 LÍNEAS / FÓSFOROS):
El entrenador anota las jugadas dibujando palitos/rayitas formando CUADRADITOS DE 5 LÍNEAS (notación sudamericana / truco):
- 1 línea (| o —) = 1
- 2 líneas formando una "L" o esquina (|_ o ⌜ o ||) = 2
- 3 líneas formando una "U" o "C" abierta (|_| o ⊓ o |||) = 3
- 4 líneas formando un CUADRADO CERRADO SIN DIAGONAL (□) = 4  ¡ATENCIÓN: un cuadrado vacío dibujado a mano vale 4, NO es un cero ni un 5!
- 5 líneas formando un CUADRADO CERRADO CON UNA LÍNEA DIAGONAL ADENTRO (⧄ o ⧅) = 5  (también puede usar 4 palitos verticales + 1 diagonal tachada 卌 = 5).
- Múltiples grupos en la misma casilla SE SUMAN (ej. 5 + 1 = 6, 5 + 4 = 9, 5 + 5 = 10).
- Si en alguna casilla hay un número arábigo escrito directamente (ej. "3", "7"), léelo como ese número.
- Si una casilla está completamente en blanco o tiene solo un guion "—" centrado sin marcas, vale 0.

INSTRUCCIONES CRÍTICAS:
1. Lee la cabecera: Torneo, Rival, Fecha (YYYY-MM-DD), Duración en minutos (por defecto 90), Goles a favor y Goles en contra.
2. Lee CADA FILA de jugador que tenga nombre escrito o marcas (titulares y suplentes). Omite filas vacías.
3. Cuenta casilla por casilla las 15 columnas: pl, hc, ra, g, ce, gc, recup_zi, recup_zc, recup_zf, perd_zi, perd_zc, perd_zf, pi, fc, fr.
4. Minutos: titular sin salida -> min_entrada=0, min_salida=duracion; titular que sale min X -> min_entrada=0, min_salida=X; suplente que entra min X -> min_entrada=X, min_salida=duracion.
5. $rosterContext
6. Devuelve EXCLUSIVAMENTE JSON válido con esta estructura exacta (sin texto adicional ni markdown):
{
  "fecha": "YYYY-MM-DD",
  "rival": "NOMBRE RIVAL",
  "torneo": "TORNEO",
  "duracion": 90,
  "golesFavor": 0,
  "golesContra": 0,
  "notasLectura": "Breve nota si alguna casilla estuvo dudosa",
  "jugadores": [
    {
      "dorsal": 1, "nombre": "NOMBRE", "pos": "MED",
      "min_entrada": 0, "min_salida": 90,
      "pl": 0, "hc": 0, "ra": 0, "g": 0, "ce": 0, "gc": 0,
      "recup_zi": 0, "recup_zc": 0, "recup_zf": 0,
      "perd_zi": 0, "perd_zc": 0, "perd_zf": 0,
      "pi": 0, "fc": 0, "fr": 0
    }
  ]
}''';

      final body = {
        'contents': [
          {
            'role': 'user',
            'parts': [
              {
                'inlineData': {
                  'mimeType': mimeType == 'image/jpg' ? 'image/jpeg' : mimeType,
                  'data': base64Encode(imageBytes),
                },
              },
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'temperature': 0.1,
        },
      };

      final resp = await http.post(
        _endpoint(apiKey),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (resp.statusCode != 200) {
        throw Exception('Error Gemini (HTTP ${resp.statusCode}): ${_extraerError(resp.body)}');
      }

      final jsonText = _extraerTextoRespuesta(resp.body);
      parsed = jsonDecode(jsonText) as Map<String, dynamic>;
    }
    final duracion = _clampInt(parsed['duracion'], 20, 130, 90);
    final rawJugadores = (parsed['jugadores'] as List<dynamic>? ?? []);

    final posPorNombre = <String, String>{};
    for (final p in plantel) {
      final nom = (p['nombre'] ?? '').trim().toUpperCase();
      if (nom.isNotEmpty) posPorNombre[nom] = normalizePosicion(p['pos'] ?? 'MED');
    }

    final jugadores = <FilaScoutingPartido>[];
    for (int idx = 0; idx < rawJugadores.length && idx < 30; idx++) {
      final item = rawJugadores[idx];
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final nombre = (m['nombre'] ?? '').toString().trim().toUpperCase();
      if (nombre.isEmpty) continue;

      final minEntrada = _clampInt(m['min_entrada'], 0, duracion, 0);
      final rawSalida = m.containsKey('min_salida') ? _clampInt(m['min_salida'], 0, duracion, duracion) : duracion;
      final minSalida = rawSalida > minEntrada ? rawSalida : duracion;
      final esTitular = minEntrada == 0;

      jugadores.add(
        FilaScoutingPartido(
          id: 'scan_${DateTime.now().microsecondsSinceEpoch}_$idx',
          dorsal: _clampInt(m['dorsal'], 0, 99, idx + 1),
          nombre: nombre,
          pos: posPorNombre[nombre] ?? normalizePosicion((m['pos'] ?? 'MED').toString()),
          titular: esTitular,
          enCancha: minSalida >= duracion,
          minEntrada: minEntrada,
          minSalida: minSalida,
          pl: _clampInt(m['pl'], 0, 99),
          hc: _clampInt(m['hc'], 0, 99),
          ra: _clampInt(m['ra'], 0, 99),
          g: _clampInt(m['g'], 0, 30),
          ce: _clampInt(m['ce'], 0, 99),
          gc: _clampInt(m['gc'], 0, 99),
          recupZi: _clampInt(m['recup_zi'], 0, 99),
          recupZc: _clampInt(m['recup_zc'], 0, 99),
          recupZf: _clampInt(m['recup_zf'], 0, 99),
          perdZi: _clampInt(m['perd_zi'], 0, 99),
          perdZc: _clampInt(m['perd_zc'], 0, 99),
          perdZf: _clampInt(m['perd_zf'], 0, 99),
          pi: _clampInt(m['pi'], 0, 99),
          fc: _clampInt(m['fc'], 0, 99),
          fr: _clampInt(m['fr'], 0, 99),
        ),
      );
    }

    return ResultadoEscaneoHoja(
      fecha: _normalizeDateISO(parsed['fecha']),
      rival: (parsed['rival'] ?? 'Rival').toString().trim().isEmpty
          ? 'Rival'
          : parsed['rival'].toString().trim().toUpperCase(),
      torneo: (parsed['torneo'] ?? 'Torneo').toString().trim().isEmpty
          ? 'Torneo'
          : parsed['torneo'].toString().trim().toUpperCase(),
      duracion: duracion,
      golesFavor: _clampInt(parsed['golesFavor'], 0, 30, jugadores.fold(0, (s, j) => s + j.g)),
      golesContra: _clampInt(parsed['golesContra'], 0, 30, 0),
      notasLectura: (parsed['notasLectura'] ?? '').toString().trim(),
      jugadores: jugadores,
    );
  }

  /// MODO VOZ IA: Respaldo con Gemini (directo o vía proxy) para frases naturales o múltiples jugadas.
  static Future<List<AccionVozInterpretada>> interpretarVoz({
    required String apiKey,
    String proxyBaseUrl = '',
    required String texto,
    required int minutoActual,
    required List<FilaScoutingPartido> filas,
  }) async {
    final proxy = proxyBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (proxy.isEmpty && apiKey.trim().isEmpty) return [];

    Map<String, dynamic> parsed;
    if (proxy.isNotEmpty) {
      final resp = await http.post(
        Uri.parse('$proxy/api/scouting/interpretar-voz'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'texto': texto,
          'minutoActual': minutoActual,
          'titulares': filas
              .where((f) => f.enCancha)
              .map((j) => {'dorsal': j.dorsal, 'nombre': j.nombre, 'pos': j.pos})
              .toList(),
          'suplentes': filas
              .where((f) => !f.enCancha)
              .map((j) => {'dorsal': j.dorsal, 'nombre': j.nombre, 'pos': j.pos})
              .toList(),
        }),
      );
      if (resp.statusCode != 200) {
        throw Exception('Error Proxy Voz (HTTP ${resp.statusCode}): ${_extraerError(resp.body)}');
      }
      parsed = jsonDecode(resp.body) as Map<String, dynamic>;
    } else {
      final titulares = filas.where((f) => f.enCancha).map((j) => '#${j.dorsal} ${j.nombre} (${j.pos})').join(', ');
      final suplentes = filas.where((f) => !f.enCancha).map((j) => '#${j.dorsal} ${j.nombre} (${j.pos})').join(', ');

      final prompt = '''Eres asistente de scouting en tiempo real de MC Emprender.
Convierte esta frase dictada en acciones JSON.
MINUTO ACTUAL: $minutoActual'
TITULARES EN CANCHA: ${titulares.isEmpty ? 'Sin lista' : titulares}
SUPLENTES EN BANCA: ${suplentes.isEmpty ? 'Sin lista' : suplentes}

Campos válidos (tipo="accion"): pl, hc, ra, g, ce, gc, recup_zi, recup_zc, recup_zf, perd_zi, perd_zc, perd_zf, pi, fc, fr.
Para sustituciones usa tipo="cambio" con "sale", "entra" y "minuto".
Devuelve SOLO JSON: {"acciones":[{"tipo":"accion","jugador":"NOMBRE","campo":"pl","cantidad":1,"minuto":$minutoActual,"resumen":"NOMBRE · Pase Largo (+1)"}]}
FRASE DICTADA: "$texto"''';

      final resp = await http.post(
        _endpoint(apiKey),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt},
              ],
            },
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
            'temperature': 0.1,
          },
        }),
      );

      if (resp.statusCode != 200) {
        throw Exception('Error Gemini Voz (HTTP ${resp.statusCode}): ${_extraerError(resp.body)}');
      }

      final jsonText = _extraerTextoRespuesta(resp.body);
      parsed = jsonDecode(jsonText) as Map<String, dynamic>;
    }
    final raw = (parsed['acciones'] as List<dynamic>? ?? []);
    final out = <AccionVozInterpretada>[];

    for (final item in raw.take(10)) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      if (m['tipo'] == 'cambio') {
        final sale = (m['sale'] ?? '').toString().trim();
        final entra = (m['entra'] ?? '').toString().trim();
        if (sale.isEmpty || entra.isEmpty) continue;
        final min = _clampInt(m['minuto'], 0, 130, minutoActual);
        out.add(AccionVozInterpretada.cambio(
          sale: sale,
          entra: entra,
          minuto: min,
          resumen: (m['resumen'] ?? "Cambio min $min': sale $sale, entra $entra").toString(),
        ));
      } else {
        final jug = (m['jugador'] ?? '').toString().trim();
        final campo = CampoStatScouting.fromKey((m['campo'] ?? '').toString());
        if (jug.isEmpty || campo == null) continue;
        final cant = _clampInt(m['cantidad'], 1, 10, 1);
        final min = _clampInt(m['minuto'], 0, 130, minutoActual);
        out.add(AccionVozInterpretada.accion(
          jugador: jug,
          campo: campo,
          cantidad: cant,
          minuto: min,
          resumen: (m['resumen'] ?? '$jug · ${campo.nombre} (+$cant)').toString(),
        ));
      }
    }

    return out;
  }

  static String _extraerTextoRespuesta(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini no devolvió respuesta.');
    }
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      throw Exception('Gemini devolvió contenido vacío.');
    }
    var text = (parts.first['text'] ?? '').toString().trim();
    text = text.replaceAll(RegExp(r'^```json\s*|\s*```$'), '').trim();
    return text;
  }

  static String _extraerError(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final err = decoded['error'] as Map<String, dynamic>?;
      return (err?['message'] ?? body).toString();
    } catch (_) {
      return body.length > 180 ? body.substring(0, 180) : body;
    }
  }
}
