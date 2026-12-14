import 'package:flutter/material.dart';
import '../models/estadisticas.dart';

class PantallaTop10 extends StatefulWidget {
  final MotorEstadisticas motor;

  const PantallaTop10({super.key, required this.motor});

  @override
  State<PantallaTop10> createState() => _PantallaTop10State();
}

class _PantallaTop10State extends State<PantallaTop10> {
  String _filtroTorneo = 'Todos';
  String _partidoSeleccionadoId = 'todos';

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 750;
    final esJugador = widget.motor.rolActual == RolUsuario.jugador;
    final miId = widget.motor.idJugadorSesion;

    // Partidos según el torneo seleccionado
    final partidosDisponibles = widget.motor.partidosFiltrados(torneo: _filtroTorneo);

    // Obtener Top 10
    final top10 = widget.motor.obtenerTop10(
      partidoId: _partidoSeleccionadoId,
      torneo: _filtroTorneo,
    );

    // Partido seleccionado actualmente
    final partidoActual = widget.motor.partidos.where((p) => p.id == _partidoSeleccionadoId).firstOrNull;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161922),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.calendar_month, color: Color(0xFFFFB800), size: 22),
            SizedBox(width: 8),
            Text(
              'ANÁLISIS POR FECHA & TOP 10',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.8),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(esMovil ? 12.0 : 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filtros de Torneo y Partido
            _construirBarraFiltros(partidosDisponibles, esMovil),
            const SizedBox(height: 18),

            // Resumen del Equipo por Partido (si hay un partido específico seleccionado o global)
            if (partidoActual != null)
              _construirResumenPartido(partidoActual, esMovil)
            else
              _construirResumenGlobalCampeonato(esMovil),

            const SizedBox(height: 24),

            // Header del Top 10
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      partidoActual != null
                          ? 'TOP 10 DE LA FECHA (${partidoActual.rival})'
                          : 'TOP 10 DEL CAMPEONATO ($_filtroTorneo)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: esMovil ? 13 : 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${top10.length} clasificados',
                    style: const TextStyle(color: Color(0xFFFFB800), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (top10.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFF161922),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text(
                    'No hay registros de jugadores para este partido.',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                ),
              )
            else ...[
              // Podio de los primeros 3
              if (top10.length >= 3) ...[
                _construirPodio(top10.take(3).toList(), esMovil, miId),
                const SizedBox(height: 20),
              ],

              // Lista del Ranking
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: top10.length,
                itemBuilder: (context, index) {
                  final item = top10[index];
                  final jugador = item['jugador'] as Jugador;
                  final esMiPerfil = esJugador && jugador.id == miId;
                  return _construirFilaRanking(index + 1, item, esMiPerfil, esMovil);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _construirBarraFiltros(List<PartidoFecha> partidosDisponibles, bool esMovil) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_alt, color: Color(0xFFFFB800), size: 18),
          const SizedBox(width: 10),
          // Filtro Torneo
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _filtroTorneo,
              dropdownColor: const Color(0xFF1A1D28),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              items: widget.motor.torneosDisponibles.map((t) {
                return DropdownMenuItem(value: t, child: Text('Torneo: $t'));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _filtroTorneo = val;
                    _partidoSeleccionadoId = 'todos';
                  });
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          // Filtro Fecha / Partido
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _partidoSeleccionadoId,
                isExpanded: true,
                dropdownColor: const Color(0xFF1A1D28),
                style: const TextStyle(color: Colors.white, fontSize: 12),
                items: [
                  const DropdownMenuItem(value: 'todos', child: Text('🗓️ Acumulado de Todas las Fechas')),
                  ...partidosDisponibles.map((p) {
                    return DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        '${p.nombre} (${p.golesFavor}-${p.golesContra}) • ${p.torneo}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _partidoSeleccionadoId = val);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirResumenPartido(PartidoFecha p, bool esMovil) {
    int sumaIndice = 0;
    int sumaPositivas = 0;
    int sumaNegativas = 0;
    int minutosTotales = 0;
    int jugadoresActivos = 0;

    for (var reg in widget.motor.registros) {
      for (final act in reg.actuaciones.where((a) => a.partidoId == p.id)) {
        if (act.minutosJugados > 0) {
          sumaIndice += act.indiceNeto;
          sumaPositivas += act.totalPositivas;
          sumaNegativas += act.totalNegativas;
          minutosTotales += act.minutosJugados;
          jugadoresActivos++;
        }
      }
    }

    final goleadores = widget.motor.obtenerGoleadoresPartido(p.id);
    final Color colorRes = p.esVictoria ? Colors.greenAccent : (p.esEmpate ? Colors.amber : Colors.redAccent);
    final String labelRes = p.esVictoria ? 'VICTORIA' : (p.esEmpate ? 'EMPATE' : 'DERROTA');

    const meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final fechaStr = '${p.fecha.day} ${meses[p.fecha.month - 1]} ${p.fecha.year}';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorRes.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorRes.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: colorRes),
                        ),
                        child: Text(labelRes, style: TextStyle(color: colorRes, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                      const SizedBox(width: 8),
                      Text(p.torneo, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    p.nombre,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: esMovil ? 16 : 20),
                  ),
                  Text(fechaStr, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: colorRes.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colorRes.withValues(alpha: 0.4)),
                ),
                child: Text(
                  '${p.golesFavor} – ${p.golesContra}',
                  style: TextStyle(color: colorRes, fontWeight: FontWeight.bold, fontSize: 24),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white10),
          const SizedBox(height: 10),

          // Métricas Colectivas de este partido
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _construirStatPartido('Índice Colectivo', '${sumaIndice >= 0 ? '+' : ''}$sumaIndice', const Color(0xFFFFB800)),
              _construirStatPartido('ACC (+)', '$sumaPositivas', Colors.greenAccent),
              _construirStatPartido('ACC (-)', '$sumaNegativas', Colors.redAccent),
              _construirStatPartido('Jugadores', '$jugadoresActivos', Colors.lightBlueAccent),
              _construirStatPartido('Minutos', '$minutosTotales', Colors.white70),
            ],
          ),

          if (goleadores.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.sports_soccer, color: Colors.greenAccent, size: 16),
                const SizedBox(width: 6),
                const Text('Goleadores: ', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
                Expanded(
                  child: Text(
                    goleadores.join(', '),
                    style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _construirResumenGlobalCampeonato(bool esMovil) {
    final partidosTorneo = widget.motor.partidosFiltrados(torneo: _filtroTorneo);
    final idsTorneo = partidosTorneo.map((p) => p.id).toSet();
    int totalRegs = 0;
    int plantelDistintos = 0;
    int sumaPos = 0;
    int sumaNeg = 0;
    for (final reg in widget.motor.registros) {
      final acts = _filtroTorneo == 'Todos'
          ? reg.actuaciones
          : reg.actuaciones.where((a) => idsTorneo.contains(a.partidoId)).toList();
      if (acts.isNotEmpty) {
        plantelDistintos++;
        totalRegs += acts.length;
        for (final a in acts) {
          sumaPos += a.totalPositivas;
          sumaNeg += a.totalNegativas;
        }
      }
    }
    final indiceNeto = sumaPos - sumaNeg;
    final indiceProm = totalRegs > 0 ? (indiceNeto / totalRegs) : 0.0;
    final eficiencia = (sumaPos + sumaNeg) > 0 ? (sumaPos / (sumaPos + sumaNeg)) * 100.0 : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.3), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RESUMEN ACUMULADO — TORNEO: $_filtroTorneo',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${partidosTorneo.length} partidos',
                  style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _construirStatPartido('Total Registros', '$totalRegs', Colors.white),
              _construirStatPartido('Plantel', '$plantelDistintos jug.', Colors.lightBlueAccent),
              _construirStatPartido('Índice Prom.', indiceProm.toStringAsFixed(2), const Color(0xFFFFB800)),
              _construirStatPartido('Eficiencia', '${eficiencia.toStringAsFixed(1)}%', Colors.greenAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirStatPartido(String label, String valor, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        const SizedBox(height: 4),
        Text(valor, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    );
  }

  Widget _construirPodio(List<Map<String, dynamic>> top3, bool esMovil, String? miId) {
    final medallas = ['🥇', '🥈', '🥉'];
    final colores = [const Color(0xFFFFD700), const Color(0xFFC0C0C0), const Color(0xFFCD7F32)];

    return LayoutBuilder(
      builder: (context, constraints) {
        final anchoPodio = (constraints.maxWidth - 24) / 3;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(3, (index) {
            final item = top3[index];
            final j = item['jugador'] as Jugador;
            final esMiPerfil = j.id == miId;

            return Container(
              width: anchoPodio,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF161922),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: esMiPerfil ? const Color(0xFFFFB800) : colores[index].withValues(alpha: 0.5),
                  width: esMiPerfil ? 2.0 : 1.0,
                ),
              ),
              child: Column(
                children: [
                  Text(medallas[index], style: const TextStyle(fontSize: 26)),
                  const SizedBox(height: 6),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.red.shade900,
                    child: Text('#${j.dorsal}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    j.nombre,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(j.posicion, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colores[index].withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Índice: +${item['indiceNeto']}',
                      style: TextStyle(color: colores[index], fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _construirFilaRanking(int pos, Map<String, dynamic> item, bool esMiPerfil, bool esMovil) {
    final j = item['jugador'] as Jugador;
    final minutos = item['minutos'] as int;
    final indice = item['indiceNeto'] as int;
    final eficiencia = item['eficiencia'] as double;
    final goles = item['goles'] as int;
    final recuperaciones = item['recuperaciones'] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: esMiPerfil ? const Color(0xFFFFB800).withValues(alpha: 0.15) : const Color(0xFF161922),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: esMiPerfil ? const Color(0xFFFFB800) : Colors.white10),
      ),
      child: Row(
        children: [
          // Posición
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pos <= 3 ? const Color(0xFFFFB800).withValues(alpha: 0.2) : Colors.white10,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$pos',
              style: TextStyle(
                color: pos <= 3 ? const Color(0xFFFFB800) : Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Jugador
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.red.shade900,
            child: Text('#${j.dorsal}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  j.nombre,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${j.posicion} • $minutos min • Goles: $goles • Rec: $recuperaciones',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),

          // Eficiencia
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${eficiencia.toStringAsFixed(0)}% Efic.',
              style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),

          // Índice Neto
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (indice >= 0 ? Colors.green : Colors.red).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${indice >= 0 ? '+' : ''}$indice',
              style: TextStyle(
                color: indice >= 0 ? Colors.greenAccent : Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
