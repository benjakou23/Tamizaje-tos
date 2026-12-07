import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../servicios/ayuda.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';

/// Ayuda para llegar a un centro de salud. No contiene datos de
/// establecimientos: abre la aplicación de mapas con una búsqueda y muestra
/// líneas de ayuda con el número escrito en el marcador.
class CentroSalud extends StatelessWidget {
  const CentroSalud({super.key});

  Future<void> _abrir(BuildContext context, Future<bool> Function() accion) async {
    final mensajes = ScaffoldMessenger.of(context);
    final error = context.t('centro.error');
    if (!await accion()) {
      mensajes.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final lanzador = context.lanzador;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('centro.titulo'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(MedidasSalud.margen),
          children: [
            BannerInformativo(texto: context.t('centro.intro'), icono: Icons.local_hospital_outlined),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _abrir(context, () => abrirMapaCentros(lanzador)),
              icon: const Icon(Icons.map_outlined),
              label: Text(context.t('centro.buscar')),
            ),
            const SizedBox(height: 8),
            Text(context.t('centro.privacidad'), style: tema.textTheme.bodySmall),
            const SizedBox(height: 20),
            TarjetaSeccion(
              titulo: context.t('centro.lineas'),
              icono: Icons.call_outlined,
              child: Column(
                children: [
                  for (final l in lineasDeAyuda)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.t(l.claveNombre), style: tema.textTheme.titleSmall),
                                Text(l.numero, style: tema.textTheme.titleLarge),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                            onPressed: () =>
                                _abrir(context, () => lanzador.abrir(uriLlamar(l.numero))),
                            icon: const Icon(Icons.call),
                            label: Text(context.t('centro.llamar')),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            BannerInformativo(texto: context.t('aviso')),
          ],
        ),
      ),
    );
  }
}
