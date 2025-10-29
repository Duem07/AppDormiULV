import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gestion_dormitorios/providers/user_provider.dart';
import 'package:gestion_dormitorios/services/limpieza_service.dart';
import 'package:gestion_dormitorios/Administrador/Monitor/models/criterio_limpieza_model.dart';

class RegistrarLimpiezaScreen extends StatefulWidget {
  final int idCuarto; // Recibimos el ID del cuarto a evaluar

  const RegistrarLimpiezaScreen({super.key, required this.idCuarto});

  @override
  State<RegistrarLimpiezaScreen> createState() => _RegistrarLimpiezaScreenState();
}

class _RegistrarLimpiezaScreenState extends State<RegistrarLimpiezaScreen> {
  final LimpiezaService _limpiezaService = LimpiezaService();
  late Future<List<CriterioLimpieza>> _futureCriterios;

  // Estado para guardar las calificaciones adicionales
  int _ordenGeneral = 10;
  int _disciplina = 10;
  final TextEditingController _observacionesController = TextEditingController();

  // Guardamos la lista de criterios una vez cargada para poder modificarla
  List<CriterioLimpieza> _criteriosList = [];
  bool _isLoading = false; // Para mostrar un indicador al guardar

  @override
  void initState() {
    super.initState();
    // Cargamos los criterios al iniciar la pantalla
    _futureCriterios = _limpiezaService.obtenerCriterios();
  }

  @override
  void dispose() {
    _observacionesController.dispose();
    super.dispose();
  }

  /// Función para guardar la limpieza
  Future<void> _guardarLimpieza() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    // Asegúrate de que el UserProvider tenga la matrícula del monitor
    final monitorMatricula = userProvider.matricula; 

    if (monitorMatricula.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No se pudo obtener la matrícula del monitor.'), backgroundColor: Colors.red),
      );
      return;
    }
    
    // Validar que la lista de criterios no esté vacía (aunque es poco probable)
    if (_criteriosList.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No hay criterios para guardar.'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true); // Mostramos indicador de carga

    try {
      // Llamamos al servicio para registrar la limpieza
      final resultado = await _limpiezaService.registrarLimpieza(
        idCuarto: widget.idCuarto,
        evaluadoPorMatricula: monitorMatricula,
        criterios: _criteriosList, // Enviamos la lista con las calificaciones actualizadas
        ordenGeneral: _ordenGeneral,
        disciplina: _disciplina,
        observaciones: _observacionesController.text, // Puede estar vacío
      );

      // Si todo salió bien, mostramos mensaje de éxito y cerramos la pantalla
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(resultado['message'] ?? 'Limpieza guardada correctamente'), backgroundColor: Colors.green),
      );
      // Devolvemos 'true' para que la pantalla anterior sepa que se guardó
      Navigator.pop(context, true); 

    } catch (e) {
      // Si hubo un error (del servicio o de la API), mostramos el mensaje
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e'), backgroundColor: Colors.red),
      );
    } finally {
      // Ocultamos el indicador de carga, haya éxito o error
      if (mounted) { // Verificamos si el widget sigue montado
         setState(() => _isLoading = false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Mostramos el ID del cuarto en el título
        title: Text('Evaluar Limpieza Cuarto ${widget.idCuarto}'), 
        actions: [
          // Botón de guardar en la AppBar
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _isLoading 
              // Mostramos un indicador de progreso si está guardando
              ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))) 
              // Si no, mostramos el botón de guardar
              : IconButton(
                  icon: const Icon(Icons.save_outlined),
                  onPressed: _criteriosList.isEmpty ? null : _guardarLimpieza, // Deshabilitar si no hay criterios
                  tooltip: 'Guardar Evaluación',
                ),
          ),
        ],
      ),
      // Usamos un FutureBuilder para cargar los criterios
      body: FutureBuilder<List<CriterioLimpieza>>(
        future: _futureCriterios,
        builder: (context, snapshot) {
          // Mientras carga, muestra un indicador
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Si hubo un error al cargar los criterios
          if (snapshot.hasError) {
            return Center(child: Text('Error al cargar criterios: ${snapshot.error}'));
          }
          // Si no hay datos o la lista está vacía
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No se encontraron criterios de limpieza definidos.'));
          }

          // Guardamos la lista en el estado la primera vez que carga
          // Esto evita que se reinicien las calificaciones si la pantalla se reconstruye
          if (_criteriosList.isEmpty) {
            _criteriosList = snapshot.data!;
          }

          // Usamos ListView para que todo el formulario sea desplazable
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text('Califica cada criterio (1-10):', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              // --- Lista de Criterios ---
              // Creamos una fila para cada criterio usando map()
              ..._criteriosList.map((criterio) => _buildCriterioRow(criterio)).toList(),
              
              const Divider(height: 30, thickness: 1),

              // --- Calificaciones Adicionales ---
              Text('Calificaciones Adicionales (1-10):', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _buildAdditionalScoreRow('Orden General', _ordenGeneral, (newValue) {
                setState(() => _ordenGeneral = newValue);
              }),
              _buildAdditionalScoreRow('Disciplina', _disciplina, (newValue) {
                setState(() => _disciplina = newValue);
              }),

              const SizedBox(height: 20),
              
              // --- Campo de Observaciones ---
              TextField(
                controller: _observacionesController,
                decoration: InputDecoration(
                  labelText: 'Observaciones (Opcional)',
                  hintText: 'Añade comentarios si es necesario...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.comment_outlined),
                ),
                maxLines: 3, // Permite escribir varias líneas
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 30), // Espacio al final antes del borde inferior
            ],
          );
        },
      ),
    );
  }

  /// Widget para mostrar la descripción de un criterio y su Dropdown de calificación
  Widget _buildCriterioRow(CriterioLimpieza criterio) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          // Descripción del criterio (ocupa el espacio disponible)
          Expanded(child: Text(criterio.descripcion, style: const TextStyle(fontSize: 16))),
          const SizedBox(width: 16),
          // Dropdown para seleccionar la calificación
          DropdownButton<int>(
            value: criterio.calificacion, // Valor actual del criterio
            // Generamos los números del 1 al 10 como opciones
            items: List.generate(10, (index) => index + 1) 
                .map((score) => DropdownMenuItem(
                      value: score, 
                      child: Text('$score') // Mostramos el número
                    ))
                .toList(),
            // Cuando se selecciona un nuevo valor...
            onChanged: (int? newValue) {
              if (newValue != null) {
                // Actualizamos la calificación del criterio específico en la lista _criteriosList
                setState(() {
                  criterio.calificacion = newValue;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalScoreRow(String label, int currentValue, ValueChanged<int> onChanged) {
     return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
          const SizedBox(width: 16),
          DropdownButton<int>(
            value: currentValue, // Valor actual (ej. _ordenGeneral)
            items: List.generate(10, (index) => index + 1)
                .map((score) => DropdownMenuItem(value: score, child: Text('$score')))
                .toList(),
            onChanged: (int? newValue) {
              if (newValue != null) {
                // Llama a la función que le pasaron para actualizar el estado
                onChanged(newValue); 
              }
            },
          ),
        ],
      ),
    );
  }
}

