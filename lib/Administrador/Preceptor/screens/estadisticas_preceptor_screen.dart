import 'package:flutter/material.dart';

class EstadisticasPreceptorScreen extends StatelessWidget {
  const EstadisticasPreceptorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas Generales'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen general',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            _buildStatCard(
              context,
              icon: Icons.people,
              title: 'Total de Estudiantes',
              value: '115',
              color: Colors.blue,
            ),
            _buildStatCard(
              context,
              icon: Icons.cleaning_services,
              title: 'Limpiezas Aprobadas',
              value: '89',
              color: Colors.teal,
            ),
            _buildStatCard(
              context,
              icon: Icons.report_outlined,
              title: 'Reportes Totales',
              value: '12',
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context,
      {required IconData icon,
      required String title,
      required String value,
      required Color color}) {
    final theme = Theme.of(context);
    return Card(
      color: theme.cardColor,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing: Text(
          value,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }
}
