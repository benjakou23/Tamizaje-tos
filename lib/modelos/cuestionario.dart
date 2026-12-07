import '../idioma/idioma.dart';

/// Rango de edad (la app es solo para mayores de 18 años).
enum RangoEdad { de18a29, de30a39, de40a49, de50a59, de60omas }

enum Tabaquismo { actual, exFumador, nunca, noResponde }

/// Exposición al humo de leña (por ejemplo, al cocinar).
enum HumoLena { aDiario, aVeces, nunca, noResponde }

/// Desde cuándo tiene tos. Cortes habituales de tos aguda (menos de 3 semanas),
/// subaguda (3 a 8) y crónica (más de 8). BORRADOR: debe revisarlo un profesional.
enum DuracionTos { sinTos, menosDe3Semanas, de3a8Semanas, masDe8Semanas }

enum Sintoma { faltaAire, silbidos, dolorPecho, fiebre, flema, sangre }

/// Respuestas del cuestionario de síntomas y exposición. Solo viven en memoria
/// durante el análisis: no se guardan, no se envían y NO cambian la puntuación
/// ni la categoría del modelo.
class RespuestasCuestionario {
  const RespuestasCuestionario({
    this.edad,
    this.tabaquismo,
    this.humoLena,
    this.duracionTos,
    this.sintomas = const {},
  });

  final RangoEdad? edad;
  final Tabaquismo? tabaquismo;
  final HumoLena? humoLena;
  final DuracionTos? duracionTos;
  final Set<Sintoma> sintomas;

  /// Síntomas que, si están presentes, justifican consultar sin esperar.
  static const Set<Sintoma> sintomasDeAlarma = {
    Sintoma.faltaAire,
    Sintoma.dolorPecho,
    Sintoma.sangre,
  };

  bool get tieneRespuestas =>
      edad != null ||
      tabaquismo != null ||
      humoLena != null ||
      duracionTos != null ||
      sintomas.isNotEmpty;

  /// true si marcó algún síntoma de alarma.
  bool get senalesDeAlarma => sintomas.any(sintomasDeAlarma.contains);

  /// Líneas "Pregunta: respuesta" para mostrar. Omite lo no respondido y
  /// "Prefiero no responder".
  List<String> resumen(Textos t) {
    final lineas = <String>[];
    void agregar(String etiqueta, String respuesta) => lineas.add('${t.t(etiqueta)}: $respuesta');

    if (edad != null) agregar('q.edad.lbl', t.t('q.edad.${edad!.name}'));
    if (tabaquismo != null && tabaquismo != Tabaquismo.noResponde) {
      agregar('q.tab.lbl', t.t('q.tab.${tabaquismo!.name}'));
    }
    if (humoLena != null && humoLena != HumoLena.noResponde) {
      agregar('q.lena.lbl', t.t('q.lena.${humoLena!.name}'));
    }
    if (duracionTos != null) agregar('q.tos.lbl', t.t('q.tos.${duracionTos!.name}'));
    if (sintomas.isNotEmpty) {
      final ordenados = Sintoma.values.where(sintomas.contains);
      agregar('q.sint.lbl', ordenados.map((s) => t.t('q.sint.${s.name}')).join(', '));
    }
    return lineas;
  }
}
