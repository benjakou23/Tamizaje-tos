// Utilidades compartidas por tool/verificar_preproceso.dart y los tests.
// Dart puro: lee con File, sin rootBundle.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:epoc_tos/servicios/preprocesamiento.dart';

const rutaModelo = 'assets/modelo';
const rutaGolden = 'assets/modelo/golden';
const rutaV2 = 'test/fixtures/golden_v2';

Float32List leerF32(String ruta, int n) {
  final b = Uint8List.fromList(File(ruta).readAsBytesSync());
  if (b.length != n * 4) throw StateError('$ruta: ${b.length} bytes, esperados ${n * 4}');
  return b.buffer.asFloat32List();
}

Float32List cargarBanco() => leerF32('$rutaModelo/mel_filterbank_128x513_f32le.bin', kMels * kBins);
Float32List cargarHann() => leerF32('$rutaModelo/hann_1024_f32le.bin', kNFft);

/// Muestras int16 de un WAV PCM16 mono con cabecera de 44 bytes.
Int16List leerWavInt16(String ruta) {
  final b = File(ruta).readAsBytesSync();
  final bd = ByteData.sublistView(b);
  final n = (b.length - 44) ~/ 2;
  final r = Int16List(n);
  for (var i = 0; i < n; i++) {
    r[i] = bd.getInt16(44 + i * 2, Endian.little);
  }
  return r;
}

/// int16 / 32768 como Float32List (lo que entrega la grabadora).
Float32List aFloat32(Int16List pcm) {
  final r = Float32List(pcm.length);
  for (var i = 0; i < pcm.length; i++) {
    r[i] = pcm[i] / 32768.0;
  }
  return r;
}

({double media, double maxima}) diferencia(Float32List a, Float32List b) {
  if (a.length != b.length) throw StateError('largos distintos ${a.length} vs ${b.length}');
  var s = 0.0, m = 0.0;
  for (var i = 0; i < a.length; i++) {
    final d = (a[i] - b[i]).abs();
    s += d;
    if (d > m) m = d;
  }
  return (media: s / a.length, maxima: m);
}

Map<String, dynamic> leerEsperadosV2() =>
    jsonDecode(File('$rutaV2/esperados_v2.json').readAsStringSync()) as Map<String, dynamic>;

/// (a) golden: ventana = int16/32767 -> logMelDeVentana vs .bin de Python.
({double media, double maxima}) comparaA(String wav, String bin, Float32List fb, Float32List win) {
  final pcm = leerWavInt16('$rutaGolden/$wav');
  final v = Float64List(kWin);
  for (var i = 0; i < kWin && i < pcm.length; i++) {
    v[i] = pcm[i] / 32767.0;
  }
  final out = logMelDeVentana(v, fb, win);
  return diferencia(out, leerF32('$rutaV2/$bin', kMels * kFrames));
}

/// (b) golden por el camino completo, más cuántas muestras cambian 1 LSB.
({double media, double maxima, int cambian, int menosUno, int noNulas}) comparaB(
    String wav, String bin, Float32List fb, Float32List win) {
  final pcm = leerWavInt16('$rutaGolden/$wav');
  final audio = aFloat32(pcm);
  final out = preprocesar(audio, fb, win);
  final d = diferencia(out, leerF32('$rutaV2/$bin', kMels * kFrames));
  final w = prepararVentana(audio).ventana;
  var cambian = 0, menosUno = 0, noNulas = 0;
  for (var i = 0; i < kWin; i++) {
    final orig = i < pcm.length ? pcm[i] : 0;
    final nuevo = (w[i] * 32767.0).round();
    if (orig != 0) noNulas++;
    if (nuevo != orig) cambian++;
    if (orig != 0 && nuevo.abs() == orig.abs() - 1 && (nuevo == 0 || nuevo.sign == orig.sign)) menosUno++;
  }
  return (media: d.media, maxima: d.maxima, cambian: cambian, menosUno: menosUno, noNulas: noNulas);
}

/// (c) largo, camino completo.
({double media, double maxima, int inicio}) comparaC(
    String wav, String bin, Float32List fb, Float32List win) {
  final audio = aFloat32(leerWavInt16('$rutaV2/$wav'));
  final out = preprocesar(audio, fb, win);
  final d = diferencia(out, leerF32('$rutaV2/$bin', kMels * kFrames));
  return (media: d.media, maxima: d.maxima, inicio: prepararVentana(audio).inicio);
}
