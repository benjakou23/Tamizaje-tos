// Filtro "solo tos" previo al clasificador. Dart puro (sin Flutter ni tflite).
import 'dart:typed_data';

import 'validacion_audio.dart';

/// Muestras de una ventana de entrada de YAMNet (0.975 s a 16 kHz).
const int muestrasVentanaYamnet = 15600;

/// Salto entre ventanas consecutivas (0.5 s a 16 kHz).
const int saltoVentanaYamnet = 8000;

/// Índice de la clase "Cough" entre las 521 clases de AudioSet de YAMNet.
const int indiceTosYamnet = 42;

/// Puntuación mínima de la clase Cough en al menos una ventana para aceptar
/// la grabación.
///
/// Es un valor de partida elegido con una calibración pequeña
/// (tool/calibrar_detector_tos.py, ventanas de 15600 con salto 8000): 12
/// grabaciones de tos real dieron un máximo de Cough entre 0.98 y 0.996, y
/// voz en español, ruido, tonos, golpes y ventilador dieron 0.000. Queda
/// mucho margen a ambos lados, pero NO está validado con grabaciones de este
/// teléfono.
const double umbralTos = 0.3;

/// Ventanas de [muestrasVentanaYamnet] con salto [saltoVentanaYamnet].
///
/// Si [audio] es más corto que una ventana, devuelve una sola ventana
/// rellena con ceros. La última ventana parcial NO se agrega (igual que el
/// script de calibración).
List<Float32List> ventanasYamnet(Float32List audio) {
  if (audio.length < muestrasVentanaYamnet) {
    final unica = Float32List(muestrasVentanaYamnet);
    unica.setRange(0, audio.length, audio);
    return [unica];
  }
  final ventanas = <Float32List>[];
  for (var ini = 0; ini + muestrasVentanaYamnet <= audio.length; ini += saltoVentanaYamnet) {
    ventanas.add(Float32List.sublistView(audio, ini, ini + muestrasVentanaYamnet));
  }
  return ventanas;
}

/// true si alguna puntuación de tos es >= [umbral].
bool hayTos(Iterable<double> puntuacionesTos, {double umbral = umbralTos}) =>
    puntuacionesTos.any((p) => p >= umbral);

/// Decide si una grabación se rechaza antes de clasificarla. Devuelve la
/// clave de texto del motivo o null si se puede clasificar.
///
/// [minMuestras]: duración mínima en muestras. Orden de las comprobaciones:
/// corta, casi silenciosa y sin tos (el detector solo se consulta si las
/// anteriores pasan).
Future<String?> claveRechazo(
  Float32List audio,
  DetectorTos detector, {
  required int minMuestras,
}) async {
  if (audio.length < minMuestras) return 'grab.corta';
  if (esCasiSilencio(audio)) return 'grab.silencio';
  if (!await detector.contieneTos(audio)) return 'grab.sintos';
  return null;
}

/// Decide si una grabación contiene tos.
abstract class DetectorTos {
  Future<bool> contieneTos(Float32List audio16k);
}

/// Detector que siempre acepta. Para pruebas y como valor por defecto.
class DetectorTosPermisivo implements DetectorTos {
  const DetectorTosPermisivo();

  @override
  Future<bool> contieneTos(Float32List audio16k) async => true;
}
