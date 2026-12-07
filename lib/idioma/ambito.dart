import 'package:flutter/widgets.dart';

import '../servicios/ayuda.dart';
import '../servicios/voz.dart';
import 'idioma.dart';

/// Guarda el idioma elegido. [alCambiar] sirve para persistirlo (ver main.dart).
class ControladorIdioma extends ChangeNotifier {
  ControladorIdioma(this._idioma, {this.alCambiar});

  Idioma _idioma;
  final void Function(Idioma)? alCambiar;

  Idioma get idioma => _idioma;

  void cambiar(Idioma nuevo) {
    if (nuevo == _idioma) return;
    _idioma = nuevo;
    alCambiar?.call(nuevo);
    notifyListeners();
  }
}

/// Reparte el idioma, la voz y el lanzador a toda la app. Al cambiar el idioma,
/// las pantallas que lo usan se reconstruyen solas.
class Ambito extends InheritedNotifier<ControladorIdioma> {
  const Ambito({
    super.key,
    required ControladorIdioma controlador,
    required this.voz,
    required this.lanzador,
    required super.child,
  }) : super(notifier: controlador);

  final Voz voz;
  final Lanzador lanzador;

  static Ambito? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Ambito>();
}

final Voz _vozPorDefecto = VozNula();
final Lanzador _lanzadorPorDefecto = LanzadorNulo();

/// Acceso corto desde cualquier pantalla. Sin [Ambito] (por ejemplo, en una
/// prueba de una pantalla suelta) se usa español, sin voz y sin lanzador.
extension AmbitoContexto on BuildContext {
  Idioma get idioma => Ambito.maybeOf(this)?.notifier?.idioma ?? Idioma.es;

  Voz get voz => Ambito.maybeOf(this)?.voz ?? _vozPorDefecto;

  Lanzador get lanzador => Ambito.maybeOf(this)?.lanzador ?? _lanzadorPorDefecto;

  Textos get textos => Textos(idioma);

  /// Texto de la clave en el idioma actual.
  String t(String clave, [Map<String, String> args = const {}]) => textos.t(clave, args);
}
