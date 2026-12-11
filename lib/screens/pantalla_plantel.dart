import 'package:flutter/material.dart';
import '../models/estadisticas.dart';
import 'perfil_individual.dart';

class PantallaPlantel extends StatefulWidget {
  final MotorEstadisticas motor;

  const PantallaPlantel({super.key, required this.motor});

  @override
  State<PantallaPlantel> createState() => _PantallaPlantelState();
}

class _PantallaPlantelState extends State<PantallaPlantel> {
  String _filtroPosicion = 'Todos';
  String _textoBusqueda = '';
  int _columnaOrden = 17; // Por defecto ordenado por Índice / Tot Neto
  bool _ordenAscendente = false;

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 800;
    final totalMinutosEquipo = widget.motor.totalMinutosEquipo;

    // Filtrar y ordenar jugadores
    List<RegistroPartido> jugadores = widget.motor.registros.where((r) {
      final cumplePos = _filtroPosicion == 'Todos' || r.jugador.posicion.toUpperCase() == _filtroPosicion;
      final cumpleBusqueda = _textoBusqueda.isEmpty || r.jugador.nombre.toLowerCase().contains(_textoBusqueda.toLowerCase());
      return cumplePos && cumpleBusqueda;
    }).toList();

    _ordenarLista(jugadores, totalMinutosEquipo);

