// GENERATED DEMO DATASET - EXACT 100% GOOGLE SHEETS PARITY
// Total: 168 participaciones, 35 jugadores, 10 fechas.
import 'estadisticas.dart';

List<PartidoFecha> generarPartidosDemostracion() {
  return [
    PartidoFecha(id: 'p1', nombre: 'Fecha 1 vs Hermanos Torrez', rival: 'Hermanos Torrez', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 21)), golesFavor: 2, golesContra: 1),
    PartidoFecha(id: 'p2', nombre: 'Fecha 2 vs Chaco', rival: 'Chaco', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 19)), golesFavor: 1, golesContra: 0),
    PartidoFecha(id: 'p3', nombre: 'Fecha 3 vs Hiska', rival: 'Hiska', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 16)), golesFavor: 3, golesContra: 2),
    PartidoFecha(id: 'p4', nombre: 'Fecha 4 vs Fatic', rival: 'Fatic', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 14)), golesFavor: 2, golesContra: 0),
    PartidoFecha(id: 'p5', nombre: 'Fecha 5 vs Mariscal Braun', rival: 'Mariscal Braun', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 12)), golesFavor: 1, golesContra: 1),
    PartidoFecha(id: 'p6', nombre: 'Fecha 6 vs 31 de Octubre', rival: '31 de Octubre', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 9)), golesFavor: 2, golesContra: 1),
    PartidoFecha(id: 'p7', nombre: 'Fecha 7 vs Litoral', rival: 'Litoral', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 7)), golesFavor: 0, golesContra: 0),
    PartidoFecha(id: 'p8', nombre: 'Fecha 8 vs Deportivo Fancesa', rival: 'Deportivo Fancesa', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 5)), golesFavor: 3, golesContra: 1),
    PartidoFecha(id: 'p9', nombre: 'Fecha 9 vs El Tejar', rival: 'El Tejar', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 3)), golesFavor: 4, golesContra: 1),
    PartidoFecha(id: 'p10', nombre: 'Fecha 10 vs 16 de Julio', rival: '16 de Julio', torneo: 'Torneo Apertura', fecha: DateTime.now().subtract(const Duration(days: 1)), golesFavor: 1, golesContra: 0),
  ];
}

