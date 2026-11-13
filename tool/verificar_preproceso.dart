// Verificación en Dart puro: dart run tool/verificar_preproceso.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:epoc_tos/servicios/preprocesamiento.dart';

Float32List f32(String ruta, int n) {
  final b = Uint8List.fromList(File(ruta).readAsBytesSync());
  if (b.length != n * 4) throw StateError('$ruta: ${b.length} bytes');
  return b.buffer.asFloat32List();
}

Float32List wav(String ruta) {
  final b = File(ruta).readAsBytesSync();
  final bd = ByteData.sublistView(b);
  final n = (b.length - 44) ~/ 2;
  return Float32List.fromList(
      List.generate(n, (i) => bd.getInt16(44 + i * 2, Endian.little) / 32768.0));
}

void main() {
  final fb = f32('assets/modelo/mel_filterbank_128x513_f32le.bin', kMels * kBins);
  final win = f32('assets/modelo/hann_1024_f32le.bin', kNFft);
  final esp = (jsonDecode(File('assets/modelo/golden/esperados.json').readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();
  for (final e in esp) {
    final a = e['archivo'] as String;
    final out = preprocesar(wav('assets/modelo/golden/$a'), fb, win);
    var m = 0.0;
    for (final v in out) {
      m += v;
    }
    m /= out.length;
    var s = 0.0;
    for (final v in out) {
      s += (v - m) * (v - m);
    }
    s = math.sqrt(s / out.length);
    final muestra = out.sublist(0, 5).map((v) => v.toStringAsFixed(4)).join(', ');
    print('$a  n=${out.length}  media=$m (esp ${e['log_mel_media']})  '
        'std=$s (esp ${e['log_mel_std']})');
    print('   muestra[0,0:5]=[$muestra]  esp=${e['log_mel_muestra_[0,0:5]']}');
  }
}
