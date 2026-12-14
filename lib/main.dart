import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'models/estadisticas.dart';
import 'screens/perfil_individual.dart';
import 'screens/pantalla_top10.dart';
import 'screens/pantalla_constancia.dart';
import 'screens/pantalla_analitico.dart';
import 'screens/pantalla_global.dart';
import 'screens/pantalla_plantel.dart';
import 'screens/pantalla_inicio.dart';
import 'screens/pantalla_registrar_partido.dart';
import 'widgets/mapa_calor_tactico.dart';
import 'widgets/app_feedback.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } catch (_) {
    // Si no hay conexión o configuración en la plataforma actual, la app corre con los datos integrados
  }
  runApp(const CamilnetApp());
}

class CamilnetApp extends StatelessWidget {
  const CamilnetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MC-Tactics by Camilnet',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090C12),
        canvasColor: const Color(0xFF131823),
        cardColor: const Color(0xFF131823),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFFD32F2F), // Rojo MC Emprender
          secondary: const Color(0xFFFFB800), // Dorado táctico
          tertiary: const Color(0xFF00E5FF), // Cian Camilnet
          surface: const Color(0xFF131823),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F131C),
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const ShellPrincipal(),
    );
  }
}

class ShellPrincipal extends StatefulWidget {
  const ShellPrincipal({super.key});

  @override
  State<ShellPrincipal> createState() => _ShellPrincipalState();
}

