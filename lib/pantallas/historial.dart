import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../modelos/registro_historial.dart';
import '../modelos/resultado_tos.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/exportar_csv.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';

class Historial extends StatefulWidget {
  const Historial({super.key, required this.almacenamiento});

  final Almacenamiento almacenamiento;

  @override
  State<Historial> createState() => _HistorialState();
}

class _HistorialState extends State<Historial> {
  late Future<List<RegistroHistorial>> _registros = widget.almacenamiento.listarRegistros();

  String _fecha(DateTime d) {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(d.day)}/${dos(d.month)}/${d.year} ${dos(d.hour)}:${dos(d.minute)}';
  }

  Future<void> _borrar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Borrar historial'),
        content: const Text('Se borrarán todos los resultados guardados en este teléfono.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Borrar todo')),
        ],
      ),
    );
    if (confirmar != true) return;
    await widget.almacenamiento.borrarHistorial();
    setState(() => _registros = widget.almacenamiento.listarRegistros());
  }

  Future<void> _exportar(List<RegistroHistorial> lista) async {
    final nuevos = lista.where((r) => !r.esAntiguo).length;
    await Clipboard.setData(ClipboardData(text: generarCsv(lista)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('CSV copiado al portapapeles ($nuevos registros; '
            'los antiguos no se incluyen).')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial')),
      body: SafeArea(
        child: FutureBuilder<List<RegistroHistorial>>(
          future: _registros,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final lista = snap.data!;
            return Column(
              children: [
                Expanded(
                  child: lista.isEmpty
                      ? const _SinRegistros()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                              MedidasSalud.margen, 8, MedidasSalud.margen, 8),
                          itemCount: lista.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (_, i) => _TarjetaRegistro(
                              registro: lista[i], fecha: _fecha(lista[i].fecha)),
                        ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(MedidasSalud.margen, 8, MedidasSalud.margen, 0),
                  child: BannerInformativo(texto: mensajeOrientativo),
                ),
                Padding(
                  padding: const EdgeInsets.all(MedidasSalud.margen),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: lista.any((r) => !r.esAntiguo) ? () => _exportar(lista) : null,
                        icon: const Icon(Icons.copy),
                        label: const Text('Exportar CSV (copiar)'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: lista.isEmpty ? null : _borrar,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Borrar todo el historial'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SinRegistros extends StatelessWidget {
  const _SinRegistros();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconoCircular(
                icono: Icons.history,
                color: ColoresSalud.primario,
                fondo: ColoresSalud.primarioContenedor,
                tamano: 72),
            const SizedBox(height: 16),
            Text('Aún no hay análisis guardados.',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _TarjetaRegistro extends StatelessWidget {
  const _TarjetaRegistro({required this.registro, required this.fecha});

  final RegistroHistorial registro;
  final String fecha;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = registro;
    final seg = (r.duracion.inMilliseconds / 1000).toStringAsFixed(1);
    if (r.esAntiguo) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const IconoCircular(
                  icono: Icons.history,
                  color: ColoresSalud.textoSuave,
                  fondo: ColoresSalud.fondo),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Registro antiguo (clasificador simulado)',
                        style: tema.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text('$fecha · $seg s', style: tema.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final estilo = EstiloCategoria.de(r.categoria!);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconoCircular(icono: estilo.icono, color: estilo.acento, fondo: estilo.fondo),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.categoria!.etiqueta, style: tema.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text('$fecha · $seg s', style: tema.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _Dato('Puntuación ${r.puntuacion!.toStringAsFixed(2)}'),
                      _Dato('preproceso ${r.preprocesoMs ?? '-'} ms'),
                      _Dato('inferencia ${r.inferenciaMs ?? '-'} ms'),
                    ],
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

class _Dato extends StatelessWidget {
  const _Dato(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ColoresSalud.primarioContenedor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(texto,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: ColoresSalud.sobrePrimarioContenedor, fontWeight: FontWeight.w600)),
    );
  }
}
