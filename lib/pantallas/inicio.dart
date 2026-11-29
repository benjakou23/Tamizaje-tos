import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/clasificador.dart';
import '../servicios/clasificador_tflite.dart';
import 'acerca_de.dart';
import 'herramientas.dart';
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
                onPressed: () {
                  final nav = Navigator.of(context);
                  final c = clasificador;
                  nav.push(MaterialPageRoute(
                      builder: (_) => AcercaDe(
                            alAbrirHerramientas: c is ClasificadorTflite
                                ? () => nav.push(MaterialPageRoute(
                                    builder: (_) =>
                                        Herramientas(clasificador: c, almacenamiento: almacenamiento)))
                                : null,
                          )));
                },
                icon: const Icon(Icons.info_outline),
                label: const Text('Acerca de'),
              ),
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
