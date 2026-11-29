// Acceso discreto a las herramientas de prueba (Dart puro).

/// Toques seguidos necesarios sobre la versión en "Acerca de".
const int toquesNecesarios = 7;

/// Tiempo máximo entre dos toques para que cuenten como seguidos.
const Duration pausaMaxima = Duration(seconds: 2);

/// Cuenta toques seguidos. Si pasa más de [pausaMaxima] entre dos toques, la
/// cuenta vuelve a empezar. Al llegar a [toquesNecesarios] devuelve true y
/// reinicia la cuenta.
class ContadorToques {
  int _cuenta = 0;
  DateTime? _ultimo;

  int get cuenta => _cuenta;

  bool registrar(DateTime ahora) {
    final ultimo = _ultimo;
    if (ultimo != null && ahora.difference(ultimo) > pausaMaxima) _cuenta = 0;
    _ultimo = ahora;
    _cuenta++;
    if (_cuenta >= toquesNecesarios) {
      _cuenta = 0;
      _ultimo = null;
      return true;
    }
    return false;
  }
}
