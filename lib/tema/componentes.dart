import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../idioma/idioma.dart';
import '../modelos/resultado_tos.dart';
import '../servicios/voz.dart';
import 'tema_salud.dart';

/// Icono sobre un cuadrado de esquinas suaves, para listas y encabezados.
class InsigniaIcono extends StatelessWidget {
  const InsigniaIcono({
    super.key,
    required this.icono,
    required this.color,
    required this.fondo,
    this.tamano = 44,
  });

  final IconData icono;
  final Color color;
  final Color fondo;
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
        width: tamano,
        height: tamano,
        decoration:
            BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(MedidasSalud.radioBoton)),
        child: Icon(icono, color: color, size: tamano * 0.52),
      );
}

/// Tarjeta tipo ficha: cabecera con título e icono sobre fondo azul claro y
/// contenido debajo. Con [acento], lleva una franja lateral de ese color.
class TarjetaSeccion extends StatelessWidget {
  const TarjetaSeccion({super.key, this.titulo, this.icono, this.acento, required this.child});

  final String? titulo;
  final IconData? icono;
  final Color? acento;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final contenido = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titulo != null)
          Container(
            color: ColoresSalud.primarioContenedor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              children: [
                if (icono != null) ...[
                  Icon(icono, color: ColoresSalud.primario, size: 20),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(titulo!,
                      style: tema.textTheme.titleSmall
                          ?.copyWith(color: ColoresSalud.sobrePrimarioContenedor)),
                ),
              ],
            ),
          ),
        Padding(padding: const EdgeInsets.all(16), child: child),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        color: ColoresSalud.tarjeta,
        borderRadius: BorderRadius.circular(MedidasSalud.radioTarjeta),
        border: Border.all(color: ColoresSalud.borde),
      ),
      clipBehavior: Clip.antiAlias,
      child: acento == null
          ? contenido
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 6, color: acento),
                  Expanded(child: contenido),
                ],
              ),
            ),
    );
  }
}

/// Nota con barra lateral (por ejemplo, el mensaje orientativo fijo).
class BannerInformativo extends StatelessWidget {
  const BannerInformativo({super.key, required this.texto, this.icono = Icons.info_outline});

