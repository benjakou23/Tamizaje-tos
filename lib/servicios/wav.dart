// Lectura mínima de WAV PCM de 16 bits (Dart puro).
import 'dart:typed_data';

/// Muestras int16 del bloque `data` de un WAV PCM16 mono.
Int16List leerWavInt16(Uint8List b) {
  final bd = ByteData.sublistView(b);
  var i = 12;
  while (i + 8 <= b.length) {
    final id = String.fromCharCodes(b.sublist(i, i + 4));
    final size = bd.getUint32(i + 4, Endian.little);
    if (id == 'data') {
      final inicio = i + 8;
      final n = (size ~/ 2).clamp(0, (b.length - inicio) ~/ 2);
      final out = Int16List(n);
      for (var k = 0; k < n; k++) {
        out[k] = bd.getInt16(inicio + 2 * k, Endian.little);
      }
      return out;
    }
    i += 8 + size + (size & 1);
  }
  throw StateError('WAV sin bloque data');
}

/// int16 / 32768 como Float32List (lo que entrega la grabadora).
Float32List aFloat32(Int16List pcm) {
  final r = Float32List(pcm.length);
  for (var i = 0; i < pcm.length; i++) {
    r[i] = pcm[i] / 32768.0;
  }
  return r;
}
