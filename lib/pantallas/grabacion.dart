import 'dart:async';

import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../modelos/cuestionario.dart';
import '../modelos/registro_historial.dart';
import '../servicios/almacenamiento.dart';
import '../servicios/clasificador.dart';
import '../servicios/grabadora.dart';
import '../servicios/validacion_audio.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';
import 'resultado.dart';

class Grabacion extends StatefulWidget {
  const Grabacion({
    super.key,
    required this.almacenamiento,
    required this.clasificador,
    this.respuestas,
  });

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;

  /// Respuestas del cuestionario (solo se muestran en el resultado; no se guardan).
  final RespuestasCuestionario? respuestas;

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
      setState(() => _mensaje = 'grab.permiso');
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
        _mensaje = 'grab.corta';
      });
      return;
    }
    if (esCasiSilencio(audio)) {
      if (!mounted) return;
      setState(() {
        _procesando = false;
        _nivel = 0;
        _mensaje = 'grab.silencio';
      });
      return;
    }
    final resultado = await widget.clasificador.clasificar(audio);
    await widget.almacenamiento.guardarRegistro(RegistroHistorial.deResultado(resultado,
        fecha: DateTime.now(), duracion: duracion));
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PantallaResultado(resultado: resultado, respuestas: widget.respuestas)));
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
    final progreso = (_segundos / Grabadora.maxSegundos).clamp(0.0, 1.0);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('grab.titulo')),
        actions: const [BotonIdioma(sobreBarra: true), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MedidasSalud.margen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: SizedBox(
                  width: 230,
                  height: 230,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 230,
                        height: 230,
                        child: CircularProgressIndicator(
                          value: _grabando ? progreso : 0,
                          strokeWidth: 12,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_grabando ? Icons.mic : Icons.mic_none,
                              size: 36, color: ColoresSalud.primario),
                          const SizedBox(height: 4),
                          Text(
                            '${_segundos.toStringAsFixed(1)} / ${Grabadora.maxSegundos} s',
                            style: tema.textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: _grabando ? _nivel : 0, minHeight: 10),
              ),
              const SizedBox(height: 6),
              Text(context.t('grab.nivel'), textAlign: TextAlign.center, style: tema.textTheme.bodySmall),
              const SizedBox(height: 20),
              Text(
                context.t(_grabando ? 'grab.guia.grabando' : 'grab.guia.reposo'),
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyLarge,
              ),
              if (!_grabando && !_procesando) ...[
                const SizedBox(height: 16),
                BotonVoz(
                  etiquetaClave: 'voz.escuchar.grab',
                  construirTexto: (c) => c.t('voz.guia.grab'),
                ),
              ],
              if (_mensaje != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ColoresSalud.alertaContenedor,
                    borderRadius: BorderRadius.circular(MedidasSalud.radioBoton),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline,
                          size: 20, color: ColoresSalud.sobreAlertaContenedor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(context.t(_mensaje!),
                            style: tema.textTheme.bodyMedium
                                ?.copyWith(color: ColoresSalud.sobreAlertaContenedor)),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              if (_procesando)
                const Center(child: CircularProgressIndicator())
              else if (_grabando)
                FilledButton.icon(
                  onPressed: _detener,
                  icon: const Icon(Icons.stop),
                  label: Text(context.t('grab.detener')),
                )
              else
                FilledButton.icon(
                  onPressed: _iniciar,
                  icon: const Icon(Icons.mic),
                  label: Text(context.t('grab.grabar')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
