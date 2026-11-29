import 'package:flutter/material.dart';

import '../modelos/resultado_tos.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';

class PantallaResultado extends StatelessWidget {
  const PantallaResultado({super.key, required this.resultado});

  final ResultadoTos resultado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final alerta = resultado.alerta;
    final estilo = EstiloCategoria.de(resultado.categoria);
    final mensaje = alerta
        ? 'El modelo detectó en la grabación patrones acústicos que suele asociar con '
            'personas con síntomas respiratorios. Se recomienda consultar a un '
            'profesional de la salud.'
        : 'El modelo no detectó en la grabación patrones de alerta. Esto no descarta '
            'ninguna enfermedad. Si tienes síntomas, consulta a un profesional de la salud.';
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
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
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: estilo.fondo,
                          borderRadius: BorderRadius.circular(MedidasSalud.radioTarjeta + 4),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconoCircular(
                                icono: estilo.icono,
                                color: Colors.white,
                                fondo: estilo.acento,
                                tamano: 52),
                            const SizedBox(height: 14),
                            Text(resultado.categoria.etiqueta,
                                style: tema.textTheme.headlineMedium
                                    ?.copyWith(color: estilo.texto)),
                            const SizedBox(height: 10),
                            Text(mensaje,
                                style: tema.textTheme.bodyLarge?.copyWith(color: estilo.texto)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TarjetaSeccion(
                        titulo: 'Detalle del modelo',
                        icono: Icons.analytics_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Puntuación del modelo: ${resultado.puntuacion.toStringAsFixed(2)} '
                              '(umbral ${resultado.umbral.toStringAsFixed(2)})',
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
                              'La puntuación NO es una probabilidad de enfermedad ni una medida '
                              'de certeza clínica. El rendimiento del modelo es limitado.',
                              style: tema.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const BannerInformativo(texto: mensajeOrientativo),
                      const SizedBox(height: 12),
                      Text(
                        'Preproceso ${resultado.preprocesoMs} ms · '
                        'inferencia ${resultado.inferenciaMs} ms',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Volver al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
