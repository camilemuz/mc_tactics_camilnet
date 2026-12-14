import 'package:flutter/material.dart';
import '../models/estadisticas.dart';

class PantallaGlobal extends StatelessWidget {
  final MotorEstadisticas motor;

  const PantallaGlobal({super.key, required this.motor});

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 750;
    final stats = motor.obtenerEstadisticasGlobales();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161922),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.public, color: Color(0xFFFFB800), size: 22),
            SizedBox(width: 8),
            Text(
              'ESTADÍSTICAS GLOBALES DEL EQUIPO',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.8),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(esMovil ? 14 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 4 KPIs Principales (exactamente como en Google Sheets)
            _construirBannerKpis(esMovil),
            const SizedBox(height: 18),

            // Tarjeta Calc_Insights (Hoja 12 Google Sheets)
            _construirTarjetaCalcInsights(esMovil),
            const SizedBox(height: 20),

            // Título de la tabla
            Row(
              children: [
                const Icon(Icons.table_chart, color: Color(0xFFFFB800), size: 20),
                const SizedBox(width: 8),
                Text(
                  'TOTALES Y PROMEDIOS POR PARÁMETRO — TODO EL EQUIPO',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: esMovil ? 13 : 15,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tabla o lista según tamaño de pantalla
            if (esMovil)
              _construirListaMovil(stats)
            else
              _construirTablaDesktop(stats),
          ],
        ),
      ),
    );
  }

  Widget _construirBannerKpis(bool esMovil) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final anchoCol = constraints.maxWidth / (esMovil ? 2 : 4);
          return Wrap(
            children: [
              _construirItemKpi('REGISTROS TOTALES', '${motor.totalRegistros}', const Color(0xFFFFB800), anchoCol),
              _construirItemKpi('JUGADORES DISTINTOS', '${motor.cantidadJugadoresDistintos}', Colors.lightBlueAccent, anchoCol),
              _construirItemKpi('ÍNDICE PROMEDIO EQUIPO', motor.indicePromedioPlantel.toStringAsFixed(2), Colors.greenAccent, anchoCol),
              _construirItemKpi('PARAM. MÁS ACTIVO (EQUIPO)', motor.parametroMasActivo, Colors.amberAccent, anchoCol),
            ],
          );
        },
      ),
    );
  }

  Widget _construirItemKpi(String label, String valor, Color color, double ancho) {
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
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTablaDesktop(List<ParametroGlobal> stats) {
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
            DataColumn(label: Text('TOTAL ACUMULADO'), numeric: true),
            DataColumn(label: Text('PROM. POR REGISTRO'), numeric: true),
            DataColumn(label: Text('MÁX EN 1 PARTIDO'), numeric: true),
            DataColumn(label: Text('REGISTROS CON ACCIÓN'), numeric: true),
            DataColumn(label: Text('% ACTIVO'), numeric: true),
            DataColumn(label: Text('EVALUACIÓN EQUIPO')),
          ],
          rows: stats.map((s) {
            return DataRow(cells: [
              DataCell(Text(s.parametro, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (s.esPositivo ? Colors.green : Colors.amber).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        s.esPositivo ? Icons.check_circle : Icons.warning_amber,
                        size: 13,
                        color: s.esPositivo ? Colors.greenAccent : const Color(0xFFFFB800),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        s.esPositivo ? 'Positivo' : 'Negativo',
                        style: TextStyle(
                          color: s.esPositivo ? Colors.greenAccent : const Color(0xFFFFB800),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(Text('${s.totalAcumulado}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              DataCell(Text(s.promPorRegistro.toStringAsFixed(2))),
              DataCell(Text('${s.maxEnUnPartido}')),
              DataCell(Text('${s.registrosConAccion}')),
              DataCell(Text('${s.porcentajeActivo.toStringAsFixed(1)}%')),
              DataCell(_construirBadgeEvaluacion(s.evaluacionEquipo)),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _construirListaMovil(List<ParametroGlobal> stats) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final s = stats[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF161922),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      s.parametro,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  _construirBadgeEvaluacion(s.evaluacionEquipo),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _construirDatoMovil('Total', '${s.totalAcumulado}', Colors.white),
                  _construirDatoMovil('Prom.', s.promPorRegistro.toStringAsFixed(2), Colors.lightBlueAccent),
                  _construirDatoMovil('Máx 1P', '${s.maxEnUnPartido}', const Color(0xFFFFB800)),
                  _construirDatoMovil('% Activo', '${s.porcentajeActivo.toStringAsFixed(1)}%', Colors.greenAccent),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _construirDatoMovil(String label, String valor, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        const SizedBox(height: 2),
        Text(valor, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _construirBadgeEvaluacion(String eval) {
    Color color;
    if (eval.contains('Bien controlado')) {
      color = Colors.greenAccent;
    } else if (eval.contains('Volumen medio') || eval.contains('Aceptable')) {
      color = const Color(0xFFFFB800);
    } else {
      color = Colors.redAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            eval,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _construirTarjetaCalcInsights(bool esMovil) {
    final efectividad = motor.efectividadTiroEquipo;
    final ratioRecup = motor.ratioRecuperacionesEquipo;
    final ratioRecPerd = motor.ratioRecupPerdidaEquipo;
    final ataque = motor.totalAccionesAtaque;
    final defensa = motor.totalAccionesDefensa;
    final errores = motor.totalErroresEquipo;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.insights, color: Color(0xFFFFB800), size: 20),
              const SizedBox(width: 8),
              const Text(
                'CALC_INSIGHTS — DINÁMICA TÁCTICA & PROPORCIONES',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'HOJA 12',
                  style: TextStyle(color: Color(0xFFFFB800), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final anchoItem = esMovil ? constraints.maxWidth : (constraints.maxWidth - 24) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  // KPI 1: Efectividad Ofensiva
                  Container(
                    width: anchoItem,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F131C),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EFECTIVIDAD OFENSIVA',
                          style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${efectividad.toStringAsFixed(1)}%',
                              style: const TextStyle(color: Colors.amberAccent, fontSize: 22, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Efectividad de Tiro',
                              style: TextStyle(color: Colors.white60, fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${motor.totalGolesEquipo} goles en ${motor.totalRematesEquipo} remates al arco',
                          style: const TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                      ],
                    ),
                  ),

                  // KPI 2: Balance de Posesión
                  Container(
                    width: anchoItem,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F131C),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BALANCE DE POSESIÓN',
                          style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${ratioRecup.toStringAsFixed(1)}%',
                              style: const TextStyle(color: Colors.greenAccent, fontSize: 22, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Ratio: ${ratioRecPerd.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.white60, fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${motor.totalRecuperacionesEquipo} recup. vs ${motor.totalPerdidasEquipo} pérdidas',
                          style: const TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                      ],
                    ),
                  ),

                  // KPI 3: Perfil de Juego Agrupado
                  Container(
                    width: anchoItem,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F131C),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PERFIL DE JUEGO AGRUPADO',
                          style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _construirMiniPilar('Ataque', '$ataque', const Color(0xFF00E5FF)),
                            _construirMiniPilar('Defensa', '$defensa', Colors.greenAccent),
                            _construirMiniPilar('Errores', '$errores', Colors.redAccent),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$ataque Ofensivas • $defensa Defensivas • $errores Errores',
                          style: const TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _construirMiniPilar(String label, String valor, Color color) {
    return Column(
      children: [
        Text(valor, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
      ],
    );
  }
}
