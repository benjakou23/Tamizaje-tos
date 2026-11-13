import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';

class PantallaResultado extends StatelessWidget {
  const PantallaResultado({super.key, required this.resultado});

  final ResultadoTos resultado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final alerta = resultado.alerta;
    final titulo = resultado.categoria.etiqueta;
    final mensaje = alerta
        ? 'El modelo detectó en la grabación patrones acústicos que suele asociar con '
            'personas con síntomas respiratorios. Se recomienda consultar a un '
            'profesional de la salud.'
        : 'El modelo no detectó en la grabación patrones de alerta. Esto no descarta '
            'ninguna enfermedad. Si tienes síntomas, consulta a un profesional de la salud.';
    final color = alerta ? tema.colorScheme.errorContainer : tema.colorScheme.primaryContainer;
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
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
                              Icon(alerta ? Icons.warning_amber : Icons.check_circle_outline,
                                  size: 40),
                              const SizedBox(height: 8),
                              Text(titulo, style: tema.textTheme.headlineMedium),
                              const SizedBox(height: 12),
                              Text(mensaje, style: tema.textTheme.bodyLarge),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Puntuación del modelo: ${resultado.puntuacion.toStringAsFixed(2)} '
                        '(umbral ${resultado.umbral.toStringAsFixed(2)})',
                        style: tema.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'La puntuación NO es una probabilidad de enfermedad ni una medida '
                        'de certeza clínica. El rendimiento del modelo es limitado.',
                        style: tema.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(mensajeOrientativo,
                          textAlign: TextAlign.center,
                          style: tema.textTheme.titleSmall),
                      const SizedBox(height: 12),
                      Text(
                        'Preproceso ${resultado.preprocesoMs} ms · '
                        'inferencia ${resultado.inferenciaMs} ms',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