class _ShellPrincipalState extends State<ShellPrincipal> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final MotorEstadisticas _motor = MotorEstadisticas();
  int _indiceSeleccionado = 0;
  String? _perfilSeleccionadoId;

  @override
  void initState() {
    super.initState();
    _motor.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _mostrarSelectorRol() {
    final screenHeight = MediaQuery.of(context).size.height;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131823),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/images/logo_mc_tactics.png',
                        height: 32,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.shield, color: Colors.amber, size: 28),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'PERFIL DE ACCESO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Selecciona si deseas ver la información global o el seguimiento personal:',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 16),

                // Opción Entrenador
                ListTile(
                  tileColor: _motor.rolActual == RolUsuario.entrenador
                      ? const Color(0xFFD32F2F).withValues(alpha: 0.25)
                      : const Color(0xFF0F131C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: _motor.rolActual == RolUsuario.entrenador
                          ? const Color(0xFFD32F2F)
                          : Colors.white12,
                      width: 1.5,
                    ),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD32F2F).withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.military_tech, color: Color(0xFFD32F2F), size: 24),
                  ),
                  title: const Text(
                    'CUERPO TÉCNICO (VISTA TOTAL)',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  subtitle: const Text(
                    'Plantel completo, análisis zonal, constancia, mapa de calor y scouting.',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  onTap: () {
                    _motor.cambiarRol(RolUsuario.entrenador);
                    setState(() => _indiceSeleccionado = 0);
                    Navigator.pop(context);
                    AppFeedback.mostrarInfo(
                      context,
                      titulo: 'Modo Entrenador Activado',
                      mensaje: 'Acceso habilitado a todas las herramientas tácticas.',
                    );
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'O seleccionar jugador individual:',
                  style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                // Lista de jugadores
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _motor.registros.length,
                    itemBuilder: (context, index) {
                      final reg = _motor.registros[index];
                      final esSeleccionado = _motor.rolActual == RolUsuario.jugador &&
                          _motor.idJugadorSesion == reg.jugador.id;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          dense: true,
                          tileColor: esSeleccionado
                              ? const Color(0xFFFFB800).withValues(alpha: 0.2)
                              : const Color(0xFF0F131C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: esSeleccionado ? const Color(0xFFFFB800) : Colors.white10,
                            ),
                          ),
                          leading: CircleAvatar(
                            radius: 14,
                            backgroundColor: const Color(0xFFFFB800),
                            child: Text(
                              '#${reg.jugador.dorsal}',
                              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 10),
                            ),
                          ),
                          title: Text(
                            reg.jugador.nombre,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white10,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              reg.jugador.posicion,
                              style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          onTap: () {
                            _motor.cambiarRol(RolUsuario.jugador, jugadorId: reg.jugador.id);
                            setState(() => _indiceSeleccionado = 0);
                            Navigator.pop(context);
                            AppFeedback.mostrarExito(
                              context,
                              titulo: 'Perfil de ${reg.jugador.nombre}',
                              mensaje: 'Cargando estadísticas personalizadas de rendimiento.',
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _mostrarDialogoAcercaDe() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF131823),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo MC-Tactics
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/logo_mc_tactics.png',
                    height: 85,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.sports_soccer, size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'MC-TACTICS',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 1.5),
                ),
                const Text(
                  'SISTEMA OFICIAL DE SCOUTING & RENDIMIENTO',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFFFB800), fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white12),
                const SizedBox(height: 16),

                // Logo Camilnet
                Image.asset(
                  'assets/images/logo_camilnet.png',
                  height: 52,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.code, size: 40, color: Color(0xFF00E5FF)),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Desarrollado por Camilnet',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Text(
                  'Software Developer • Versión 1.0.3',
                  style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Plataforma integral sincronizada con Google Sheets y Google Cloud Firestore para análisis de rendimiento deportivo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 11),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CERRAR', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _mostrarDialogoGuiaUso() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF131823),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white12),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 650),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.menu_book, color: Color(0xFFFFB800), size: 24),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'GUÍA METODOLÓGICA DE SCOUTING (v3)',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Criterios oficiales y fórmulas del libro de cálculo de MC Emprender',
                  style: TextStyle(color: Color(0xFFFFB800), fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Divider(color: Colors.white12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '1. Criterios de Conteo',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '• Acciones Positivas (+): Pase Largo (PL), Habilitación Clave (HC), Remate al Arco (RA), Gol (G), Centro Efectivo (CE), Golpeo de Cabeza (GC) y Recuperaciones en 3 Zonas (ZI, ZC, ZF).\n'
                          '• Acciones Negativas (−): Pérdidas de Balón en 3 Zonas (ZI, ZC, ZF), Pases Incorrectos (PI) y Faltas Cometidas (FC).\n'
                          '• Faltas Recibidas (FR): Se registran como referencia disciplinaria sin sumar al índice neto directo.',
                          style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '2. Fórmula del Índice de Rendimiento',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F131C),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: const Text(
                            'Índice = Total Acciones Positivas (+) − Total Acciones Negativas (−)\n'
                            'Índice P90 = (Índice Total / Minutos Totales) × 90',
                            style: TextStyle(color: Color(0xFF00E5FF), fontFamily: 'monospace', fontSize: 11, height: 1.4),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '3. Niveles de Rendimiento del Jugador',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '• ⭐⭐⭐ ÉLITE: Promedio de Índice ≥ 8.0 por partido.\n'
                          '• ⭐⭐ BUENO: Promedio de Índice ≥ 4.0 y < 8.0.\n'
                          '• ⭐ REGULAR: Promedio de Índice < 4.0.',
                          style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '4. Zonas Tácticas Longitudinales',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '• ZI (Zona Inicial): Tercio defensivo / salida propia. Ratio ≥ 2.0: Salida Muy Segura.\n'
                          '• ZC (Zona de Creación): Mediocampo / progresión. Ratio ≥ 1.5: Dominio Central.\n'
                          '• ZF (Zona de Finalización): Tercio ofensivo / bloque alto. Recup ≥ 5: Presión Alta Asfixiante.\n'
                          '• Presión vs Salida: Recup(ZF) / Pérd(ZI) ≥ 1.5: Presión Dominante.',
                          style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFB800),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('ENTENDIDO', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;
    final esEscritorio = ancho >= 820;
    final esEntrenador = _motor.rolActual == RolUsuario.entrenador;
    final jugadorSesion = _motor.registroJugadorSesion;

    final churaReg = _motor.registros.where((r) => r.jugador.nombre.toUpperCase() == 'CHURA').firstOrNull;
    final perfilInicialReg = (_perfilSeleccionadoId != null
            ? _motor.registros.where((r) => r.jugador.id == _perfilSeleccionadoId).firstOrNull
            : null) ??
        churaReg ??
        _motor.registros.first;

    void navegarPorId(String moduloId) {
      const mapaEntrenador = {
        'inicio': 0,
        'registrar': 1,
        'plantel': 2,
        'tactico': 3,
        'perfiles': 4,
        'en_vivo': 5,
        'constancia': 6,
        'top10': 7,
        'globales': 8,
        'mapa': 9,
      };
      final idx = mapaEntrenador[moduloId];
      if (idx != null) setState(() => _indiceSeleccionado = idx);
    }

    // Todas las pantallas disponibles
    final List<_ItemModulo> todosLosModulos = esEntrenador
        ? [
            _ItemModulo(
              widget: PantallaInicio(
                motor: _motor,
                onAbrirPerfil: (reg) {
                  setState(() {
                    _perfilSeleccionadoId = reg.jugador.id;
                    _indiceSeleccionado = 4;
                  });
                },
                onNavegar: navegarPorId,
              ),
              label: 'Inicio',
              icon: Icons.home_rounded,
            ),
            _ItemModulo(
              widget: PantallaRegistrarPartido(motor: _motor),
              label: 'Registrar',
              icon: Icons.assignment_add,
            ),
            _ItemModulo(
              widget: PantallaPlantel(motor: _motor),
              label: 'Plantel',
              icon: Icons.groups_2_rounded,
            ),
            _ItemModulo(
              widget: PantallaAnalitico(motor: _motor),
              label: 'Táctico',
              icon: Icons.analytics_rounded,
            ),
            _ItemModulo(
              widget: PerfilIndividual(
                key: ValueKey('perfil_${perfilInicialReg.jugador.id}'),
                registroInicial: perfilInicialReg,
                todosLosRegistros: _motor.registros,
              ),
              label: 'Perfiles',
              icon: Icons.person_search_rounded,
            ),
            _ItemModulo(
              widget: PantallaScouting(motor: _motor),
              label: 'En Vivo',
              icon: Icons.sports_soccer_rounded,
            ),
            _ItemModulo(
              widget: PantallaConstancia(motor: _motor),
              label: 'Constancia',
              icon: Icons.show_chart_rounded,
            ),
            _ItemModulo(
              widget: PantallaTop10(motor: _motor),
              label: 'Top 10 / Fechas',
              icon: Icons.leaderboard_rounded,
            ),
            _ItemModulo(
              widget: PantallaGlobal(motor: _motor),
              label: 'Métricas Globales',
              icon: Icons.public_rounded,
            ),
            _ItemModulo(
              widget: MapaCalorTactico(motor: _motor),
              label: 'Mapa de Calor',
              icon: Icons.wb_sunny_rounded,
            ),
          ]
        : [
            _ItemModulo(
              widget: PerfilIndividual(
                registroInicial: jugadorSesion ?? (churaReg ?? _motor.registros.first),
                todosLosRegistros: _motor.registros,
                permitirCambioJugador: false,
              ),
              label: 'Mi Perfil',
              icon: Icons.person_rounded,
            ),
            _ItemModulo(
              widget: PantallaConstancia(motor: _motor),
              label: 'Constancia',
              icon: Icons.show_chart_rounded,
            ),
            _ItemModulo(
              widget: PantallaTop10(motor: _motor),
              label: 'Top 10',
              icon: Icons.leaderboard_rounded,
            ),
            _ItemModulo(
              widget: PantallaPlantel(motor: _motor),
              label: 'Plantel',
              icon: Icons.groups_2_rounded,
            ),
            _ItemModulo(
              widget: PantallaGlobal(motor: _motor),
              label: 'Globales',
              icon: Icons.public_rounded,
            ),
          ];

    if (_indiceSeleccionado >= todosLosModulos.length) {
      _indiceSeleccionado = 0;
    }

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0, top: 4.0, bottom: 4.0),
          child: InkWell(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/images/logo_mc_tactics.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.menu, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text(
                  'MC EMPRENDER',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFFB800), width: 0.8),
                  ),
                  child: const Text(
                    'TACTICS',
                    style: TextStyle(
                      color: Color(0xFFFFB800),
                      fontWeight: FontWeight.w900,
                      fontSize: 9,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                InkWell(
                  onTap: () => AppFeedback.mostrarDialogoDiagnostico(context, _motor),
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _motor.conectadoAFirebase ? const Color(0xFF00E676) : const Color(0xFFFFB800),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _motor.conectadoAFirebase ? 'En Vivo' : 'Caché',
                        style: TextStyle(
                          color: _motor.conectadoAFirebase ? const Color(0xFF00E676) : const Color(0xFFFFB800),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(' • ', style: TextStyle(color: Colors.white24, fontSize: 10)),
                InkWell(
                  onTap: _mostrarDialogoAcercaDe,
                  child: const Text(
                    'by Camilnet',
                    style: TextStyle(color: Color(0xFF00E5FF), fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Botón selector de rol
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: InkWell(
              onTap: _mostrarSelectorRol,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: esEntrenador
                      ? const Color(0xFFD32F2F).withValues(alpha: 0.2)
                      : const Color(0xFFFFB800).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: esEntrenador ? const Color(0xFFD32F2F) : const Color(0xFFFFB800),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      esEntrenador ? Icons.military_tech : Icons.person,
                      color: esEntrenador ? const Color(0xFFEF5350) : const Color(0xFFFFB800),
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      esEntrenador ? 'DT' : (jugadorSesion?.jugador.nombre.split(' ').first ?? 'JUGADOR'),
                      style: TextStyle(
                        color: esEntrenador ? Colors.white : const Color(0xFFFFB800),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 16),
                  ],
                ),
              ),
            ),
          ),
          // Botón de Guía Metodológica e Instrucciones (v3)
          IconButton(
            icon: const Icon(Icons.menu_book, color: Color(0xFFFFB800), size: 20),
            tooltip: 'Guía Metodológica e Instrucciones (v3)',
            onPressed: _mostrarDialogoGuiaUso,
          ),
          // Botón de ayuda/acerca de
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white70, size: 20),
            tooltip: 'Acerca de MC-Tactics',
            onPressed: _mostrarDialogoAcercaDe,
          ),
        ],
      ),

      // Drawer lateral moderno
      drawer: Drawer(
        backgroundColor: const Color(0xFF0F131C),
        child: Column(
          children: [
            // Cabecera con Logo de MC Emprender
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8B0000), Color(0xFF1B0508), Color(0xFF0F131C)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/logo_mc_tactics.png',
                      height: 85,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.sports_soccer, size: 70, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'MC EMPRENDER',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1.2),
                  ),
                  const Text(
                    'SISTEMA TÁCTICO & SCOUTING',
                    style: TextStyle(color: Color(0xFFFFB800), fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // Lista de Módulos
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                itemCount: todosLosModulos.length,
                itemBuilder: (context, i) {
                  final item = todosLosModulos[i];
                  final activo = _indiceSeleccionado == i;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: activo ? const Color(0xFFD32F2F).withValues(alpha: 0.25) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: activo ? const Color(0xFFD32F2F) : Colors.transparent),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        item.icon,
                        color: activo ? const Color(0xFFFFB800) : Colors.white70,
                        size: 22,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          color: activo ? Colors.white : Colors.white70,
                          fontWeight: activo ? FontWeight.bold : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                      onTap: () {
                        setState(() => _indiceSeleccionado = i);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),

            const Divider(color: Colors.white10, height: 1),

            // Diagnóstico rápido
            ListTile(
              dense: true,
              leading: Icon(
                _motor.conectadoAFirebase ? Icons.cloud_done : Icons.cloud_off,
                color: _motor.conectadoAFirebase ? const Color(0xFF00E676) : const Color(0xFFFFB800),
                size: 20,
              ),
              title: const Text('Estado de Conexión', style: TextStyle(color: Colors.white70, fontSize: 12)),
              subtitle: Text(
                _motor.conectadoAFirebase ? 'Sincronizado con Sheets' : 'Modo local',
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
              onTap: () {
                Navigator.pop(context);
                AppFeedback.mostrarDialogoDiagnostico(context, _motor);
              },
            ),

            // Guía Metodológica
            ListTile(
              dense: true,
              leading: const Icon(Icons.menu_book, color: Color(0xFFFFB800), size: 20),
              title: const Text('Guía Metodológica (v3)', style: TextStyle(color: Colors.white70, fontSize: 12)),
              subtitle: const Text('Criterios de conteo y fórmulas', style: TextStyle(color: Colors.white38, fontSize: 10)),
              onTap: () {
                Navigator.pop(context);
                _mostrarDialogoGuiaUso();
              },
            ),

            // Footer con Logo de Camilnet
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF090C12),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo_camilnet.png',
                    height: 38,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.code, color: Color(0xFF00E5FF)),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Camilnet Developer',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        Text(
                          'Soluciones de Software • v1.0.4',
                          style: TextStyle(color: Color(0xFF00E5FF), fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Cuerpo
      body: esEscritorio
          ? Row(
              children: [
                NavigationRail(
                  backgroundColor: const Color(0xFF0F131C),
                  selectedIndex: _indiceSeleccionado,
                  onDestinationSelected: (idx) => setState(() => _indiceSeleccionado = idx),
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(color: Color(0xFFFFB800)),
                  unselectedIconTheme: const IconThemeData(color: Colors.white54),
                  selectedLabelTextStyle: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 11),
                  unselectedLabelTextStyle: const TextStyle(color: Colors.white54, fontSize: 11),
                  destinations: todosLosModulos.map((item) {
                    return NavigationRailDestination(
                      icon: Icon(item.icon),
                      label: Text(item.label),
                    );
                  }).toList(),
                ),
                const VerticalDivider(width: 1, color: Colors.white10),
                Expanded(child: todosLosModulos[_indiceSeleccionado].widget),
              ],
            )
          : todosLosModulos[_indiceSeleccionado].widget,

      // Barra inferior para móviles: 4 pestañas clave + botón "Más..."
      bottomNavigationBar: !esEscritorio
          ? Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white10, width: 0.8)),
              ),
              child: NavigationBar(
                height: 62,
                backgroundColor: const Color(0xFF0F131C),
                indicatorColor: const Color(0xFFD32F2F).withValues(alpha: 0.3),
                selectedIndex: _indiceSeleccionado < 4 ? _indiceSeleccionado : 4,
                onDestinationSelected: (idx) {
                  if (idx == 4) {
                    _scaffoldKey.currentState?.openDrawer();
                  } else {
                    setState(() => _indiceSeleccionado = idx);
                  }
                },
                destinations: [
                  NavigationDestination(
                    icon: Icon(todosLosModulos[0].icon, size: 20),
                    label: todosLosModulos[0].label,
                  ),
                  NavigationDestination(
                    icon: Icon(todosLosModulos[1].icon, size: 20),
                    label: todosLosModulos[1].label,
                  ),
                  if (todosLosModulos.length > 2)
                    NavigationDestination(
                      icon: Icon(todosLosModulos[2].icon, size: 20),
                      label: todosLosModulos[2].label,
                    ),
                  if (todosLosModulos.length > 3)
                    NavigationDestination(
                      icon: Icon(todosLosModulos[3].icon, size: 20),
                      label: todosLosModulos[3].label,
                    ),
                  const NavigationDestination(
                    icon: Icon(Icons.grid_view_rounded, size: 20),
                    label: 'Más...',
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class _ItemModulo {
  final Widget widget;
  final String label;
  final IconData icon;

  _ItemModulo({required this.widget, required this.label, required this.icon});
}

// -----------------------------------------------------------------------------
// PANTALLA: SCOUTING EN VIVO (Cancha Reglamentaria de Solo Lectura con Heatmap)
// -----------------------------------------------------------------------------
class PantallaScouting extends StatefulWidget {
  final MotorEstadisticas motor;

  const PantallaScouting({super.key, required this.motor});

  @override
  State<PantallaScouting> createState() => _PantallaScoutingState();
}

class _PantallaScoutingState extends State<PantallaScouting> {
  late RegistroPartido _jugadorSeleccionado;

  @override
  void initState() {
    super.initState();
    _jugadorSeleccionado = widget.motor.registros.first;
  }

  @override
  Widget build(BuildContext context) {
    final esMovil = MediaQuery.of(context).size.width < 700;
    final eventosJugador = _jugadorSeleccionado.accionesEnVivo.isNotEmpty
        ? _jugadorSeleccionado.accionesEnVivo
        : widget.motor.eventosGlobales
            .where((e) => e.idJugador == _jugadorSeleccionado.jugador.id || e.idJugador == _jugadorSeleccionado.jugador.nombre)
            .toList();
    final posCount = eventosJugador.where((a) => a.esPositivo).length + _jugadorSeleccionado.totalPositivas;
    final negCount = eventosJugador.where((a) => !a.esPositivo).length + _jugadorSeleccionado.totalNegativas;
    final indice = posCount - negCount;

    final puntosRecuperacion = eventosJugador.where((e) => e.esPositivo).map((e) => Offset(e.x, e.y)).toList();
    final puntosPerdida = eventosJugador.where((e) => !e.esPositivo).map((e) => Offset(e.x, e.y)).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(esMovil ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector de Jugador Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF131823),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/images/logo_mc_tactics.png',
                        height: 28,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.sports_soccer, color: Colors.amber),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'SCOUTING EN VIVO',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F131C),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.5)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<RegistroPartido>(
                      value: _jugadorSeleccionado,
                      dropdownColor: const Color(0xFF1A1D28),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      items: widget.motor.registros.map((j) {
                        return DropdownMenuItem(value: j, child: Text(j.jugador.nombre));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _jugadorSeleccionado = val);
                          AppFeedback.mostrarInfo(
                            context,
                            titulo: 'Jugador Seleccionado',
                            mensaje: 'Mostrando datos consolidados de ${val.jugador.nombre}',
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tarjetas de Contador Rápido
          Row(
            children: [
              Expanded(child: _construirPillScouting('ACCIONES (+)', '+$posCount', const Color(0xFF00E676))),
              const SizedBox(width: 8),
              Expanded(child: _construirPillScouting('ACCIONES (-)', '-$negCount', const Color(0xFFFF3D57))),
              const SizedBox(width: 8),
              Expanded(child: _construirPillScouting('ÍNDICE NETO', '$indice', const Color(0xFFFFB800))),
            ],
          ),
          const SizedBox(height: 16),

          // Cancha con Mapa de Calor (Solo Lectura)
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF07140B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white30, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: CustomPaint(
                  painter: CanchaReglamentariaYCalorPainter(
                    recuperaciones: puntosRecuperacion,
                    perdidas: puntosPerdida,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Historial de eventos
          const Text(
            'REGISTRO DE ACCIONES CONSOLIDADAS',
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 8),
          eventosJugador.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131823),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: const Center(
                    child: Text(
                      'No hay acciones tácticas individuales registradas para este jugador',
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: eventosJugador.length,
                  itemBuilder: (context, i) {
                    final acc = eventosJugador.reversed.toList()[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131823),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            acc.esPositivo ? Icons.check_circle : Icons.cancel,
                            color: acc.esPositivo ? const Color(0xFF00E676) : const Color(0xFFFF3D57),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            acc.tipoAccion,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Fase: ${acc.fase}',
                              style: const TextStyle(color: Colors.white54, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _construirPillScouting(String titulo, String valor, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131823),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(titulo, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(valor, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 20)),
        ],
      ),
    );
  }
}
