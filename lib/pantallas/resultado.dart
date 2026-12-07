import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../modelos/cuestionario.dart';
import '../modelos/resultado_tos.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';
import 'centro_salud.dart';

class PantallaResultado extends StatelessWidget {
  const PantallaResultado({super.key, required this.resultado, this.respuestas});

  final ResultadoTos resultado;

  /// Respuestas del cuestionario, si las dio. No cambian la puntuación ni la categoría.
  final RespuestasCuestionario? respuestas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final alerta = resultado.alerta;
    final estilo = EstiloCategoria.de(resultado.categoria);
    String mensaje(BuildContext c) => c.t(alerta ? 'res.msg.alerta' : 'res.msg.sin');
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('res.titulo')),
        actions: const [BotonIdioma(sobreBarra: true), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MedidasSalud.margen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TarjetaSeccion(
                        titulo: context.t('res.tarjeta'),
                        icono: Icons.assignment_outlined,
                        acento: estilo.acento,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(estilo.icono, color: estilo.acento, size: 30),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(context.textos.categoria(resultado.categoria),
                                      style: tema.textTheme.headlineMedium
                                          ?.copyWith(color: estilo.acento)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(mensaje(context), style: tema.textTheme.bodyLarge),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TarjetaSeccion(
                        titulo: context.t('res.detalle'),
                        icono: Icons.analytics_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.t('res.puntuacion', {
                                'p': resultado.puntuacion.toStringAsFixed(2),
                                'u': resultado.umbral.toStringAsFixed(2),
                              }),
                              style: tema.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            MedidorPuntuacion(
                              puntuacion: resultado.puntuacion,
                              umbral: resultado.umbral,
                              color: estilo.acento,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.t('res.nota'),
                              style: tema.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      if (respuestas != null && respuestas!.tieneRespuestas) ...[
                        const SizedBox(height: 12),
                        TarjetaSeccion(
                          titulo: context.t('q.res.titulo'),
                          icono: Icons.fact_check_outlined,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final linea in respuestas!.resumen(context.textos))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(linea, style: tema.textTheme.bodyMedium),
                                ),
                              const SizedBox(height: 4),
                              Text(context.t('q.res.aviso'), style: tema.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        if (respuestas!.senalesDeAlarma) ...[
                          const SizedBox(height: 12),
                          BannerInformativo(
                              texto: context.t('q.res.alarma'), icono: Icons.priority_high),
                        ],
                      ],
                      const SizedBox(height: 12),
                      BannerInformativo(texto: context.t('aviso')),
                      const SizedBox(height: 12),
                      BotonVoz(
                        etiquetaClave: 'voz.escuchar.res',
                        construirTexto: (c) => c.t('voz.resultado', {
                          'c': c.textos.categoria(resultado.categoria),
                          'm': mensaje(c),
                          'a': c.t('aviso'),
                        }),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.t('res.tiempos', {
                          'a': '${resultado.preprocesoMs}',
                          'b': '${resultado.inferenciaMs}',
                        }),
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const CentroSalud())),
                icon: const Icon(Icons.local_hospital_outlined),
                label: Text(context.t('res.centro')),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: Text(context.t('res.volver')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
