import 'package:flutter/material.dart';
import '../models/estadisticas.dart';

class MapaCalorTactico extends StatefulWidget {
  final MotorEstadisticas motor;

  const MapaCalorTactico({super.key, required this.motor});

  @override
  State<MapaCalorTactico> createState() => _MapaCalorTacticoState();
}

class _MapaCalorTacticoState extends State<MapaCalorTactico> {
  String _filtroJugadorId = 'todos';
  String _filtroTipo = 'todas'; // 'todas', 'recuperaciones', 'perdidas'

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 700;
    final esJugador = widget.motor.rolActual == RolUsuario.jugador;
    final miId = widget.motor.idJugadorSesion;

    // Si es rol jugador, solo puede ver su propio mapa de calor o el del equipo
    final idJugadorActivo = esJugador ? (miId ?? 'todos') : _filtroJugadorId;

    // Filtrar eventos tácticos
    var eventosFiltrados = widget.motor.eventosGlobales.where((e) {
      if (idJugadorActivo != 'todos' && e.idJugador != idJugadorActivo) return false;
      if (_filtroTipo == 'recuperaciones' && !e.esPositivo) return false;
      if (_filtroTipo == 'perdidas' && e.esPositivo) return false;
      return true;
    }).toList();

    final puntosRecuperacion = eventosFiltrados.where((e) => e.esPositivo).map((e) => Offset(e.x, e.y)).toList();
    final puntosPerdida = eventosFiltrados.where((e) => !e.esPositivo).map((e) => Offset(e.x, e.y)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(esMovil ? 16.0 : 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.wb_sunny, color: Color(0xFFFFB800), size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'MAPA DE CALOR TÁCTICO',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: esMovil ? 18 : 22,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Densidad espacial de recuperaciones y pérdidas sobre el campo',
                        style: TextStyle(color: Colors.white54, fontSize: esMovil ? 11 : 13),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Barra de Filtros
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  // Selector de Jugador (solo si es entrenador)
                  if (!esJugador)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161922),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _filtroJugadorId,
                          dropdownColor: const Color(0xFF1A1D28),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          items: [
                            const DropdownMenuItem(value: 'todos', child: Text('👥 Todo el Plantel')),
                            ...widget.motor.registros.map((r) {
                              return DropdownMenuItem(
                                value: r.jugador.id,
                                child: Text('👤 ${r.jugador.nombre} (${r.jugador.posicion})'),
                              );
                            }),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _filtroJugadorId = val);
                          },
                        ),
                      ),
                    ),

                  // Filtro de tipo de acción
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161922),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _filtroTipo,
                        dropdownColor: const Color(0xFF1A1D28),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        items: const [
                          DropdownMenuItem(value: 'todas', child: Text('⚡ Todas las Acciones')),
                          DropdownMenuItem(value: 'recuperaciones', child: Text('🟢 Solo Recuperaciones / Aciertos')),
                          DropdownMenuItem(value: 'perdidas', child: Text('🔴 Solo Pérdidas')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _filtroTipo = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Cancha con mapa de calor
              Center(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 750,
                    maxHeight: esMovil ? 360 : 480,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A1810), // Césped táctico oscuro
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white38, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(
                      aspectRatio: 16 / 10,
                      child: CustomPaint(
                        painter: CanchaReglamentariaYCalorPainter(
                          recuperaciones: puntosRecuperacion,
                          perdidas: puntosPerdida,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Leyenda y Resumen
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF161922),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _construirElementoLeyenda(
                      'Recuperaciones / Positivas',
                      '${puntosRecuperacion.length} zonas',
                      const Color(0xFFFFB800),
                      Colors.greenAccent,
                    ),
                    Container(width: 1, height: 35, color: Colors.white12),
                    _construirElementoLeyenda(
                      'Pérdidas / Negativas',
                      '${puntosPerdida.length} zonas',
                      Colors.redAccent,
                      Colors.orangeAccent,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirElementoLeyenda(String titulo, String cantidad, Color primario, Color secundario) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [primario, secundario.withValues(alpha: 0.4)]),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
            Text(cantidad, style: TextStyle(color: primario, fontSize: 12, fontWeight: FontWeight.w900)),
          ],
        ),
      ],
    );
  }
}

class CanchaReglamentariaYCalorPainter extends CustomPainter {
  final List<Offset> recuperaciones;
  final List<Offset> perdidas;

  CanchaReglamentariaYCalorPainter({required this.recuperaciones, required this.perdidas});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Franjas de corte de césped
    final paintCesped = Paint()..style = PaintingStyle.fill;
    final anchoFranja = w / 10;
    for (int i = 0; i < 10; i++) {
      paintCesped.color = i % 2 == 0 ? const Color(0xFF0B1E13) : const Color(0xFF0F2618);
      canvas.drawRect(Rect.fromLTWH(i * anchoFranja, 0, anchoFranja, h), paintCesped);
    }

    // 2. Líneas reglamentarias blancas
    final paintLineas = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Líneas perimetrales
    canvas.drawRect(Rect.fromLTWH(8, 8, w - 16, h - 16), paintLineas);

    // Línea de medio campo
    canvas.drawLine(Offset(w / 2, 8), Offset(w / 2, h - 8), paintLineas);

    // Círculo central
    canvas.drawCircle(Offset(w / 2, h / 2), h * 0.18, paintLineas);
    // Punto central
    canvas.drawCircle(Offset(w / 2, h / 2), 3, Paint()..color = Colors.white70..style = PaintingStyle.fill);

    // Área grande izquierda
    canvas.drawRect(Rect.fromLTWH(8, h * 0.22, w * 0.16, h * 0.56), paintLineas);
    // Área chica izquierda
    canvas.drawRect(Rect.fromLTWH(8, h * 0.36, w * 0.06, h * 0.28), paintLineas);
    // Punto penal izquierdo
    canvas.drawCircle(Offset(w * 0.11, h / 2), 3, Paint()..color = Colors.white70..style = PaintingStyle.fill);

    // Área grande derecha
    canvas.drawRect(Rect.fromLTWH(w - 8 - w * 0.16, h * 0.22, w * 0.16, h * 0.56), paintLineas);
    // Área chica derecha
    canvas.drawRect(Rect.fromLTWH(w - 8 - w * 0.06, h * 0.36, w * 0.06, h * 0.28), paintLineas);
    // Punto penal derecho
    canvas.drawCircle(Offset(w - (w * 0.11), h / 2), 3, Paint()..color = Colors.white70..style = PaintingStyle.fill);

    // 3. Puntos de Recuperación (Ámbar y Verde con efecto de calor / glow)
    final paintAureolaRecup = Paint()
      ..color = const Color(0xFFFFB800).withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);

    final paintCentroRecup = Paint()
      ..color = Colors.greenAccent
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    for (var p in recuperaciones) {
      final real = Offset(p.dx * w, p.dy * h);
      canvas.drawCircle(real, 28, paintAureolaRecup);
      canvas.drawCircle(real, 10, paintCentroRecup);
    }

    // 4. Puntos de Pérdida (Rojo y Naranja con resplandor)
    final paintAureolaPerd = Paint()
      ..color = Colors.red.shade800.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);

    final paintCentroPerd = Paint()
      ..color = Colors.orangeAccent
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    for (var p in perdidas) {
      final real = Offset(p.dx * w, p.dy * h);
      canvas.drawCircle(real, 28, paintAureolaPerd);
      canvas.drawCircle(real, 10, paintCentroPerd);
    }
  }

  @override
  bool shouldRepaint(covariant CanchaReglamentariaYCalorPainter oldDelegate) => true;
}
