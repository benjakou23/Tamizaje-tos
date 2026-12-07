import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../modelos/cuestionario.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';

/// Cuestionario opcional de síntomas y exposición, antes de grabar.
///
/// Al terminar devuelve con `Navigator.pop`:
/// - [RespuestasCuestionario] con lo respondido ("Continuar"),
/// - un [RespuestasCuestionario] vacío ("Omitir"),
/// - null si la persona vuelve atrás (cancela el análisis).
class Cuestionario extends StatefulWidget {
  const Cuestionario({super.key});

  @override
  State<Cuestionario> createState() => _CuestionarioState();
}

class _CuestionarioState extends State<Cuestionario> {
  RangoEdad? _edad;
  Tabaquismo? _tabaquismo;
  HumoLena? _humoLena;
  DuracionTos? _duracionTos;
  final Set<Sintoma> _sintomas = {};

  RespuestasCuestionario get _respuestas => RespuestasCuestionario(
        edad: _edad,
        tabaquismo: _tabaquismo,
        humoLena: _humoLena,
        duracionTos: _duracionTos,
        sintomas: Set.of(_sintomas),
      );

  /// Texto para la guía por voz: introducción y cada pregunta con sus opciones.
  String _textoParaVoz(BuildContext c) {
    String bloque(String pregunta, Iterable<String> opciones) =>
        '${c.t(pregunta)} ${opciones.map(c.t).join(', ')}.';
    return [
      c.t('q.intro'),
      bloque('q.edad.p', RangoEdad.values.map((v) => 'q.edad.${v.name}')),
      bloque('q.tab.p', Tabaquismo.values.map((v) => 'q.tab.${v.name}')),
      bloque('q.lena.p', HumoLena.values.map((v) => 'q.lena.${v.name}')),
      bloque('q.tos.p', DuracionTos.values.map((v) => 'q.tos.${v.name}')),
      bloque('q.sint.p', Sintoma.values.map((v) => 'q.sint.${v.name}')),
    ].join(' ');
  }

  /// Pregunta de respuesta única: una ficha con opciones tipo "chip".
  Widget _unica<T extends Enum>({
    required String preguntaClave,
    required String grupo,
    required List<T> valores,
    required T? actual,
    required void Function(T?) alCambiar,
  }) {
    return TarjetaSeccion(
      titulo: context.t(preguntaClave),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in valores)
            ChoiceChip(
              label: _EtiquetaFicha(context.t('$grupo.${v.name}')),
              selected: actual == v,
              onSelected: (marcado) => setState(() => alCambiar(marcado ? v : null)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('q.titulo')),
        actions: const [BotonIdioma(sobreBarra: true), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(MedidasSalud.margen),
                children: [
                  BannerInformativo(texto: context.t('q.intro'), icono: Icons.lock_outline),
                  const SizedBox(height: 12),
                  BotonVoz(etiquetaClave: 'voz.escuchar.q', construirTexto: _textoParaVoz),
                  const SizedBox(height: 12),
                  _unica<RangoEdad>(
                    preguntaClave: 'q.edad.p',
                    grupo: 'q.edad',
                    valores: RangoEdad.values,
                    actual: _edad,
                    alCambiar: (v) => _edad = v,
                  ),
                  const SizedBox(height: 12),
                  _unica<Tabaquismo>(
                    preguntaClave: 'q.tab.p',
                    grupo: 'q.tab',
                    valores: Tabaquismo.values,
                    actual: _tabaquismo,
                    alCambiar: (v) => _tabaquismo = v,
                  ),
                  const SizedBox(height: 12),
                  _unica<HumoLena>(
                    preguntaClave: 'q.lena.p',
                    grupo: 'q.lena',
                    valores: HumoLena.values,
                    actual: _humoLena,
                    alCambiar: (v) => _humoLena = v,
                  ),
                  const SizedBox(height: 12),
                  _unica<DuracionTos>(
                    preguntaClave: 'q.tos.p',
                    grupo: 'q.tos',
                    valores: DuracionTos.values,
                    actual: _duracionTos,
                    alCambiar: (v) => _duracionTos = v,
                  ),
                  const SizedBox(height: 12),
                  TarjetaSeccion(
                    titulo: context.t('q.sint.p'),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in Sintoma.values)
                          FilterChip(
                            label: _EtiquetaFicha(context.t('q.sint.${s.name}')),
                            selected: _sintomas.contains(s),
                            onSelected: (marcado) => setState(
                                () => marcado ? _sintomas.add(s) : _sintomas.remove(s)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(context.t('q.res.aviso'), style: tema.textTheme.bodySmall),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: ColoresSalud.tarjeta,
                border: Border(top: BorderSide(color: ColoresSalud.borde)),
              ),
              padding: const EdgeInsets.fromLTRB(MedidasSalud.margen, 12, MedidasSalud.margen, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(_respuestas),
                    child: Text(context.t('q.continuar')),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(const RespuestasCuestionario()),
                    child: Text(context.t('q.omitir')),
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

/// Texto de una ficha de respuesta. Las fichas de Flutter no dejan saltar de línea
/// por defecto y cortan el texto largo (p. ej. "Falta de aire o dificultad para
/// respirar" al marcarse, que agrega una marca de verificación); aquí se permiten
/// dos líneas.
class _EtiquetaFicha extends StatelessWidget {
  const _EtiquetaFicha(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Text(texto, softWrap: true, maxLines: 2);
}
