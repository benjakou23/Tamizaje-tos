import '../modelos/resultado_tos.dart';
import 'textos_es.dart';
import 'textos_qu.dart';

/// Idiomas de la aplicación.
enum Idioma {
  es('es', 'Español'),
  qu('qu', 'Runasimi (quechua)');

  const Idioma(this.codigo, this.nombre);

  final String codigo;
  final String nombre;

  static Idioma deCodigo(String? codigo) =>
      values.firstWhere((i) => i.codigo == codigo, orElse: () => es);
}

/// Pasar a true solo cuando un hablante de quechua haya revisado TODOS los
/// textos de lib/idioma/textos_qu.dart. Mientras sea false, la app avisa en
/// "Acerca de" que la traducción es un borrador.
const bool traduccionQuechuaRevisada = false;

/// Busca textos por clave en el idioma elegido; si falta la clave, usa el
/// español, y si tampoco está, devuelve la propia clave (nunca lanza error).
class Textos {
  const Textos(this.idioma);

  final Idioma idioma;

  Map<String, String> get _mapa => idioma == Idioma.qu ? textosQu : textosEs;

  /// [args]: reemplaza `{nombre}` por su valor.
  String t(String clave, [Map<String, String> args = const {}]) {
    var s = _mapa[clave] ?? textosEs[clave] ?? clave;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  String categoria(CategoriaResultado c) => t('cat.${c.name}');
}
