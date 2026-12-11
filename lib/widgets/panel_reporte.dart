import 'dart:io';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

class PanelReporteExportable extends StatefulWidget {
  final Widget dashboardStats; // El widget del gráfico o tabla que quieres capturar

  const PanelReporteExportable({super.key, required this.dashboardStats});

  @override
  State<PanelReporteExportable> createState() => _PanelReporteExportableState();
}

class _PanelReporteExportableState extends State<PanelReporteExportable> {
  // Controlador que toma la foto virtual de la pantalla
  final ScreenshotController screenshotController = ScreenshotController();

  void _capturarYCompartir() async {
    // 1. Toma la captura invisiblemente
    final imageBytes = await screenshotController.capture();
    if (imageBytes == null) return;

    // 2. Guarda la imagen temporalmente en el dispositivo
    final directory = await getApplicationDocumentsDirectory();
    final imagePath = await File('${directory.path}/Reporte_MC_Tactics.png').create();
    await imagePath.writeAsBytes(imageBytes);

    // 3. Abre el menú nativo para compartir (WhatsApp, Drive, Email)
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(imagePath.path)],
        text: '📊 Reporte de Rendimiento generado por MC-Tactics (Camilnet Software)',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Botón superior para generar el reporte
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade800,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.share, color: Colors.white),
            label: const Text(
              'EXPORTAR REPORTE',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            onPressed: _capturarYCompartir,
          ),
        ),
        // Área que será capturada en la imagen
        Expanded(
          child: Screenshot(
            controller: screenshotController,
            child: Container(
              color: Colors.black, // Fondo de la imagen exportada
              child: widget.dashboardStats, 
            ),
          ),
        ),
      ],
    );
  }
}