  final String texto;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColoresSalud.primarioContenedor,
        borderRadius: BorderRadius.circular(4),
        border: const Border(left: BorderSide(color: ColoresSalud.primario, width: 4)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: ColoresSalud.primario),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: ColoresSalud.sobrePrimarioContenedor, fontWeight: FontWeight.w600),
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
            Icons.report_problem_outlined),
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
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 8,
                    child: Container(
                      width: ancho * p,
                      height: 12,
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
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
            children: [
              Text('0', style: tema.textTheme.bodySmall),
              Expanded(
                child: Text(context.t('res.marca', {'u': umbral.toStringAsFixed(2)}),
                    textAlign: TextAlign.center, style: tema.textTheme.bodySmall),
              ),
              Text('1', style: tema.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

/// Botón que lee un texto en voz alta y lo detiene al volver a tocarlo.
/// [construirTexto] se evalúa al tocar, así usa el idioma vigente.
class BotonVoz extends StatefulWidget {
  const BotonVoz({super.key, required this.etiquetaClave, required this.construirTexto});

  /// Clave del texto del botón cuando está en reposo (p. ej. 'voz.escuchar.res').
  final String etiquetaClave;
  final String Function(BuildContext context) construirTexto;

  @override
  State<BotonVoz> createState() => _BotonVozState();
}

class _BotonVozState extends State<BotonVoz> {
  Voz? _voz;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _voz = context.voz;
  }

  @override
  void dispose() {
    _voz?.detener();
    super.dispose();
  }

  Future<void> _alTocar() async {
    final voz = _voz!;
    if (voz.hablando.value) {
      await voz.detener();
      return;
    }
    final idioma = context.idioma;
    final texto = widget.construirTexto(context);
    final resultado = await voz.hablar(texto, idioma);
    if (!mounted) return;
    final mensaje = switch (resultado) {
      ResultadoVoz.ok => null,
      ResultadoVoz.aproximada => context.t('voz.aprox'),
      ResultadoVoz.noDisponible => context.t('voz.nodisp'),
    };
    if (mensaje != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final voz = _voz ?? context.voz;
    return ValueListenableBuilder<bool>(
      valueListenable: voz.hablando,
      builder: (context, hablando, _) => OutlinedButton.icon(
        onPressed: _alTocar,
        icon: Icon(hablando ? Icons.stop_circle_outlined : Icons.volume_up_outlined),
        label: Text(hablando ? context.t('voz.detener') : context.t(widget.etiquetaClave)),
      ),
    );
  }
}

/// Abre la lista de idiomas y cambia el idioma de la app al elegir uno.
Future<void> mostrarSelectorIdioma(BuildContext context) {
  final controlador = Ambito.maybeOf(context)?.notifier;
  final actual = context.idioma;
  return showDialog<void>(
    context: context,
    builder: (dialogo) => SimpleDialog(
      title: Text(context.t('idioma.titulo')),
      children: [
        for (final i in Idioma.values)
          ListTile(
            title: Text(i.nombre),
            trailing: i == actual
                ? const Icon(Icons.check, color: ColoresSalud.primario)
                : null,
            onTap: () {
              controlador?.cambiar(i);
              Navigator.pop(dialogo);
            },
          ),
      ],
    ),
  );
}

/// Botón pequeño con el idioma actual (ES, QU) que abre el selector.
/// [sobreBarra]: true cuando va dentro de la barra azul (texto blanco; con el
/// color normal quedaría azul sobre azul y no se vería).
class BotonIdioma extends StatelessWidget {
  const BotonIdioma({super.key, this.sobreBarra = false});

  final bool sobreBarra;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: sobreBarra ? TextButton.styleFrom(foregroundColor: Colors.white) : null,
      onPressed: () => mostrarSelectorIdioma(context),
      icon: const Icon(Icons.translate, size: 20),
      label: Text(context.idioma.codigo.toUpperCase()),
    );
  }
}

/// Opción de respuesta seleccionable (reemplaza a ChoiceChip/FilterChip, que no
/// crecen con textos largos y cortan la segunda línea). Crece con el texto,
/// muestra una marca cuando está elegida y mide al menos 48 dp de alto.
class FichaOpcion extends StatelessWidget {
  const FichaOpcion({
    super.key,
    required this.texto,
    required this.marcada,
    required this.alTocar,
  });

  final String texto;
  final bool marcada;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colorTexto = marcada ? ColoresSalud.sobreSinAlertaContenedor : ColoresSalud.texto;
    return Semantics(
      button: true,
      selected: marcada,
      child: Material(
        color: marcada ? ColoresSalud.sinAlertaContenedor : ColoresSalud.fondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MedidasSalud.radioBoton),
          side: BorderSide(
              color: marcada ? ColoresSalud.secundario : ColoresSalud.borde,
              width: marcada ? 1.5 : 1),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MedidasSalud.radioBoton)),
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (marcada) ...[
                    Icon(Icons.check, size: 18, color: colorTexto),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      texto,
                      softWrap: true,
                      style: tema.textTheme.bodyMedium
                          ?.copyWith(color: colorTexto, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Caja de aviso de la pantalla de grabación (permiso, corta, silencio, sin tos).
/// [clave] es la clave de texto que se muestra.
class AvisoGrabacion extends StatelessWidget {
  const AvisoGrabacion(this.clave, {super.key});

  final String clave;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColoresSalud.alertaContenedor,
        borderRadius: BorderRadius.circular(MedidasSalud.radioBoton),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: ColoresSalud.sobreAlertaContenedor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(context.t(clave),
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: ColoresSalud.sobreAlertaContenedor)),
          ),
        ],
      ),
    );
  }
}
