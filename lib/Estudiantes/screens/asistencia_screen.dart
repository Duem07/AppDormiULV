import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AsistenciaScreen extends StatefulWidget {
  const AsistenciaScreen({super.key});

  @override
  State<AsistenciaScreen> createState() => _AsistenciaScreenState();
}

class _AsistenciaScreenState extends State<AsistenciaScreen> {
  bool mostrandoQR = false;
  bool _yaNotifiqueEsteCodigo = false;
  String actividadSeleccionada = '';
  final MobileScannerController _scannerController = MobileScannerController();

  late final String fechaActual;
  late final String diaSemana;

  // Datos de ejemplo
  final String nombreUsuario = 'Duilio Emiliano Ortega Cardona';
  final String carrera = 'Ingeniería en desarrollo de software';

  @override
  void initState() {
    super.initState();
    final hoy = DateTime.now();
    fechaActual = DateFormat('dd/MM/yyyy').format(hoy);
    diaSemana = toTitle(DateFormat('EEEE', 'es').format(hoy));
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Asistencia'),
        centerTitle: true,
      ),
      // Usamos un ListView para asegurar que todo quepa en pantallas pequeñas
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildUserCard(context),
          const SizedBox(height: 20),
          // Si ya se escaneó un código, mostramos la confirmación
          if (actividadSeleccionada.isNotEmpty)
            _buildConfirmacion(Theme.of(context).textTheme.bodyMedium?.color)
          // Si no, mostramos la tarjeta de acción para escanear
          else
            _buildActionCard(context),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildUserHeader(context),
            const Divider(height: 24, thickness: 1),
            _buildInfoRow(Icons.calendar_today_outlined, 'Fecha actual', fechaActual),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.event_note_outlined, 'Día', diaSemana),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            if (!mostrandoQR) ...[
              Text(
                'Registro de Asistencia',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Presiona el botón para escanear el código QR y registrar tu asistencia.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildBotonQR(context),
            ] else
              _buildQRScanner(context),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            nombreUsuario[0],
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nombreUsuario, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(carrera, style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Text('$label:', style: Theme.of(context).textTheme.bodyMedium),
        const Spacer(),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildBotonQR(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => setState(() => mostrandoQR = true),
      icon: const Icon(Icons.qr_code_scanner),
      label: const Text('Escanear código QR'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildQRScanner(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        Container(
          height: 320,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primary.withOpacity(0.3)),
          ),
          child: Stack(
            children: [
              MobileScanner(
                controller: _scannerController,
                onDetect: (capture) {
                  final barcode = capture.barcodes.isNotEmpty ? capture.barcodes.first : null;
                  final valor = barcode?.rawValue;
                  if (valor == null || _yaNotifiqueEsteCodigo) return;
                  _yaNotifiqueEsteCodigo = true;
                  _scannerController.stop();
                  setState(() {
                    actividadSeleccionada = valor;
                    mostrandoQR = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Asistencia registrada correctamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Future.delayed(const Duration(milliseconds: 400), () {
                    _yaNotifiqueEsteCodigo = false;
                  });
                },
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _roundBtn(icon: Icons.flashlight_on_outlined, onTap: () => _scannerController.toggleTorch()),
                    _roundBtn(icon: Icons.cameraswitch_outlined, onTap: () => _scannerController.switchCamera()),
                    _roundBtn(icon: Icons.close, onTap: () {
                      _scannerController.stop();
                      setState(() => mostrandoQR = false);
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Apunta al código QR para registrar tu asistencia',
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildConfirmacion(Color? textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.5))
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
          const SizedBox(height: 12),
          Text(
            '¡Asistencia Registrada!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.green.shade800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Actividad: $actividadSeleccionada',
            style: TextStyle(color: textColor, fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  Widget _roundBtn({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(21),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  String toTitle(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
