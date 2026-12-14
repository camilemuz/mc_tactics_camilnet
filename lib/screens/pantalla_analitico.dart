import 'package:flutter/material.dart';
import '../models/estadisticas.dart';

class PantallaAnalitico extends StatefulWidget {
  final MotorEstadisticas motor;

  const PantallaAnalitico({super.key, required this.motor});

  @override
  State<PantallaAnalitico> createState() => _PantallaAnaliticoState();
}

class _PantallaAnaliticoState extends State<PantallaAnalitico> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filtroTorneo = 'Todos';
  String _filtroPartidoId = 'todos';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 750;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161922),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.analytics, color: Color(0xFFFFB800), size: 22),
            SizedBox(width: 8),
            Text(
              'ANÁLISIS TÁCTICO POR LÍNEA Y ZONAS',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.8),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFFFB800),
          indicatorWeight: 3,
          labelColor: const Color(0xFFFFB800),
          unselectedLabelColor: Colors.white54,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.shield), text: 'Defensivo por Línea'),
            Tab(icon: Icon(Icons.sports_soccer), text: 'Ofensivo por Línea'),
            Tab(icon: Icon(Icons.grid_view), text: 'Zonas Tácticas (ZI/ZC/ZF)'),
          ],
        ),
      ),
      body: Column(
        children: [
          _construirBarraFiltros(esMovil),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _construirVistaDefensiva(esMovil),
                _construirVistaOfensiva(esMovil),
                _construirVistaZonas(esMovil),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirBarraFiltros(bool esMovil) {
    final partidosDisponibles = widget.motor.partidosFiltrados(torneo: _filtroTorneo);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF12141C),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_list, color: Color(0xFFFFB800), size: 18),
          const SizedBox(width: 8),
          // Filtro de Torneo
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _filtroTorneo,
              dropdownColor: const Color(0xFF161922),
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              items: widget.motor.torneosDisponibles.map((t) {
                return DropdownMenuItem(value: t, child: Text('Torneo: $t'));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _filtroTorneo = val;
                    _filtroPartidoId = 'todos';
                  });
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          // Filtro de Partido
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _filtroPartidoId,
                isExpanded: true,
                dropdownColor: const Color(0xFF161922),
                style: const TextStyle(color: Colors.white, fontSize: 12),
                items: [
                  const DropdownMenuItem(value: 'todos', child: Text('Partidos: Todo el Campeonato')),
                  ...partidosDisponibles.map((p) {
                    return DropdownMenuItem(
                      value: p.id,
                      child: Text('${p.nombre} (${p.golesFavor}-${p.golesContra})', overflow: TextOverflow.ellipsis),
                    );
                  }),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _filtroPartidoId = val);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. MÉTRICAS DEFENSIVAS POR LÍNEA
  // ---------------------------------------------------------------------------
  Widget _construirVistaDefensiva(bool esMovil) {
    final metricas = widget.motor.metricasDefensivasPorLinea(
      partidoId: _filtroPartidoId,
      torneo: _filtroTorneo,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(esMovil ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _construirHeaderModulo(
            'MÉTRICAS DEFENSIVAS POR LÍNEA',
            'Recuperaciones, pérdidas, pases incorrectos y faltas cometidas por cada línea posicional. Calcula el balance neto defensivo y el ratio Recuperaciones/Pérdidas.',
            Icons.shield,
            Colors.lightBlueAccent,
          ),
          const SizedBox(height: 16),

          // Tarjetas KPI de resumen por línea
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 550 ? 2 : 1);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: constraints.maxWidth > 900 ? 1.6 : 2.0,
                ),
                itemCount: metricas.length,
                itemBuilder: (context, index) {
                  final m = metricas[index];
                  final esPositivo = m.balanceDefensivo >= 0;
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161922),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: esPositivo ? Colors.greenAccent.withValues(alpha: 0.3) : Colors.redAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              m.linea.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E2333),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${m.jugadoresCantidad} jug.',
                                style: const TextStyle(color: Colors.white70, fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Balance Def.', style: TextStyle(color: Colors.white54, fontSize: 10)),
                                Text(
                                  '${esPositivo ? '+' : ''}${m.balanceDefensivo}',
                                  style: TextStyle(
                                    color: esPositivo ? Colors.greenAccent : Colors.redAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Ratio Rec/Perd', style: TextStyle(color: Colors.white54, fontSize: 10)),
                                Text(
                                  m.ratioRecupPerd.toStringAsFixed(2),
                                  style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          'Rec: ${m.recuperaciones} • Pérd: ${m.perdidasBalon} • P.Inc: ${m.pasesIncorrectos} • FC: ${m.faltasCometidas}',
                          style: const TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 20),

          // Tabla Completa Defensiva
          Container(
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
                  DataColumn(label: Text('LÍNEA')),
                  DataColumn(label: Text('RECUPERÓ (RB)'), numeric: true),
                  DataColumn(label: Text('PERDIÓ BALÓN (PB)'), numeric: true),
                  DataColumn(label: Text('PASES INC. (PI)'), numeric: true),
                  DataColumn(label: Text('FALTAS COM. (FC)'), numeric: true),
                  DataColumn(label: Text('BALANCE DEF.'), numeric: true),
                  DataColumn(label: Text('RATIO REC/PERD'), numeric: true),
                ],
                rows: [
                  ...metricas.map((m) {
                    final esPos = m.balanceDefensivo >= 0;
                    return DataRow(cells: [
                      DataCell(Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: esPos ? Colors.greenAccent : Colors.redAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${m.linea} (${m.posicionCodigo})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      )),
                      DataCell(Text('${m.recuperaciones}', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
                      DataCell(Text('${m.perdidasBalon}', style: const TextStyle(color: Colors.orangeAccent))),
                      DataCell(Text('${m.pasesIncorrectos}')),
                      DataCell(Text('${m.faltasCometidas}', style: const TextStyle(color: Colors.redAccent))),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (esPos ? Colors.green : Colors.red).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${esPos ? '+' : ''}${m.balanceDefensivo}',
                          style: TextStyle(color: esPos ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold),
                        ),
                      )),
                      DataCell(Text('${m.ratioRecupPerd.toStringAsFixed(2)}x', style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
                    ]);
                  }),
                  (() {
                    final totRec = metricas.fold<int>(0, (s, m) => s + m.recuperaciones);
                    final totPerd = metricas.fold<int>(0, (s, m) => s + m.perdidasBalon);
                    final totPi = metricas.fold<int>(0, (s, m) => s + m.pasesIncorrectos);
                    final totFc = metricas.fold<int>(0, (s, m) => s + m.faltasCometidas);
                    final totBal = totRec - totPerd;
                    final totRatio = totPerd > 0 ? totRec / totPerd : 0.0;
                    final esPos = totBal >= 0;
                    return DataRow(
                      color: WidgetStateProperty.all(const Color(0xFF1A2030)),
                      cells: [
                        const DataCell(Text('TOTAL EQUIPO', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
                        DataCell(Text('$totRec', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
                        DataCell(Text('$totPerd', style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold))),
                        DataCell(Text('$totPi', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataCell(Text('$totFc', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
                        DataCell(Text('${esPos ? '+' : ''}$totBal', style: TextStyle(color: esPos ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold))),
                        DataCell(Text('${totRatio.toStringAsFixed(2)}x', style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
                      ],
                    );
                  })(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Desglose de Jugadores por Línea
          const Text(
            'DESGLOSE DETALLADO POR JUGADOR',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.8),
          ),
          const SizedBox(height: 10),
          ...metricas.map((m) => _construirExpansionLineaDefensiva(m)),
        ],
      ),
    );
  }

  Widget _construirExpansionLineaDefensiva(MetricasDefensivasLinea m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: ExpansionTile(
        collapsedIconColor: Colors.white54,
        iconColor: const Color(0xFFFFB800),
        title: Text(
          '${m.linea} (${m.jugadores.length} jugadores)',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Text(
          'Balance: ${m.balanceDefensivo >= 0 ? '+' : ''}${m.balanceDefensivo} • Ratio: ${m.ratioRecupPerd.toStringAsFixed(2)}x',
          style: TextStyle(color: m.balanceDefensivo >= 0 ? Colors.greenAccent : Colors.redAccent, fontSize: 11),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              children: m.jugadores.map((j) {
                final balanceJug = j.rb - (j.pb + j.fc);
                final ratioJug = j.pb > 0 ? (j.rb / j.pb) : j.rb.toDouble();
                return Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12141C),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.red.shade900,
                            child: Text('#${j.jugador.dorsal}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          Text(j.jugador.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                      Row(
                        children: [
                          Text('Rec: ${j.rb} | Pérd: ${j.pb} | PI: ${j.pi} | FC: ${j.fc}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: (balanceJug >= 0 ? Colors.green : Colors.red).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Bal: ${balanceJug >= 0 ? '+' : ''}$balanceJug (${ratioJug.toStringAsFixed(1)}x)',
                              style: TextStyle(
                                color: balanceJug >= 0 ? Colors.greenAccent : Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. MÉTRICAS OFENSIVAS POR LÍNEA
  // ---------------------------------------------------------------------------
  Widget _construirVistaOfensiva(bool esMovil) {
    final metricas = widget.motor.metricasOfensivasPorLinea(
      partidoId: _filtroPartidoId,
      torneo: _filtroTorneo,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(esMovil ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _construirHeaderModulo(
            'MÉTRICAS OFENSIVAS POR LÍNEA',
            'Pases largos, habilitaciones, centros, remates al arco y goles. Calcula el ratio de conversión (Goles / Remates al Arco) de cada sector del campo.',
            Icons.sports_soccer,
            Colors.greenAccent,
          ),
          const SizedBox(height: 16),

          // Tarjetas KPI de resumen ofensivo
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 550 ? 2 : 1);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: constraints.maxWidth > 900 ? 1.6 : 2.0,
                ),
                itemCount: metricas.length,
                itemBuilder: (context, index) {
                  final m = metricas[index];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161922),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              m.linea.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${m.goles} goles',
                                style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Conversión', style: TextStyle(color: Colors.white54, fontSize: 10)),
                                Text(
                                  '${m.conversionRatio.toStringAsFixed(1)}%',
                                  style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Remates al Arco', style: TextStyle(color: Colors.white54, fontSize: 10)),
                                Text(
                                  '${m.remates}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          'PL: ${m.pasesLargos} • Hab: ${m.habilitaciones} • Centros: ${m.centros}',
                          style: const TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 20),

          // Tabla Completa Ofensiva
          Container(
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
                  DataColumn(label: Text('LÍNEA')),
                  DataColumn(label: Text('PASES LARGOS (PL)'), numeric: true),
                  DataColumn(label: Text('HABILITACIONES (HC)'), numeric: true),
                  DataColumn(label: Text('CENTROS (CE)'), numeric: true),
                  DataColumn(label: Text('REMATES AL ARCO (RA)'), numeric: true),
                  DataColumn(label: Text('GOLES (G)'), numeric: true),
                  DataColumn(label: Text('CONVERSIÓN %'), numeric: true),
                ],
                rows: [
                  ...metricas.map((m) {
                    return DataRow(cells: [
                      DataCell(Text('${m.linea} (${m.posicionCodigo})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      DataCell(Text('${m.pasesLargos}', style: const TextStyle(color: Colors.lightBlueAccent))),
                      DataCell(Text('${m.habilitaciones}', style: const TextStyle(color: Color(0xFFFFB800)))),
                      DataCell(Text('${m.centros}')),
                      DataCell(Text('${m.remates}', style: const TextStyle(fontWeight: FontWeight.bold))),
                      DataCell(Text('${m.goles}', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${m.conversionRatio.toStringAsFixed(1)}%',
                          style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
                        ),
                      )),
                    ]);
                  }),
                  (() {
                    final totPl = metricas.fold<int>(0, (s, m) => s + m.pasesLargos);
                    final totHc = metricas.fold<int>(0, (s, m) => s + m.habilitaciones);
                    final totCe = metricas.fold<int>(0, (s, m) => s + m.centros);
                    final totRa = metricas.fold<int>(0, (s, m) => s + m.remates);
                    final totG = metricas.fold<int>(0, (s, m) => s + m.goles);
                    final totConv = totRa > 0 ? (totG / totRa) * 100.0 : 0.0;
                    return DataRow(
                      color: WidgetStateProperty.all(const Color(0xFF1A2030)),
                      cells: [
                        const DataCell(Text('TOTAL EQUIPO', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
                        DataCell(Text('$totPl', style: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold))),
                        DataCell(Text('$totHc', style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
                        DataCell(Text('$totCe', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataCell(Text('$totRa', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        DataCell(Text('$totG', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
                        DataCell(Text('${totConv.toStringAsFixed(1)}%', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
                      ],
                    );
                  })(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Desglose de Jugadores Ofensivos
          const Text(
            'DESGLOSE DETALLADO POR JUGADOR',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.8),
          ),
          const SizedBox(height: 10),
          ...metricas.map((m) => _construirExpansionLineaOfensiva(m)),
        ],
      ),
    );
  }

  Widget _construirExpansionLineaOfensiva(MetricasOfensivasLinea m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: ExpansionTile(
        collapsedIconColor: Colors.white54,
        iconColor: const Color(0xFFFFB800),
        title: Text(
          '${m.linea} (${m.jugadores.length} jugadores)',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Text(
          'Goles: ${m.goles} • Remates: ${m.remates} • Conv.: ${m.conversionRatio.toStringAsFixed(1)}%',
          style: const TextStyle(color: Colors.greenAccent, fontSize: 11),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              children: m.jugadores.map((j) {
                final convJug = j.ra > 0 ? (j.g / j.ra) * 100 : (j.g > 0 ? 100.0 : 0.0);
                return Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12141C),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.red.shade900,
                            child: Text('#${j.jugador.dorsal}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          Text(j.jugador.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                      Row(
                        children: [
                          Text('PL: ${j.pl} | Hab: ${j.hc} | Cent: ${j.ce} | Rem: ${j.ra}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${j.g}G (${convJug.toStringAsFixed(0)}%)',
                              style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. BALANCE POR ZONAS TÁCTICAS (ZI / ZC / ZF)
  // ---------------------------------------------------------------------------
  Widget _construirVistaZonas(bool esMovil) {
    final zonas = widget.motor.metricasPorZona(
      partidoId: _filtroPartidoId,
      torneo: _filtroTorneo,
    );
    final filasTablaZonas = [
      ...zonas,
      ...widget.motor.resumenZonasTacticas(zonas),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(esMovil ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _construirHeaderModulo(
            'MÉTRICAS Y BALANCE POR ZONAS TÁCTICAS',
            'Evaluación táctica en 3 fases: Zona Inicial (ZI - Salida), Zona de Creación (ZC - Mediocampo) y Zona de Finalización (ZF - Definición).',
            Icons.grid_view,
            const Color(0xFFFFB800),
          ),
          const SizedBox(height: 16),

          // Representación visual de las 3 zonas
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFF161922),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                _construirPilarZonaVisual('ZONA INICIAL (ZI)', 'Salida & Recuperación', Colors.blueAccent, flex: 33),
                const VerticalDivider(width: 1, color: Colors.white24),
                _construirPilarZonaVisual('ZONA CREACIÓN (ZC)', 'Distribución & Gestación', const Color(0xFFFFB800), flex: 34),
                const VerticalDivider(width: 1, color: Colors.white24),
                _construirPilarZonaVisual('ZONA FINALIZACIÓN (ZF)', 'Ataque & Definición', Colors.greenAccent, flex: 33),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Tarjetas de cada zona con su diagnóstico
          ...zonas.map((z) => _construirTarjetaZona(z, esMovil)),

          const SizedBox(height: 20),

          // Tabla consolidada de Zonas
          Container(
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
                  DataColumn(label: Text('ZONA TÁCTICA')),
                  DataColumn(label: Text('RECUPERACIONES'), numeric: true),
                  DataColumn(label: Text('PÉRDIDAS'), numeric: true),
                  DataColumn(label: Text('BALANCE ZONAL'), numeric: true),
                  DataColumn(label: Text('RATIO REC/PERD'), numeric: true),
                  DataColumn(label: Text('% RECUP. TOTAL'), numeric: true),
                  DataColumn(label: Text('DIAGNÓSTICO TÁCTICO')),
                ],
                rows: filasTablaZonas.map((z) {
                  final esPos = z.balanceZonal >= 0;
                  final esResumen = z.codigo == 'TOTAL' || z.codigo == 'PRESION';
                  return DataRow(
                    color: esResumen ? WidgetStateProperty.all(const Color(0xFF1A2030)) : null,
                    cells: [
                    DataCell(Text(
                      z.zona,
                      style: TextStyle(
                        color: esResumen ? const Color(0xFFFFB800) : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )),
                    DataCell(Text('${z.recuperaciones}', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
                    DataCell(Text('${z.perdidas}', style: const TextStyle(color: Colors.orangeAccent))),
                    DataCell(Text(
                      '${esPos ? '+' : ''}${z.balanceZonal}',
                      style: TextStyle(color: esPos ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold),
                    )),
                    DataCell(Text('${z.ratioRecPerd.toStringAsFixed(2)}x', style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold))),
                    DataCell(Text('${z.porcentajeRecuperaciones.toStringAsFixed(1)}%')),
                    DataCell(Text(z.diagnosticoTactico, style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic))),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirPilarZonaVisual(String titulo, String subtitulo, Color color, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(titulo, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(subtitulo, style: const TextStyle(color: Colors.white54, fontSize: 10), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaZona(MetricasZonaTactica z, bool esMovil) {
    Color colorZona;
    if (z.codigo == 'ZI') {
      colorZona = Colors.lightBlueAccent;
    } else if (z.codigo == 'ZC') {
      colorZona = const Color(0xFFFFB800);
    } else {
      colorZona = Colors.greenAccent;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorZona.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorZona.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colorZona),
                    ),
                    child: Text(
                      z.codigo,
                      style: TextStyle(color: colorZona, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    z.zona,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${z.porcentajeRecuperaciones.toStringAsFixed(1)}% del total',
                  style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Métricas clave
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _construirStatItem('Recuperaciones', '${z.recuperaciones}', Colors.greenAccent),
              _construirStatItem('Pérdidas', '${z.perdidas}', Colors.orangeAccent),
              _construirStatItem('Balance Zonal', '${z.balanceZonal >= 0 ? '+' : ''}${z.balanceZonal}', z.balanceZonal >= 0 ? Colors.greenAccent : Colors.redAccent),
              _construirStatItem('Ratio Rec/Perd', '${z.ratioRecPerd.toStringAsFixed(2)}x', const Color(0xFFFFB800)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white10),
          const SizedBox(height: 6),

          // Diagnóstico táctico
          Row(
            children: [
              const Icon(Icons.psychology, color: Color(0xFFFFB800), size: 18),
              const SizedBox(width: 8),
              const Text('Diagnóstico Táctico: ', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
              Expanded(
                child: Text(
                  z.diagnosticoTactico,
                  style: TextStyle(color: colorZona, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirStatItem(String label, String valor, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        const SizedBox(height: 4),
        Text(valor, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _construirHeaderModulo(String titulo, String subtitulo, IconData icono, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          radius: 20,
          child: Icon(icono, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.8),
              ),
              const SizedBox(height: 4),
              Text(subtitulo, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
