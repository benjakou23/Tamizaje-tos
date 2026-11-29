import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';
import 'tema_salud.dart';

/// Círculo con un icono, para encabezados y listas.
class IconoCircular extends StatelessWidget {
  const IconoCircular({
    super.key,
    required this.icono,
    required this.color,
    required this.fondo,
    this.tamano = 48,
  });

  final IconData icono;
  final Color color;
  final Color fondo;
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(color: fondo, shape: BoxShape.circle),
        child: Icon(icono, color: color, size: tamano * 0.5),
      );
}

/// Tarjeta con título opcional (y un icono) y contenido.
class TarjetaSeccion extends StatelessWidget {
  const TarjetaSeccion({super.key, this.titulo, this.icono, required this.child});

  final String? titulo;
  final IconData? icono;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(MedidasSalud.margen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (titulo != null) ...[
              Row(
                children: [
                  if (icono != null) ...[
                    Icon(icono, color: ColoresSalud.primario, size: 22),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: Text(titulo!, style: tema.textTheme.titleMedium)),
                ],
              ),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Franja informativa con icono (por ejemplo, el mensaje orientativo fijo).
class BannerInformativo extends StatelessWidget {
  const BannerInformativo({super.key, required this.texto, this.icono = Icons.info_outline});

  final String texto;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ColoresSalud.primarioContenedor,
        borderRadius: BorderRadius.circular(MedidasSalud.radioBoton),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: ColoresSalud.sobrePrimarioContenedor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: ColoresSalud.sobrePrimarioContenedor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Colores e icono de cada categoría de resultado.
class EstiloCategoria {
  const EstiloCategoria(this.fondo, this.texto, this.acento, this.icono);

  final Color fondo;
  final Color texto;
  final Color acento;
  final IconData icono;

  static EstiloCategoria de(CategoriaResultado c) => switch (c) {
        CategoriaResultado.posibleAnomalia => const EstiloCategoria(
            ColoresSalud.alertaContenedor,
            ColoresSalud.sobreAlertaContenedor,
            ColoresSalud.alerta,
            Icons.warning_amber_rounded),
        CategoriaResultado.sinPatronDeAlerta => const EstiloCategoria(
            ColoresSalud.sinAlertaContenedor,
            ColoresSalud.sobreSinAlertaContenedor,
            ColoresSalud.sinAlerta,
            Icons.check_circle_outline),
      };
}

/// Barra de 0 a 1 con la puntuación del modelo y una marca en el umbral.
/// No es una probabilidad: solo ubica la puntuación respecto al umbral.
class MedidorPuntuacion extends StatelessWidget {
  const MedidorPuntuacion({
    super.key,
    required this.puntuacion,
    required this.umbral,
    required this.color,
  });

  final double puntuacion;
  final double umbral;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = puntuacion.clamp(0.0, 1.0);
    final u = umbral.clamp(0.0, 1.0);
    return Semantics(
      label: 'Puntuación ${puntuacion.toStringAsFixed(2)}, umbral ${umbral.toStringAsFixed(2)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, c) {
            final ancho = c.maxWidth;
            return SizedBox(
              height: 28,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 8,
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: ColoresSalud.primarioContenedor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 8,
                    child: Container(
                      width: ancho * p,
                      height: 12,
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                  Positioned(
                    left: ancho * u - 1.5,
                    top: 2,
                    child: Container(width: 3, height: 24, color: ColoresSalud.texto),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0', style: tema.textTheme.bodySmall),
              Text('Marca negra: umbral ${umbral.toStringAsFixed(2)}', style: tema.textTheme.bodySmall),
              Text('1', style: tema.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
