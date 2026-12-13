import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../idioma/ambito.dart';
import '../modelos/cuestionario.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/clasificador.dart';
import '../servicios/clasificador_tflite.dart';
import '../servicios/detector_tos.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';
import 'acerca_de.dart';
import 'centro_salud.dart';
import 'consentimiento.dart';
import 'cuestionario.dart';
import 'grabacion.dart';
import 'herramientas.dart';
import 'historial.dart';
import 'textos.dart';

class Inicio extends StatelessWidget {
  const Inicio({
    super.key,
    required this.almacenamiento,
    required this.clasificador,
    this.detector = const DetectorTosPermisivo(),
  });

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;
  final DetectorTos detector;

  Future<void> _analizar(BuildContext context) async {
    final nav = Navigator.of(context);
    if (!await almacenamiento.consentimientoAceptado()) {
      final acepto = await nav.push<bool>(
          MaterialPageRoute(builder: (_) => Consentimiento(almacenamiento: almacenamiento)));
      if (acepto != true) return;
    }
    // Cuestionario opcional: volver atrás (null) cancela el análisis.
    final respuestas = await nav
        .push<RespuestasCuestionario>(MaterialPageRoute(builder: (_) => const Cuestionario()));
    if (respuestas == null) return;
    await nav.push(MaterialPageRoute(
        builder: (_) => Grabacion(
            almacenamiento: almacenamiento,
            clasificador: clasificador,
            detector: detector,
            respuestas: respuestas)));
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
                    label: Text(context.t('inicio.analizar')),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _Fila(
                          icono: Icons.assignment_outlined,
                          texto: context.t('inicio.historial'),
                          alTocar: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => Historial(almacenamiento: almacenamiento))),
                        ),
                        const Divider(),
                        _Fila(
                          icono: Icons.local_hospital_outlined,
                          texto: context.t('inicio.centro'),
                          alTocar: () => Navigator.of(context)
                              .push(MaterialPageRoute(builder: (_) => const CentroSalud())),
                        ),
                        const Divider(),
                        _Fila(
                          icono: Icons.translate,
                          texto: context.t('inicio.idioma'),
                          detalle: context.idioma.nombre,
                          alTocar: () => mostrarSelectorIdioma(context),
                        ),
                        const Divider(),
                        _Fila(
                          icono: Icons.info_outline,
                          texto: context.t('inicio.acerca'),
                          alTocar: () => _abrirAcercaDe(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BannerInformativo(texto: context.t('aviso')),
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
              Image.asset('assets/imagenes/logo.png', width: 60, height: 60),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombreApp,
                        style: tema.textTheme.headlineMedium?.copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                      context.t('app.subtitulo'),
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
  const _Fila({required this.icono, required this.texto, required this.alTocar, this.detalle});

  final IconData icono;
  final String texto;
  final String? detalle;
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
      subtitle: detalle == null ? null : Text(detalle!),
      trailing: const Icon(Icons.chevron_right, color: ColoresSalud.textoSuave),
    );
  }
}
