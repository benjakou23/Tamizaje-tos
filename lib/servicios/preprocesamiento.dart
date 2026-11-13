// Preprocesamiento idéntico al del entrenamiento (log-Mel). Dart puro: no importa
// Flutter, así que se puede probar con `dart test`.
// Pasos: normalizar por pico -> ventana de 5 s de mayor energía (o relleno con
// ceros) -> cuantizar a int16 como en el entrenamiento -> STFT (n_fft 1024,
// hop 256, Hann periódica, relleno de ceros, center=true) -> potencia -> banco
// Mel (128x513) -> log(x + 1e-6) -> estandarización por audio.
import 'dart:math' as math;
import 'dart:typed_data';

const int kSr = 16000;
const int kWin = 80000; // 5 s
const int kNFft = 1024;
const int kHop = 256;
const int kMels = 128;
const int kBins = 513;
const int kFrames = 313;
const double kEps = 1e-6;

class _Fft {
  final int n;
  late final Int32List rev;
  late final Float64List cosT;
  late final Float64List sinT;

  _Fft(this.n) {
    final bits = (math.log(n) / math.ln2).round();
    rev = Int32List(n);
    for (var i = 0; i < n; i++) {
      var r = 0;
      for (var b = 0; b < bits; b++) {
        if ((i >> b) & 1 == 1) r |= 1 << (bits - 1 - b);
      }
      rev[i] = r;
    }
    cosT = Float64List(n ~/ 2);
    sinT = Float64List(n ~/ 2);
    for (var k = 0; k < n ~/ 2; k++) {
      cosT[k] = math.cos(2 * math.pi * k / n);
      sinT[k] = math.sin(2 * math.pi * k / n);
    }
  }

  void run(Float64List re, Float64List im) {
    for (var i = 0; i < n; i++) {
      final j = rev[i];
      if (j > i) {
        final tr = re[i];
        re[i] = re[j];
        re[j] = tr;
        final ti = im[i];
        im[i] = im[j];
        im[j] = ti;
      }
    }
    for (var len = 2; len <= n; len <<= 1) {
      final half = len >> 1;
      final step = n ~/ len;
      for (var i = 0; i < n; i += len) {
        for (var k = 0; k < half; k++) {
          final wr = cosT[k * step];
          final wi = -sinT[k * step];
          final a = i + k;
          final b = a + half;
          final tr = re[b] * wr - im[b] * wi;
          final ti = re[b] * wi + im[b] * wr;
          re[b] = re[a] - tr;
          im[b] = im[a] - ti;
          re[a] += tr;
          im[a] += ti;
        }
      }
    }
  }
}

/// [audio]: muestras en [-1, 1] a 16 kHz, mono (equivale a int16/32768).
/// [fb]: 128*513 (fila = banda). [win]: Hann de 1024.
/// Devuelve 128*313 valores en orden [banda][tramo].
Float32List preprocesar(Float32List audio, Float32List fb, Float32List win) =>
    logMelDeVentana(prepararVentana(audio).ventana, fb, win);

/// Pasos 1-3: normalización por pico, ventana de 5 s (de mayor energía, o con
/// relleno de ceros) y cuantización. Devuelve la ventana (int16/32767) y su
/// muestra de inicio en la grabación (0 si el audio dura 5 s o menos).
({Float64List ventana, int inicio}) prepararVentana(Float32List audio) {
  final n = audio.length;

  // 1) normalización por pico (sobre la grabación completa)
  final x = Float64List(n);
  var peak = 0.0;
  for (var i = 0; i < n; i++) {
    final v = audio[i].toDouble();
    x[i] = v;
    final a = v.abs();
    if (a > peak) peak = a;
  }
  final g = 1.0 / (peak + 1e-9);
  for (var i = 0; i < n; i++) {
    x[i] *= g;
  }

  // 2) ventana de 5 s
  final w = Float64List(kWin);
  var start0 = 0;
  if (n <= kWin) {
    for (var i = 0; i < n; i++) {
      w[i] = x[i];
    }
  } else {
    final cs = Float64List(n + 1);
    for (var i = 0; i < n; i++) {
      cs[i + 1] = cs[i] + x[i] * x[i];
    }
    var best = -1.0;
    var start = 0;
    for (var s = 0; s <= n - kWin; s += 160) {
      final e = cs[s + kWin] - cs[s];
      if (e > best) {
        best = e;
        start = s;
      }
    }
    start0 = start;
    for (var i = 0; i < kWin; i++) {
      w[i] = x[start + i];
    }
  }

  // 3) cuantización a int16 (como se guardó en el entrenamiento)
  for (var i = 0; i < kWin; i++) {
    w[i] = (w[i] * 32767.0).truncate() / 32767.0;
  }

  return (ventana: w, inicio: start0);
}

/// Pasos 4-5: [w] es la ventana de 80000 muestras ya cuantizada (int16/32767).
/// STFT con relleno de ceros, potencia, banco Mel, log y estandarización.
/// Devuelve 128*313 valores en orden [banda][tramo].
Float32List logMelDeVentana(Float64List w, Float32List fb, Float32List win) {
  // 4) STFT + potencia + Mel + log
  final fft = _Fft(kNFft);
  final re = Float64List(kNFft);
  final im = Float64List(kNFft);
  final pw = Float64List(kBins);
  final mel = Float64List(kMels * kFrames);
  const pad = kNFft ~/ 2;

  for (var t = 0; t < kFrames; t++) {
    for (var j = 0; j < kNFft; j++) {
      final idx = t * kHop + j - pad;
      final v = (idx >= 0 && idx < kWin) ? w[idx] : 0.0;
      re[j] = v * win[j];
      im[j] = 0.0;
    }
    fft.run(re, im);
    for (var k = 0; k < kBins; k++) {
      pw[k] = re[k] * re[k] + im[k] * im[k];
    }
    for (var m = 0; m < kMels; m++) {
      final base = m * kBins;
      var acc = 0.0;
      for (var k = 0; k < kBins; k++) {
        acc += fb[base + k] * pw[k];
      }
      mel[m * kFrames + t] = math.log(acc + kEps);
    }
  }

  // 5) estandarización por audio (desviación poblacional, como np.std)
  final total = mel.length;
  var mean = 0.0;
  for (var i = 0; i < total; i++) {
    mean += mel[i];
  }
  mean /= total;
  var varSum = 0.0;
  for (var i = 0; i < total; i++) {
    final d = mel[i] - mean;
    varSum += d * d;
  }
  final std = math.sqrt(varSum / total);
  final out = Float32List(total);
  for (var i = 0; i < total; i++) {
    out[i] = ((mel[i] - mean) / (std + kEps)).toDouble();
  }
  return out;
}
