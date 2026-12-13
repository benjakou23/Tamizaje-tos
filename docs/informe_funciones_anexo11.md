# Informe: funciones del Anexo 11 implementadas (versión 1.1.0)

Actualiza el informe del piloto (`docs/informe_piloto.md`, versión 1.0.1). Aquí solo se documenta lo nuevo.
Lo que no se probó se dice expresamente.

## 1. Alcance

El Anexo 11 propone seis funciones. Siguen sin implementarse el modo salud y la calibración con datos locales.

| Función del Anexo 11 | Estado | Notas |
|---|---|---|
| Cuestionario de riesgo | **Implementada** como *Cuestionario de síntomas y exposición* | Opcional; no se guarda; no cambia el resultado del modelo. La palabra "riesgo" no se usa en la app (regla de redacción) |
| Guía por voz y multilingüe | **Implementada** (voz + español y quechua) | Quechua: **borrador sin revisar por un hablante** |
| Ruta al centro de salud | **Implementada** | Abre mapas y marcador; sin datos de establecimientos |
| Detección de tos | **Implementada** como filtro previo con YAMNet | Rechaza grabaciones sin tos antes del modelo. Umbral de partida, sin validar con grabaciones del teléfono |
| Modo salud | No implementada | Requiere aprobación ética y esquema de datos protegido |
| Calibración con datos locales | No implementada | Requiere grabaciones de población peruana |

El modelo (`cnn_propia_rango_dinamico.tflite`, SHA-256 `e2536b6f…25eb`), el umbral 0.6199 y el preprocesamiento
**no cambiaron**. El filtro de tos solo decide si la grabación pasa al modelo; no toca su entrada ni su salida. La Autoprueba con el APK final da 9 de 9 audios dentro de ±0.01.

## 2. Qué hace cada función

**Cuestionario de síntomas y exposición** (pantalla antes de grabar, tras el consentimiento)
- Preguntas: edad en rangos (18 a 29, 30 a 39, 40 a 49, 50 a 59, 60 o más), tabaco, humo de leña, desde cuándo
  tiene tos y síntomas (falta de aire, silbidos, dolor en el pecho, fiebre, flema, sangre).
- Es **opcional** ("Omitir cuestionario"). Volver atrás cancela el análisis.
- Las respuestas **solo viven en memoria**: no se guardan en la base de datos, no se envían y no entran al CSV.
- **No cambian la puntuación ni la categoría del modelo.** Se muestran en el resultado como "Lo que indicaste".
- Si se marca falta de aire, dolor en el pecho o tos con sangre, el resultado agrega la recomendación de consultar a
  un profesional sin esperar, aunque el modelo dé otro resultado.
- **La redacción de las preguntas, los rangos y los cortes de duración de la tos son un borrador mío.** El Anexo 11 solo
  indica las variables; no trae las preguntas. Deben ser revisados por el asesor antes de usarse con personas.

**Guía por voz**
- Botones "Escuchar preguntas" (cuestionario), "Escuchar instrucciones" (grabación) y "Escuchar resultado".
  El segundo toque detiene la voz; también se detiene al salir de la pantalla.
- Usa la síntesis de voz de Android (`flutter_tts` 4.2.5). Lee exactamente la categoría, el mensaje y el aviso fijo
  que están escritos.
- Si el teléfono no tiene motor de voz, la app avisa en vez de fallar. Si no hay voz en el idioma elegido, lee con
  voz en español y avisa que la pronunciación es aproximada.

**Español y quechua**
- Selector de idioma (ES / QU) en el inicio y en la barra de cada pantalla. Se guarda y se recuerda al reiniciar.
- Quechua sureño (runasimi). Donde no hubo certeza del término se usó el préstamo del español.
- "Acerca de" muestra un aviso mientras la traducción no esté revisada
  (constante `traduccionQuechuaRevisada` en `lib/idioma/idioma.dart`).
- Las herramientas de prueba (Autoprueba y Benchmark) quedan en español.

**Ruta al centro de salud**
- Pantalla "Centro de salud", accesible desde el inicio y desde el resultado.
- Botón que abre la aplicación de mapas con la búsqueda "centro de salud"; si no hay, abre el navegador.
- Líneas de ayuda con botón que abre el marcador con el número escrito (no llama solo): SAMU **106** e Infosalud
  **113**. **Los números están puestos de memoria y deben confirmarse.**
