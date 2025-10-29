import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gestion_dormitorios/providers/user_provider.dart';
import 'package:gestion_dormitorios/services/reporte_service.dart';

class CrearReportePreceptorScreen extends StatefulWidget {
  const CrearReportePreceptorScreen({super.key});

  @override
  State<CrearReportePreceptorScreen> createState() => _CrearReportePreceptorScreenState();
}

class _CrearReportePreceptorScreenState extends State<CrearReportePreceptorScreen> {
  final TextEditingController _matriculaController = TextEditingController(); 
  final TextEditingController _motivoController = TextEditingController();   
  final ReporteService _reporteService = ReporteService();
  final _formKey = GlobalKey<FormState>(); 
  bool _isLoading = false;

  @override
  void dispose() {
    _matriculaController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  /// Función para intentar guardar el reporte
  Future<void> _guardarReporte() async {
    // Validamos ambos campos
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus(); // Ocultar teclado

    // Obtenemos la ClaveEmpleado (o ID) del Preceptor logueado
    final preceptorId = Provider.of<UserProvider>(context, listen: false).usuarioID;

    if (preceptorId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No se pudo obtener tu ID de preceptor.'), backgroundColor: Colors.red),
      );
      return;
    }

    if (mounted) setState(() => _isLoading = true);

    try {
      final resultado = await _reporteService.crearReporte(
        matriculaReportado: _matriculaController.text.trim(), 
        reportadoPor: preceptorId,                           
        tipoUsuarioReportante: 'Preceptor',                
        motivo: _motivoController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(resultado['message'] ?? 'Reporte guardado'), backgroundColor: Colors.green),
      );
      // Regresamos a la pantalla anterior indicando éxito
      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar el reporte: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Reporte (Preceptor)'),
        actions: [
          // Botón de guardar
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading
                ? const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)))
                : IconButton(
                    icon: const Icon(Icons.save_outlined),
                    onPressed: _guardarReporte,
                    tooltip: 'Guardar Reporte',
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reportar Estudiante:',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),

              // --- Campo para la Matrícula ---
              TextFormField(
                controller: _matriculaController,
                decoration: InputDecoration(
                  labelText: 'Matrícula del Estudiante',
                  hintText: 'Ingresa la matrícula (ej. 222100)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                keyboardType: TextInputType.number, // Teclado numérico
                textInputAction: TextInputAction.next, // Ir al siguiente campo
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa la matrícula del estudiante.';
                  }
                  if (value.length != 6) { // Asumiendo matrículas de 6 dígitos
                    return 'La matrícula debe tener 6 dígitos.';
                  }
                  return null; // Todo bien
                },
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _motivoController,
                decoration: InputDecoration(
                  labelText: 'Motivo del Reporte',
                  hintText: 'Describe la razón detalladamente...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.edit_note_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el motivo del reporte.';
                  }
                  if (value.length < 10) {
                    return 'El motivo debe tener al menos 10 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),

            ],
          ),
        ),
      ),
    );
  }
}

