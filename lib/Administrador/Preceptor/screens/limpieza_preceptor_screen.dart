import 'package:flutter/material.dart';
import 'package:collection/collection.dart'; 
import 'package:gestion_dormitorios/services/limpieza_service.dart';
import 'package:gestion_dormitorios/Administrador/Monitor/models/cuarto_para_evaluar_model.dart';

class LimpiezaPreceptorScreen extends StatefulWidget {
  const LimpiezaPreceptorScreen({super.key});

  @override
  State<LimpiezaPreceptorScreen> createState() => _LimpiezaPreceptorScreenState();
}

class _LimpiezaPreceptorScreenState extends State<LimpiezaPreceptorScreen> {
  final LimpiezaService _limpiezaService = LimpiezaService();
  late Future<List<CuartoParaEvaluar>> _futureCuartos;

  @override
  void initState() {
    super.initState();
    _cargarCuartos(); // Carga inicial
  }


  void _cargarCuartos() {
    if (!mounted) return;
    setState(() {
      _futureCuartos = _limpiezaService.obtenerCuartosConCalificacion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estado de Limpieza (General)'),
        centerTitle: true,
      ),
      body: RefreshIndicator( // Permite recargar deslizando
        onRefresh: () async => _cargarCuartos(),
        child: FutureBuilder<List<CuartoParaEvaluar>>(
          future: _futureCuartos,
          builder: (context, snapshot) {
            // Carga
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            // Error
            if (snapshot.hasError) {
              return Center(child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text('Error al cargar datos:\n${snapshot.error}', textAlign: TextAlign.center, style: TextStyle(color: theme.colorScheme.error)),
              ));
            }
            // Vacío
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No hay cuartos registrados o no se pudo cargar la información.'));
            }

            // --- Agrupamos los cuartos por Pasillo ---
            final cuartos = snapshot.data!;
            // Usamos groupBy del paquete 'collection'
            final Map<int?, List<CuartoParaEvaluar>> cuartosAgrupados =
                 groupBy(cuartos, (cuarto) => cuarto.idPasillo);

            // Obtenemos las claves (IDs de Pasillo) y las ordenamos
            final List<int?> pasilloIds = cuartosAgrupados.keys.toList()
              ..sort((a, b) => (a ?? -1).compareTo(b ?? -1)); // Ordena los pasillos

            // --- Construimos la lista agrupada ---
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              // Número de secciones (pasillos) + los items dentro de cada sección
              itemCount: pasilloIds.length,
              itemBuilder: (context, index) {
                 final pasilloId = pasilloIds[index];
                 final cuartosDelPasillo = cuartosAgrupados[pasilloId]!;

                 // Devolvemos una Columna por cada Pasillo
                 return Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     // Encabezado del Pasillo
                     Padding(
                       padding: EdgeInsets.only(top: index == 0 ? 0 : 24.0, bottom: 8.0), // Espacio entre pasillos
                       child: Text(
                         'Pasillo ${pasilloId ?? "Desconocido"}',
                         style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                       ),
                     ),
                     // Lista de cuartos de este pasillo
                     ListView.builder(
                       shrinkWrap: true, // Para que funcione dentro de la Column
                       physics: const NeverScrollableScrollPhysics(), // Deshabilita scroll interno
                       itemCount: cuartosDelPasillo.length,
                       itemBuilder: (context, cuartoIndex) {
                          final cuarto = cuartosDelPasillo[cuartoIndex];
                          return _buildCuartoCard(context, cuarto);
                       }
                     )
                   ],
                 );
              },
            );
          },
        ),
      ),
    );
  }

  /// Widget para mostrar la tarjeta de un cuarto con su última calificación
  Widget _buildCuartoCard(BuildContext context, CuartoParaEvaluar cuarto) {
    final theme = Theme.of(context);
    final bool evaluado = cuarto.ultimaCalificacion != null;
    final Color? statusColor = evaluado ? (cuarto.ultimaCalificacion! >= 70 ? Colors.green : Colors.orange) : Colors.grey; // Verde si >= 70, Naranja si < 70

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(Icons.meeting_room_outlined, color: theme.colorScheme.secondary),
        title: Text('Cuarto ${cuarto.numeroCuarto}'),
        subtitle: Text(
          evaluado
            ? 'Última Calificación: ${cuarto.ultimaCalificacion}/100' // Asumiendo que TotalFinal es sobre 100
            : 'Pendiente de evaluación',
          style: TextStyle(color: evaluado ? null : Colors.grey[600]),
        ),
        // Indicador visual del estado (check, warning o info)
        trailing: Icon(
          evaluado ? (cuarto.ultimaCalificacion! >= 70 ? Icons.check_circle_outline : Icons.warning_amber_rounded) : Icons.hourglass_empty_rounded,
          color: statusColor,
          size: 20,
        ),
        // El preceptor solo ve, no interactúa con cada item
        onTap: null, 
      ),
    );
  }
}
