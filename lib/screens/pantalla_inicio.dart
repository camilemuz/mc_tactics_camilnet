import 'package:flutter/material.dart';
import '../models/estadisticas.dart';

class PantallaInicio extends StatefulWidget {
  final MotorEstadisticas motor;
  final void Function(RegistroPartido registro) onAbrirPerfil;
  final void Function(String moduloId) onNavegar;

  const PantallaInicio({
    super.key,
    required this.motor,
    required this.onAbrirPerfil,
    required this.onNavegar,
  });

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

enum _RankingTab { indice, p90, goles }

class _PantallaInicioState extends State<PantallaInicio> {
  String _torneo = 'Todos';
  _RankingTab _rankingTab = _RankingTab.indice;

  static const _meses = [
    'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
    'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
  ];

  @override
  Widget build(BuildContext context) {
    final motor = widget.motor;
    final torneos = motor.torneosDisponibles;
    if (!torneos.contains(_torneo)) {
      _torneo = 'Todos';
    }

    final partidosFiltrados = motor.partidosFiltrados(torneo: _torneo);
    final idsTorneo = partidosFiltrados.map((p) => p.id).toSet();

    final registrosFiltrados = _torneo == 'Todos'
        ? List<RegistroPartido>.from(motor.registros)
        : (motor.registros
              .map((r) {
                final acts = r.actuaciones.where((a) => idsTorneo.contains(a.partidoId)).toList();
                if (acts.isEmpty) return null;
                return RegistroPartido(jugador: r.jugador, actuaciones: acts);
              })
              .whereType<RegistroPartido>()
              .toList()
            ..sort((a, b) => b.indice.compareTo(a.indice)));

    final ultimoPartido = partidosFiltrados.isNotEmpty ? partidosFiltrados.last : null;

    int ultPos = 0, ultNeg = 0, ultActivos = 0;
    List<Map<String, dynamic>> ultTop3 = [];
    if (ultimoPartido != null) {
      for (final r in motor.registros) {
        final act = r.actuaciones.where((a) => a.partidoId == ultimoPartido.id).firstOrNull;
        if (act != null) {
          ultPos += act.totalPositivas;
          ultNeg += act.totalNegativas;
          if (act.totalPositivas > 0 || act.totalNegativas > 0) ultActivos++;
        }
      }
      ultTop3 = motor.obtenerTop10(partidoId: ultimoPartido.id).take(3).toList();
    }
    final ultIndice = ultPos - ultNeg;
    final ultEfic = (ultPos + ultNeg) > 0 ? (ultPos / (ultPos + ultNeg)) * 100.0 : 0.0;

    final lideres = List<RegistroPartido>.from(registrosFiltrados);
    if (_rankingTab == _RankingTab.p90) {
      lideres.sort((a, b) => b.indiceP90.compareTo(a.indiceP90));
    } else if (_rankingTab == _RankingTab.goles) {
      lideres.sort((a, b) {
        final cg = b.g.compareTo(a.g);
        return cg != 0 ? cg : b.ra.compareTo(a.ra);
      });
    } else {
      lideres.sort((a, b) => b.indice.compareTo(a.indice));
    }
    final top5Lideres = lideres.take(5).toList();

    final zonas = motor.metricasPorZona(torneo: _torneo);

    final totalRegistros = registrosFiltrados.fold<int>(0, (s, r) => s + r.partidosJugados);
    final totalPos = registrosFiltrados.fold<int>(0, (s, r) => s + r.totalPositivas);
    final totalNeg = registrosFiltrados.fold<int>(0, (s, r) => s + r.totalNegativas);
    final indiceNeto = totalPos - totalNeg;
    final indicePromReg = totalRegistros > 0 ? indiceNeto / totalRegistros : 0.0;
    final eficiencia = (totalPos + totalNeg) > 0 ? (totalPos / (totalPos + totalNeg)) * 100.0 : 0.0;
    final goles = registrosFiltrados.fold<int>(0, (s, r) => s + r.g);
    final remates = registrosFiltrados.fold<int>(0, (s, r) => s + r.ra);
    final efectividad = remates > 0 ? (goles / remates) * 100.0 : 0.0;
    final recup = registrosFiltrados.fold<int>(0, (s, r) => s + r.rb);
    final perd = registrosFiltrados.fold<int>(0, (s, r) => s + r.pb);
    final ratioRecPerd = perd > 0 ? recup / perd : 0.0;

    final ancho = MediaQuery.of(context).size.width;
    final esAncho = ancho >= 860;

    return SingleChildScrollView(
      padding: EdgeInsets.all(esAncho ? 22 : 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera + Botón Registrar + Filtro de Torneo
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resumen del Equipo',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${partidosFiltrados.length} partidos · ${registrosFiltrados.length} jugadores · $totalRegistros actuaciones registradas',
                        style: const TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.assignment_add, color: Color(0xFFFFB800), size: 18),
                        label: const Text(
                          'Registrar partido (Voz / Foto)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        onPressed: () => widget.onNavegar('registrar'),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161922),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Wrap(
                          spacing: 4,
                          children: torneos.map((t) {
                            final active = _torneo == t;
                            return InkWell(
                              borderRadius: BorderRadius.circular(7),
                              onTap: () => setState(() => _torneo = t),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: active ? const Color(0xFFFFB800) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Text(
                                  t,
                                  style: TextStyle(
                                    color: active ? Colors.black : Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Franja de 4 KPIs Principales
              LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 760 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: cols == 4 ? 1.85 : 1.55,
                    children: [
                      _kpiCard(
                        titulo: 'Índice Neto Colectivo',
                        valor: '${indiceNeto >= 0 ? '+' : ''}$indiceNeto',
                        color: const Color(0xFFFFB800),
                        subtitulo: 'Promedio ${indicePromReg.toStringAsFixed(2)} por registro',
                      ),
                      _kpiCard(
                        titulo: 'Eficiencia del Equipo',
                        valor: '${eficiencia.toStringAsFixed(1)}%',
                        color: const Color(0xFF00E676),
                        subtitulo: 'Acciones positivas sobre el total',
                      ),
                      _kpiCard(
                        titulo: 'Goles y Efectividad',
                        valor: '$goles (${efectividad.toStringAsFixed(1)}%)',
                        color: Colors.white,
                        subtitulo: 'En $remates remates al arco',
                      ),
                      _kpiCard(
                        titulo: 'Balance Recuperaciones',
                        valor: '${ratioRecPerd.toStringAsFixed(2)}x',
                        color: const Color(0xFF00E5FF),
                        subtitulo: '$recup recup. vs $perd pérdidas',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),

              // Bloque Central en 2 Columnas (Último Partido + Líderes del Plantel)
              if (esAncho)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _cardUltimoPartido(ultimoPartido, ultActivos, ultIndice, ultEfic, ultTop3),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _cardLideresPlantel(top5Lideres),
                    ),
                  ],
                )
              else ...[
                _cardUltimoPartido(ultimoPartido, ultActivos, ultIndice, ultEfic, ultTop3),
                const SizedBox(height: 14),
                _cardLideresPlantel(top5Lideres),
              ],
              const SizedBox(height: 18),

              // Rendimiento por Zonas del Campo
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF161922),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: Color(0xFFFFB800), size: 18),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Rendimiento por Zonas del Campo',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => widget.onNavegar('tactico'),
                          icon: const Icon(Icons.arrow_forward, size: 14, color: Color(0xFFFFB800)),
                          label: const Text(
                            'Análisis táctico',
                            style: TextStyle(color: Color(0xFFFFB800), fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, c) {
                        final horizontal = c.maxWidth >= 680;
                        final children = zonas.map((z) => _zonaTile(z)).toList();
                        if (horizontal) {
                          return Row(
                            children: [
                              for (int i = 0; i < children.length; i++) ...[
                                Expanded(child: children[i]),
                                if (i < children.length - 1) const SizedBox(width: 10),
                              ],
                            ],
                          );
                        }
                        return Column(
                          children: [
                            for (int i = 0; i < children.length; i++) ...[
                              children[i],
                              if (i < children.length - 1) const SizedBox(height: 10),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              motor.conectadoAFirebase ? Icons.cloud_done : Icons.cloud_off,
                              size: 14,
                              color: motor.conectadoAFirebase ? const Color(0xFF00E676) : Colors.amber,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              motor.conectadoAFirebase
                                  ? 'Datos sincronizados automáticamente desde tu Google Sheets'
                                  : 'Modo sin conexión / caché local',
                              style: const TextStyle(color: Colors.white54, fontSize: 11),
                            ),
                          ],
                        ),
                        const Text(
                          '• Fórmulas exactas de MC Emprender',
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kpiCard({
    required String titulo,
    required String valor,
    required Color color,
    required String subtitulo,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(titulo, style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 24),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _cardUltimoPartido(
    PartidoFecha? ultimo,
    int activos,
    int indice,
    double efic,
    List<Map<String, dynamic>> top3,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month, color: Color(0xFFFFB800), size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Último Partido Registrado',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              TextButton.icon(
                onPressed: () => widget.onNavegar('top10'),
                icon: const Icon(Icons.arrow_forward, size: 14, color: Color(0xFFFFB800)),
                label: const Text(
                  'Ver fechas',
                  style: TextStyle(color: Color(0xFFFFB800), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (ultimo != null) ...[
            Container(
              padding: const EdgeInsets.only(bottom: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.white12)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'vs ${ultimo.rival}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${ultimo.fecha.day} ${_meses[ultimo.fecha.month - 1]} ${ultimo.fecha.year} · ${ultimo.torneo} · $activos activos',
                          style: const TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${ultimo.golesFavor} goles',
                        style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                      Text(
                        'Índice ${indice >= 0 ? '+' : ''}$indice · ${efic.toStringAsFixed(0)}% efic.',
                        style: const TextStyle(color: Color(0xFFFFB800), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Destacados de ese partido (toca para abrir ficha)',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 6),
            for (int i = 0; i < top3.length; i++) _filaDestacadoPartido(i, top3[i]),
          ] else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No hay partidos registrados para este torneo.',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ),
          const Divider(color: Colors.white12, height: 22),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () => widget.onNavegar('constancia'),
                child: const Text('Ver evolución por partido', style: TextStyle(fontSize: 11)),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () => widget.onNavegar('globales'),
                child: const Text('Estadísticas globales', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filaDestacadoPartido(int idx, Map<String, dynamic> item) {
    final jugador = item['jugador'] as Jugador;
    final minutos = item['minutos'] as int;
    final goles = item['goles'] as int;
    final rec = item['recuperaciones'] as int;
    final ind = item['indiceNeto'] as int;
    final efic = (item['eficiencia'] as double).toStringAsFixed(0);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        final found = widget.motor.registros.where((r) => r.jugador.id == jugador.id).firstOrNull;
        if (found != null) widget.onAbrirPerfil(found);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '#${idx + 1}',
                style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jugador.nombre,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    '${jugador.posicion} · $minutos min · $goles G · $rec Rec.',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${ind >= 0 ? '+' : ''}$ind',
                  style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text('$efic% efic.', style: const TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardLideresPlantel(List<RegistroPartido> lideres) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Líderes del Plantel',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F131C),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _tabChip('Índice', _RankingTab.indice),
                    _tabChip('P90', _RankingTab.p90),
                    _tabChip('Goles', _RankingTab.goles),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < lideres.length; i++) _filaLider(i, lideres[i]),
          const Divider(color: Colors.white12, height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Toca un jugador para abrir su ficha completa',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ),
              TextButton.icon(
                onPressed: () => widget.onNavegar('plantel'),
                icon: const Icon(Icons.arrow_forward, size: 14, color: Color(0xFFFFB800)),
                label: const Text(
                  'Ver plantel',
                  style: TextStyle(color: Color(0xFFFFB800), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tabChip(String label, _RankingTab tab) {
    final active = _rankingTab == tab;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => setState(() => _rankingTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFFB800) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.black : Colors.white60,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _filaLider(int idx, RegistroPartido reg) {
    String valPrincipal;
    String valSecundario;
    Color valColor;

    if (_rankingTab == _RankingTab.p90) {
      valPrincipal = reg.indiceP90.toStringAsFixed(2);
      valSecundario = 'Índice ${reg.indice >= 0 ? '+' : ''}${reg.indice}';
      valColor = const Color(0xFF00E676);
    } else if (_rankingTab == _RankingTab.goles) {
      valPrincipal = '${reg.g} goles';
      valSecundario = '${reg.ra} remates';
      valColor = const Color(0xFF00E676);
    } else {
      valPrincipal = '${reg.indice >= 0 ? '+' : ''}${reg.indice}';
      valSecundario = 'P90: ${reg.indiceP90.toStringAsFixed(2)}';
      valColor = const Color(0xFFFFB800);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => widget.onAbrirPerfil(reg),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '${idx + 1}.',
                style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reg.jugador.nombre,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  Text(
                    '${reg.jugador.posicion} · ${reg.partidosJugados} PJ · ${reg.minutosJugados} min',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  valPrincipal,
                  style: TextStyle(color: valColor, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(valSecundario, style: const TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _zonaTile(MetricasZonaTactica z) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF12141C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  z.zona,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              Text(
                '${z.porcentajeRecuperaciones.toStringAsFixed(1)}% recup.',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${z.recuperaciones} rec. / ${z.perdidas} pérd.',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
              ),
              Text(
                '${z.ratioRecPerd.toStringAsFixed(2)}x',
                style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            z.diagnosticoTactico,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
