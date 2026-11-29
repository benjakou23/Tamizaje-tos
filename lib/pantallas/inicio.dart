import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/clasificador.dart';
import '../servicios/clasificador_tflite.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';
import 'acerca_de.dart';
import 'consentimiento.dart';
import 'grabacion.dart';
import 'herramientas.dart';
import 'historial.dart';
import 'textos.dart';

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

  void _abrirAcercaDe(BuildContext context) {
    final nav = Navigator.of(context);
    final c = clasificador;
    nav.push(MaterialPageRoute(
        builder: (_) => AcercaDe(
              alAbrirHerramientas: c is ClasificadorTflite
                  ? () => nav.push(MaterialPageRoute(
                      builder: (_) => Herramientas(clasificador: c, almacenamiento: almacenamiento)))
                  : null,
            )));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(MedidasSalud.margen),
          children: [
            _Cabecera(tema: tema),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _analizar(context),
              icon: const Icon(Icons.mic),
              label: const Text('Analizar tos'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _Acceso(
                    icono: Icons.history,
                    texto: 'Historial',
                    alTocar: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => Historial(almacenamiento: almacenamiento))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Acceso(
                    icono: Icons.info_outline,
                    texto: 'Acerca de',
                    alTocar: () => _abrirAcercaDe(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const BannerInformativo(texto: mensajeOrientativo),
          ],
        ),
      ),
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.tema});

  final ThemeData tema;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColoresSalud.primario, ColoresSalud.secundario],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: const Icon(Icons.graphic_eq, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 20),
          Text(nombreApp,
              style: tema.textTheme.headlineMedium?.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text(
            'Alerta orientativa a partir del sonido de la tos. '
            'Prototipo de investigación.',
            style: tema.textTheme.bodyLarge?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({required this.icono, required this.texto, required this.alTocar});

  final IconData icono;
  final String texto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            children: [
              IconoCircular(
                  icono: icono,
                  color: ColoresSalud.primario,
                  fondo: ColoresSalud.primarioContenedor),
              const SizedBox(height: 10),
              Text(texto, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