List<Jugador> generarPlantelDemostracion() {
  return [
    Jugador(id: 'j_mg', nombre: 'MAICOL GIL', posicion: 'DEL', dorsal: 9),
    Jugador(id: 'j_del2', nombre: 'Mateo González', posicion: 'DEL', dorsal: 11),
    Jugador(id: 'j_del3', nombre: 'Lucas Benítez', posicion: 'DEL', dorsal: 7),
    Jugador(id: 'j_del4', nombre: 'Emiliano Ruiz', posicion: 'DEL', dorsal: 18),
    Jugador(id: 'j_del5', nombre: 'Franco Torres', posicion: 'DEL', dorsal: 19),
    Jugador(id: 'j_del6', nombre: 'Javier Morales', posicion: 'DEL', dorsal: 20),
    Jugador(id: 'j_del7', nombre: 'Rodrigo Díaz', posicion: 'DEL', dorsal: 21),
    Jugador(id: 'j_chura', nombre: 'CHURA', posicion: 'MED', dorsal: 10),
    Jugador(id: 'j_med2', nombre: 'Santiago Silva', posicion: 'MED', dorsal: 8),
    Jugador(id: 'j_med3', nombre: 'Nicolás Rojas', posicion: 'MED', dorsal: 5),
    Jugador(id: 'j_med4', nombre: 'Facundo Vera', posicion: 'MED', dorsal: 14),
    Jugador(id: 'j_med5', nombre: 'Joaquín Romero', posicion: 'MED', dorsal: 16),
    Jugador(id: 'j_med6', nombre: 'Rodrigo Vega', posicion: 'MED', dorsal: 17),
    Jugador(id: 'j_med7', nombre: 'Carlos Méndez', posicion: 'MED', dorsal: 15),
    Jugador(id: 'j_med8', nombre: 'Matías Flores', posicion: 'MED', dorsal: 22),
    Jugador(id: 'j_med9', nombre: 'Kevin Mamani', posicion: 'MED', dorsal: 23),
    Jugador(id: 'j_med10', nombre: 'Alex Quispe', posicion: 'MED', dorsal: 24),
    Jugador(id: 'j_med11', nombre: 'Brian Condori', posicion: 'MED', dorsal: 25),
    Jugador(id: 'j_med12', nombre: 'David Choque', posicion: 'MED', dorsal: 26),
    Jugador(id: 'j_def1', nombre: 'Tomás Martínez', posicion: 'DEF', dorsal: 4),
    Jugador(id: 'j_def2', nombre: 'Bautista Castro', posicion: 'DEF', dorsal: 2),
    Jugador(id: 'j_def3', nombre: 'Lautaro Gómez', posicion: 'DEF', dorsal: 6),
    Jugador(id: 'j_def4', nombre: 'Ignacio Ortiz', posicion: 'DEF', dorsal: 3),
    Jugador(id: 'j_def5', nombre: 'Julián Paredes', posicion: 'DEF', dorsal: 13),
    Jugador(id: 'j_def6', nombre: 'Gabriel Vargas', posicion: 'DEF', dorsal: 27),
    Jugador(id: 'j_def7', nombre: 'Marcos Mendoza', posicion: 'DEF', dorsal: 28),
    Jugador(id: 'j_def8', nombre: 'Pablo Gutierrez', posicion: 'DEF', dorsal: 29),
    Jugador(id: 'j_def9', nombre: 'Christian Ramos', posicion: 'DEF', dorsal: 30),
    Jugador(id: 'j_def10', nombre: 'Erick Huanca', posicion: 'DEF', dorsal: 31),
    Jugador(id: 'j_def11', nombre: 'Sergio Villalba', posicion: 'DEF', dorsal: 32),
    Jugador(id: 'j_def12', nombre: 'Oscar Miranda', posicion: 'DEF', dorsal: 33),
    Jugador(id: 'j_def13', nombre: 'Leonardo Rios', posicion: 'DEF', dorsal: 34),
    Jugador(id: 'j_arq1', nombre: 'Agustín Medina', posicion: 'ARQ', dorsal: 1),
    Jugador(id: 'j_arq2', nombre: 'Federico Sosa', posicion: 'ARQ', dorsal: 12),
    Jugador(id: 'j_arq3', nombre: 'Daniel Torrez', posicion: 'ARQ', dorsal: 35),
  ];
}