- Aclara que la app no envía la ubicación. La búsqueda y la ubicación las resuelve la aplicación de mapas.

**Filtro de tos (detección de tos)**
- Después de comprobar la duración y el silencio, y antes del modelo, la grabación pasa por **YAMNet** (Google,
  licencia Apache 2.0, entrenado con AudioSet; 521 clases de sonido). El archivo es `assets/modelo/yamnet.tflite`
  (4.1 MB, SHA-256 `4d8b4a53…4faf`), en el teléfono y sin internet.
- El audio se corta en ventanas de 0.975 s con salto de 0.5 s. Si en ninguna la clase *Cough* llega a **0.3**, la
  app muestra "No se detectó tos en la grabación. Tose 2 o 3 veces cerca del teléfono y vuelve a grabar." No se
  analiza, no se guarda en el historial y no se pasa al resultado.
- Calibración (`tool/calibrar_detector_tos.py`): las 12 grabaciones de tos de COUGHVID del proyecto dieron un máximo
  de *Cough* entre 0.98 y 0.996; voz en español, ruido, tonos, acordes, golpes y ruido de ventilador dieron 0.000.
  El umbral 0.3 deja margen para toses más débiles, pero **no está validado con grabaciones del teléfono**.

**Otros cambios de esta versión**
- Ícono de la aplicación y onboarding de tres pantallas (descritos en el informe anterior).
- Dependencias nuevas: `flutter_tts` y `url_launcher`.
- Versión 1.1.0 (versionCode 3).

## 3. Verificación

| Comprobación | Resultado |
|---|---|
| `flutter analyze lib test tool` | Sin problemas |
| `flutter test` | **263 pruebas pasan** (antes 123) |
| Pruebas nuevas | idioma (claves iguales en ES y QU, marcadores coincidentes), voz, centro de salud, cuestionario, bienvenida en pantallas bajas, botón de idioma y fichas de respuesta |
| Pantallas a 320 y 360 dp, en ambos idiomas, con letra 1.3x | Sin desbordes (prueba automática) |
| Release compila | Sí, sin advertencias nuevas |
| Autoprueba del modelo con el APK final | 9 de 9 dentro de ±0.01 (captura 32 y 33) |
| Aviso "Grabación casi silenciosa" | **Se vio en pantalla** (captura 22): el micrófono virtual del emulador no tiene señal. Antes solo estaba probado con pruebas automáticas |

**Errores que las pruebas automáticas no habían detectado y se corrigieron al verlos en pantalla:**
1. La bienvenida cortaba el título y el texto en una pantalla de 360×640 dp. Ahora la ilustración se achica.
2. El botón de idioma quedaba azul sobre la barra azul (invisible) en el resultado, la grabación y el historial.
3. Las fichas de respuesta del cuestionario recortaban la segunda línea de los textos largos. Se reemplazaron por un
   componente propio (`FichaOpcion`) que crece con el texto.
4. En pantallas de 360 dp, la fila "0 · Marca negra: umbral · 1" del medidor del resultado se desbordaba 41 px.

## 4. Dónde se probó y límites

**Todo esto se probó en el emulador LDPlayer** (Android 9, x86_64, 1080×1920). **No se probó en el Redmi 13.**

| No verificado | Por qué |
|---|---|
| Rendimiento (latencias) | No valen en un emulador; las del informe anterior son del Redmi 13 |
| Voz en quechua | El emulador solo tiene voz en español. No se sabe si el Redmi 13 tiene una voz quechua |
| Apertura de la app de Google Maps | El emulador no la trae; se verificó la ruta de respaldo (navegador) |
| Llamada real | El marcador mostró el número; no se llamó |
| Cuestionario y flujo de resultado con micrófono real | La grabación del emulador no tiene un micrófono real, y el resultado con cuestionario se mostró con una **pantalla de demostración** (ver abajo) |
| Migración de la base de datos | Sigue sin verificarse en un dispositivo con datos antiguos |

