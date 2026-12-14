import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../models/estadisticas.dart';
import '../services/gemini_scouting_service.dart';
import '../services/partidos_locales_service.dart';
import '../services/voz_parser_local.dart';
import '../widgets/app_feedback.dart';

class PantallaRegistrarPartido extends StatefulWidget {
  final MotorEstadisticas motor;

  const PantallaRegistrarPartido({super.key, required this.motor});

  @override
  State<PantallaRegistrarPartido> createState() => _PantallaRegistrarPartidoState();
}

class _LogEvento {
  final String textoOriginal;
  final String fuente; // 'rapido' | 'ia' | 'manual'
  final List<AccionVozInterpretada> acciones;
  final List<FilaScoutingPartido> snapshotPrevio;
  final String hora;

  _LogEvento({
    required this.textoOriginal,
    required this.fuente,
    required this.acciones,
    required this.snapshotPrevio,
    required this.hora,
  });
}

class _PantallaRegistrarPartidoState extends State<PantallaRegistrarPartido>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  String? _editandoId;
  final _fechaCtrl = TextEditingController();
  final _rivalCtrl = TextEditingController();
  final _torneoCtrl = TextEditingController(text: 'VUELTA PRIMERA A');
  final _duracionCtrl = TextEditingController(text: '90');
  final _golesContraCtrl = TextEditingController(text: '0');
  final _comandoCtrl = TextEditingController();

  List<FilaScoutingPartido> _filas = [];
  final List<_LogEvento> _historial = [];

  // Cronómetro y tiempos del partido
  Timer? _timer;
  bool _corriendo = false;
  int _segundos = 0;
  String _fase = '1T'; // '1T', 'ET', '2T', 'FIN'
  int _adicion1T = 0;
  int _adicion2T = 0;

  // Voz (speech_to_text — modo manos libres continuo)
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _micDisponible = false;
  bool _escuchando = false;
  bool _manosLibresActivo = false;
  bool _procesandoVozIA = false;
  String _textoParcialVoz = '';
  String? _localeId;

  // Foto de hoja (image_picker + Gemini)
  final ImagePicker _picker = ImagePicker();
  Uint8List? _fotoBytes;
  String _fotoMime = 'image/jpeg';
  bool _escaneandoFoto = false;
  String? _notasLecturaIA;
  String _geminiApiKey = '';
  String _proxyUrl = '';

  bool get _iaConfigurada => _geminiApiKey.isNotEmpty || _proxyUrl.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    final now = DateTime.now();
    _fechaCtrl.text =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (widget.motor.torneosDisponibles.length > 1) {
      _torneoCtrl.text = widget.motor.torneosDisponibles.last;
    }
    _cargarPlantelInicial();
    _inicializarVozYClave();
  }

  Future<void> _inicializarVozYClave() async {
    final key = await PartidosLocalesService.cargarGeminiApiKey();
    final proxy = await PartidosLocalesService.cargarProxyUrl();
    bool disponible = false;
    String? mejorLocale;
    try {
      disponible = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') {
            final pendiente = _textoParcialVoz.trim();
            setState(() {
              _escuchando = false;
              _textoParcialVoz = '';
            });
            if (pendiente.isNotEmpty) {
              _procesarFrase(pendiente);
            }
            if (_manosLibresActivo) {
              Future.delayed(const Duration(milliseconds: 350), () {
                if (mounted && _manosLibresActivo && !_escuchando) {
                  _iniciarEscuchaContinua();
                }
              });
            }
          }
        },
        onError: (err) {
          if (!mounted) return;
          final msg = err.errorMsg.toLowerCase();
          final permisoDenegado = msg.contains('not-allowed') ||
              msg.contains('permission') ||
              msg.contains('service-not-allowed') ||
              msg.contains('audio-capture');
          setState(() {
            _escuchando = false;
            if (permisoDenegado) _manosLibresActivo = false;
          });
          if (permisoDenegado) {
            AppFeedback.mostrarError(
              context,
              titulo: 'Permiso de micrófono requerido',
              mensaje: 'Habilita el micrófono en tu navegador/dispositivo para usar el dictado por voz.',
            );
            return;
          }
          if (_manosLibresActivo) {
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted && _manosLibresActivo && !_escuchando) {
                _iniciarEscuchaContinua();
              }
            });
          }
        },
      );
      if (disponible) {
        final locales = await _speech.locales();
        const preferidos = ['es_BO', 'es-BO', 'es_419', 'es-419', 'es_ES', 'es-ES', 'es_MX', 'es-MX'];
        for (final p in preferidos) {
          final match = locales.where((l) => l.localeId.toLowerCase() == p.toLowerCase()).firstOrNull;
          if (match != null) {
            mejorLocale = match.localeId;
            break;
          }
        }
        mejorLocale ??= locales
            .where((l) => l.localeId.toLowerCase().startsWith('es'))
            .map((l) => l.localeId)
            .firstOrNull;
      }
    } catch (_) {
      disponible = false;
    }
    if (mounted) {
      setState(() {
        _geminiApiKey = key;
        _proxyUrl = proxy;
        _micDisponible = disponible;
        _localeId = mejorLocale;
      });
    }
  }

  void _cargarPlantelInicial() {
    final regs = widget.motor.registros;
    final dur = int.tryParse(_duracionCtrl.text) ?? 90;
    _filas = [
      for (int i = 0; i < regs.length; i++)
        FilaScoutingPartido.vacia(
          nombre: regs[i].jugador.nombre,
          pos: regs[i].jugador.posicion,
          dorsal: regs[i].jugador.dorsal > 0 ? regs[i].jugador.dorsal : (i + 1),
          titular: i < 11,
          duracion: dur,
        ),
    ];
  }

  int get _minutoActual => (_segundos ~/ 60).clamp(0, 130);
  int get _duracion => (int.tryParse(_duracionCtrl.text) ?? 90).clamp(20, 130);
  int get _golesFavor => _filas.fold(0, (s, f) => s + f.g);

  String _formatoReloj() {
    final m = (_segundos ~/ 60).toString().padLeft(2, '0');
    final s = (_segundos % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _toggleCronometro() {
    if (_corriendo) {
      _timer?.cancel();
      setState(() => _corriendo = false);
    } else {
      setState(() => _corriendo = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _segundos++);
      });
    }
  }

  void _reiniciarCronometro() {
    _timer?.cancel();
    setState(() {
      _corriendo = false;
      _segundos = 0;
      _fase = '1T';
      _adicion1T = 0;
      _adicion2T = 0;
      _duracionCtrl.text = '90';
      _filas = _filas
          .map((f) => f.enCancha ? f.copyWith(minSalida: 90) : f)
          .toList();
    });
  }

  void _actualizarDuracionConAdicion() {
    final total = (90 + _adicion1T + _adicion2T).clamp(20, 130);
    _duracionCtrl.text = '$total';
    _filas = _filas
        .map((f) => f.enCancha ? f.copyWith(minSalida: total) : f)
        .toList();
  }

  void _finalizarPrimerTiempo() {
    _timer?.cancel();
    final min = _minutoActual;
    final adicion = min > 45 ? (min - 45) : 0;
    setState(() {
      _corriendo = false;
      _fase = 'ET';
      _adicion1T = adicion;
      _actualizarDuracionConAdicion();
    });
    AppFeedback.mostrarInfo(
      context,
      titulo: 'Fin del 1er Tiempo',
      mensaje: adicion > 0
          ? "Adición 1T: +$adicion' · Duración total ajustada a $_duracion'."
          : "1er Tiempo cerrado en $min'.",
    );
  }

  void _iniciarSegundoTiempo() {
    _timer?.cancel();
    setState(() {
      _fase = '2T';
      _segundos = 45 * 60;
      _corriendo = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _segundos++);
    });
    AppFeedback.mostrarInfo(
      context,
      titulo: 'Inicio del 2do Tiempo',
      mensaje: "Cronómetro iniciado en 45:00.",
    );
  }

  void _finalizarSegundoTiempo() {
    _timer?.cancel();
    final min = _minutoActual;
    final adicion = min > 90 ? (min - 90) : 0;
    setState(() {
      _corriendo = false;
      _fase = 'FIN';
      _adicion2T = adicion;
      _actualizarDuracionConAdicion();
    });
    AppFeedback.mostrarExito(
      context,
      titulo: 'Partido Finalizado',
      mensaje: "Duración total: $_duracion' (Adición 1T: +$_adicion1T' · 2T: +$_adicion2T').",
    );
  }

  String _etiquetaMinutoConAdicion() {
    final min = _minutoActual;
    if (_fase == '1T' && min > 45) return "45+${min - 45}' (1T)";
    if (_fase == '2T' && min > 90) return "90+${min - 90}' (2T)";
    return "Min $min' ($_fase)";
  }

  void _ajustarMinuto(int deltaMin) {
    setState(() {
      final nuevo = _segundos + (deltaMin * 60);
      _segundos = nuevo < 0 ? 0 : nuevo;
    });
  }

  Future<void> _iniciarEscuchaContinua() async {
    if (!_micDisponible || !_manosLibresActivo || !mounted || _speech.isListening) return;
    setState(() {
      _escuchando = true;
      _textoParcialVoz = '';
    });

    await _speech.listen(
      localeId: _localeId,
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        listenMode: stt.ListenMode.dictation,
      ),
      onResult: (result) {
        if (!mounted) return;
        setState(() => _textoParcialVoz = result.recognizedWords);
        if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
          final frase = result.recognizedWords.trim();
          setState(() => _textoParcialVoz = '');
          _procesarFrase(frase);
        }
      },
    );
  }

  Future<void> _toggleMicrofono() async {
    if (!_micDisponible) {
      AppFeedback.mostrarError(
        context,
        titulo: 'Micrófono no disponible',
        mensaje: 'Tu navegador/dispositivo no permitió reconocimiento de voz directo. Puedes usar el micrófono del teclado en el campo de comando.',
      );
      return;
    }
    if (_manosLibresActivo) {
      setState(() {
        _manosLibresActivo = false;
        _escuchando = false;
        _textoParcialVoz = '';
      });
      await _speech.stop();
      return;
    }

    setState(() => _manosLibresActivo = true);
    await _iniciarEscuchaContinua();
  }

  Future<void> _procesarFrase(String texto) async {
    final limpio = texto.trim();
    if (limpio.isEmpty) return;

    // 1. Parser local ultrarrápido (0 ms)
    final locales = parsearVozRapidoLocal(limpio, _filas, _minutoActual);
    if (locales.isNotEmpty) {
      _aplicarAcciones(locales, limpio, fuente: 'rapido');
      return;
    }

    // 2. Respaldo opcional con Gemini IA (directo o proxy) si está configurado
    if (_iaConfigurada) {
      setState(() => _procesandoVozIA = true);
      try {
        final iaAcciones = await GeminiScoutingService.interpretarVoz(
          apiKey: _geminiApiKey,
          proxyBaseUrl: _proxyUrl,
          texto: limpio,
          minutoActual: _minutoActual,
          filas: _filas,
        );
        if (!mounted) return;
        if (iaAcciones.isNotEmpty) {
          _aplicarAcciones(iaAcciones, limpio, fuente: 'ia');
          return;
        }
      } catch (e) {
        if (!mounted) return;
        AppFeedback.mostrarError(context, titulo: 'Error Voz IA', mensaje: e.toString());
        return;
      } finally {
        if (mounted) setState(() => _procesandoVozIA = false);
      }
    }

    if (!mounted) return;
    AppFeedback.mostrarError(
      context,
      titulo: 'Comando no reconocido',
      mensaje: 'Prueba decir o escribir: "4 pase largo", "Chura recupera medio", "10 gol" o "sale 9 entra 14".',
    );
  }

  void _aplicarAcciones(
    List<AccionVozInterpretada> acciones,
    String textoOriginal, {
    required String fuente,
  }) {
    final snapshot = List<FilaScoutingPartido>.from(_filas);
    final nuevas = List<FilaScoutingPartido>.from(_filas);

    for (final acc in acciones) {
      if (acc.esCambio && acc.sale != null && acc.entra != null) {
        final idxSale = nuevas.indexWhere((f) => f.nombre.toUpperCase() == acc.sale!.toUpperCase());
        final idxEntra = nuevas.indexWhere((f) => f.nombre.toUpperCase() == acc.entra!.toUpperCase());
        if (idxSale >= 0 && idxEntra >= 0) {
          nuevas[idxSale] = nuevas[idxSale].copyWith(enCancha: false, minSalida: acc.minuto);
          nuevas[idxEntra] = nuevas[idxEntra].copyWith(
            enCancha: true,
            minEntrada: acc.minuto,
            minSalida: _duracion,
          );
        }
      } else if (!acc.esCambio && acc.jugador != null && acc.campo != null) {
        final idx = nuevas.indexWhere((f) => f.nombre.toUpperCase() == acc.jugador!.toUpperCase());
        if (idx >= 0) {
          nuevas[idx] = nuevas[idx].withStatDelta(acc.campo!, acc.cantidad);
        }
      }
    }

    HapticFeedback.mediumImpact();

    final now = DateTime.now();
    final hora =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    setState(() {
      _filas = nuevas;
      _historial.insert(
        0,
        _LogEvento(
          textoOriginal: textoOriginal,
          fuente: fuente,
          acciones: acciones,
          snapshotPrevio: snapshot,
          hora: hora,
        ),
      );
    });

    AppFeedback.mostrarExito(
      context,
      titulo: fuente == 'ia' ? 'Registrado (IA)' : 'Registrado',
      mensaje: acciones.map((a) => a.resumen).join(' • '),
    );
  }

  void _deshacerUltimo() {
    if (_historial.isEmpty) return;
    final ultimo = _historial.first;
    HapticFeedback.lightImpact();
    setState(() {
      _filas = ultimo.snapshotPrevio;
      _historial.removeAt(0);
    });
    AppFeedback.mostrarInfo(context, titulo: 'Deshecho', mensaje: 'Se revirtió: ${ultimo.textoOriginal}');
  }

  void _incrementarRapido(FilaScoutingPartido fila, CampoStatScouting campo, [int delta = 1]) {
    final acc = AccionVozInterpretada.accion(
      jugador: fila.nombre,
      campo: campo,
      cantidad: delta,
      minuto: _minutoActual,
      resumen: '#${fila.dorsal} ${fila.nombre} · ${campo.corto} (${delta > 0 ? '+$delta' : '$delta'})',
    );
    _aplicarAcciones([acc], acc.resumen, fuente: 'manual');
  }

  Future<void> _seleccionarFoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 2400,
        imageQuality: 90,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final ext = picked.name.toLowerCase();
      final mime = ext.endsWith('.png')
          ? 'image/png'
          : (ext.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
      setState(() {
        _fotoBytes = bytes;
        _fotoMime = mime;
        _notasLecturaIA = null;
      });
    } catch (e) {
      if (!mounted) return;
      AppFeedback.mostrarError(context, titulo: 'Error al cargar foto', mensaje: e.toString());
    }
  }

  Future<void> _escanearFotoConGemini() async {
    if (_fotoBytes == null) return;
    if (!_iaConfigurada) {
      await _mostrarDialogoConfigGemini();
      if (!_iaConfigurada) return;
    }

    setState(() {
      _escaneandoFoto = true;
      _notasLecturaIA = null;
    });

    try {
      final plantel = widget.motor.registros
          .map((r) => {'nombre': r.jugador.nombre, 'pos': r.jugador.posicion})
          .toList();

      final res = await GeminiScoutingService.escanearHoja(
        apiKey: _geminiApiKey,
        proxyBaseUrl: _proxyUrl,
        imageBytes: _fotoBytes!,
        mimeType: _fotoMime,
        plantel: plantel,
      );

      if (!mounted) return;
      setState(() {
        _fechaCtrl.text = res.fecha;
        _rivalCtrl.text = res.rival;
        _torneoCtrl.text = res.torneo;
        _duracionCtrl.text = '${res.duracion}';
        _golesContraCtrl.text = '${res.golesContra}';
        _notasLecturaIA = res.notasLectura;
        if (res.jugadores.isNotEmpty) {
          _filas = res.jugadores;
        }
      });

      AppFeedback.mostrarExito(
        context,
        titulo: 'Hoja digitalizada (${res.jugadores.length} jugadores)',
        mensaje: 'Revisa los números en "Tabla Completa" y presiona Guardar.',
      );
      _tabCtrl.animateTo(2);
    } catch (e) {
      if (!mounted) return;
      AppFeedback.mostrarError(context, titulo: 'Error escaneando hoja', mensaje: e.toString());
    } finally {
      if (mounted) setState(() => _escaneandoFoto = false);
    }
  }

  Future<void> _mostrarDialogoConfigGemini() async {
    final keyCtrl = TextEditingController(text: _geminiApiKey);
    final proxyCtrl = TextEditingController(text: _proxyUrl);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131823),
        title: const Text('Configuración IA (Gemini / Proxy)', style: TextStyle(color: Colors.white, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Puedes usar GEMINI_API_KEY (o compilar con --dart-define=GEMINI_API_KEY=...) o una URL de backend proxy. Se guarda solo en tu dispositivo.',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: keyCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'GEMINI_API_KEY',
                hintText: 'AIza...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: proxyCtrl,
              decoration: const InputDecoration(
                labelText: 'URL Backend Proxy (opcional)',
                hintText: 'https://tu-servidor.run.app',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFB800), foregroundColor: Colors.black),
            onPressed: () async {
              final k = keyCtrl.text.trim();
              final p = proxyCtrl.text.trim();
              await PartidosLocalesService.guardarGeminiApiKey(k);
              await PartidosLocalesService.guardarProxyUrl(p);
              final kEff = await PartidosLocalesService.cargarGeminiApiKey();
              final pEff = await PartidosLocalesService.cargarProxyUrl();
              if (mounted) {
                setState(() {
                  _geminiApiKey = kEff;
                  _proxyUrl = pEff;
                });
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoCambio() {
    final enCancha = _filas.where((f) => f.enCancha).toList();
    final enBanca = _filas.where((f) => !f.enCancha).toList();
    if (enCancha.isEmpty || enBanca.isEmpty) {
      AppFeedback.mostrarError(
        context,
        titulo: 'Sin cambio disponible',
        mensaje: 'Necesitas al menos un jugador en cancha y uno en banca.',
      );
      return;
    }

    FilaScoutingPartido saleSel = enCancha.first;
    FilaScoutingPartido entraSel = enBanca.first;
    final minCtrl = TextEditingController(text: '${_minutoActual > 0 ? _minutoActual : 46}');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: const Color(0xFF131823),
          title: const Text('Registrar Cambio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<FilaScoutingPartido>(
                initialValue: saleSel,
                dropdownColor: const Color(0xFF1A1F2E),
                decoration: const InputDecoration(labelText: 'Sale (en cancha)'),
                items: enCancha
                    .map((f) => DropdownMenuItem(value: f, child: Text('#${f.dorsal} ${f.nombre}')))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModal(() => saleSel = v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<FilaScoutingPartido>(
                initialValue: entraSel,
                dropdownColor: const Color(0xFF1A1F2E),
                decoration: const InputDecoration(labelText: 'Entra (banca)'),
                items: enBanca
                    .map((f) => DropdownMenuItem(value: f, child: Text('#${f.dorsal} ${f.nombre}')))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModal(() => entraSel = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: minCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Minuto del cambio'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
              onPressed: () {
                final min = (int.tryParse(minCtrl.text) ?? _minutoActual).clamp(0, _duracion);
                Navigator.pop(ctx);
                _aplicarAcciones([
                  AccionVozInterpretada.cambio(
                    sale: saleSel.nombre,
                    entra: entraSel.nombre,
                    minuto: min,
                    resumen: "Cambio min $min': sale ${saleSel.nombre}, entra ${entraSel.nombre}",
                  ),
                ], 'Cambio manual', fuente: 'manual');
              },
              child: const Text('Aplicar Cambio', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDialogoAgregarJugador() {
    final nomCtrl = TextEditingController();
    final dorCtrl = TextEditingController(text: '${_filas.length + 1}');
    String posSel = 'MED';
    bool esTitular = _filas.where((f) => f.enCancha).length < 11;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: const Color(0xFF131823),
          title: const Text('Agregar Jugador al Partido', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Nombre del jugador'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: dorCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Dorsal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: posSel,
                      dropdownColor: const Color(0xFF1A1F2E),
                      decoration: const InputDecoration(labelText: 'Posición'),
                      items: const ['ARQ', 'DEF', 'MED', 'DEL']
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModal(() => posSel = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Inicia en cancha (Titular)', style: TextStyle(fontSize: 13)),
                value: esTitular,
                onChanged: (v) => setModal(() => esTitular = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                final nombre = nomCtrl.text.trim().toUpperCase();
                if (nombre.isEmpty) return;
                final dorsal = int.tryParse(dorCtrl.text) ?? (_filas.length + 1);
                setState(() {
                  _filas.add(
                    FilaScoutingPartido.vacia(
                      nombre: nombre,
                      pos: posSel,
                      dorsal: dorsal,
                      titular: esTitular,
                      duracion: _duracion,
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  PartidoGuardadoLocal _construirPartidoActual() {
    final now = DateTime.now();
    final hoy =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return PartidoGuardadoLocal(
      id: _editandoId ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
      fecha: _fechaCtrl.text.trim().isEmpty ? hoy : _fechaCtrl.text.trim(),
      rival: _rivalCtrl.text.trim().isEmpty ? 'Rival' : _rivalCtrl.text.trim().toUpperCase(),
      torneo: _torneoCtrl.text.trim().isEmpty ? 'Torneo' : _torneoCtrl.text.trim().toUpperCase(),
      duracion: _duracion,
      golesFavor: _golesFavor,
      golesContra: int.tryParse(_golesContraCtrl.text) ?? 0,
      origen: _fotoBytes != null ? 'foto' : (_historial.isNotEmpty ? 'voz' : 'manual'),
      creadoEn: DateTime.now().toIso8601String(),
      filas: List<FilaScoutingPartido>.from(_filas),
    );
  }

  Future<void> _guardarPartido() async {
    final partido = _construirPartidoActual();
    await widget.motor.guardarPartidoLocal(partido);
    setState(() => _editandoId = partido.id);

    final res = await PartidosLocalesService.enviarPartidoAGoogleSheets(partido);
    if (!mounted) return;

    if (res.ok) {
      AppFeedback.mostrarExito(
        context,
        titulo: 'Guardado y enviado a Google Sheets',
        mensaje: 'vs ${partido.rival} (${res.agregados} filas) guardado en tu Google Sheets y sincronizado.',
      );
    } else {
      AppFeedback.mostrarInfo(
        context,
        titulo: 'Guardado localmente',
        mensaje: 'vs ${partido.rival} guardado en el dispositivo. No se pudo enviar a Sheets (${res.error}); puedes copiarlo desde "Guardados".',
      );
    }
  }

  Future<void> _copiarTSV(PartidoGuardadoLocal partido, {bool soloDatosBU = false}) async {
    final tsv = PartidosLocalesService.generarTSVRegistroGlobal(partido, soloDatosBU: soloDatosBU);
    if (tsv.isEmpty) {
      AppFeedback.mostrarError(
        context,
        titulo: 'Sin filas activas',
        mensaje: 'Asegúrate de tener jugadores con minutos o acciones registradas.',
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: tsv));
    if (!mounted) return;
    AppFeedback.mostrarExito(
      context,
      titulo: soloDatosBU ? 'Copiado (Columnas B..U)' : 'Copiado para Google Sheets (A..AC)',
      mensaje: 'Abre "📋 Registro Global" en Google Sheets y pega con Ctrl+V.',
    );
  }

  Future<void> _compartirCSV(PartidoGuardadoLocal partido) async {
    final csv = PartidosLocalesService.generarCSVRegistroGlobal(partido);
    await SharePlus.instance.share(
      ShareParams(
        text: csv,
        subject: 'MC-Tactics ${partido.fecha} vs ${partido.rival} (CSV)',
      ),
    );
  }

  void _cargarParaEditar(PartidoGuardadoLocal p) {
    setState(() {
      _editandoId = p.id;
      _fechaCtrl.text = p.fecha;
      _rivalCtrl.text = p.rival;
      _torneoCtrl.text = p.torneo;
      _duracionCtrl.text = '${p.duracion}';
      _golesContraCtrl.text = '${p.golesContra}';
      _filas = List<FilaScoutingPartido>.from(p.filas);
      _historial.clear();
    });
    _tabCtrl.animateTo(2);
    AppFeedback.mostrarInfo(context, titulo: 'Editando partido', mensaje: 'vs ${p.rival} (${p.fecha})');
  }

  void _nuevoPartidoLimpio() {
    setState(() {
      _editandoId = null;
      _rivalCtrl.clear();
      _golesContraCtrl.text = '0';
      _fotoBytes = null;
      _notasLecturaIA = null;
      _historial.clear();
      _cargarPlantelInicial();
    });
    _reiniciarCronometro();
    AppFeedback.mostrarInfo(context, titulo: 'Planilla reiniciada', mensaje: 'Lista para registrar un nuevo partido.');
  }

  @override
  void dispose() {
    _manosLibresActivo = false;
    _timer?.cancel();
    _speech.stop();
    _tabCtrl.dispose();
    _fechaCtrl.dispose();
    _rivalCtrl.dispose();
    _torneoCtrl.dispose();
    _duracionCtrl.dispose();
    _golesContraCtrl.dispose();
    _comandoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guardados = widget.motor.partidosLocales;

    return Column(
      children: [
        Container(
          color: const Color(0xFF0F131C),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.assignment_add, color: Color(0xFFFFB800), size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'REGISTRAR PARTIDO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Configurar Gemini API Key o Proxy (Foto / Voz IA)',
                    icon: Icon(
                      Icons.key,
                      size: 18,
                      color: _iaConfigurada ? const Color(0xFF00E676) : Colors.white54,
                    ),
                    onPressed: _mostrarDialogoConfigGemini,
                  ),
                  TextButton.icon(
                    onPressed: _nuevoPartidoLimpio,
                    icon: const Icon(Icons.refresh, size: 16, color: Colors.white70),
                    label: const Text('Nuevo', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ),
                  const SizedBox(width: 4),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E676),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    icon: const Icon(Icons.save, size: 16),
                    label: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    onPressed: _guardarPartido,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TabBar(
                controller: _tabCtrl,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: const Color(0xFFFFB800),
                labelColor: const Color(0xFFFFB800),
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                tabs: [
                  const Tab(icon: Icon(Icons.mic, size: 16), text: 'Voz en Cancha'),
                  const Tab(icon: Icon(Icons.camera_alt, size: 16), text: 'Foto Hoja (IA)'),
                  const Tab(icon: Icon(Icons.table_chart, size: 16), text: 'Tabla Completa'),
                  Tab(icon: const Icon(Icons.folder_copy, size: 16), text: 'Guardados (${guardados.length})'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _buildTabVozEnCancha(),
              _buildTabFotoHoja(),
              _buildTabTablaCompleta(),
              _buildTabGuardados(guardados),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDatosPartidoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131823),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DATOS DEL PARTIDO',
            style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 140,
                child: TextField(
                  controller: _fechaCtrl,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Fecha (YYYY-MM-DD)',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _rivalCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Rival',
                    hintText: 'Ej. CHACO',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 180,
                child: TextField(
                  controller: _torneoCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Torneo',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(
                width: 85,
                child: TextField(
                  controller: _duracionCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Min',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F131C),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white12),
                ),
                child: Text(
                  'Goles Favor: $_golesFavor',
                  style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              SizedBox(
                width: 95,
                child: TextField(
                  controller: _golesContraCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'G. Contra',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabVozEnCancha() {
    final enCancha = _filas.where((f) => f.enCancha).toList();
    final enBanca = _filas.where((f) => !f.enCancha).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDatosPartidoCard(),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF131823),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_outlined, color: Color(0xFFFFB800), size: 22),
                            const SizedBox(width: 8),
                            Text(
                              "${_formatoReloj()}  ·  ${_etiquetaMinutoConAdicion()}",
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _corriendo ? Colors.orange.shade800 : const Color(0xFF00E676),
                                foregroundColor: _corriendo ? Colors.white : Colors.black,
                              ),
                              icon: Icon(_corriendo ? Icons.pause : Icons.play_arrow, size: 18),
                              label: Text(_corriendo ? 'Pausar' : 'Iniciar'),
                              onPressed: _toggleCronometro,
                            ),
                            OutlinedButton(onPressed: () => _ajustarMinuto(1), child: const Text('+1 min')),
                            OutlinedButton(onPressed: _reiniciarCronometro, child: const Text('00:00')),
                            if (_fase == '1T')
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.amber.shade800,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.flag_outlined, size: 17),
                                label: const Text('Fin 1T'),
                                onPressed: _finalizarPrimerTiempo,
                              ),
                            if (_fase == 'ET')
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.lightBlueAccent,
                                  foregroundColor: Colors.black,
                                ),
                                icon: const Icon(Icons.play_circle_outline, size: 17),
                                label: const Text('Inicio 2T'),
                                onPressed: _iniciarSegundoTiempo,
                              ),
                            if (_fase == '2T')
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD32F2F),
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.sports_score, size: 17),
                                label: const Text('Fin 2T'),
                                onPressed: _finalizarSegundoTiempo,
                              ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1F2A3E),
                                foregroundColor: const Color(0xFF00E5FF),
                              ),
                              icon: const Icon(Icons.swap_horiz, size: 18),
                              label: const Text('Cambio'),
                              onPressed: _mostrarDialogoCambio,
                            ),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.person_add_alt, size: 16),
                              label: const Text('+ Jugador'),
                              onPressed: _mostrarDialogoAgregarJugador,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _manosLibresActivo ? const Color(0xFFD32F2F) : const Color(0xFFFFB800),
                            foregroundColor: _manosLibresActivo ? Colors.white : Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                          ),
                          icon: Icon(_manosLibresActivo ? Icons.mic_off : Icons.mic, size: 18),
                          label: Text(
                            _manosLibresActivo ? 'Detener Voz' : 'Manos Libres',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: _toggleMicrofono,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _comandoCtrl,
                            onSubmitted: (v) {
                              _procesarFrase(v);
                              _comandoCtrl.clear();
                            },
                            decoration: InputDecoration(
                              hintText: _textoParcialVoz.isNotEmpty
                                  ? _textoParcialVoz
                                  : 'Ej: "4 pase largo", "Chura recupera medio", "10 gol", "sale 9 entra 14"',
                              hintStyle: TextStyle(
                                color: _textoParcialVoz.isNotEmpty ? const Color(0xFFFFB800) : Colors.white38,
                                fontSize: 12,
                              ),
                              filled: true,
                              fillColor: const Color(0xFF090C12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                          ),
                          onPressed: _procesandoVozIA
                              ? null
                              : () {
                                  final v = _comandoCtrl.text;
                                  _comandoCtrl.clear();
                                  _procesarFrase(v);
                                },
                          child: _procesandoVozIA
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.send, size: 16),
                        ),
                        if (_historial.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'Deshacer última acción',
                            icon: const Icon(Icons.undo, color: Color(0xFFFFB800)),
                            onPressed: _deshacerUltimo,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text(
                'EN CANCHA (${enCancha.length}) — toca una acción para +1 (mantén presionado para -1)',
                style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ...enCancha.map(_cardJugadorEnCancha),

              if (enBanca.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'SUPLENTES EN BANCA (${enBanca.length}) — toca para ingresar',
                  style: const TextStyle(color: Colors.white60, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: enBanca.map((f) {
                    return ActionChip(
                      backgroundColor: const Color(0xFF131823),
                      side: const BorderSide(color: Colors.white12),
                      label: Text(
                        '#${f.dorsal} ${f.nombre} (${f.pos})',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      onPressed: () {
                        final idx = _filas.indexWhere((x) => x.id == f.id);
                        if (idx >= 0) {
                          setState(() {
                            _filas[idx] = f.copyWith(
                              enCancha: true,
                              titular: _minutoActual == 0,
                              minEntrada: _minutoActual,
                              minSalida: _duracion,
                            );
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
              ],

              if (_historial.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text(
                  'ÚLTIMAS JUGADAS REGISTRADAS',
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 6),
                ..._historial.take(10).map((h) => Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131823),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          Text(h.hora, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              h.acciones.map((a) => a.resumen).join(' • '),
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabFotoHoja() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF131823),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.document_scanner, color: Color(0xFFFFB800), size: 22),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'ESCANEAR HOJA IMPRESA "📋 Scouting Partido"',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        TextButton.icon(
                          icon: Icon(
                            Icons.key,
                            size: 16,
                            color: _iaConfigurada ? const Color(0xFF00E676) : const Color(0xFFFFB800),
                          ),
                          label: Text(
                            _iaConfigurada ? 'IA configurada' : 'Configurar clave / proxy IA',
                            style: TextStyle(
                              fontSize: 11,
                              color: _iaConfigurada ? const Color(0xFF00E676) : const Color(0xFFFFB800),
                            ),
                          ),
                          onPressed: _mostrarDialogoConfigGemini,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Entrenado para contar tus cuadraditos de 5 líneas (sistema truco: 1 línea=1, L=2, U=3, □=4, ⧄=5) y números manuscritos en las 15 columnas.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (!kIsWeb)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD32F2F),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: const Text('Tomar Foto'),
                            onPressed: _escaneandoFoto ? null : () => _seleccionarFoto(ImageSource.camera),
                          ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1F2A3E),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.photo_library, size: 18),
                          label: const Text('Subir Foto desde Galería / PC'),
                          onPressed: _escaneandoFoto ? null : () => _seleccionarFoto(ImageSource.gallery),
                        ),
                        if (_fotoBytes != null)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFB800),
                              foregroundColor: Colors.black,
                            ),
                            icon: _escaneandoFoto
                                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                : const Icon(Icons.auto_awesome, size: 18),
                            label: Text(
                              _escaneandoFoto ? 'Analizando hoja...' : 'Digitalizar con Gemini IA',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onPressed: _escaneandoFoto ? null : _escanearFotoConGemini,
                          ),
                      ],
                    ),
                    if (_notasLecturaIA != null && _notasLecturaIA!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A1F0E),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFFB800)),
                        ),
                        child: Text(
                          'Notas de lectura IA: $_notasLecturaIA',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (_fotoBytes != null) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_fotoBytes!, fit: BoxFit.contain),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardJugadorEnCancha(FilaScoutingPartido f) {
    final tot = f.calcularTotales(_duracion);
    final recCampo = f.pos == 'ARQ' || f.pos == 'DEF'
        ? CampoStatScouting.recupZi
        : (f.pos == 'DEL' ? CampoStatScouting.recupZf : CampoStatScouting.recupZc);
    final perdCampo = f.pos == 'ARQ' || f.pos == 'DEF'
        ? CampoStatScouting.perdZi
        : (f.pos == 'DEL' ? CampoStatScouting.perdZf : CampoStatScouting.perdZc);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF131823),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: const Color(0xFFFFB800),
                child: Text(
                  '#${f.dorsal}',
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 10),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${f.nombre} (${f.pos})',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Text(
                '+${tot.totalPos} / -${tot.totalNeg}  |  Índ: ${tot.indice >= 0 ? '+' : ''}${tot.indice}',
                style: TextStyle(
                  color: tot.indice >= 0 ? const Color(0xFF00E676) : const Color(0xFFFF3D57),
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Mover a banca',
                icon: const Icon(Icons.arrow_downward, size: 16, color: Colors.white38),
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  final idx = _filas.indexWhere((x) => x.id == f.id);
                  if (idx >= 0) {
                    setState(() {
                      _filas[idx] = f.copyWith(enCancha: false, minSalida: _minutoActual > 0 ? _minutoActual : 0);
                    });
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _quickBtn(f, CampoStatScouting.pl, const Color(0xFF00E676)),
              _quickBtn(f, CampoStatScouting.hc, const Color(0xFF00E676)),
              _quickBtn(f, CampoStatScouting.ra, const Color(0xFF00E676)),
              _quickBtn(f, CampoStatScouting.g, const Color(0xFFFFB800)),
              _quickBtn(f, CampoStatScouting.ce, const Color(0xFF00E676)),
              _quickBtn(f, CampoStatScouting.gc, const Color(0xFF00E676)),
              _quickBtn(f, recCampo, const Color(0xFF00E5FF)),
              _quickBtn(f, perdCampo, const Color(0xFFFF3D57)),
              _quickBtn(f, CampoStatScouting.pi, const Color(0xFFFF3D57)),
              _quickBtn(f, CampoStatScouting.fc, const Color(0xFFFF3D57)),
              _quickBtn(f, CampoStatScouting.fr, Colors.white70),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickBtn(FilaScoutingPartido f, CampoStatScouting campo, Color color) {
    final val = f.getStat(campo);
    return InkWell(
      borderRadius: BorderRadius.circular(7),
      onTap: () => _incrementarRapido(f, campo, 1),
      onLongPress: val > 0 ? () => _incrementarRapido(f, campo, -1) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: val > 0 ? color.withValues(alpha: 0.18) : const Color(0xFF0F131C),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: val > 0 ? color : Colors.white12),
        ),
        child: Text(
          '${campo.corto}${val > 0 ? ' ($val)' : ''}',
          style: TextStyle(
            color: val > 0 ? color : Colors.white70,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildTabTablaCompleta() {
    final partidoActual = _construirPartidoActual();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copiar para Sheets (A..AC)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                onPressed: () => _copiarTSV(partidoActual, soloDatosBU: false),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.copy_all, size: 16),
                label: const Text('Copiar Datos (B..U)', style: TextStyle(fontSize: 12)),
                onPressed: () => _copiarTSV(partidoActual, soloDatosBU: true),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.share, size: 16),
                label: const Text('Compartir CSV', style: TextStyle(fontSize: 12)),
                onPressed: () => _compartirCSV(partidoActual),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Toca cualquier celda numérica para +1 (mantén presionado para -1).',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFF161922)),
              dataRowColor: WidgetStateProperty.all(const Color(0xFF10131C)),
              columnSpacing: 14,
              horizontalMargin: 10,
              columns: [
                const DataColumn(label: Text('#', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('JUGADOR', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('POS', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('MJ', style: TextStyle(fontWeight: FontWeight.bold))),
                ...CampoStatScouting.values.map(
                  (c) => DataColumn(
                    label: Text(
                      c.corto,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: c.positivo ? const Color(0xFF00E676) : const Color(0xFFFF3D57),
                      ),
                    ),
                  ),
                ),
                const DataColumn(label: Text('+', style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('-', style: TextStyle(color: Color(0xFFFF3D57), fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('ÍND', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
              ],
              rows: _filas.map((f) {
                final tot = f.calcularTotales(_duracion);
                return DataRow(
                  cells: [
                    DataCell(Text('${f.dorsal}')),
                    DataCell(Text(f.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    DataCell(Text(f.pos, style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11))),
                    DataCell(Text('${tot.mj}')),
                    ...CampoStatScouting.values.map((c) {
                      final val = f.getStat(c);
                      return DataCell(
                        InkWell(
                          onTap: () => _incrementarRapido(f, c, 1),
                          onLongPress: val > 0 ? () => _incrementarRapido(f, c, -1) : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: val > 0 ? Colors.white10 : Colors.transparent,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              '$val',
                              style: TextStyle(
                                color: val > 0 ? Colors.white : Colors.white38,
                                fontWeight: val > 0 ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    DataCell(Text('${tot.totalPos}', style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold))),
                    DataCell(Text('${tot.totalNeg}', style: const TextStyle(color: Color(0xFFFF3D57), fontWeight: FontWeight.bold))),
                    DataCell(Text('${tot.indice >= 0 ? '+' : ''}${tot.indice}', style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabGuardados(List<PartidoGuardadoLocal> guardados) {
    if (guardados.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Aún no guardaste partidos localmente.\nUsa "Voz en Cancha", "Foto Hoja (IA)" o "Tabla Completa" y toca Guardar.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: guardados.length,
      itemBuilder: (context, idx) {
        final p = guardados[idx];
        final sincronizado = widget.motor.estaPartidoSincronizado(p);
        final activas = p.toFirestoreStyleMaps().length;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF131823),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sincronizado ? const Color(0xFF00E676).withValues(alpha: 0.4) : Colors.white12,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'vs ${p.rival}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${p.fecha} · ${p.torneo} · $activas jugadores · ${p.golesFavor}-${p.golesContra}',
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: sincronizado
                          ? const Color(0xFF00E676).withValues(alpha: 0.15)
                          : const Color(0xFFFFB800).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      sincronizado ? '✓ En Google Sheets' : 'Local (pegar en Sheets)',
                      style: TextStyle(
                        color: sincronizado ? const Color(0xFF00E676) : const Color(0xFFFFB800),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                    icon: const Icon(Icons.copy, size: 15),
                    label: const Text('Copiar TSV (A..AC)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: () => _copiarTSV(p, soloDatosBU: false),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy_all, size: 15),
                    label: const Text('Datos (B..U)', style: TextStyle(fontSize: 11)),
                    onPressed: () => _copiarTSV(p, soloDatosBU: true),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.share, size: 15),
                    label: const Text('CSV', style: TextStyle(fontSize: 11)),
                    onPressed: () => _compartirCSV(p),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit, size: 15),
                    label: const Text('Editar', style: TextStyle(fontSize: 11)),
                    onPressed: () => _cargarParaEditar(p),
                  ),
                  IconButton(
                    tooltip: 'Eliminar partido local',
                    icon: const Icon(Icons.delete_outline, color: Color(0xFFFF3D57), size: 20),
                    onPressed: () async {
                      await widget.motor.eliminarPartidoLocal(p.id);
                      if (!context.mounted) return;
                      AppFeedback.mostrarInfo(context, titulo: 'Eliminado', mensaje: 'Se eliminó del dispositivo.');
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
