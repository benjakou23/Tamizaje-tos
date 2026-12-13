# Tamizaje por tos

Prototipo de investigación (tesis, Universidad Señor de Sipán, Ingeniería de Sistemas)
para Android, hecho con Flutter. Graba la tos y un modelo de inteligencia artificial
emite una **alerta orientativa**.

> **Aviso: no es una herramienta diagnóstica.** No diagnostica ni indica qué
> enfermedad podría haber, no reemplaza una evaluación médica y puede equivocarse en
> ambos sentidos. Su rendimiento es limitado. Si tienes dificultad para respirar,
> dolor en el pecho u otros síntomas preocupantes, consulta a un profesional de la
> salud sin esperar el resultado.

Mensaje fijo en toda la aplicación: *Resultado orientativo. No reemplaza una evaluación médica.*

## Qué muestra

Dos categorías, y nada más:

- **Posible anomalía respiratoria**: el modelo detectó patrones acústicos que suele
  asociar con personas con síntomas respiratorios. Se recomienda consultar a un
  profesional de la salud.
- **Sin patrón de alerta**: no descarta ninguna enfermedad. Si hay síntomas, se debe
  consultar a un profesional.

También muestra la *puntuación del modelo* junto con su umbral. La puntuación no es
una probabilidad de enfermedad ni una medida de certeza clínica.

## El modelo

- CNN propia entrenada desde cero sobre espectrogramas log-Mel.
- Formato TFLite: `assets/modelo/cnn_propia_rango_dinamico.tflite` (257128 bytes).
- Entrada `float32 [1, 128, 313, 1]`; salida `float32 [1, 1]` (sigmoide).
- Umbral de decisión: **0.6199** (elegido en validación). Una salida mayor o igual al
  umbral genera la alerta. Se lee de `assets/config/clasificador.json`.
- Distingue, en los datos de entrenamiento, entre personas sin síntomas y personas
  sintomáticas o con COVID-19 autorreportado; no identifica ninguna enfermedad concreta.

### Preprocesamiento (Dart, `lib/servicios/preprocesamiento.dart`)

1. Audio de 16 kHz, mono, en [-1, 1].
2. Normalización por pico sobre la grabación completa.
3. Ventana de 5 s (80000 muestras): la de mayor energía si el audio es más largo
   (inicios cada 160 muestras); relleno con ceros si es más corto.
4. Cuantización a 16 bits como en el entrenamiento.
5. STFT: n_fft 1024, hop 256, ventana Hann periódica, relleno de 512 ceros a cada lado
   (313 tramos x 513 bins). Potencia = |X|².
6. Banco Mel de 128 bandas (`assets/modelo/mel_filterbank_128x513_f32le.bin`).
7. Logaritmo natural de (mel + 1e-6).
8. Estandarización por audio (media y desviación estándar poblacional).

Antes de analizar, la grabación debe durar entre 3 y 8 s y no ser casi silenciosa
(RMS ≥ 0.005, constante `rmsMinimo` en `lib/servicios/validacion_audio.dart`).

Después se aplica un filtro de tos con YAMNet (Google, licencia Apache 2.0, entrenado con
AudioSet): la grabación se corta en ventanas de ~1 s (15600 muestras, salto de 8000) y se
acepta solo si la clase Cough puntúa >= 0.3 (`umbralTos`) en al menos una ventana. Con la
calibración de `tool/calibrar_detector_tos.py`, 12 grabaciones de tos real dieron un máximo
de Cough de 0.98 a 0.996, y voz en español, ruido, tonos, golpes y ventilador dieron 0.000.
El umbral 0.3 es de partida, no validado con grabaciones de este teléfono. El filtro se
ejecuta antes del clasificador y no cambia el modelo ni su umbral.

## Funciones de accesibilidad y apoyo

Propuestas del Anexo 11 de la tesis, implementadas sin cambiar el modelo, el umbral ni el
preprocesamiento:

- **Cuestionario de síntomas y exposición** (antes de grabar): edad en rangos, tabaco, humo
  de leña, duración de la tos y síntomas. Es **opcional**; las respuestas **no se guardan ni
  se envían** y **no cambian la puntuación ni la categoría** del modelo. Si se marcan
  síntomas de alarma (falta de aire, dolor en el pecho, tos con sangre) se recomienda consultar
  a un profesional, aunque el resultado del modelo sea otro. La redacción de las preguntas
  es un **borrador** pendiente de revisión por el asesor.
- **Guía por voz**: botones "Escuchar" en el cuestionario, la grabación y el resultado, con la
  síntesis de voz de Android (`flutter_tts`).
