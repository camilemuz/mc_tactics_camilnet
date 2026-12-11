import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/estadisticas.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Guarda una acción en la base de datos al momento de tocar la pantalla
  Future<void> registrarAccion(EventoTactico evento) async {
    await _db.collection('partidos').doc(evento.torneo).collection('eventos').add({
      'idJugador': evento.idJugador,
      'tipoAccion': evento.tipoAccion,
      'esPositivo': evento.esPositivo,
      'fase': evento.fase,
      'x': evento.x,
      'y': evento.y,
      'fecha': FieldValue.serverTimestamp(),
    });
  }

  // Lee los datos en tiempo real para alimentar el MotorEstadisticas
  Stream<QuerySnapshot> escucharEventos(String torneo) {
    return _db.collection('partidos').doc(torneo).collection('eventos').snapshots();
  }
}
