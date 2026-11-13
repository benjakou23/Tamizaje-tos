import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../modelos/registro_historial.dart';
import '../modelos/resultado_tos.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/exportar_csv.dart';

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
                      ? const Center(child: Text('Aún no hay análisis guardados.'))
                      : ListView.separated(
                          itemCount: lista.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final r = lista[i];
                            final seg = (r.duracion.inMilliseconds / 1000).toStringAsFixed(1);
                            if (r.esAntiguo) {
                              return ListTile(
                                leading: const Icon(Icons.history),
                                title: const Text('Registro antiguo (clasificador simulado)'),
                                subtitle: Text('${_fecha(r.fecha)} · $seg s'),
                              );
                            }
                            return ListTile(
                              leading: Icon(
                                  r.alerta ? Icons.warning_amber : Icons.check_circle_outline),
                              title: Text(r.categoria!.etiqueta),
                              subtitle: Text('${_fecha(r.fecha)} · $seg s\n'
                                  'Puntuación: ${r.puntuacion!.toStringAsFixed(2)} · '
                                  'preproceso ${r.preprocesoMs ?? '-'} ms · '
                                  'inferencia ${r.inferenciaMs ?? '-'} ms'),
                              isThreeLine: true,
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(mensajeOrientativo,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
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
