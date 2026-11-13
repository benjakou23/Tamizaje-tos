import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/clasificador.dart';
import '../servicios/clasificador_tflite.dart';
import 'acerca_de.dart';
import 'autoprueba.dart';
import 'benchmark.dart';
import 'consentimiento.dart';
import 'textos.dart';
import 'grabacion.dart';
import 'historial.dart';

class Inicio extends StatelessWidget {
  const Inicio({super.key, required this.almacenamiento, required this.clasificador});

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;

  Future<void> _analizar(BuildContext context) async {
    final nav = Navigator.of(context);
    if (!await almacenamiento.consentimientoAceptado()) {
      final acepto = await nav.push<bool>(
          MaterialPageRoute(builder: (_) => Consentimiento(almacenamiento: almacenamiento)));
      if (acepto != true) return;
    }
    await nav.push(MaterialPageRoute(
        builder: (_) => Grabacion(almacenamiento: almacenamiento, clasificador: clasificador)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(nombreApp)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.graphic_eq, size: 72, color: tema.colorScheme.primary),
              const SizedBox(height: 16),
              Text(nombreApp, textAlign: TextAlign.center, style: tema.textTheme.headlineMedium),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => _analizar(context),
                icon: const Icon(Icons.mic),
                label: const Text('Analizar tos'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => Historial(almacenamiento: almacenamiento))),
                icon: const Icon(Icons.history),
                label: const Text('Historial'),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const AcercaDe())),
                icon: const Icon(Icons.info_outline),
                label: const Text('Acerca de'),
              ),
              if (clasificador case final ClasificadorTflite c) ...[
                const SizedBox(height: 12),
                Text('Herramientas de prueba',
                    textAlign: TextAlign.center, style: tema.textTheme.labelLarge),
                TextButton.icon(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => Autoprueba(clasificador: c))),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Autoprueba del modelo'),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => Benchmark(clasificador: c, almacenamiento: almacenamiento))),
                  icon: const Icon(Icons.speed),
                  label: const Text('Benchmark'),
                ),
              ],
              const Spacer(),
              Text(
                mensajeOrientativo,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
