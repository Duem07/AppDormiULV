import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gestion_dormitorios/providers/user_provider.dart';
import 'package:gestion_dormitorios/services/reporte_service.dart';

class CrearReporteScreen extends StatefulWidget {
  final String matriculaEstudiante; 
  const CrearReporteScreen({super.key, required this.matriculaEstudiante});

  @override
  State<CrearReporteScreen> createState() => _CrearReporteScreenState();
}

class _CrearReporteScreenState extends State<CrearReporteScreen> {
  final TextEditingController _motivoController = TextEditingController();
  final ReporteService _reporteService = ReporteService();
  final _formKey = GlobalKey<FormState>(); 
  bool _isLoading = false;

  @override
  void dispose() {
    _motivoController.dispose();
    super.dispose();
  }

  Future<void> _guardarReporte() async {
    if (!_formKey.currentState!.validate()) {
      return; 
    }

    FocusScope.of(context).unfocus();

    final monitorMatricula = Provider.of<UserProvider>(context, listen: false).matricula;

    if (monitorMatricula.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No se pudo obtener tu matrícula.'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final resultado = await _reporteService.crearReporte(
        matriculaReportado: widget.matriculaEstudiante,
        reportadoPor: monitorMatricula,
        tipoUsuarioReportante: 'Monitor', // El rol siempre será Monitor aquí
        motivo: _motivoController.text.trim(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(resultado['message'] ?? 'Reporte guardado'), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true); 

    } catch (e) {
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
        title: const Text('Crear Nuevo Reporte'),
        actions: [
          // Botón de guardar en la AppBar
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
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
                'Reporte para el estudiante:',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                widget.matriculaEstudiante, 
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _motivoController,
                decoration: InputDecoration(
                  labelText: 'Motivo del Reporte',
                  hintText: 'Describe la razón detalladamente...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.edit_note_outlined),
                ),
                maxLines: 5, 
                textInputAction: TextInputAction.done, 
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, ingresa el motivo del reporte.';
                  }
                  return null; // Todo bien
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

