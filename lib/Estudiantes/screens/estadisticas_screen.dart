import 'package:flutter/material.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  String mesSeleccionado = 'Enero';

  final List<Map<String, dynamic>> estadisticasPasillo = [
    {'pasillo': 'Pasillo A', 'porcentaje': 80},
    {'pasillo': 'Pasillo B', 'porcentaje': 75},
    {'pasillo': 'Pasillo C', 'porcentaje': 90},
    {'pasillo': 'Pasillo D', 'porcentaje': 85},
  ];

  final List<String> meses = const [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Estadísticas'),
        centerTitle: true,
      ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMesSelector(context),
        const SizedBox(height: 16),
        _buildEstadisticasCard(context, textColor)
      ],
    ),
    );
  }

  Widget _buildMesSelector(BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DropdownButtonFormField<String>(
          value: mesSeleccionado,
          decoration: const InputDecoration(
            labelText: 'Seleccionar Mes',
            border: InputBorder.none,
          ),
          items: meses.map((mes) {
            return DropdownMenuItem(value: mes, child: Text(mes));
          }).toList(),
          onChanged: (nuevoMes) {
            setState(() => mesSeleccionado = nuevoMes!);
          },
        ),
      ),
    );
  }

  Widget _buildEstadisticasCard(BuildContext context, Color? textColor) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas de Limpieza por Pasillo',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            ...estadisticasPasillo.map((e) => _buildProgressRow(
                  context,
                  e['pasillo'],
                  e['porcentaje'],
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(BuildContext context, String nombre, int porcentaje) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final textColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(nombre, style: TextStyle(fontSize: 15, color: textColor)),
          ),
          Expanded(
            flex: 5,
            child: LinearProgressIndicator(
              value: porcentaje / 100,
              color: primaryColor,
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white12
                  : Colors.grey[300],
              minHeight: 6,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 8),
          Text('$porcentaje%',
              style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
        ],
      ),
    );
  }
}
