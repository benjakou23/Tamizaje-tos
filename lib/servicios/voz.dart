import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../idioma/idioma.dart';

/// Cómo salió el intento de hablar.
enum ResultadoVoz {
  /// Se lee con una voz del idioma elegido.
  ok,

  /// No hay voz del idioma (p. ej. quechua); se lee con voz en español.
  aproximada,

  /// El teléfono no tiene ninguna voz utilizable.
  noDisponible,
}

/// Códigos de voz que se prueban, en orden, para cada idioma. Para quechua se
/// intenta primero una voz quechua y, si no existe, una española (aproximada).
List<String> candidatosDeVoz(Idioma idioma) => switch (idioma) {
      Idioma.es => const ['es-PE', 'es-US', 'es-MX', 'es-ES', 'es'],
      Idioma.qu => const ['qu-PE', 'qu', 'es-PE', 'es-US', 'es-MX', 'es-ES', 'es'],
    };

/// true si el código elegido no es del idioma pedido (voz aproximada).
bool esVozAproximada(Idioma idioma, String codigo) =>
    idioma == Idioma.qu && !codigo.startsWith('qu');

/// Guía por voz. La app solo depende de esta interfaz.
abstract class Voz {
  /// true mientras se está leyendo un texto.
  ValueListenable<bool> get hablando;

  Future<ResultadoVoz> hablar(String texto, Idioma idioma);

  Future<void> detener();
}

/// Voz que no hace nada: se usa cuando no hay una voz configurada (por ejemplo,
/// en pruebas de pantallas sueltas).
class VozNula implements Voz {
  final ValueNotifier<bool> _hablando = ValueNotifier<bool>(false);

  @override
  ValueListenable<bool> get hablando => _hablando;

  @override
  Future<ResultadoVoz> hablar(String texto, Idioma idioma) async => ResultadoVoz.noDisponible;

  @override
  Future<void> detener() async {}
}

/// Voz real del teléfono (síntesis de voz de Android, vía flutter_tts).
class VozTts implements Voz {
  final FlutterTts _tts = FlutterTts();
  final ValueNotifier<bool> _hablando = ValueNotifier<bool>(false);
  bool _preparada = false;

  @override
  ValueListenable<bool> get hablando => _hablando;

  Future<void> _preparar() async {
    if (_preparada) return;
    await _tts.awaitSpeakCompletion(true);
    // Un poco más lenta que lo normal (0.5), para instrucciones de salud.
    await _tts.setSpeechRate(0.45);
    _tts.setCompletionHandler(() => _hablando.value = false);
    _tts.setCancelHandler(() => _hablando.value = false);
    _tts.setErrorHandler((_) => _hablando.value = false);
    _preparada = true;
  }

  Future<String?> _elegirVoz(Idioma idioma) async {
    for (final codigo in candidatosDeVoz(idioma)) {
      try {
        final r = await _tts.isLanguageAvailable(codigo);
        if (r == true || r == 1) return codigo;
      } catch (_) {
        // Sigue con el siguiente candidato.
      }
    }
    return null;
  }

  @override
  Future<ResultadoVoz> hablar(String texto, Idioma idioma) async {
    try {
      await _preparar();
      final codigo = await _elegirVoz(idioma);
      if (codigo == null) return ResultadoVoz.noDisponible;
      await _tts.stop();
      await _tts.setLanguage(codigo);
      _hablando.value = true;
      // Sin await: la lectura sigue mientras la pantalla responde.
      unawaited(_tts.speak(texto).whenComplete(() => _hablando.value = false));
      return esVozAproximada(idioma, codigo) ? ResultadoVoz.aproximada : ResultadoVoz.ok;
    } catch (_) {
      _hablando.value = false;
      return ResultadoVoz.noDisponible;
    }
  }

  @override
  Future<void> detener() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Nada que detener.
    }
    _hablando.value = false;
  }
}
