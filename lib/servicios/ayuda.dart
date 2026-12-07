import 'package:url_launcher/url_launcher.dart';

/// Abre direcciones web, mapas y llamadas. La app solo depende de esta interfaz.
abstract class Lanzador {
  /// true si el teléfono pudo abrir [uri].
  Future<bool> abrir(Uri uri);
}

/// Lanzador real (url_launcher). Nunca lanza error: devuelve false si falla.
class LanzadorUrl implements Lanzador {
  @override
  Future<bool> abrir(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

/// Lanzador que no abre nada (pruebas de pantallas sueltas).
class LanzadorNulo implements Lanzador {
  @override
  Future<bool> abrir(Uri uri) async => false;
}

/// Texto que se busca en el mapa. No hay lista de establecimientos en la app:
/// la búsqueda la resuelve la aplicación de mapas con la ubicación del teléfono.
const String busquedaCentroDeSalud = 'centro de salud';

/// Búsqueda en la aplicación de mapas del teléfono (esquema geo:).
Uri uriMapaGeo() => Uri.parse('geo:0,0?q=${Uri.encodeComponent(busquedaCentroDeSalud)}');

/// Misma búsqueda en el navegador, si no hay aplicación de mapas.
Uri uriMapaWeb() => Uri.https(
    'www.google.com', '/maps/search/', {'api': '1', 'query': busquedaCentroDeSalud});

/// Abre el marcador del teléfono con el número escrito; la persona decide llamar.
Uri uriLlamar(String numero) => Uri(scheme: 'tel', path: numero);

/// Una línea de ayuda: [claveNombre] es la clave del texto (ver textos_es.dart).
class LineaAyuda {
  const LineaAyuda(this.claveNombre, this.numero);

  final String claveNombre;
  final String numero;
}

/// Líneas de ayuda del Perú que muestra la pantalla "Centro de salud".
/// IMPORTANTE: confirmar estos números antes de usar la app con otras personas.
const List<LineaAyuda> lineasDeAyuda = [
  LineaAyuda('centro.samu', '106'),
  LineaAyuda('centro.infosalud', '113'),
];

/// Intenta la aplicación de mapas y, si no, el navegador. true si algo abrió.
Future<bool> abrirMapaCentros(Lanzador lanzador) async =>
    await lanzador.abrir(uriMapaGeo()) || await lanzador.abrir(uriMapaWeb());
