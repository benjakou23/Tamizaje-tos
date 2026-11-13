import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';

class PantallaResultado extends StatelessWidget {
  const PantallaResultado({super.key, required this.resultado});

  final ResultadoTos resultado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final alto = resultado.categoria == CategoriaResultado.posibleAnomalia;
    final titulo = alto ? 'Riesgo alto' : 'Riesgo bajo';
    final mensaje = alto
        ? 'Se recomienda una espirometría. Consulta con un profesional de salud.'
        : 'No se detectó riesgo alto con esta herramienta. Si tienes síntomas '
            '(tos de más de 3 semanas, falta de aire), consulta a un médico.';
    final color = alto ? tema.colorScheme.errorContainer : tema.colorScheme.primaryContainer;
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: color,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: tema.textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      Text(mensaje, style: tema.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Resultado orientativo, no es un diagnóstico.',
                  textAlign: TextAlign.center, style: tema.textTheme.bodyMedium),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
