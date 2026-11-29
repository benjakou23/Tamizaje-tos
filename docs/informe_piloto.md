# Informe del piloto técnico: Tamizaje por tos

Resultados medidos en un teléfono real el 2026-11-29. Todo lo marcado como *no verificado* no se probó.

## 1. Identificación de la compilación

| Dato | Valor |
|---|---|
| Aplicación | Tamizaje por tos 1.0.1 (versionCode 2), paquete `pe.edu.uss.epoc_tos` |
| Commit con el que se compiló el APK | `5cd34838e54b677c37e18b514bf602b015ab0545` (árbol limpio al compilar) |
| APK | `build/app/outputs/flutter-apk/app-release.apk`, 71,612,390 B |
| SHA-256 del APK | `b4f0bb9d721c325470f6eea0396231b4914f53b659d6d7c32befe97279cf7e10` |
| Modelo | `assets/modelo/cnn_propia_rango_dinamico.tflite`, 257,128 B |
| SHA-256 del modelo | `e2536b6f0e6601777cac741eaba9155263f874f9fd742ad7ed779df80a1525eb` |
| Umbral | 0.6199 (`assets/config/clasificador.json`) |
| Repositorio | https://github.com/benjakou23/Tamizaje-tos |
| Pruebas automáticas | 119, todas pasan (`flutter test`); `flutter analyze lib test tool` sin problemas |
| Flutter / Dart | 3.38.5 / 3.10.4 |

El hash del APK corresponde solo a ese archivo: una nueva compilación da otro hash. Este informe y las capturas
se añadieron en un commit posterior al de compilación (solo documentación, sin cambios de código).

## 2. Dispositivo

| Dato | Valor |
|---|---|
| Modelo | Redmi 13 (24049RN28L) |
| Android | 16 (API 36), arm64-v8a |
| RAM | `MemTotal` = 7,833,100 kB = 7.47 GiB (modelo de 8 GB) |
| Batería durante el benchmark | 33 % al inicio, 34 % al final; **conectado por USB (cargando)** |
| Temperatura de la batería | 39 °C al inicio, 40 °C al final |
| Condiciones | Compilación release; WhatsApp abierto en segundo plano (no se cerró) |

La app no mide batería; los valores salen de `dumpsys battery`.

## 3. Pruebas funcionales

| Prueba | Resultado | Evidencia |
|---|---|---|
| Bienvenida de 3 páginas (botones Siguiente y Comenzar) | Pasó; "Omitir" solo probado con pruebas automáticas | capturas 01 a 03 |
| Inicio con logo, "Analizar tos", Historial y Acerca de | Pasó | 04 |
| Historial: categoría, puntuación, duración y tiempos | Pasó | 05, 22 |
| Acerca de: créditos de COUGHVID y Coswara, versión 1.0.1 | Pasó | 06, 07 |
| Acceso a herramientas con 7 toques sobre la versión | Pasó | 08 |
| Autoprueba del modelo (9 audios) | Pasó, 9 de 9 dentro de ±0.01 | 09 a 11 |
| Benchmark (193 análisis) | Se ejecutó completo | 12 a 16 |
| Grabación con anillo de progreso | Pasó | 18, 19 |
| Grabación de menos de 3 s: aviso | Pasó ("Se necesitan al menos 3 segundos de tos") | 20 |
| Resultado con categoría, puntuación y umbral, nota y mensaje fijo | Pasó (ambas categorías) | 20b, 21 |
| Exportar CSV desde el historial | Pasó (verificado antes del rediseño; el CSV pegado tenía cabecera y fila correctas) | texto pegado |
| Grabación casi silenciosa: aviso | **No verificado en el dispositivo** (ver sección 7) | |
| Migración de la base con registros antiguos | **No verificado** (la base solo tiene registros nuevos) | |
| Consentimiento con el diseño nuevo | **No recapturado** (ya estaba aceptado; ver sección 7) | |
| Ícono de la app en el lanzador | Declarado como ícono adaptable en el APK; vista previa en 00 | 00 |

## 4. Autoprueba del modelo (en el teléfono, release)

Tolerancia ±0.01. Veredicto mostrado por la app: "los 9 audios están dentro de la tolerancia".

| Audio | Camino | Esperado | Obtenido | Diferencia | Preproceso (ms) | Inferencia (ms) |
|---|---|---|---|---|---|---|
| largo_00 | completo | 0.7787 | 0.7787 | 0.0000 | 172 | 163 |
| largo_01 | completo | 0.4274 | 0.4274 | 0.0000 | 189 | 129 |
| largo_02 | completo | 0.5973 | 0.5973 | 0.0000 | 150 | 150 |
| golden_00 | ventana directa | 0.7932 | 0.7932 | 0.0000 | 138 | 162 |
| golden_01 | ventana directa | 0.5401 | 0.5401 | 0.0000 | 141 | 133 |
| golden_02 | ventana directa | 0.4818 | 0.4819 | 0.0002 | 141 | 139 |
| golden_03 | ventana directa | 0.6236 | 0.6236 | 0.0000 | 142 | 142 |
| golden_04 | ventana directa | 0.7773 | 0.7773 | 0.0000 | 127 | 134 |
| golden_05 | ventana directa | 0.5836 | 0.5836 | 0.0000 | 140 | 139 |

Los valores esperados vienen de `assets/modelo/golden/esperados.json` y `assets/modelo/autoprueba/esperados.json`
(calculados con el modelo TFLite y el preprocesamiento de Python). La pantalla muestra 4 decimales.

