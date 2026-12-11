import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/estadisticas.dart';

class PantallaConstancia extends StatefulWidget {
  final MotorEstadisticas motor;

  const PantallaConstancia({super.key, required this.motor});

  @override
  State<PantallaConstancia> createState() => _PantallaConstanciaState();
}

class _PantallaConstanciaState extends State<PantallaConstancia> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late RegistroPartido _jugadorSeleccionado;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final mg = widget.motor.registros.where((r) => r.jugador.nombre.toUpperCase() == 'MAICOL GIL').firstOrNull;
    _jugadorSeleccionado = mg ?? (widget.motor.registroJugadorSesion ?? widget.motor.registros.first);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 750;
    final esJugador = widget.motor.rolActual == RolUsuario.jugador;

    if (esJugador && widget.motor.registroJugadorSesion != null) {
      _jugadorSeleccionado = widget.motor.registroJugadorSesion!;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: const Color(0xFF161922),
          child: TabBar(
            controller: _tabController,
            indicatorColor: const Color(0xFFFFB800),
            indicatorWeight: 3,
            labelColor: const Color(0xFFFFB800),
            unselectedLabelColor: Colors.white54,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: const [
              Tab(icon: Icon(Icons.person), text: 'Constancia Individual'),
              Tab(icon: Icon(Icons.groups), text: 'Evolución Colectiva Equipo'),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _construirVistaIndividual(esMovil, esJugador),
          _construirVistaColectiva(esMovil),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // VISTA 1: CONSTANCIA INDIVIDUAL (EXACTAMENTE COMO GOOGLE SHEETS IMAGEN 2)
  // ---------------------------------------------------------------------------
  Widget _construirVistaIndividual(bool esMovil, bool esJugador) {
    final reg = _jugadorSeleccionado;

    return SingleChildScrollView(
      padding: EdgeInsets.all(esMovil ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector de Jugador
          if (!esJugador) ...[
            _construirSelectorJugador(),
            const SizedBox(height: 16),
          ],

          // Banner de 5 KPIs Principales (Idéntico a Google Sheets)
          _construirBannerKpisIndividual(reg, esMovil),
          const SizedBox(height: 20),

          // Gráfico de Evolución del Jugador vs Promedio del Equipo
          _construirSeccionGraficoEvolucion(reg, esMovil),
          const SizedBox(height: 22),

          // TABLA DE CONSTANCIA — Un fila por partido jugado
          Row(
            children: [
              const Icon(Icons.table_rows, color: Color(0xFFFFB800), size: 18),
              const SizedBox(width: 8),
              Text(
                'TABLA DE CONSTANCIA — RENDIMIENTO PARTIDO A PARTIDO',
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
          _construirTablaConstancia(reg, esMovil),
        ],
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
          value: _jugadorSeleccionado,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A1D28),
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFFFB800)),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
          items: widget.motor.registros.map((r) {
            return DropdownMenuItem(
              value: r,
              child: Text('👤 JUGADOR: ${r.jugador.nombre.toUpperCase()} (${r.jugador.posicion} • #${r.jugador.dorsal})'),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _jugadorSeleccionado = val);
          },
        ),
      ),
    );
  }

  Widget _construirBannerKpisIndividual(RegistroPartido reg, bool esMovil) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final anchoCaja = constraints.maxWidth / (esMovil ? 2 : 6);
          return Wrap(
            children: [
              _construirCajaKpi('PARTIDOS JUGADOS', '${reg.partidosJugados}', Colors.white, anchoCaja),
              _construirCajaKpi('ÍNDICE TOTAL', '${reg.indice >= 0 ? '+' : ''}${reg.indice}', const Color(0xFFFFB800), anchoCaja),
              _construirCajaKpi('ACC+ TOTAL', '${reg.totalPositivas}', Colors.greenAccent, anchoCaja),
              _construirCajaKpi('ACC- TOTAL', '${reg.totalNegativas}', Colors.redAccent, anchoCaja),
              _construirCajaKpi('EFICIENCIA %', '${reg.eficiencia.toStringAsFixed(0)}%', Colors.cyanAccent, anchoCaja),
              _construirCajaKpi('NIVEL', reg.nivelEficiencia, const Color(0xFFFFB800), anchoCaja),
            ],
          );
        },
      ),
    );
  }

  Widget _construirCajaKpi(String label, String valor, Color color, double ancho) {
    return SizedBox(
      width: ancho,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            const SizedBox(height: 6),
            Text(
              valor,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirSeccionGraficoEvolucion(RegistroPartido reg, bool esMovil) {
    final actuaciones = reg.actuaciones;

    // Calcular índices del jugador y promedios del equipo por partido
    List<FlSpot> spotsJugador = [];
    List<FlSpot> spotsEquipo = [];

    for (int i = 0; i < actuaciones.length; i++) {
      final act = actuaciones[i];
      spotsJugador.add(FlSpot(i.toDouble(), act.indiceNeto.toDouble()));

      // Promedio del equipo en ese mismo partido
      int sumaIndicePartido = 0;
      int jugadoresEnPartido = 0;
      for (var r in widget.motor.registros) {
        final a = r.actuaciones.where((ac) => ac.partidoId == act.partidoId).firstOrNull;
        if (a != null) {
          sumaIndicePartido += a.indiceNeto;
          jugadoresEnPartido++;
        }
      }
      final promPart = jugadoresEnPartido > 0 ? (sumaIndicePartido / jugadoresEnPartido) : 0.0;
      spotsEquipo.add(FlSpot(i.toDouble(), promPart));
    }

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
              const Text(
                'EVOLUCIÓN DEL ÍNDICE CON REFERENCIA AL PROMEDIO DEL EQUIPO',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Row(
                children: [
                  _construirLeyendaColor(Colors.greenAccent, 'Jugador'),
                  const SizedBox(width: 12),
                  _construirLeyendaColor(const Color(0xFFFFB800), 'Media Equipo'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => const FlLine(color: Colors.white10, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: 1,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx >= 0 && idx < actuaciones.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text('P${idx + 1}', style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (val, meta) => Text('${val.toInt()}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  // Línea del Jugador
                  LineChartBarData(
                    spots: spotsJugador,
                    isCurved: true,
                    color: Colors.greenAccent,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (s, p, b, i) => FlDotCirclePainter(radius: 4, color: Colors.greenAccent, strokeWidth: 1, strokeColor: Colors.black),
                    ),
                    belowBarData: BarAreaData(show: true, color: Colors.greenAccent.withValues(alpha: 0.12)),
                  ),
                  // Línea promedio del equipo
                  LineChartBarData(
                    spots: spotsEquipo,
                    isCurved: true,
                    color: const Color(0xFFFFB800),
                    barWidth: 2,
                    dashArray: [6, 4],
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirTablaConstancia(RegistroPartido reg, bool esMovil) {
    final actuaciones = reg.actuaciones;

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
          headingRowHeight: 42,
          dataRowMinHeight: 38,
          dataRowMaxHeight: 42,
          columnSpacing: 14,
          headingRowColor: WidgetStateProperty.all(const Color(0xFF1E2333)),
          headingTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
          dataTextStyle: const TextStyle(color: Colors.white70, fontSize: 11),
          columns: const [
            DataColumn(label: Text('#')),
            DataColumn(label: Text('FECHA')),
            DataColumn(label: Text('RIVAL')),
            DataColumn(label: Text('P.LARGO'), numeric: true),
            DataColumn(label: Text('HABILIT.'), numeric: true),
            DataColumn(label: Text('REMATE'), numeric: true),
            DataColumn(label: Text('GOLES'), numeric: true),
            DataColumn(label: Text('CENTROS'), numeric: true),
            DataColumn(label: Text('CAB.'), numeric: true),
            DataColumn(label: Text('RECUP.'), numeric: true),
            DataColumn(label: Text('PERD.'), numeric: true),
            DataColumn(label: Text('P.INC.'), numeric: true),
            DataColumn(label: Text('F.COM.'), numeric: true),
            DataColumn(label: Text('F.REC.'), numeric: true),
            DataColumn(label: Text('ACC+'), numeric: true),
            DataColumn(label: Text('ACC-'), numeric: true),
            DataColumn(label: Text('ÍNDICE'), numeric: true),
            DataColumn(label: Text('TENDENCIA')),
          ],
          rows: List.generate(actuaciones.length, (i) {
            final act = actuaciones[i];
            final partido = widget.motor.partidos.where((p) => p.id == act.partidoId).firstOrNull;
            final fechaStr = partido != null ? '${partido.fecha.day}/${partido.fecha.month}/${partido.fecha.year}' : '-';
            final rivalStr = partido?.rival ?? 'Rival';

            // Tendencia comparada con el partido anterior
            String tendenciaTexto = 'Primer partido';
            Color tendenciaColor = Colors.white54;
            IconData tendenciaIcono = Icons.remove;

            if (i > 0) {
              final indiceAnterior = actuaciones[i - 1].indiceNeto;
              if (act.indiceNeto > indiceAnterior) {
                tendenciaTexto = 'Mejora';
                tendenciaColor = Colors.greenAccent;
                tendenciaIcono = Icons.arrow_upward;
              } else if (act.indiceNeto < indiceAnterior) {
                tendenciaTexto = 'Baja';
                tendenciaColor = Colors.redAccent;
                tendenciaIcono = Icons.arrow_downward;
              } else {
                tendenciaTexto = 'Mantiene';
                tendenciaColor = const Color(0xFFFFB800);
                tendenciaIcono = Icons.drag_handle;
              }
            }

            return DataRow(cells: [
              DataCell(Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Text(fechaStr, style: const TextStyle(color: Colors.white70))),
              DataCell(Text(rivalStr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              DataCell(Text('${act.pl}')),
              DataCell(Text('${act.hc}')),
              DataCell(Text('${act.ra}')),
              DataCell(Text('${act.g}', style: TextStyle(color: act.g > 0 ? Colors.greenAccent : Colors.white70, fontWeight: act.g > 0 ? FontWeight.bold : FontWeight.normal))),
              DataCell(Text('${act.ce}')),
              DataCell(Text('${act.gc}')),
              DataCell(Text('${act.rb}')),
              DataCell(Text('${act.pb}')),
              DataCell(Text('${act.pi}')),
              DataCell(Text('${act.fc}')),
              DataCell(Text('${act.fr}')),
              // ACC+ con sombreado verde
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('${act.totalPositivas}', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                ),
              ),
              // ACC- con sombreado rojo
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('${act.totalNegativas}', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
              ),
              // ÍNDICE
              DataCell(
                Text(
                  '${act.indiceNeto >= 0 ? '+' : ''}${act.indiceNeto}',
                  style: TextStyle(
                    color: act.indiceNeto >= 0 ? Colors.greenAccent : Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // TENDENCIA con icono coloreado
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tendenciaIcono, color: tendenciaColor, size: 14),
                    const SizedBox(width: 4),
                    Text(tendenciaTexto, style: TextStyle(color: tendenciaColor, fontWeight: FontWeight.bold, fontSize: 11)),
                  ],
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // VISTA 2: RENDIMIENTO COLECTIVO DE TODO EL EQUIPO
  // ---------------------------------------------------------------------------
  Widget _construirVistaColectiva(bool esMovil) {
    final motor = widget.motor;

    return SingleChildScrollView(
      padding: EdgeInsets.all(esMovil ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner de Tendencia Colectiva
          _construirBannerMejoraColectiva(motor, esMovil),
          const SizedBox(height: 20),

          // KPIs Colectivos
          _construirGridKpisColectivos(motor, esMovil),
          const SizedBox(height: 24),

          // Gráfico de Evolución Colectiva
          Container(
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
                    const Text(
                      'EVOLUCIÓN COLECTIVA POR FECHA',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    Row(
                      children: [
                        _construirLeyendaColor(const Color(0xFFFFB800), 'Índice Neto'),
                        const SizedBox(width: 12),
                        _construirLeyendaColor(Colors.greenAccent, 'Goles'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 220,
                  child: _construirGraficoEvolucionEquipo(motor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Historial de Partidos
          const Text(
            'HISTORIAL DE PARTIDOS Y BALANCE',
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 12),
          ...motor.partidos.map((p) => _construirTarjetaPartido(p, motor, esMovil)),
        ],
      ),
    );
  }

  Widget _construirBannerMejoraColectiva(MotorEstadisticas motor, bool esMovil) {
    final tendencia = motor.tendenciaColectiva;
    final esAlza = tendencia == Tendencia.enAlza;
    final Color colorAcento = esAlza ? Colors.greenAccent : const Color(0xFFFFB800);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorAcento.withValues(alpha: 0.4), width: 1.2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorAcento.withValues(alpha: 0.15),
            radius: 24,
            child: Icon(esAlza ? Icons.trending_up : Icons.trending_flat, color: colorAcento, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  esAlza ? '¡EQUIPO EN FASE DE CRECIMIENTO!' : 'RENDIMIENTO GLOBAL ESTABLE',
                  style: TextStyle(color: colorAcento, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  esAlza
                      ? 'La mayoría de jugadores presenta índice neto positivo en los partidos recientes.'
                      : 'El colectivo mantiene regularidad en sus indicadores de juego.',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirGridKpisColectivos(MotorEstadisticas motor, bool esMovil) {
    final kpis = [
      {'titulo': 'ÍNDICE COLECTIVO', 'valor': '${motor.indiceNetoEquipo >= 0 ? '+' : ''}${motor.indiceNetoEquipo}', 'color': const Color(0xFFFFB800)},
      {'titulo': 'EFICIENCIA EQUIPO', 'valor': '${motor.eficienciaColectiva.toStringAsFixed(1)}%', 'color': Colors.greenAccent},
      {'titulo': 'ACCIONES (+)', 'valor': '${motor.totalPositivasEquipo}', 'color': Colors.greenAccent},
      {'titulo': 'ACCIONES (-)', 'valor': '${motor.totalNegativasEquipo}', 'color': Colors.redAccent},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 600 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kpis.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            childAspectRatio: esMovil ? 1.7 : 2.2,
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
                  Text(kpi['titulo'] as String, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(kpi['valor'] as String, style: TextStyle(color: kpi['color'] as Color, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _construirGraficoEvolucionEquipo(MotorEstadisticas motor) {
    final partidos = motor.partidos;
    if (partidos.isEmpty) {
      return const Center(child: Text('Sin datos de partidos', style: TextStyle(color: Colors.white54)));
    }

    List<FlSpot> spotsIndice = [];
    List<FlSpot> spotsGoles = [];

    for (int i = 0; i < partidos.length; i++) {
      final p = partidos[i];
      int sumaIndice = 0;
      for (var reg in motor.registros) {
        final act = reg.actuaciones.where((a) => a.partidoId == p.id).firstOrNull;
        if (act != null) sumaIndice += act.indiceNeto;
      }
      spotsIndice.add(FlSpot(i.toDouble(), sumaIndice.toDouble()));
      spotsGoles.add(FlSpot(i.toDouble(), p.golesFavor.toDouble()));
    }

    String etiquetaFecha(DateTime dt) {
      const meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
      return '${dt.day}/${meses[dt.month - 1]}';
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (v) => const FlLine(color: Colors.white10, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= partidos.length) return const SizedBox.shrink();
                final p = partidos[idx];
                return Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    etiquetaFecha(p.fecha),
                    style: const TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (val, meta) => Text('${val.toInt()}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spotsIndice,
            isCurved: true,
            color: const Color(0xFFFFB800),
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (s, p, b, i) => FlDotCirclePainter(radius: 4, color: const Color(0xFFFFB800), strokeWidth: 1, strokeColor: Colors.black),
            ),
            belowBarData: BarAreaData(show: true, color: const Color(0xFFFFB800).withValues(alpha: 0.12)),
          ),
          LineChartBarData(
            spots: spotsGoles,
            isCurved: true,
            color: Colors.greenAccent,
            barWidth: 2,
            dashArray: [5, 5],
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjetaPartido(PartidoFecha p, MotorEstadisticas motor, bool esMovil) {
    int sumaIndice = 0;
    int jugadoresPartido = 0;
    for (var reg in motor.registros) {
      final act = reg.actuaciones.where((a) => a.partidoId == p.id).firstOrNull;
      if (act != null) {
        sumaIndice += act.indiceNeto;
        if (act.minutosJugados > 0) jugadoresPartido++;
      }
    }

    final Color colorResultado = p.esVictoria ? Colors.greenAccent : (p.esEmpate ? Colors.amber : Colors.redAccent);
    const meses = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final fechaStr = '${p.fecha.day} ${meses[p.fecha.month - 1]} ${p.fecha.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorResultado.withValues(alpha: 0.25), width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: colorResultado.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colorResultado.withValues(alpha: 0.5)),
                ),
                child: Text(
                  '${p.golesFavor} – ${p.golesContra}',
                  style: TextStyle(color: colorResultado, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(
                    '$fechaStr  •  ${p.torneo}  •  $jugadoresPartido jugadores',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8)),
            child: Text(
              'Índice: ${sumaIndice >= 0 ? '+' : ''}$sumaIndice',
              style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirLeyendaColor(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}
