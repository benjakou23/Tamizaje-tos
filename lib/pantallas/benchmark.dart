import 'dart:io' show ProcessInfo;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData, rootBundle;

import '../servicios/almacenamiento.dart';
import '../servicios/benchmark_csv.dart';
import '../servicios/clasificador_tflite.dart';
import '../servicios/estadisticas.dart';
import '../servicios/wav.dart';

const int _calentamiento = 3;
const int _repeticiones = 30;
const int _estabilidad = 100;
const List<String> _largos = ['largo_00.wav', 'largo_01.wav', 'largo_02.wav'];

/// Texto del aviso que se muestra en compilaciones que no son release.
const String textoAvisoNoRelease =
    'Esta NO es una compilación release: los tiempos no son válidos.';

/// Aviso en rojo, visible solo si la compilación no es release.
/// [esRelease] existe para poder probarlo; por defecto vale [kReleaseMode].
class AvisoNoRelease extends StatelessWidget {
  const AvisoNoRelease({super.key, this.esRelease = kReleaseMode});

  final bool esRelease;

  @override
  Widget build(BuildContext context) {
    if (esRelease) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(textoAvisoNoRelease,
          style: TextStyle(
              color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.bold)),
    );
  }
}

/// Mide latencia y estabilidad del clasificador en este teléfono.
class Benchmark extends StatefulWidget {
  const Benchmark({super.key, required this.clasificador, required this.almacenamiento});

  final ClasificadorTflite clasificador;
  final Almacenamiento almacenamiento;

  @override
  State<Benchmark> createState() => _BenchmarkState();
}

class _BenchmarkState extends State<Benchmark> {
  static const _claves = {
    'dispositivo': 'bench_dispositivo',
    'android': 'bench_android',
    'ram': 'bench_ram_gb',
    'obs': 'bench_observaciones',
  };

  final _dispositivo = TextEditingController();
  final _android = TextEditingController();
  final _ram = TextEditingController();
  final _obs = TextEditingController();

  bool _corriendo = false;
  String _progreso = '';
  String _error = '';
  DatosBenchmark? _datos;

  @override
  void initState() {
    super.initState();
    _cargarCampos();
  }

  Future<void> _cargarCampos() async {
    _dispositivo.text = await widget.almacenamiento.leerAjuste(_claves['dispositivo']!) ?? '';
    _android.text = await widget.almacenamiento.leerAjuste(_claves['android']!) ?? '';
    _ram.text = await widget.almacenamiento.leerAjuste(_claves['ram']!) ?? '';
    _obs.text = await widget.almacenamiento.leerAjuste(_claves['obs']!) ?? '';
    if (mounted) setState(() {});
  }

  Future<void> _guardarCampos() async {
    final a = widget.almacenamiento;
    await a.guardarAjuste(_claves['dispositivo']!, _dispositivo.text);
    await a.guardarAjuste(_claves['android']!, _android.text);
    await a.guardarAjuste(_claves['ram']!, _ram.text);
    await a.guardarAjuste(_claves['obs']!, _obs.text);
  }