## 5. Benchmark (compilación release, Redmi 13)

3 ejecuciones de calentamiento descartadas, luego 30 repeticiones de cada uno de los 3 audios largos por el camino
completo (90 mediciones). Valores de la pantalla, en milisegundos:

| Métrica | Mínimo | Mediana | p95 | Máximo |
|---|---|---|---|---|
| Preproceso (incluye el arranque del Isolate) | 128.98 | 144.21 | 164.02 | 174.48 |
| Construcción del tensor | 2.04 | 3.43 | 12.21 | 19.55 |
| Inferencia (`interpreter.run`) | 101.66 | 124.58 | 157.02 | 196.38 |
| **Total** | 240.00 | 273.30 | 321.21 | 356.09 |

Estabilidad (100 análisis seguidos de largo_00):

| Dato | Valor |
|---|---|
| Mediana de los primeros 10 | 321.44 ms |
| Mediana de los últimos 10 | 318.68 ms (318.678 en el CSV) |
| Cambio | -0.9 % (-0.86 en el CSV) |
| RSS antes / después | 309.7 MB / 304.6 MB |

**Sobre el CSV.** El botón "Copiar CSV" copia 4 filas (preproceso, tensor, inferencia y total) con la cabecera:
`dispositivo,android,ram_gb,observaciones,fecha_iso,metrica,min_ms,mediana_ms,p95_ms,max_ms,estab_primeras10_ms,estab_ultimas10_ms,estab_cambio_pct,rss_antes_mb,rss_despues_mb`.
En esta sesión no pude extraer su texto completo (solo vi el final de la última fila:
`318.678,-0.86,309.7,304.6`), por eso la tabla de arriba usa los valores de la pantalla (2 decimales). Para adjuntar el
CSV exacto, abre Benchmark, ejecuta, toca "Copiar CSV" y pégalo.

Campos escritos en el benchmark: dispositivo "Redmi 13 24049RN28L", Android "16 API 36", RAM "7.47",
observaciones "bateria inicio 33 cargando por USB, WhatsApp en segundo plano".

Limitaciones de la medición: el teléfono estaba cargando por USB y con WhatsApp abierto en segundo plano, lo que
incumple "sin otras apps abiertas". La mediana de las primeras 10 del bloque de estabilidad (321 ms) es mayor que la
mediana global de 90 mediciones (273 ms) porque `largo_00` es el audio más lento de los tres.

## 6. Capturas

Carpeta `docs/capturas/`, numeradas en orden de uso.

| Archivo | Contenido |
|---|---|
| 00_icono_vista_previa | Vista previa del ícono adaptable (máscara circular y cuadrada) |
| 01 a 03_onboarding | Las tres páginas de bienvenida |
| 04_inicio, 17_inicio_tras_pruebas | Pantalla de inicio |
| 05_historial, 22_historial | Historial (22 con 4 registros) |
| 06, 07_acerca_de | Acerca de (arriba y abajo) |
| 08_herramientas | Herramientas de prueba (tras 7 toques) |
| 09 a 11_autoprueba | Autoprueba: inicio y las 9 filas |
| 12 a 16_benchmark | Benchmark: formulario, progreso, resultados y CSV copiado |
| 18_grabacion_inicio, 19_grabando | Grabación |
| 20_aviso_menos_de_3s | Aviso de grabación corta (0.9 s) |
| 20b_resultado_ruido_ambiental | Resultado de 3.1 s de ruido ambiental: "Posible anomalía respiratoria", 0.66 |
| 21_resultado_ambiente_4s | Resultado de 4.5 s de ruido ambiental: "Sin patrón de alerta", 0.53 |

## 7. Observaciones y riesgos

1. **El modelo puntúa cualquier sonido.** Dos grabaciones de ruido ambiental, sin toser, dieron 0.66 ("Posible
   anomalía respiratoria", sobre el umbral 0.6199) y 0.53 ("Sin patrón de alerta"). La app solo exige duración y un
   nivel mínimo de señal; no comprueba que el audio sea una tos. Con el rendimiento limitado del modelo, una
   alerta aislada no es evidencia de nada. Son dos muestras, no una medición.
2. **La validación de silencio no se activó en el dispositivo.** El ruido ambiental de la sala superó el RMS mínimo
   de 0.005, y no pude producir silencio real. En la captura 19 el medidor de nivel marca cerca de 29 % a los 2.3 s
   (con la escala del medidor, RMS ≈ 0.05 en ese instante, unas 10 veces el umbral; puede incluir el ruido del toque en
   pantalla), lo que sugiere que el umbral de 0.005 es permisivo. La lógica está probada con pruebas automáticas (silencio total,
   ruido muy bajo, tonos y los audios incluidos), pero el aviso "Grabación casi silenciosa" no se vio en pantalla.
3. **Migración de la base de datos no verificada en el teléfono.** No había registros de la versión anterior.
4. **Consentimiento:** ya estaba aceptado en este teléfono, así que no volvió a mostrarse y no tiene captura con el
   diseño nuevo. Se ve borrando los datos de la app (lo que también borra el historial).
5. **Registros de prueba en el historial:** esta sesión dejó en el historial los registros de ruido ambiental
   (0.66 y 0.53). Se pueden borrar con "Borrar todo el historial".
6. **Detalle visual menor:** en Benchmark, el texto del botón "Ejecutar (…)" queda alineado a la izquierda y en dos
   líneas.
7. El APK se firma con la clave de depuración (válido para el piloto, no para publicar).