- **Español y quechua**: selector de idioma (ES / QU), guardado en el teléfono. La traducción al
  quechua sureño es un **borrador sin revisar por un hablante**; la app lo avisa en "Acerca
  de" hasta que se marque como revisada (`traduccionQuechuaRevisada` en `lib/idioma/idioma.dart`).
  Android no suele traer voz quechua: en ese caso la app lee con voz en español y lo avisa.
- **Ruta al centro de salud**: abre la aplicación de mapas con la búsqueda "centro de salud"
  (o el navegador) y muestra líneas de ayuda (SAMU 106, Infosalud 113; **confirmar los números
  antes de usar la app con otras personas**). No contiene datos de establecimientos y la app no
  envía la ubicación.

## Privacidad

El audio se procesa en el teléfono, sin internet; no se guarda ni se envía. No se pide
nombre ni DNI. En el teléfono solo se guardan el resultado, la fecha, la duración y los
tiempos de procesamiento, y el historial se puede borrar en cualquier momento.
Orientada a la Ley 29733 (Protección de Datos Personales). Participación voluntaria,
solo para mayores de 18 años.

## Requisitos

Versiones con las que se desarrolló y probó (`flutter --version`):

- Flutter 3.38.5 (canal stable, revisión `f6ff1529fd`)
- Dart 3.10.4 (el proyecto pide `sdk: ^3.10.4`)
- Android SDK con `minSdk 26` (Android 8.0 o superior)
- Java 21 (el JDK que trae Android Studio) y Gradle 8.14

Dependencias directas (`pubspec.yaml`): `record`, `sqflite`, `path`, `tflite_flutter`, `flutter_tts`, `url_launcher`.

## Pruebas

```
flutter pub get
flutter analyze
flutter test
```

Las pruebas leen los archivos con `File`, así que se ejecutan desde la raíz del proyecto.
Las pantallas se prueban en anchos de 320 y 360 dp, en ambos idiomas y con letra grande.
Comparan el preprocesamiento en Dart con el log-Mel calculado en Python
(`test/fixtures/golden_v2/`).

## Compilar el APK

```
flutter build apk --release
```

Queda en `build/app/outputs/flutter-apk/app-release.apk`. Ojo: el release está firmado
con la clave de depuración (`android/app/build.gradle.kts`), válido para un piloto pero
no para publicar en una tienda. Para comprobar la integridad (PowerShell):

```
Get-FileHash -Algorithm SHA256 build\app\outputs\flutter-apk\app-release.apk
Get-FileHash -Algorithm SHA256 assets\modelo\cnn_propia_rango_dinamico.tflite
```

## Autoprueba y benchmark

Son herramientas del piloto técnico y no aparecen en el inicio. Para abrirlas: ve a
**Acerca de** y toca **7 veces seguidas** sobre el texto de la versión (con menos de 2 s
entre toques). Se abre "Herramientas de prueba".

- **Autoprueba del modelo**: ejecuta 9 audios de prueba en el teléfono y compara la
  puntuación con la calculada en Python (tolerancia ±0.01). Los 3 audios largos van por
  el camino completo; los 6 golden entran por la ventana ya cuantizada.
- **Benchmark**: mide latencia (preproceso, tensor, inferencia, total) y estabilidad
  (100 análisis seguidos y memoria) y copia un CSV al portapapeles.

Las latencias solo valen con `flutter run --release -d <id>` en un teléfono real, con la
pantalla encendida, batería sobre 30 % y sin otras apps abiertas.

## Atribuciones de datos

- **COUGHVID** (licencia CC BY 4.0): conjunto de datos con el que se entrenó el modelo;
  de él provienen los audios de prueba incluidos en `assets/modelo/golden/` y
  `assets/modelo/autoprueba/` (y sus copias en `test/fixtures/golden_v2/`).
  Artículo: https://www.nature.com/articles/s41597-021-00937-4 · DOI: 10.5281/zenodo.7024894
- **Coswara** (licencia CC BY-NC-ND 4.0): se evaluó el modelo con sus datos para medir su
  comportamiento con datos externos; el rendimiento fue limitado.
  https://github.com/iiscleap/Coswara-Data. **Este repositorio no incluye ningún audio
  de Coswara.**

- **YAMNet** (licencia Apache 2.0): modelo de Google entrenado con AudioSet, usado como
  filtro de tos previo al clasificador (`assets/modelo/yamnet.tflite`).

## Licencia

Código bajo licencia MIT (ver `LICENSE`). Los audios derivados de COUGHVID conservan su
licencia CC BY 4.0.
