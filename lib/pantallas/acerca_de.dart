import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';
import '../servicios/acceso_herramientas.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';
import 'textos.dart';

class AcercaDe extends StatefulWidget {
  /// [alAbrirHerramientas]: se llama tras [toquesNecesarios] toques seguidos
  /// sobre la versión. Si es null, el acceso no existe.
  const AcercaDe({super.key, this.alAbrirHerramientas});

  final VoidCallback? alAbrirHerramientas;

  @override
  State<AcercaDe> createState() => _AcercaDeState();
}

class _AcercaDeState extends State<AcercaDe> {
  final ContadorToques _toques = ContadorToques();

  void _tocarVersion() {
    if (_toques.registrar(DateTime.now())) widget.alAbrirHerramientas?.call();
  }

  static const List<(String, IconData, String)> _secciones = [
    (
      'Propósito y límites',
      Icons.flag_outlined,
      '$nombreApp es un prototipo de investigación de tamizaje orientativo. No es un '
          'diagnóstico, no indica qué enfermedad podría haber y no reemplaza una '
          'evaluación médica.',
    ),
    (
      'El modelo',
      Icons.memory,
      'Es una red neuronal convolucional (CNN) propia, entrenada con el conjunto de '
          'datos COUGHVID (licencia CC BY 4.0).\n'
          '• Artículo: https://www.nature.com/articles/s41597-021-00937-4\n'
          '• DOI: 10.5281/zenodo.7024894',
    ),
    (
      'Validación externa',
      Icons.fact_check_outlined,
      'Se evaluó con datos de Coswara (licencia CC BY-NC-ND 4.0) para medir su '
          'comportamiento con datos externos; el rendimiento fue limitado.\n'
          'https://github.com/iiscleap/Coswara-Data\n'
          'La aplicación no incluye ningún audio de Coswara.',
    ),
    (
      'Audios de prueba',
      Icons.audiotrack_outlined,
      'Los audios de prueba incluidos en la aplicación provienen de COUGHVID '
          '(licencia CC BY 4.0).',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MedidasSalud.margen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (titulo, icono, texto) in _secciones) ...[
                TarjetaSeccion(
                  titulo: titulo,
                  icono: icono,
                  child: SelectableText(texto, style: Theme.of(context).textTheme.bodyLarge),
                ),
                const SizedBox(height: 12),
              ],
              const BannerInformativo(texto: mensajeOrientativo),
              const SizedBox(height: 24),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _tocarVersion,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Versión $versionApp',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
