import 'package:flutter/material.dart';

import '../servicios/almacenamiento.dart';

class Consentimiento extends StatelessWidget {
  const Consentimiento({super.key, required this.almacenamiento});

  final Almacenamiento almacenamiento;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Consentimiento')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    'Antes de empezar, ten en cuenta lo siguiente:\n\n'
                    '• La grabación de tu tos se procesa en este teléfono y no sale del dispositivo.\n\n'
                    '• El historial de resultados se guarda solo en este teléfono y puedes borrarlo cuando quieras.\n\n'
                    '• Esta herramienta no es un diagnóstico. Es un apoyo de tamizaje experimental y no sustituye una consulta médica.',
                    style: tema.textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await almacenamiento.guardarConsentimiento();
                  nav.pop(true);
                },
                child: const Text('Acepto'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No acepto'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
