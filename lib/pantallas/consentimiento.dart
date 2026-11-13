import 'package:flutter/material.dart';

import '../servicios/almacenamiento.dart';
import 'textos.dart';

class Consentimiento extends StatefulWidget {
  const Consentimiento({super.key, required this.almacenamiento});

  final Almacenamiento almacenamiento;

  @override
  State<Consentimiento> createState() => _ConsentimientoState();
}

class _ConsentimientoState extends State<Consentimiento> {
  bool _mayorDeEdad = false;

  static const String _texto =
      'Prototipo de investigación\n'
      'Esta aplicación es un prototipo de investigación de una tesis a cargo de '
      '$tesistaNombre ($tesistaInstitucion). Contacto: $tesistaCorreo.\n\n'
      'Qué hace\n'
      'Graba tu tos y un modelo de inteligencia artificial emite una alerta orientativa.\n\n'
      'Qué NO hace\n'
      '• No diagnostica ni indica qué enfermedad podría haber.\n'
      '• No reemplaza una evaluación médica.\n'
      '• Puede equivocarse en ambos sentidos: puede emitir una alerta sin que haya '
      'ningún problema, y puede no emitirla aunque lo haya.\n'
      '• El modelo se entrenó con datos públicos de otras poblaciones.\n\n'
      'Tus datos\n'
      '• El audio se procesa en este teléfono, sin internet. No se guarda ni se envía.\n'
      '• No se te pide nombre ni DNI.\n'
      '• En el teléfono solo se guardan el resultado, la fecha, la duración y los '
      'tiempos de procesamiento.\n'
      '• Puedes borrar el historial en cualquier momento.\n'
      '• El tratamiento de datos está orientado a la Ley 29733, Ley de Protección '
      'de Datos Personales.\n\n'
      'Participación\n'
      '• Es voluntaria. Puedes dejar de usar la aplicación cuando quieras.\n'
      '• Si tienes dificultad para respirar, dolor en el pecho u otros síntomas '
      'preocupantes, consulta a un profesional de la salud sin esperar el resultado.';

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
                  child: Text(_texto, style: tema.textTheme.bodyLarge),
                ),
              ),
              CheckboxListTile(
                value: _mayorDeEdad,
                onChanged: (v) => setState(() => _mayorDeEdad = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('Confirmo que soy mayor de 18 años y que participo '
                    'de forma voluntaria.'),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _mayorDeEdad
                    ? () async {
                        final nav = Navigator.of(context);
                        await widget.almacenamiento.guardarConsentimiento();
                        nav.pop(true);
                      }
                    : null,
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
