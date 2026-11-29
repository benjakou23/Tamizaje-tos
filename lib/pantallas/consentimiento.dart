import 'package:flutter/material.dart';

import '../servicios/almacenamiento.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';
import 'textos.dart';

class Consentimiento extends StatefulWidget {
  const Consentimiento({super.key, required this.almacenamiento});

  final Almacenamiento almacenamiento;

  @override
  State<Consentimiento> createState() => _ConsentimientoState();
}

class _Seccion {
  const _Seccion(this.titulo, this.icono, this.lineas);

  final String titulo;
  final IconData icono;
  final List<String> lineas;
}

class _ConsentimientoState extends State<Consentimiento> {
  bool _mayorDeEdad = false;

  static const List<_Seccion> _secciones = [
    _Seccion('Prototipo de investigación', Icons.science_outlined, [
      'Esta aplicación es un prototipo de investigación de una tesis a cargo de '
          '$tesistaNombre ($tesistaInstitucion). Contacto: $tesistaCorreo.',
    ]),
    _Seccion('Qué hace', Icons.mic_none, [
      'Graba tu tos y un modelo de inteligencia artificial emite una alerta orientativa.',
    ]),
    _Seccion('Qué NO hace', Icons.block, [
      '• No diagnostica ni indica qué enfermedad podría haber.',
      '• No reemplaza una evaluación médica.',
      '• Puede equivocarse en ambos sentidos: puede emitir una alerta sin que haya '
          'ningún problema, y puede no emitirla aunque lo haya.',
      '• El modelo se entrenó con datos públicos de otras poblaciones.',
    ]),
    _Seccion('Tus datos', Icons.lock_outline, [
      '• El audio se procesa en este teléfono, sin internet. No se guarda ni se envía.',
      '• No se te pide nombre ni DNI.',
      '• En el teléfono solo se guardan el resultado, la fecha, la duración y los '
          'tiempos de procesamiento.',
      '• Puedes borrar el historial en cualquier momento.',
      '• El tratamiento de datos está orientado a la Ley 29733, Ley de Protección '
          'de Datos Personales.',
    ]),
    _Seccion('Participación', Icons.volunteer_activism_outlined, [
      '• Es voluntaria. Puedes dejar de usar la aplicación cuando quieras.',
      '• Si tienes dificultad para respirar, dolor en el pecho u otros síntomas '
          'preocupantes, consulta a un profesional de la salud sin esperar el resultado.',
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Consentimiento')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(MedidasSalud.margen),
                itemCount: _secciones.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final s = _secciones[i];
                  return TarjetaSeccion(
                    titulo: s.titulo,
                    icono: s.icono,
                    child: Text(s.lineas.join('\n'), style: tema.textTheme.bodyLarge),
                  );
                },
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: ColoresSalud.tarjeta,
                border: Border(top: BorderSide(color: ColoresSalud.borde)),
              ),
              padding: const EdgeInsets.fromLTRB(MedidasSalud.margen, 8, MedidasSalud.margen, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    value: _mayorDeEdad,
                    onChanged: (v) => setState(() => _mayorDeEdad = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Confirmo que soy mayor de 18 años y que participo '
                        'de forma voluntaria.'),
                  ),
                  const SizedBox(height: 4),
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
          ],
        ),
      ),
    );
  }
}