  Future<Float32List> _audio(String nombre) async {
    final d = await rootBundle.load('assets/modelo/autoprueba/$nombre');
    return aFloat32(leerWavInt16(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes)));
  }

  double _mb(int bytes) => bytes / (1024 * 1024);

  Future<void> _ejecutar() async {
    await _guardarCampos();
    setState(() {
      _corriendo = true;
      _error = '';
      _datos = null;
    });
    try {
      final c = widget.clasificador;
      final audios = [for (final n in _largos) await _audio(n)];

      // Calentamiento (descartado).
      for (var i = 0; i < _calentamiento; i++) {
        setState(() => _progreso = 'Calentamiento ${i + 1}/$_calentamiento');
        await c.medir(audios[0]);
      }

      // 30 repeticiones por cada largo, camino completo (90 mediciones).
      final pre = <double>[], tensor = <double>[], run = <double>[], total = <double>[];
      var hechas = 0;
      for (final audio in audios) {
        for (var i = 0; i < _repeticiones; i++) {
          final t = await c.medir(audio);
          pre.add(t.preprocesoUs / 1000);
          tensor.add(t.tensorUs / 1000);
          run.add(t.inferenciaUs / 1000);
          total.add(t.totalUs / 1000);
          hechas++;
          if (hechas % 5 == 0 && mounted) {
            setState(() => _progreso = 'Mediciones $hechas/${_largos.length * _repeticiones}');
          }
        }
      }

      // Estabilidad: 100 análisis seguidos de largo_00.
      final rssAntes = _mb(ProcessInfo.currentRss);
      final seguidos = <double>[];
      for (var i = 0; i < _estabilidad; i++) {
        seguidos.add((await c.medir(audios[0])).totalUs / 1000);
        if (i % 5 == 0 && mounted) setState(() => _progreso = 'Estabilidad ${i + 1}/$_estabilidad');
      }
      final rssDespues = _mb(ProcessInfo.currentRss);
      final primeras = mediana(seguidos.sublist(0, 10));
      final ultimas = mediana(seguidos.sublist(seguidos.length - 10));

      _datos = DatosBenchmark(
        dispositivo: _dispositivo.text,
        android: _android.text,
        ramGb: _ram.text,
        observaciones: _obs.text,
        fecha: DateTime.now(),
        metricas: {
          'preproceso': resumir(pre),
          'tensor': resumir(tensor),
          'inferencia': resumir(run),
          'total': resumir(total),
        },
        primeras10Ms: primeras,
        ultimas10Ms: ultimas,
        cambioPct: cambioPorcentual(primeras, ultimas),
        rssAntesMb: rssAntes,
        rssDespuesMb: rssDespues,
      );
    } catch (e) {
      _error = 'Error: $e';
    }
    if (mounted) setState(() => _corriendo = false);
  }

  Future<void> _copiar() async {
    final d = _datos;
    if (d == null) return;
    await Clipboard.setData(ClipboardData(text: generarCsvBenchmark(d)));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('CSV copiado al portapapeles.')));
  }

  @override
  void dispose() {
    _dispositivo.dispose();
    _android.dispose();
    _ram.dispose();
    _obs.dispose();
    super.dispose();
  }

  Widget _campo(String etiqueta, TextEditingController c, {TextInputType? tipo, int lineas = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: tipo,
          maxLines: lineas,
          enabled: !_corriendo,
          decoration: InputDecoration(labelText: etiqueta, border: const OutlineInputBorder()),
        ),
      );

  String _ms(double v) => v.toStringAsFixed(2).padLeft(8);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final d = _datos;
    return Scaffold(
      appBar: AppBar(title: const Text('Benchmark')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Solo vale en compilación release, en un teléfono real, con la pantalla '
              'encendida, con batería mayor a 30 % y sin otras apps abiertas.',
              style: tema.textTheme.bodyMedium,
            ),
            const AvisoNoRelease(),
            const SizedBox(height: 16),
            _campo('Nombre del dispositivo', _dispositivo),
            _campo('Versión de Android', _android),
            _campo('RAM (GB)', _ram, tipo: TextInputType.number),
            _campo('Observaciones', _obs, lineas: 2),
            FilledButton(
              onPressed: _corriendo ? null : _ejecutar,
              child: Text(_corriendo
                  ? _progreso
                  : 'Ejecutar ($_calentamiento de calentamiento, '
                      '${_largos.length * _repeticiones} mediciones, $_estabilidad de estabilidad)'),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error, style: TextStyle(color: tema.colorScheme.error)),
              ),
            if (d != null) ...[
              const SizedBox(height: 16),
              Text('Latencia (ms), 90 mediciones', style: tema.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                '${'métrica'.padRight(12)}${'mín'.padLeft(8)}${'mediana'.padLeft(8)}'
                '${'p95'.padLeft(8)}${'máx'.padLeft(8)}\n'
                '${d.metricas.entries.map((e) => e.key.padRight(12) + _ms(e.value.minimo) + _ms(e.value.mediana) + _ms(e.value.p95) + _ms(e.value.maximo)).join('\n')}',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
              const SizedBox(height: 16),
              Text('Estabilidad ($_estabilidad análisis seguidos)', style: tema.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Mediana de las primeras 10: ${d.primeras10Ms.toStringAsFixed(2)} ms\n'
                'Mediana de las últimas 10: ${d.ultimas10Ms.toStringAsFixed(2)} ms\n'
                'Cambio: ${d.cambioPct.toStringAsFixed(1)} %\n'
                'RSS antes: ${d.rssAntesMb.toStringAsFixed(1)} MB · '
                'después: ${d.rssDespuesMb.toStringAsFixed(1)} MB',
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _copiar,
                icon: const Icon(Icons.copy),
                label: const Text('Copiar CSV'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
