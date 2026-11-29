// ignore_for_file: avoid_print
// RMS de los audios incluidos: dart run tool/rms_audios.dart
import 'dart:io';

import 'package:epoc_tos/servicios/validacion_audio.dart';
import 'package:epoc_tos/servicios/wav.dart';

void main() {
  print('umbral rmsMinimo = $rmsMinimo');
  for (final dir in ['assets/modelo/golden', 'assets/modelo/autoprueba']) {
    final wavs = Directory(dir).listSync().whereType<File>().where((f) => f.path.endsWith('.wav')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in wavs) {
      final audio = aFloat32(leerWavInt16(f.readAsBytesSync()));
      final v = rms(audio);
      print('${f.path.replaceAll('\\', '/').split('/').last}  rms=${v.toStringAsFixed(5)}  '
          'x${(v / rmsMinimo).toStringAsFixed(1)} del umbral  rechazado=${esCasiSilencio(audio)}');
    }
  }
}