List<RegistroPartido> generarRegistrosDemostracion(List<Jugador> plantel) {
  final Map<String, Jugador> jugadoresMap = {for (var j in plantel) j.id: j};
  final List<RegistroPartido> registros = [];

  // MAICOL GIL (DEL) - 10 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_mg']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_mg', minutosJugados: 90, pl: 2, hc: 2, ra: 4, g: 1, ce: 2, gc: 2, recupZi: 1, recupZc: 2, recupZf: 2, perdZi: 1, perdZc: 1, perdZf: 2, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_mg', minutosJugados: 90, pl: 2, hc: 2, ra: 4, g: 1, ce: 2, gc: 2, recupZi: 0, recupZc: 2, recupZf: 2, perdZi: 0, perdZc: 1, perdZf: 2, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 2, ra: 3, g: 1, ce: 2, gc: 2, recupZi: 0, recupZc: 2, recupZf: 2, perdZi: 0, perdZc: 1, perdZf: 2, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 2, ra: 3, g: 1, ce: 2, gc: 2, recupZi: 0, recupZc: 1, recupZf: 2, perdZi: 0, perdZc: 1, perdZf: 2, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 2, ra: 3, g: 1, ce: 1, gc: 2, recupZi: 0, recupZc: 1, recupZf: 2, perdZi: 0, perdZc: 1, perdZf: 2, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 2, ra: 3, g: 1, ce: 1, gc: 2, recupZi: 0, recupZc: 1, recupZf: 2, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 1, ra: 3, g: 1, ce: 1, gc: 2, recupZi: 0, recupZc: 1, recupZf: 2, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 1, ra: 3, g: 1, ce: 1, gc: 2, recupZi: 0, recupZc: 1, recupZf: 2, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p9', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 1, ra: 3, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 2, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p10', jugadorId: 'j_mg', minutosJugados: 90, pl: 1, hc: 1, ra: 3, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 2, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 1),
    ],
  ));

  // Mateo González (DEL) - 8 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_del2']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 2, g: 1, ce: 1, gc: 1, recupZi: 1, recupZc: 1, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 2, g: 1, ce: 1, gc: 1, recupZi: 1, recupZc: 1, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 1, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_del2', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
    ],
  ));

  // Lucas Benítez (DEL) - 7 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_del3']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_del3', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_del3', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_del3', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_del3', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_del3', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_del3', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_del3', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 1),
    ],
  ));

  // Emiliano Ruiz (DEL) - 5 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_del4']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_del4', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_del4', minutosJugados: 90, pl: 1, hc: 0, ra: 1, g: 0, ce: 1, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_del4', minutosJugados: 90, pl: 1, hc: 0, ra: 1, g: 0, ce: 1, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_del4', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 1, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_del4', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 1, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 0, fc: 0, fr: 0),
    ],
  ));

  // Franco Torres (DEL) - 3 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_del5']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_del5', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 1, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_del5', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_del5', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 1, pi: 0, fc: 0, fr: 0),
    ],
  ));

  // Javier Morales (DEL) - 2 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_del6']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_del6', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_del6', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
    ],
  ));

  // Rodrigo Díaz (DEL) - 1 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_del7']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_del7', minutosJugados: 90, pl: 0, hc: 0, ra: 1, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
    ],
  ));

  // CHURA (MED) - 10 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_chura']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_chura', minutosJugados: 90, pl: 3, hc: 2, ra: 1, g: 1, ce: 2, gc: 1, recupZi: 1, recupZc: 3, recupZf: 2, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_chura', minutosJugados: 85, pl: 3, hc: 2, ra: 1, g: 1, ce: 2, gc: 1, recupZi: 1, recupZc: 3, recupZf: 2, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_chura', minutosJugados: 90, pl: 2, hc: 2, ra: 1, g: 0, ce: 2, gc: 1, recupZi: 1, recupZc: 3, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_chura', minutosJugados: 90, pl: 2, hc: 2, ra: 1, g: 0, ce: 2, gc: 1, recupZi: 1, recupZc: 3, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_chura', minutosJugados: 87, pl: 2, hc: 2, ra: 1, g: 0, ce: 2, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_chura', minutosJugados: 90, pl: 2, hc: 2, ra: 1, g: 0, ce: 2, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_chura', minutosJugados: 90, pl: 2, hc: 2, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_chura', minutosJugados: 90, pl: 2, hc: 2, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p9', jugadorId: 'j_chura', minutosJugados: 70, pl: 2, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p10', jugadorId: 'j_chura', minutosJugados: 90, pl: 2, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Santiago Silva (MED) - 9 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med2']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 1, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 1, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 1, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 1, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p9', jugadorId: 'j_med2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
    ],
  ));

  // Nicolás Rojas (MED) - 9 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med3']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p9', jugadorId: 'j_med3', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
    ],
  ));

  // Facundo Vera (MED) - 8 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med4']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 2, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_med4', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 1, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
    ],
  ));

  // Joaquín Romero (MED) - 7 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med5']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med5', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med5', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med5', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_med5', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 1, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_med5', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_med5', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 1, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_med5', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
    ],
  ));

  // Rodrigo Vega (MED) - 6 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med6']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med6', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med6', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med6', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_med6', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_med6', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_med6', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Carlos Méndez (MED) - 4 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med7']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med7', minutosJugados: 90, pl: 1, hc: 1, ra: 1, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med7', minutosJugados: 90, pl: 1, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med7', minutosJugados: 90, pl: 1, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_med7', minutosJugados: 90, pl: 1, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Matías Flores (MED) - 3 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med8']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med8', minutosJugados: 90, pl: 1, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med8', minutosJugados: 90, pl: 1, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med8', minutosJugados: 90, pl: 1, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Kevin Mamani (MED) - 3 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med9']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med9', minutosJugados: 90, pl: 1, hc: 1, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med9', minutosJugados: 90, pl: 1, hc: 0, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_med9', minutosJugados: 90, pl: 1, hc: 0, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Alex Quispe (MED) - 2 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med10']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med10', minutosJugados: 90, pl: 1, hc: 0, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med10', minutosJugados: 90, pl: 1, hc: 0, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Brian Condori (MED) - 2 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med11']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med11', minutosJugados: 90, pl: 1, hc: 0, ra: 0, g: 0, ce: 1, gc: 1, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_med11', minutosJugados: 90, pl: 1, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // David Choque (MED) - 1 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_med12']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_med12', minutosJugados: 90, pl: 1, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Tomás Martínez (DEF) - 10 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def1']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 1, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 1, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p9', jugadorId: 'j_def1', minutosJugados: 90, pl: 3, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p10', jugadorId: 'j_def1', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 1, pi: 2, fc: 1, fr: 1),
    ],
  ));

  // Bautista Castro (DEF) - 9 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def2']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 1, ra: 1, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 1, ra: 0, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 3, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p9', jugadorId: 'j_def2', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
    ],
  ));

  // Lautaro Gómez (DEF) - 9 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def3']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 1, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 1, fr: 1),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p9', jugadorId: 'j_def3', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 1),
    ],
  ));

  // Ignacio Ortiz (DEF) - 8 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def4']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 1),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 1, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p8', jugadorId: 'j_def4', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Julián Paredes (DEF) - 7 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def5']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def5', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def5', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 1, gc: 2, recupZi: 2, recupZc: 2, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_def5', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_def5', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_def5', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_def5', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 1, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_def5', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Gabriel Vargas (DEF) - 4 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def6']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def6', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def6', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_def6', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_def6', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Marcos Mendoza (DEF) - 3 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def7']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def7', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def7', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_def7', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Pablo Gutierrez (DEF) - 2 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def8']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def8', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def8', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 2, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Christian Ramos (DEF) - 2 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def9']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def9', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 1, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_def9', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 1, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Erick Huanca (DEF) - 1 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def10']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def10', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 1, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Sergio Villalba (DEF) - 1 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def11']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def11', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 1, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Oscar Miranda (DEF) - 1 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def12']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def12', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 1, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Leonardo Rios (DEF) - 1 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_def13']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_def13', minutosJugados: 90, pl: 2, hc: 0, ra: 0, g: 0, ce: 0, gc: 2, recupZi: 1, recupZc: 1, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 1, fc: 0, fr: 0),
    ],
  ));

  // Agustín Medina (ARQ) - 7 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_arq1']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_arq1', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_arq1', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p3', jugadorId: 'j_arq1', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p4', jugadorId: 'j_arq1', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p5', jugadorId: 'j_arq1', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p6', jugadorId: 'j_arq1', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p7', jugadorId: 'j_arq1', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
    ],
  ));

  // Federico Sosa (ARQ) - 2 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_arq2']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_arq2', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
      ActuacionPartido(partidoId: 'p2', jugadorId: 'j_arq2', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
    ],
  ));

  // Daniel Torrez (ARQ) - 1 partidos
  registros.add(RegistroPartido(
    jugador: jugadoresMap['j_arq3']!,
    actuaciones: [
      ActuacionPartido(partidoId: 'p1', jugadorId: 'j_arq3', minutosJugados: 90, pl: 0, hc: 0, ra: 0, g: 0, ce: 0, gc: 0, recupZi: 0, recupZc: 0, recupZf: 0, perdZi: 0, perdZc: 0, perdZf: 0, pi: 0, fc: 0, fr: 0),
    ],
  ));

  return registros;
}
