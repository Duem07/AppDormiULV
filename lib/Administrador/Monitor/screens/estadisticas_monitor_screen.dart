import 'package:flutter/material.dart';

class EstadisticasMonitorScreen extends StatelessWidget {
  const EstadisticasMonitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bar_chart_outlined,
                  size: 90, color: theme.colorScheme.primary),
              const SizedBox(height: 20),
              Text(
                'Aquí se mostrarán las estadísticas del desempeño del pasillo.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
