import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:record/record.dart';

/// Graba mono, 16 kHz, PCM de 16 bits, hasta [maxSegundos].
class Grabadora {
  static const int sampleRate = 16000;
  static const int maxSegundos = 8;
  static const int minSegundos = 3;

  final AudioRecorder _rec = AudioRecorder();
  final BytesBuilder _bytes = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _sub;
  final StreamController<double> _nivel = StreamController<double>.broadcast();

  /// Nivel de entrada normalizado (0 a 1) para el medidor.
  Stream<double> get nivel => _nivel.stream;

  /// Segundos grabados hasta ahora.
  double get segundos => _bytes.length / 2 / sampleRate;

  Future<bool> pedirPermiso() => _rec.hasPermission();

  Future<void> iniciar() async {
    _bytes.clear();
    final flujo = await _rec.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
      autoGain: false,
      echoCancel: false,
      noiseSuppress: false,
    ));
    _sub = flujo.listen((chunk) {
      if (_bytes.length >= maxSegundos * sampleRate * 2) return;
      final restante = maxSegundos * sampleRate * 2 - _bytes.length;
      _bytes.add(chunk.length <= restante ? chunk : chunk.sublist(0, restante));
      _nivel.add(_rms(chunk));
    });
  }

  bool get lleno => _bytes.length >= maxSegundos * sampleRate * 2;

  /// Detiene y devuelve el audio en [-1, 1].
  Future<Float32List> detener() async {
    await _rec.stop();
    await _sub?.cancel();
    final datos = _bytes.toBytes();
    final bd = ByteData.sublistView(datos);
    final n = datos.length ~/ 2;
    final audio = Float32List(n);
    for (var i = 0; i < n; i++) {
      audio[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return audio;
  }

  double _rms(Uint8List chunk) {
    final n = chunk.length ~/ 2;
    if (n == 0) return 0;
    final bd = ByteData.sublistView(chunk);
    var s = 0.0;
    for (var i = 0; i < n; i++) {
      final v = bd.getInt16(i * 2, Endian.little).toDouble();
      s += v * v;
    }
    final rms = math.sqrt(s / n) / 32768.0;
    return (rms * 6).clamp(0.0, 1.0); // escala visual
  }

  Future<void> liberar() async {
    await _sub?.cancel();
    await _nivel.close();
    await _rec.dispose();
  }
}
