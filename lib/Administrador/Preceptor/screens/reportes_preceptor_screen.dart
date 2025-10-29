import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gestion_dormitorios/providers/user_provider.dart';
import 'package:gestion_dormitorios/services/reporte_service.dart';
import 'package:gestion_dormitorios/Administrador/Monitor/models/reporte_monitor_model.dart';
import 'package:gestion_dormitorios/Administrador/Preceptor/screens/crear_reporte_preceptor_screen.dart';
import 'dart:async'; 
class ReportesPreceptorScreen extends StatefulWidget {
  const ReportesPreceptorScreen({super.key});

  @override
  State<ReportesPreceptorScreen> createState() => _ReportesPreceptorScreenState();
}

class _ReportesPreceptorScreenState extends State<ReportesPreceptorScreen> {
  final ReporteService _reporteService = ReporteService();
  List<ReporteMonitor> _reportes = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  int _currentPage = 1;
  int _limit = 20; // Mostrar 20 por página
  int _totalReportes = 0;
  bool _isLastPage = false;
  final ScrollController _scrollController = ScrollController(); 

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce; 

  @override
  void initState() {
    super.initState();
    _cargarReportesIniciales(); 

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 &&
          !_isLoading && !_isLastPage) {
        _cargarMasReportes();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _cargarReportesIniciales({String? searchTerm}) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
      _currentPage = 1; 
      _isLastPage = false;
      _reportes = [];
    });

    try {
      final resultado = await _reporteService.getAllReportes(
        page: _currentPage,
        limit: _limit,
        search: searchTerm, 
      );
      if (!mounted) return;
      setState(() {
        _reportes = resultado['reportes'] as List<ReporteMonitor>;
        _totalReportes = resultado['total'] as int;
        _isLastPage = _reportes.length >= _totalReportes;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }


  Future<void> _cargarMasReportes() async {
    if (_isLoading || _isLastPage || !mounted) return; 

    setState(() => _isLoading = true); 
    _currentPage++;

    try {
       final resultado = await _reporteService.getAllReportes(
        page: _currentPage,
        limit: _limit,
        search: _searchController.text.trim(), 
      );
       if (!mounted) return;
       setState(() {
         _reportes.addAll(resultado['reportes'] as List<ReporteMonitor>); 
         _totalReportes = resultado['total'] as int; 
         _isLastPage = _reportes.length >= _totalReportes;
       });

    } catch (e) {
       if (!mounted) return;
       setState(() {
         _hasError = true; 
         _errorMessage = "Error al cargar más: $e";
         _currentPage--; 
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_errorMessage), backgroundColor: Colors.red));
       });
    } finally {
       if (mounted) {
        setState(() => _isLoading = false);
       }
    }

  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {

      _cargarReportesIniciales(searchTerm: query.trim());
    });
  }


  /// Navega a la pantalla para crear un nuevo reporte
  void _irACrearReportePreceptor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CrearReportePreceptorScreen()), // Navega a la pantalla del preceptor
    ).then((seGuardo) {
      // Si se guardó un reporte, recargamos la lista desde la página 1
      if (seGuardo == true && mounted) {
        _cargarReportesIniciales(searchTerm: _searchController.text.trim());
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todos los Reportes (HVU)'),
        centerTitle: true,
      ),
      body: Column( // Usamos Column para poner el buscador arriba
        children: [
          // --- Campo de Búsqueda ---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar por Matrícula o Nombre',
                hintText: 'Escribe para buscar...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged(''); // Llama a buscar con texto vacío
                      },
                    )
                  : null,
              ),
              onChanged: _onSearchChanged, // Llama a la función con debounce
            ),
          ),

          // --- Lista de Reportes ---
          Expanded(
            child: _buildBodyContent(theme), // Usamos una función auxiliar para el contenido
          ),
        ],
      ),
      // Botón flotante para crear un nuevo reporte
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _irACrearReportePreceptor,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Reporte'),
        tooltip: 'Crear un nuevo reporte para un estudiante',
      ),
    );
  }

  Widget _buildBodyContent(ThemeData theme){
     // Estado de Carga inicial
      if (_isLoading && _reportes.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      // Estado de Error al cargar inicial
      if (_hasError && _reportes.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'Error al cargar los reportes:\n$_errorMessage',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        );
      }
      if (_reportes.isEmpty) {
        return Center(
          child: Text(
             _searchController.text.isNotEmpty
               ? 'No se encontraron reportes para "${_searchController.text}".'
               : 'No hay reportes registrados en el sistema.',
            textAlign: TextAlign.center,
          ),
        );
      }

      return RefreshIndicator( // Permite recargar deslizando
         onRefresh: () async => _cargarReportesIniciales(searchTerm: _searchController.text.trim()),
        child: ListView.builder(
          controller: _scrollController, // Asigna el controller para scroll infinito
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80), // Padding + espacio para FAB
          itemCount: _reportes.length + (_isLoading ? 1 : 0) + (_isLastPage ? 0 : 1), // Añade espacio para indicadores
          itemBuilder: (context, index) {
            // Indicador de carga al final
            if (index == _reportes.length && !_isLastPage) {
               return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (index >= _reportes.length) {
              return Container(); 
            }
            return _buildReporteCard(context, _reportes[index]);
          },
        ),
      );
  }


  Widget _buildReporteCard(BuildContext context, ReporteMonitor reporte) {
    final theme = Theme.of(context);
    const colorEstado = Colors.green; // Siempre verde (Aprobado)
    const iconoEstado = Icons.check_circle_outline; // Siempre check

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
         onTap: () {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text('Viendo detalle del reporte ${reporte.idReporte} (Pendiente)')),
           );
         },
         borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estudiante: ${reporte.nombreEstudianteReportado}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              if(reporte.matriculaReportado != null)
                Text(
                  'Matrícula: ${reporte.matriculaReportado}',
                  style: theme.textTheme.bodySmall,
                ),
              const Divider(height: 16),
              Text(
                'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(reporte.fechaReporte)}',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text('Motivo: ${reporte.motivo}'),
              const SizedBox(height: 8),
              Text(
                'Reportado por: ${reporte.reportadoPorNombre} (${reporte.tipoUsuarioReportante ?? 'N/A'})',
                style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 12),
              // Estado del reporte (Siempre Aprobado)
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorEstado.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row( // Usamos const porque siempre es igual
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(iconoEstado, size: 16, color: colorEstado),
                      SizedBox(width: 6),
                      Text(
                        'Aprobado', // Texto fijo
                        style: TextStyle(color: colorEstado, fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

} 

