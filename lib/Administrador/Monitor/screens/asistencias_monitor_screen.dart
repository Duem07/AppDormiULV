import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'package:gestion_dormitorios/Administrador/Monitor/models/asistencia_model.dart';
import 'package:gestion_dormitorios/services/asistencia_service.dart';
import 'package:gestion_dormitorios/Administrador/Monitor/models/tipo_culto_model.dart';
import 'package:gestion_dormitorios/services/culto_service.dart';

class AsistenciasMonitorScreen extends StatefulWidget {
  const AsistenciasMonitorScreen({super.key});

  @override
  State<AsistenciasMonitorScreen> createState() => _AsistenciasMonitorScreenState();
}

class _AsistenciasMonitorScreenState extends State<AsistenciasMonitorScreen> {
  final AsistenciaService _asistenciaService = AsistenciaService();
  final CultoService _cultoService = CultoService(); 

  late Future<List<TipoCulto>> _futureTiposCulto;
  Future<List<Asistencia>>? _futureAsistencias; 
  TipoCulto? _cultoSeleccionado;
  DateTime _fechaSeleccionada = DateTime.now(); 

  @override
  void initState() {
    super.initState();
    _futureTiposCulto = _cultoService.getTiposCulto();
  }

  void _cargarAsistencias() {
    if (_cultoSeleccionado == null) return;
    
    setState(() {
      _futureAsistencias = _asistenciaService.getAsistenciasCulto(
        idTipoCulto: _cultoSeleccionado!.idTipoCulto,
        fecha: _fechaSeleccionada, 
      );
    });
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020), 
      lastDate: DateTime.now(),  
    );
    if (picked != null && picked != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = picked;
        _cargarAsistencias();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ver Asistencias')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSelectorCultos(),
            const SizedBox(height: 16),
            _buildSelectorFecha(context), 
            
            Padding(
              padding: const EdgeInsets.only(top: 24.0, bottom: 16.0),
              child: Text(
                'Asistencias registradas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),


            Expanded(
              child: _buildListaResultados(),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSelectorCultos() {
    return FutureBuilder<List<TipoCulto>>(
      future: _futureTiposCulto,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
           return const Text('Cargando tipos de culto...');
        }
        if (!snapshot.hasData) {
          return Center(child: Text('No se encontraron tipos de culto. ${snapshot.error ?? ''}'));
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error al cargar cultos: ${snapshot.error}'));
        }

        // --- Estado de Éxito ---
        final tiposCulto = snapshot.data!;


        if (_cultoSeleccionado == null && tiposCulto.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _cultoSeleccionado = tiposCulto[0];
                _cargarAsistencias(); // Cargamos asistencias para el primer culto
              });
            }
          });
        }
        
        return DropdownButtonFormField<TipoCulto>(
          value: _cultoSeleccionado,
          decoration: InputDecoration(
            labelText: 'Tipo de Culto',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.church_outlined),
          ),
          hint: const Text('Selecciona un culto'),
          items: tiposCulto.isEmpty ? [] : tiposCulto.map((TipoCulto culto) {
            return DropdownMenuItem<TipoCulto>(
              value: culto,
              child: Text(culto.nombre),
            );
          }).toList(),
          onChanged: (TipoCulto? newValue) {
            setState(() {
              _cultoSeleccionado = newValue;
              _cargarAsistencias(); 
            });
          },
        );
      },
    );
  }

  Widget _buildSelectorFecha(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300)
      ),
      child: ListTile(
        leading: Icon(Icons.calendar_today_outlined, color: Theme.of(context).colorScheme.primary),
        title: const Text('Fecha de asistencia'),
        subtitle: Text(
          DateFormat('EEEE dd MMMM, yyyy', 'es').format(_fechaSeleccionada),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        trailing: const Icon(Icons.edit_calendar_outlined),
        onTap: () => _seleccionarFecha(context),
      ),
    );
  }

  /// Widget que muestra la lista de asistencias
  Widget _buildListaResultados() {
    if (_futureAsistencias == null) {
      return const Center(child: Text('Por favor, selecciona un tipo de culto.'));
    }

    return FutureBuilder<List<Asistencia>>(
      future: _futureAsistencias,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No hay asistencias registradas para esta selección.'));
        }
        
        final asistencias = snapshot.data!;
        return ListView.builder(
          itemCount: asistencias.length,
          itemBuilder: (_, i) {
            final estudiante = asistencias[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: Text(
                    estudiante.nombreCompleto.isNotEmpty ? estudiante.nombreCompleto[0] : '?',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(estudiante.nombreCompleto),
                subtitle: Text('Matrícula: ${estudiante.matricula}'),
                trailing: const Icon(Icons.check, color: Colors.green),
              ),
            );
          },
        );
      },
    );
  }
}

