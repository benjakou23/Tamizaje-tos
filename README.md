# Tamizaje por tos

Prototipo de investigación (tesis) para Android, hecho con Flutter. Graba la tos y
un modelo de inteligencia artificial emite una **alerta orientativa**.

## Qué NO hace

- No diagnostica ni indica qué enfermedad podría haber.
- No reemplaza una evaluación médica.
- Puede equivocarse en ambos sentidos: puede emitir una alerta sin que haya ningún
  problema y puede no emitirla aunque lo haya.
- Su rendimiento es limitado.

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
- Formato TFLite: `assets/modelo/cnn_propia_rango_dinamico.tflite`.
- Entrada `float32 [1, 128, 313, 1]`; salida `float32 [1, 1]` (sigmoide).
- Umbral de decisión: **0.6199** (elegido en validación). Una salida mayor o igual al
  umbral genera la alerta. Se lee de `assets/config/clasificador.json`.
- Distingue, en los datos de entrenamiento, entre personas sin síntomas y personas
  sintomáticas o con COVID-19 autorreportado; no identifica ninguna enfermedad concreta.

### Preprocesamiento (en Dart, `lib/servicios/preprocesamiento.dart`)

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

El audio se procesa en el teléfono, sin internet; no se guarda ni se envía. En el
teléfono solo se guardan el resultado, la fecha, la duración y los tiempos de
procesamiento.

## Compilar

Requiere Flutter (Dart 3.10) y el SDK de Android (minSdk 26).

```
flutter pub get
flutter build apk --debug
flutter test
```

Las mediciones de latencia solo son válidas con `flutter run --release` en un
teléfono real.

## Créditos de datos

- **COUGHVID** (licencia CC BY 4.0): datos de entrenamiento y audios de prueba.
  Artículo: https://www.nature.com/articles/s41597-021-00937-4 · DOI: 10.5281/zenodo.7024894
- **Coswara** (licencia CC BY-NC-ND 4.0): se evaluó con sus datos para medir el
  comportamiento del modelo con datos externos; el rendimiento fue limitado.
  https://github.com/iiscleap/Coswara-Data. La aplicación no incluye audios de Coswara.

## Datos personales

Orientada a la Ley 29733, Ley de Protección de Datos Personales. No se pide nombre ni
DNI. Participación voluntaria, solo para mayores de 18 años.
