import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            const _Cabecera(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(MedidasSalud.margen),
                children: [
                  FilledButton.icon(
                    onPressed: () => _analizar(context),
                    icon: const Icon(Icons.mic),
                    label: const Text('Analizar tos'),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _Fila(
                          icono: Icons.assignment_outlined,
                          texto: 'Historial',
                          alTocar: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => Historial(almacenamiento: almacenamiento))),
                        ),
                        const Divider(),
                        _Fila(
                          icono: Icons.info_outline,
                          texto: 'Acerca de',
                          alTocar: () => _abrirAcercaDe(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const BannerInformativo(texto: mensajeOrientativo),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cabecera azul plana con la marca de la aplicación.
class _Cabecera extends StatelessWidget {
  const _Cabecera();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      width: double.infinity,
      color: ColoresSalud.primario,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(MedidasSalud.margen, 20, MedidasSalud.margen, 24),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(MedidasSalud.radioBoton),
                ),
                child: const Icon(Icons.medical_services_outlined,
                    color: ColoresSalud.primario, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombreApp,
                        style: tema.textTheme.headlineMedium?.copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                      'Alerta orientativa a partir del sonido de la tos. '
                      'Prototipo de investigación.',
                      style: tema.textTheme.bodyMedium?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.icono, required this.texto, required this.alTocar});

  final IconData icono;
  final String texto;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: alTocar,
      minVerticalPadding: 14,
      leading: InsigniaIcono(
          icono: icono,
          color: ColoresSalud.primario,
          fondo: ColoresSalud.primarioContenedor,
          tamano: 40),
      title: Text(texto, style: Theme.of(context).textTheme.titleSmall),
      trailing: const Icon(Icons.chevron_right, color: ColoresSalud.textoSuave),
    );
  }
}