    // Encontrar máximos para el Heat Map
    final maximos = _calcularMaximos(widget.motor.registros);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161922),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.military_tech, color: Color(0xFFFFB800), size: 22),
            SizedBox(width: 8),
            Text(
              'COMPARATIVA DE RENDIMIENTO — PLANTEL COMPLETO',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.8),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Barra de Búsqueda y Filtros de Posición
          _construirBarraHerramientas(esMovil),

          // Tabla con Heat Map
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(esMovil ? 10 : 16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF161922),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    sortColumnIndex: _columnaOrden,
                    sortAscending: _ordenAscendente,
                    columnSpacing: 18,
                    horizontalMargin: 14,
                    headingRowHeight: 44,
                    dataRowMinHeight: 38,
                    dataRowMaxHeight: 42,
                    headingRowColor: WidgetStateProperty.all(const Color(0xFF1A1F2C)),
                    headingTextStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                    dataTextStyle: const TextStyle(color: Colors.white, fontSize: 11),
                    columns: [
                      DataColumn(label: const Text('JUGADOR'), onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('POS'), onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('PJ'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Pase Largo'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Habilitación'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Remate'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Goles'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Centros'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Golpes Cab.'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Recupera Balón'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Pérd. Balón'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('Pase Incorr.'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('F. Cometida'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('F. Recibidas'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('ÍNDICE /PART'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('ACC+ /PART'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('ACC- /PART'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('TOT NETO'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('MIN. TOTALES'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('PROM. MIN/PART'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('% MINUTOS'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                      DataColumn(label: const Text('ÍNDICE P90'), numeric: true, onSort: (col, asc) => _cambiarOrden(col, asc)),
                    ],
                    rows: jugadores.map((r) {
                      final pctMinutos = totalMinutosEquipo > 0 ? (r.minutosJugados / totalMinutosEquipo) * 100 : 0.0;
                      return DataRow(
                        cells: [
                          // 0. JUGADOR
                          DataCell(
                            InkWell(
                              onTap: () => _abrirPerfil(r),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 11,
                                    backgroundColor: Colors.red.shade900,
                                    child: Text(
                                      '#${r.jugador.dorsal}',
                                      style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    r.jugador.nombre,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.arrow_forward_ios, size: 10, color: Colors.white24),
                                ],
                              ),
                            ),
                          ),
                          // 1. POS
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _colorPorPosicion(r.jugador.posicion).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                r.jugador.posicion,
                                style: TextStyle(color: _colorPorPosicion(r.jugador.posicion), fontWeight: FontWeight.bold, fontSize: 10),
                              ),
                            ),
                          ),
                          // 2. PJ
                          DataCell(Text('${r.partidosJugados}', style: const TextStyle(fontWeight: FontWeight.bold))),
                          // 3. Pase Largo Prom
                          _celdaHeatMap(r.plProm, maximos['plProm']!, esPositivo: true),
                          // 4. Habilitación Prom
                          _celdaHeatMap(r.hcProm, maximos['hcProm']!, esPositivo: true),
                          // 5. Remate Prom
                          _celdaHeatMap(r.raProm, maximos['raProm']!, esPositivo: true),
                          // 6. Goles Prom
                          _celdaHeatMap(r.gProm, maximos['gProm']!, esPositivo: true),
                          // 7. Centros Prom
                          _celdaHeatMap(r.ceProm, maximos['ceProm']!, esPositivo: true),
                          // 8. Golpes Cab. Prom
                          _celdaHeatMap(r.gcProm, maximos['gcProm']!, esPositivo: true),
                          // 9. Recupera Balón Prom
                          _celdaHeatMap(r.rbProm, maximos['rbProm']!, esPositivo: true),
                          // 10. Pérd. Balón Prom
                          _celdaHeatMap(r.pbProm, maximos['pbProm']!, esPositivo: false),
                          // 11. Pase Incorr. Prom
                          _celdaHeatMap(r.piProm, maximos['piProm']!, esPositivo: false),
                          // 12. F. Cometida Prom
                          _celdaHeatMap(r.fcProm, maximos['fcProm']!, esPositivo: false),
                          // 13. F. Recibidas Prom
                          _celdaHeatMap(r.frProm, maximos['frProm']!, esPositivo: true),
                          // 14. ÍNDICE /PART
                          _celdaHeatMap(r.indicePromPlantel, maximos['indiceProm']!, esPositivo: r.indicePromPlantel >= 0),
                          // 15. ACC+ /PART
                          _celdaHeatMap(r.accPosPromPlantel, maximos['accPosProm']!, esPositivo: true),
                          // 16. ACC- /PART
                          _celdaHeatMap(r.accNegPromPlantel, maximos['accNegProm']!, esPositivo: false),
                          // 17. TOT NETO
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: (r.indice >= 0 ? Colors.green : Colors.red).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${r.indice >= 0 ? '+' : ''}${r.indice}',
                                style: TextStyle(
                                  color: r.indice >= 0 ? Colors.greenAccent : Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          // 18. MIN. TOTALES
                          DataCell(Text('${r.minutosJugados}', style: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold))),
                          // 19. PROM. MIN/PART
                          DataCell(Text(r.promMinPart.toStringAsFixed(1))),
                          // 20. % MINUTOS
                          DataCell(Text('${pctMinutos.toStringAsFixed(2)}%')),
                          // 21. ÍNDICE P90
                          DataCell(
                            Text(
                              r.indiceP90.toStringAsFixed(2),
                              style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirBarraHerramientas(bool esMovil) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF12141C),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          // Campo de búsqueda
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 38,
              child: TextField(
                onChanged: (v) => setState(() => _textoBusqueda = v),
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Buscar jugador...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFFFB800), size: 18),
                  contentPadding: EdgeInsets.zero,
                  filled: true,
                  fillColor: const Color(0xFF161922),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.white12),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Filtro por posición
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Todos', 'POR', 'DEF', 'MED', 'DEL'].map((pos) {
                final esActivo = _filtroPosicion == pos;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    label: Text(pos, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: esActivo ? Colors.black : Colors.white70)),
                    selected: esActivo,
                    selectedColor: const Color(0xFFFFB800),
                    backgroundColor: const Color(0xFF161922),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    onSelected: (sel) {
                      if (sel) setState(() => _filtroPosicion = pos);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  DataCell _celdaHeatMap(double valor, double maxVal, {required bool esPositivo}) {
    final intensidad = maxVal > 0 ? (valor.abs() / maxVal).clamp(0.0, 1.0) : 0.0;
    Color colorFondo = Colors.transparent;

    if (valor > 0) {
      if (esPositivo) {
        colorFondo = Colors.green.withValues(alpha: 0.10 + (intensidad * 0.35));
      } else {
        colorFondo = Colors.red.withValues(alpha: 0.10 + (intensidad * 0.35));
      }
    }

    final str = valor == valor.roundToDouble() ? valor.toStringAsFixed(0) : valor.toStringAsFixed(2);

    return DataCell(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: colorFondo,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          str,
          style: TextStyle(
            fontWeight: valor > 0 ? FontWeight.bold : FontWeight.normal,
            color: valor > 0 ? Colors.white : Colors.white38,
          ),
        ),
      ),
    );
  }

  Map<String, double> _calcularMaximos(List<RegistroPartido> lista) {
    double maxDe(double Function(RegistroPartido) fn) {
      if (lista.isEmpty) return 1.0;
      final maxVal = lista.map(fn).reduce((a, b) => a > b ? a : b);
      return maxVal > 0 ? maxVal : 1.0;
    }

    return {
      'plProm': maxDe((r) => r.plProm),
      'hcProm': maxDe((r) => r.hcProm),
      'raProm': maxDe((r) => r.raProm),
      'gProm': maxDe((r) => r.gProm),
      'ceProm': maxDe((r) => r.ceProm),
      'gcProm': maxDe((r) => r.gcProm),
      'rbProm': maxDe((r) => r.rbProm),
      'pbProm': maxDe((r) => r.pbProm),
      'piProm': maxDe((r) => r.piProm),
      'fcProm': maxDe((r) => r.fcProm),
      'frProm': maxDe((r) => r.frProm),
      'indiceProm': maxDe((r) => r.indicePromPlantel.abs()),
      'accPosProm': maxDe((r) => r.accPosPromPlantel),
      'accNegProm': maxDe((r) => r.accNegPromPlantel),
    };
  }

  void _cambiarOrden(int columna, bool ascendente) {
    setState(() {
      _columnaOrden = columna;
      _ordenAscendente = ascendente;
    });
  }

  void _ordenarLista(List<RegistroPartido> lista, int totalMinutosEquipo) {
    lista.sort((a, b) {
      num valA = 0;
      num valB = 0;
      switch (_columnaOrden) {
        case 0:
          return _ordenAscendente ? a.jugador.nombre.compareTo(b.jugador.nombre) : b.jugador.nombre.compareTo(a.jugador.nombre);
        case 1:
          return _ordenAscendente ? a.jugador.posicion.compareTo(b.jugador.posicion) : b.jugador.posicion.compareTo(a.jugador.posicion);
        case 2:
          valA = a.partidosJugados; valB = b.partidosJugados; break;
        case 3:
          valA = a.plProm; valB = b.plProm; break;
        case 4:
          valA = a.hcProm; valB = b.hcProm; break;
        case 5:
          valA = a.raProm; valB = b.raProm; break;
        case 6:
          valA = a.gProm; valB = b.gProm; break;
        case 7:
          valA = a.ceProm; valB = b.ceProm; break;
        case 8:
          valA = a.gcProm; valB = b.gcProm; break;
        case 9:
          valA = a.rbProm; valB = b.rbProm; break;
        case 10:
          valA = a.pbProm; valB = b.pbProm; break;
        case 11:
          valA = a.piProm; valB = b.piProm; break;
        case 12:
          valA = a.fcProm; valB = b.fcProm; break;
        case 13:
          valA = a.frProm; valB = b.frProm; break;
        case 14:
          valA = a.indicePromPlantel; valB = b.indicePromPlantel; break;
        case 15:
          valA = a.accPosPromPlantel; valB = b.accPosPromPlantel; break;
        case 16:
          valA = a.accNegPromPlantel; valB = b.accNegPromPlantel; break;
        case 17:
          valA = a.indice; valB = b.indice; break;
        case 18:
          valA = a.minutosJugados; valB = b.minutosJugados; break;
        case 19:
          valA = a.promMinPart; valB = b.promMinPart; break;
        case 20:
          valA = a.porcentajeMinutos(totalMinutosEquipo); valB = b.porcentajeMinutos(totalMinutosEquipo); break;
        case 21:
          valA = a.indiceP90; valB = b.indiceP90; break;
      }
      return _ordenAscendente ? valA.compareTo(valB) : valB.compareTo(valA);
    });
  }

  Color _colorPorPosicion(String pos) {
    switch (pos.toUpperCase()) {
      case 'POR': return Colors.amber;
      case 'DEF': return Colors.lightBlueAccent;
      case 'MED': return Colors.purpleAccent;
      case 'DEL': return Colors.greenAccent;
      default: return Colors.white54;
    }
  }

  void _abrirPerfil(RegistroPartido r) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PerfilIndividual(
          registroInicial: r,
          todosLosRegistros: widget.motor.registros,
        ),
      ),
    );
  }
}
