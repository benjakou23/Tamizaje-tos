// Validación de la grabación antes de analizarla. Dart puro (sin Flutter).
import 'dart:math' as math;
import 'dart:typed_data';

/// RMS mínimo (muestras en [-1, 1]) para considerar que hay señal.
///
/// 0.005 equivale a unos -46 dBFS (20*log10(0.005)). Es un valor de partida
/// elegido por criterio, NO calibrado con grabaciones de este teléfono: un
/// cuarto en silencio suele dar un RMS de micrófono bastante menor, y una tos
/// a 20-30 cm del micrófono, bastante mayor. Los audios de prueba incluidos
/// (tos real de COUGHVID) quedan muy por encima; ver test/validacion_audio_test.dart.
const double rmsMinimo = 0.005;

/// Mensaje que se muestra cuando la grabación se rechaza por casi silenciosa.
const String mensajeCasiSilencio =
    'Grabación casi silenciosa. Repite la grabación en un lugar más tranquilo '
    'y acerca el teléfono.';

/// Raíz de la media de los cuadrados. 0 si [audio] está vacío.
double rms(Float32List audio) {
  if (audio.isEmpty) return 0;
  var s = 0.0;
  for (final x in audio) {
    s += x * x;
  }
  return math.sqrt(s / audio.length);
}

/// true si el RMS de [audio] es menor que [minimo] (por defecto [rmsMinimo]).
bool esCasiSilencio(Float32List audio, {double minimo = rmsMinimo}) => rms(audio) < minimo;
