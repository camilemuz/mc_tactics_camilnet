import 'package:flutter_test/flutter_test.dart';
import 'package:mc_tactics_camilnet/models/estadisticas.dart';

void main() {
  test('Prueba de cálculo de estadísticas de Jugador y RegistroPartido', () {
    final jugador = Jugador(id: 'j1', nombre: 'Lionel Messi', posicion: 'DEL', dorsal: 10);
    final reg = RegistroPartido(
      jugador: jugador,
      actuaciones: [
        ActuacionPartido(
          partidoId: 'p1',
          jugadorId: 'j1',
          minutosJugados: 90,
          g: 2,
          ra: 4,
          pb: 1,
        ),
        ActuacionPartido(
          partidoId: 'p2',
          jugadorId: 'j1',
          minutosJugados: 90,
          g: 0,
          ra: 0,
          pb: 0,
        ),
      ],
    );

    expect(reg.partidosJugados, 2);
    expect(reg.minutosJugados, 180);
    expect(reg.totalPositivas, 6);
    expect(reg.totalNegativas, 1);
    expect(reg.indice, 5);
    expect(reg.indiceNeto, 5);
    expect(reg.promMinPart, 90.0);
    expect(reg.indiceP90, 2.5);
    expect(reg.tasaConstancia, 50.0);

    // Verificación de radarStats de 10 vértices
    final radar = reg.radarStats;
    expect(radar.length, 10);
    expect(radar.containsKey('Pase Largo'), isTrue);
    expect(radar.containsKey('Habilitación'), isTrue);
    expect(radar.containsKey('Remate'), isTrue);
    expect(radar.containsKey('Centros'), isTrue);
    expect(radar.containsKey('Golpe Cab.'), isTrue);
    expect(radar.containsKey('Recuperación'), isTrue);
    expect(radar.containsKey('Pérd. Balón'), isTrue);
    expect(radar.containsKey('Pase Incorr.'), isTrue);
    expect(radar.containsKey('F. Cometidas'), isTrue);
    expect(radar.containsKey('F. Recibidas'), isTrue);

    expect(radar['Remate'], 4.0);
    expect(radar['Pérd. Balón'], 1.0);
  });
}