**Pantalla de demostración.** Para capturar el resultado junto al cuestionario sin micrófono, se compiló un arranque
aparte (`tool/demo_resultado.dart`) que clasifica `largo_00.wav` con el modelo real (0.78) y le añade respuestas de
ejemplo. Es la misma pantalla de resultado de la app, pero **no es el flujo real de grabación**. Las capturas 25 a 30
salen de ahí. No se incluyó en el APK entregado.

**Demostración del filtro de tos.** Con la misma idea, `tool/demo_detector_tos.dart` corre YAMNet en el teléfono
sobre las 3 toses de la Autoprueba y sobre 4 audios generados (tono, ruido blanco, acorde y melodía con percusión), y
muestra el aviso. En el emulador Medium Phone API 37 las 3 toses dieron 0.996 y pasan; los 4 audios generados dieron
0.000 y se rechazan (captura 34), igual que en Python. Con música grabada de verdad todavía no se probó.

## 5. Capturas (`docs/capturas_v2/`)

| Archivos | Contenido |
|---|---|
| 01 a 03 | Bienvenida en español (tres páginas) |
| 04, 05, 10 | Selector de idioma; bienvenida en quechua |
| 06_inicio_qu, 11_inicio_es, 24 | Inicio en ambos idiomas; idioma recordado tras reiniciar |
| 07, 09 | Centro de salud (quechua) y marcador con el número 106 |
| 12 | Consentimiento |
| 13 a 18 | Cuestionario: preguntas, opciones marcadas y respuesta larga completa |
| 14_voz_leyendo | Botón "Detener voz" mientras se lee |
| 19 a 22 | Grabación, permiso de micrófono y aviso de grabación casi silenciosa |
| 06_acerca_de_arriba, 23 | Acerca de, con el aviso de traducción en borrador |
| 25 a 30 | Resultado (pantalla de demostración): con cuestionario, señal de alarma, voz en español y en quechua |
| 31 a 33 | Herramientas de prueba y Autoprueba |
| 34 | Filtro de tos en el emulador (pantalla de demostración): puntuación de tos de cada audio y aviso que ve la persona |
| 35 | Búsqueda "centro de salud" abierta en el navegador (Chrome, con la app de Maps desactivada), la misma dirección que usa la app si no hay aplicación de mapas. Ubicación **simulada** en el centro de Lima |
| 36 | Ícono de la app en la pantalla de inicio de Android (emulador Medium Phone API 37) |

La captura de Google Maps no se incluye: muestra una zona geográfica. La 35 usa una ubicación simulada (Plaza Dos de Mayo, Lima), no la real.

Del informe anterior (`docs/capturas/`, versión 1.0.1) siguen valiendo: historial (05 y 22), los dos resultados con
ruido ambiental (20b y 21), Herramientas (08), Benchmark (12 a 16) y la vista previa del ícono (00). Con el filtro de
tos de esta versión, las dos grabaciones de ruido ambiental ya no llegarían al modelo: se mostraría el aviso de la
captura 34.

## 6. Compilación

| Dato | Valor |
|---|---|
| Versión | 1.1.0 (versionCode 3) |
| Commit con el que se compiló | `57033a66774710342582ad0db8e0f59ce3b8a5c1` |
| APK | `build/app/outputs/flutter-apk/app-release.apk`, 71,953,022 B |
| SHA-256 del APK | `fe1631b78c7009f984e37ec2f1fdcb5fdd6de4369402d0f0bf69395a6762c5a1` |
| SHA-256 del modelo | `e2536b6f0e6601777cac741eaba9155263f874f9fd742ad7ed779df80a1525eb` |

El hash vale para ese archivo; si se recompila, cambia. El APK sigue firmado con la clave de depuración.

## 7. Pendiente

1. Que el asesor revise las preguntas del cuestionario, los rangos y los cortes de duración.
2. Que un hablante de quechua revise todos los textos (luego, poner `traduccionQuechuaRevisada = true`).
3. Confirmar los números 106 y 113.
4. Instalar y probar el APK en el Redmi 13: voz, mapas, llamada y el flujo completo con micrófono real, incluido el
   filtro de tos con toses reales (que no rechace toses débiles) y con música, voz y ruido de la calle.
5. Las dos funciones del Anexo 11 que siguen sin implementarse (modo salud y calibración local).
