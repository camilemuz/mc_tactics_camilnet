import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/estadisticas.dart';

class PerfilIndividual extends StatefulWidget {
  final RegistroPartido registroInicial;
  final List<RegistroPartido>? todosLosRegistros;
  final bool permitirCambioJugador;

  const PerfilIndividual({
    super.key,
    required this.registroInicial,
    this.todosLosRegistros,
    this.permitirCambioJugador = true,
  });

  @override
  State<PerfilIndividual> createState() => _PerfilIndividualState();
}

class _PerfilIndividualState extends State<PerfilIndividual> {
  late RegistroPartido _reg;

  @override
  void initState() {
    super.initState();
    final chura = widget.todosLosRegistros?.where((r) => r.jugador.nombre.toUpperCase() == 'CHURA').firstOrNull;
    _reg = chura ?? widget.registroInicial;
  }

  @override
  void didUpdateWidget(covariant PerfilIndividual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.registroInicial != widget.registroInicial) {
      _reg = widget.registroInicial;
    }
  }

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 750;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161922),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.person, color: Color(0xFFFFB800), size: 22),
            const SizedBox(width: 8),
            Text(
              'PERFIL: ${_reg.jugador.nombre.toUpperCase()}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.8),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(esMovil ? 14.0 : 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selector de Jugador si está habilitado
            if (widget.permitirCambioJugador && widget.todosLosRegistros != null && widget.todosLosRegistros!.length > 1) ...[
              _construirSelectorJugador(),
              const SizedBox(height: 16),
            ],

            // Ficha del Jugador
            _construirFichaJugador(esMovil),
            const SizedBox(height: 18),

            // 8 KPIs Principales requeridos
            _construirGridKpis(esMovil),
            const SizedBox(height: 22),

            // Gráfico de Radar / Araña
            _construirSeccionRadar(esMovil),
            const SizedBox(height: 24),

            // Tabla de Acciones por Parámetro (11 Parámetros)
            Row(
              children: [
                const Icon(Icons.assessment, color: Color(0xFFFFB800), size: 20),
                const SizedBox(width: 8),
                Text(
                  'ACCIONES POR PARÁMETRO (TOTALES Y PROMEDIO POR PARTIDO)',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: esMovil ? 12 : 14,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _construirTablaParametros(esMovil),
          ],
        ),
      ),
    );
  }

  Widget _construirSelectorJugador() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<RegistroPartido>(
          value: _reg,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A1D28),
          icon: const Icon(Icons.swap_horiz, color: Color(0xFFFFB800)),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          items: widget.todosLosRegistros!.map((r) {
            return DropdownMenuItem(
              value: r,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.red.shade900,
                    child: Text('#${r.jugador.dorsal}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  Text('${r.jugador.nombre} (${r.jugador.posicion}) • ${r.partidosJugados} partidos'),
                ],
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _reg = val);
          },
        ),
      ),
    );
  }

  Widget _construirFichaJugador(bool esMovil) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: esMovil ? 26 : 32,
            backgroundColor: Colors.red.shade800,
            child: Text(
              '#${_reg.jugador.dorsal}',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: esMovil ? 18 : 22,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _reg.jugador.nombre,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: esMovil ? 18 : 22,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade900.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _reg.jugador.posicion,
                        style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${_reg.minutosJugados} minutos disputados',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.greenAccent),
            ),
            child: Text(
              _reg.nivelEficiencia,
              style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirGridKpis(bool esMovil) {
    final kpis = [
      {'titulo': 'PARTIDOS JUGADOS', 'valor': '${_reg.partidosJugados}', 'color': Colors.white},
      {'titulo': 'TOTAL ACCIONES +', 'valor': '${_reg.totalPositivas}', 'color': Colors.greenAccent},
      {'titulo': 'TOTAL ACCIONES -', 'valor': '${_reg.totalNegativas}', 'color': Colors.redAccent},
      {'titulo': 'ÍNDICE TOTAL', 'valor': '${_reg.indice >= 0 ? '+' : ''}${_reg.indice}', 'color': const Color(0xFFFFB800)},
      {'titulo': 'MINUTOS TOTALES', 'valor': '${_reg.minutosJugados}', 'color': Colors.lightBlueAccent},
      {'titulo': 'PROM. MIN/PART', 'valor': _reg.promMinPart.toStringAsFixed(2), 'color': Colors.cyanAccent},
      {'titulo': 'PROM. ÍNDICE/PART', 'valor': _reg.indiceProm.toStringAsFixed(2), 'color': const Color(0xFFFFB800)},
      {'titulo': 'ÍNDICE P90', 'valor': _reg.indiceP90.toStringAsFixed(1), 'color': Colors.greenAccent},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 500 ? 4 : 2);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kpis.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            childAspectRatio: esMovil ? 1.6 : 2.0,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final kpi = kpis[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF161922),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    kpi['titulo'] as String,
                    style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kpi['valor'] as String,
                    style: TextStyle(
                      color: kpi['color'] as Color,
                      fontSize: esMovil ? 16 : 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _construirSeccionRadar(bool esMovil) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.radar, color: Color(0xFFFFB800), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'GRÁFICO DE ARAÑA / RADAR DE HABILIDADES TÁCTICAS',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red.shade900.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.red.shade700),
                ),
                child: const Text('10 Ejes Tácticos', style: TextStyle(color: Colors.white70, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: esMovil ? 240 : 280,
            child: _construirRadarChart(),
          ),
        ],
      ),
    );
  }

  Widget _construirRadarChart() {
    final radarData = _reg.radarStats;
    final keys = radarData.keys.toList();
    final values = radarData.values.toList();

    List<RadarEntry> entries = values.map((v) => RadarEntry(value: v > 0 ? v : 0.5)).toList();

    return RadarChart(
      RadarChartData(
        dataSets: [
          RadarDataSet(
            fillColor: Colors.red.shade800.withValues(alpha: 0.35),
            borderColor: const Color(0xFFFFB800),
            borderWidth: 2,
            entryRadius: 3,
            dataEntries: entries,
          ),
        ],
        tickCount: 4,
        ticksTextStyle: const TextStyle(color: Colors.transparent),
        radarBackgroundColor: Colors.transparent,
        radarBorderData: const BorderSide(color: Colors.white24),
        getTitle: (index, angle) {
          if (index >= 0 && index < keys.length) {
            return RadarChartTitle(
              text: '${keys[index]} (${values[index].toInt()})',
              angle: angle,
            );
          }
          return const RadarChartTitle(text: '');
        },
        titleTextStyle: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _construirTablaParametros(bool esMovil) {
    final params = _reg.parametrosDetallados;

    if (esMovil) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: params.length,
        itemBuilder: (context, i) {
          final p = params[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF161922),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      p.nombre,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    _construirBadgeTendencia(p.tendencia),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _construirColumnaDato('Acumulado', '${p.acumulado}', Colors.white),
                    _construirColumnaDato('Prom/P', p.promedio.toStringAsFixed(2), Colors.lightBlueAccent),
                    _construirColumnaDato('Máx', '${p.maximo}', const Color(0xFFFFB800)),
                    _construirColumnaDato('Mín', '${p.minimo}', Colors.white38),
                    _construirColumnaDato('% Activo', '${p.porcentajeActivo.toStringAsFixed(0)}%', Colors.greenAccent),
                  ],
                ),
              ],
            ),
          );
        },
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFF1E2333)),
          headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          dataTextStyle: const TextStyle(color: Colors.white70, fontSize: 12),
          columns: const [
            DataColumn(label: Text('PARÁMETRO')),
            DataColumn(label: Text('TIPO')),
            DataColumn(label: Text('ACUMULADO'), numeric: true),
            DataColumn(label: Text('PROMEDIO / PARTIDO'), numeric: true),
            DataColumn(label: Text('MÁX EN 1 PARTIDO'), numeric: true),
            DataColumn(label: Text('MÍN EN 1 PARTIDO'), numeric: true),
            DataColumn(label: Text('PARTIDOS CON ACCIÓN'), numeric: true),
            DataColumn(label: Text('% PARTIDOS ACTIVOS'), numeric: true),
            DataColumn(label: Text('TENDENCIA')),
          ],
          rows: params.map((p) {
            return DataRow(cells: [
              DataCell(Text(p.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (p.esPositivo ? Colors.green : Colors.amber).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    p.esPositivo ? 'Positivo' : 'Negativo',
                    style: TextStyle(
                      color: p.esPositivo ? Colors.greenAccent : const Color(0xFFFFB800),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              DataCell(Text('${p.acumulado}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              DataCell(Text(p.promedio.toStringAsFixed(2), style: const TextStyle(color: Colors.lightBlueAccent))),
              DataCell(Text('${p.maximo}', style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
              DataCell(Text('${p.minimo}')),
              DataCell(Text('${p.partidosConAccion} de ${_reg.partidosJugados}')),
              DataCell(Text('${p.porcentajeActivo.toStringAsFixed(1)}%')),
              DataCell(_construirBadgeTendencia(p.tendencia)),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _construirColumnaDato(String label, String valor, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9)),
        const SizedBox(height: 2),
        Text(valor, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _construirBadgeTendencia(String tendencia) {
    Color color;
    IconData icon;
    if (tendencia == 'Alta' || tendencia == 'Bien controlado') {
      color = Colors.greenAccent;
      icon = Icons.arrow_upward;
    } else if (tendencia == 'Media' || tendencia == 'Aceptable') {
      color = const Color(0xFFFFB800);
      icon = Icons.drag_handle;
    } else {
      color = Colors.redAccent;
      icon = Icons.arrow_downward;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            tendencia,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
