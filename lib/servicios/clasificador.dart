import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import '../modelos/resultado_tos.dart';
import 'clasificador_logica.dart';

/// Interfaz del clasificador. La app solo depende de esta clase.
abstract class Clasificador {
  /// [audio16k]: audio mono a 16 kHz, valores en [-1, 1].
  Future<ResultadoTos> clasificar(Float32List audio16k);
}

/// Configuración leída de assets/config/clasificador.json.
Future<ConfigClasificador> cargarConfig() async =>
    parsearConfig(await rootBundle.loadString('assets/config/clasificador.json'));
