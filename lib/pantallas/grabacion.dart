import 'dart:async';

import 'package:flutter/material.dart';

import '../modelos/registro_historial.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/clasificador.dart';
import '../servicios/grabadora.dart';
import '../servicios/validacion_audio.dart';
import 'resultado.dart';

class Grabacion extends StatefulWidget {
  const Grabacion({super.key, required this.almacenamiento, required this.clasificador});

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;

  @override
  State<Grabacion> createState() => _GrabacionState();
}

class _GrabacionState extends State<Grabacion> {
  final Grabadora _grabadora = Grabadora();
  StreamSubscription<double>? _subNivel;
  Timer? _reloj;
  bool _grabando = false;
  bool _procesando = false;
  double _nivel = 0;
  double _segundos = 0;
  String? _mensaje;

  @override
  void initState() {
    super.initState();
    _subNivel = _grabadora.nivel.listen((n) {
      if (mounted) setState(() => _nivel = n);
    });
  }

  Future<void> _iniciar() async {
    if (!await _grabadora.pedirPermiso()) {
      setState(() => _mensaje = 'Se necesita permiso de micrófono para grabar la tos.');
      return;
    }
    await _grabadora.iniciar();
    setState(() {
      _grabando = true;
      _mensaje = null;
      _segundos = 0;
    });
    _reloj = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() => _segundos = _grabadora.segundos);
      if (_grabadora.lleno) _detener();
    });
  }

  Future<void> _detener() async {
    if (!_grabando || _procesando) return;
    _reloj?.cancel();
    setState(() {
      _grabando = false;
      _procesando = true;
    });
    final audio = await _grabadora.detener();
    final duracion = Duration(milliseconds: audio.length * 1000 ~/ Grabadora.sampleRate);
    if (audio.length < Grabadora.minSegundos * Grabadora.sampleRate) {
      if (!mounted) return;
      setState(() {
        _procesando = false;
        _nivel = 0;
        _mensaje = 'Se necesitan al menos 3 segundos de tos. Intenta grabar de nuevo.';
      });
      return;
    }
    if (esCasiSilencio(audio)) {
      if (!mounted) return;
      setState(() {
        _procesando = false;
        _nivel = 0;
        _mensaje = mensajeCasiSilencio;
      });
      return;
    }
    final resultado = await widget.clasificador.clasificar(audio);
    await widget.almacenamiento.guardarRegistro(RegistroHistorial.deResultado(resultado,
        fecha: DateTime.now(), duracion: duracion));
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PantallaResultado(resultado: resultado)));
  }

  @override
  void dispose() {
    _reloj?.cancel();
    _subNivel?.cancel();
    _grabadora.liberar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Grabación')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                '${_segundos.toStringAsFixed(1)} / ${Grabadora.maxSegundos} s',
                textAlign: TextAlign.center,
                style: tema.textTheme.displayMedium,
              ),
              const SizedBox(height: 24),
              LinearProgressIndicator(value: _grabando ? _nivel : 0, minHeight: 12),
              const SizedBox(height: 8),
              Text('Nivel de entrada', textAlign: TextAlign.center, style: tema.textTheme.bodySmall),
              const SizedBox(height: 24),
              Text(
                _grabando
                    ? 'Tose cerca del micrófono. Detén cuando termines (mínimo 3 s).'
                    : 'Acerca el teléfono y presiona el botón para empezar.',
                textAlign: TextAlign.center,
              ),
              if (_mensaje != null) ...[
                const SizedBox(height: 16),
                Text(_mensaje!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: tema.colorScheme.error)),
              ],
              const Spacer(),
              if (_procesando)
                const Center(child: CircularProgressIndicator())
              else if (_grabando)
                FilledButton.icon(
                  onPressed: _detener,
                  icon: const Icon(Icons.stop),
                  label: const Text('Detener'),
                )
              else
                FilledButton.icon(
                  onPressed: _iniciar,
                  icon: const Icon(Icons.mic),
                  label: const Text('Grabar'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
