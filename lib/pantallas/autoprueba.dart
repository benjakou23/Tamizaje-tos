import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../servicios/clasificador_tflite.dart';
import '../servicios/preprocesamiento.dart';
import '../servicios/wav.dart';

const double _tolerancia = 0.01;

class _Fila {
  _Fila(this.archivo, this.camino, this.esperado, this.obtenido, this.preMs, this.infMs);

  final String archivo;
  final String camino;
  final double esperado;
  final double obtenido;
  final int preMs;
  final int infMs;

  double get diferencia => (obtenido - esperado).abs();
  bool get ok => diferencia <= _tolerancia;
}

/// Compara, en el dispositivo, la puntuación de la app con la de Python.
/// - Los 3 audios largos van por el camino completo (el mismo de la grabación).
/// - Los 6 golden van solo por logMelDeVentana + inferencia (sin renormalizar),
///   porque el camino completo les añade un artefacto de 1 LSB ya identificado.
class Autoprueba extends StatefulWidget {
  const Autoprueba({super.key, required this.clasificador});

  final ClasificadorTflite clasificador;

  @override
  State<Autoprueba> createState() => _AutopruebaState();
}

class _AutopruebaState extends State<Autoprueba> {
  final List<_Fila> _filas = [];
  int _total = 0;
  bool _corriendo = false;
  String _error = '';

  Future<List<Map<String, dynamic>>> _esperados(String ruta) async =>
      (jsonDecode(await rootBundle.loadString(ruta)) as List).cast<Map<String, dynamic>>();

  Future<Int16List> _wav(String ruta) async {
    final d = await rootBundle.load(ruta);
    return leerWavInt16(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
  }

  Future<void> _ejecutar() async {
    setState(() {
      _corriendo = true;
      _filas.clear();
      _error = '';
    });
    try {
      final largos = await _esperados('assets/modelo/autoprueba/esperados.json');
      final goldens = await _esperados('assets/modelo/golden/esperados.json');
      _total = largos.length + goldens.length;

      for (final e in largos) {
        final nombre = e['archivo'] as String;
        final pcm = await _wav('assets/modelo/autoprueba/$nombre');
        final r = await widget.clasificador.clasificar(aFloat32(pcm));
        _filas.add(_Fila(nombre, 'camino completo', (e['prob_tflite'] as num).toDouble(),
            r.puntuacion, r.preprocesoMs, r.inferenciaMs));
        if (mounted) setState(() {});
      }

      for (final e in goldens) {
        final nombre = e['archivo'] as String;
        final pcm = await _wav('assets/modelo/golden/$nombre');
        final ventana = Float64List(kWin);
        for (var i = 0; i < kWin && i < pcm.length; i++) {
          ventana[i] = pcm[i] / 32767.0;
        }
        final r = await widget.clasificador.puntuacionDeVentana(ventana);
        _filas.add(_Fila(nombre, 'ventana directa', (e['prob_tflite'] as num).toDouble(),
            r.puntuacion, r.preprocesoMs, r.inferenciaMs));
        if (mounted) setState(() {});
      }
    } catch (e) {
      _error = 'Error: $e';
    }
    if (mounted) setState(() => _corriendo = false);
  }

  @override
  Widget build(BuildContext context) {
    final terminado = _total > 0 && _filas.length == _total;
    final todos = terminado && _filas.every((f) => f.ok);
    return Scaffold(
      appBar: AppBar(title: const Text('Autoprueba del modelo')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Compara la puntuación de la app con la calculada en Python. '
                  'Tolerancia: ±0.01. Los audios largos usan el camino completo; los '
                  'golden entran por la ventana ya cuantizada.'),
              const SizedBox(height: 8),
              Text(
                'Las latencias solo valen en compilación release (flutter run --release) '
                'en un teléfono real.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: _corriendo ? null : _ejecutar, child: const Text('Ejecutar')),
              const SizedBox(height: 12),
              if (_error.isNotEmpty)
                Text(_error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              Expanded(
                child: ListView(
                  children: [
                    for (final f in _filas)
                      ListTile(
                        dense: true,
                        leading: Icon(f.ok ? Icons.check_circle : Icons.cancel,
                            color: f.ok ? Colors.green : Colors.red),
                        title: Text('${f.archivo} · ${f.camino}'),
                        subtitle: Text(
                            'esperado ${f.esperado.toStringAsFixed(4)} · obtenido '
                            '${f.obtenido.toStringAsFixed(4)} · dif ${f.diferencia.toStringAsFixed(4)}\n'
                            'preproceso ${f.preMs} ms · inferencia ${f.infMs} ms'),
                        isThreeLine: true,
                      ),
                  ],
                ),
              ),
              if (terminado)
                Text(
                  todos
                      ? 'Veredicto: los $_total audios están dentro de la tolerancia.'
                      : 'Veredicto: hay audios fuera de la tolerancia '
                          '(${_filas.where((f) => !f.ok).length} de $_total).',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: todos ? Colors.green : Colors.red),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
