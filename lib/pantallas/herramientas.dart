import 'package:flutter/material.dart';

import '../servicios/almacenamiento.dart';
import '../servicios/clasificador_tflite.dart';
import 'autoprueba.dart';
import 'benchmark.dart';

/// Herramientas de prueba para el piloto técnico. Se llega desde "Acerca de"
/// con un acceso discreto (ver acceso_herramientas.dart).
class Herramientas extends StatelessWidget {
  const Herramientas({super.key, required this.clasificador, required this.almacenamiento});

  final ClasificadorTflite clasificador;
  final Almacenamiento almacenamiento;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Herramientas de prueba')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => Autoprueba(clasificador: clasificador))),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Autoprueba del modelo'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        Benchmark(clasificador: clasificador, almacenamiento: almacenamiento))),
                icon: const Icon(Icons.speed),
                label: const Text('Benchmark'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
