import '../modelos/resultado_tos.dart' show mensajeOrientativo;
import '../pantallas/textos.dart';
import '../servicios/validacion_audio.dart';

/// Textos en español (idioma de referencia). Las claves de textos_qu.dart
/// deben ser exactamente las mismas (lo comprueba test/idioma_test.dart).
const Map<String, String> textosEs = {
  // General
  'aviso': mensajeOrientativo,
  'app.subtitulo': 'Alerta orientativa a partir del sonido de la tos. Prototipo de investigación.',

  // Bienvenida
  'onb.marca': 'Alerta orientativa a partir del sonido de la tos',
  'onb.omitir': 'Omitir',
  'onb.siguiente': 'Siguiente',
  'onb.comenzar': 'Comenzar',
  'onb.1.a': 'Analiza tu tos de forma ',
  'onb.1.b': 'rápida y privada',
  'onb.1.c': 'Un modelo de inteligencia artificial analiza patrones acústicos de tu tos y '
      'emite una alerta orientativa.',
  'onb.2.a': 'Tu audio se queda ',
  'onb.2.b': 'en tu teléfono',
  'onb.2.c': 'Se procesa sin internet y no se guarda ni se envía. No pedimos nombre ni DNI.',
  'onb.3.a': 'Un resultado ',
  'onb.3.b': 'orientativo',
  'onb.3.c': 'No diagnostica ni reemplaza una evaluación médica, y puede equivocarse. '
      'Si tienes síntomas, consulta a un profesional de la salud.',

  // Inicio
  'inicio.analizar': 'Analizar tos',
  'inicio.historial': 'Historial',
  'inicio.centro': 'Centro de salud',
  'inicio.acerca': 'Acerca de',
  'inicio.idioma': 'Idioma',

  // Consentimiento
  'cons.titulo': 'Consentimiento',
  'cons.s1.t': 'Prototipo de investigación',
  'cons.s1.b': 'Esta aplicación es un prototipo de investigación de una tesis a cargo de '
      '$tesistaNombre ($tesistaInstitucion). Contacto: $tesistaCorreo.',
  'cons.s2.t': 'Qué hace',
  'cons.s2.b': 'Graba tu tos y un modelo de inteligencia artificial emite una alerta orientativa.',
  'cons.s3.t': 'Qué NO hace',
  'cons.s3.b': '• No diagnostica ni indica qué enfermedad podría haber.\n'
      '• No reemplaza una evaluación médica.\n'
      '• Puede equivocarse en ambos sentidos: puede emitir una alerta sin que haya '
      'ningún problema, y puede no emitirla aunque lo haya.\n'
      '• El modelo se entrenó con datos públicos de otras poblaciones.',
  'cons.s4.t': 'Tus datos',
  'cons.s4.b': '• El audio se procesa en este teléfono, sin internet. No se guarda ni se envía.\n'
      '• No se te pide nombre ni DNI.\n'
      '• En el teléfono solo se guardan el resultado, la fecha, la duración y los '
      'tiempos de procesamiento.\n'
      '• Puedes borrar el historial en cualquier momento.\n'
      '• El tratamiento de datos está orientado a la Ley 29733, Ley de Protección '
      'de Datos Personales.',
  'cons.s5.t': 'Participación',
  'cons.s5.b': '• Es voluntaria. Puedes dejar de usar la aplicación cuando quieras.\n'
      '• Si tienes dificultad para respirar, dolor en el pecho u otros síntomas '
      'preocupantes, consulta a un profesional de la salud sin esperar el resultado.',
  'cons.check': 'Confirmo que soy mayor de 18 años y que participo de forma voluntaria.',
  'cons.acepto': 'Acepto',
  'cons.noacepto': 'No acepto',

  // Grabación
  'grab.titulo': 'Grabación',
  'grab.nivel': 'Nivel de entrada',
  'grab.guia.grabando': 'Tose cerca del micrófono. Detén cuando termines (mínimo 3 s).',
  'grab.guia.reposo': 'Acerca el teléfono y presiona el botón para empezar.',
  'grab.detener': 'Detener',
  'grab.grabar': 'Grabar',
  'grab.permiso': 'Se necesita permiso de micrófono para grabar la tos.',
  'grab.corta': 'Se necesitan al menos 3 segundos de tos. Intenta grabar de nuevo.',
  'grab.silencio': mensajeCasiSilencio,
  'grab.sintos':
      'No se detectó tos en la grabación. Tose 2 o 3 veces cerca del teléfono y vuelve a grabar.',

  // Resultado
  'res.titulo': 'Resultado',
  'res.tarjeta': 'Resultado orientativo',
  'cat.posibleAnomalia': 'Posible anomalía respiratoria',
  'cat.sinPatronDeAlerta': 'Sin patrón de alerta',
  'res.msg.alerta': 'El modelo detectó en la grabación patrones acústicos que suele asociar con '
      'personas con síntomas respiratorios. Se recomienda consultar a un '
      'profesional de la salud.',
  'res.msg.sin': 'El modelo no detectó en la grabación patrones de alerta. Esto no descarta '
      'ninguna enfermedad. Si tienes síntomas, consulta a un profesional de la salud.',
  'res.detalle': 'Detalle del modelo',
  'res.puntuacion': 'Puntuación del modelo: {p} (umbral {u})',
  'res.nota': 'La puntuación NO es una probabilidad de enfermedad ni una medida '
      'de certeza clínica. El rendimiento del modelo es limitado.',
  'res.tiempos': 'Preproceso {a} ms · inferencia {b} ms',
  'res.marca': 'Marca negra: umbral {u}',
  'res.volver': 'Volver al inicio',
  'res.centro': 'Ir a un centro de salud',

  // Historial
  'hist.titulo': 'Historial',
  'hist.vacio': 'Aún no hay análisis guardados.',
  'hist.antiguo': 'Registro antiguo (clasificador simulado)',
  'hist.chip.punt': 'Puntuación {p}',
  'hist.chip.pre': 'preproceso {a} ms',
  'hist.chip.inf': 'inferencia {b} ms',
  'hist.exportar': 'Exportar CSV (copiar)',
  'hist.borrar': 'Borrar todo el historial',
  'hist.dlg.titulo': 'Borrar historial',
  'hist.dlg.texto': 'Se borrarán todos los resultados guardados en este teléfono.',
  'hist.dlg.cancelar': 'Cancelar',
  'hist.dlg.confirmar': 'Borrar todo',
  'hist.csv': 'CSV copiado al portapapeles ({n} registros; los antiguos no se incluyen).',

  // Acerca de
  'acerca.titulo': 'Acerca de',
  'acerca.s1.t': 'Propósito y límites',
  'acerca.s1.b': '$nombreApp es un prototipo de investigación de tamizaje orientativo. No es un '
      'diagnóstico, no indica qué enfermedad podría haber y no reemplaza una '
      'evaluación médica.',
  'acerca.s2.t': 'El modelo',
  'acerca.s2.b': 'Es una red neuronal convolucional (CNN) propia, entrenada con el conjunto de '
      'datos COUGHVID (licencia CC BY 4.0).\n'
      '• Artículo: https://www.nature.com/articles/s41597-021-00937-4\n'
      '• DOI: 10.5281/zenodo.7024894',
  'acerca.s3.t': 'Validación externa',
  'acerca.s3.b': 'Se evaluó con datos de Coswara (licencia CC BY-NC-ND 4.0) para medir su '
      'comportamiento con datos externos; el rendimiento fue limitado.\n'
      'https://github.com/iiscleap/Coswara-Data\n'
      'La aplicación no incluye ningún audio de Coswara.',
  'acerca.s4.t': 'Audios de prueba',
  'acerca.s4.b': 'Los audios de prueba incluidos en la aplicación provienen de COUGHVID '
      '(licencia CC BY 4.0).',
  'acerca.version': 'Versión {v}',
  'acerca.traduccion': 'La traducción al quechua es un borrador pendiente de revisión por un hablante.',

  // Centro de salud
  'centro.titulo': 'Centro de salud',
  'centro.intro': 'Si tienes dificultad para respirar, dolor en el pecho u otros síntomas '
      'preocupantes, acude a un centro de salud sin esperar.',
  'centro.buscar': 'Buscar centros de salud cercanos',
  'centro.privacidad': 'Se abre la aplicación de mapas de tu teléfono. Esta aplicación no '
      'envía tu ubicación ni tus datos.',
  'centro.lineas': 'Líneas de ayuda',
  'centro.samu': 'SAMU (emergencias médicas)',
  'centro.infosalud': 'Infosalud (MINSA)',
  'centro.llamar': 'Llamar',
  'centro.error': 'No se pudo abrir esta acción en tu teléfono.',

  // Voz
  'voz.escuchar.grab': 'Escuchar instrucciones',
  'voz.escuchar.res': 'Escuchar resultado',
  'voz.detener': 'Detener voz',
  'voz.guia.grab': 'Para grabar, presiona el botón Grabar y tose con normalidad cerca del '
      'micrófono. Presiona Detener cuando termines. La grabación debe durar al menos '
      'tres segundos.',
  'voz.resultado': '{c}. {m} {a}',
  'voz.aprox': 'La voz en este idioma no está disponible en tu teléfono; se lee con voz en '
      'español y la pronunciación es aproximada.',
  'voz.nodisp': 'La voz no está disponible en tu teléfono.',

  // Cuestionario (BORRADOR de redacción: revisar con el asesor)
  'q.titulo': 'Cuestionario',
  'q.intro': 'Puedes responder antes de grabar. Es opcional: tus respuestas no se guardan ni '
      'se envían, y no cambian la puntuación ni la categoría del modelo.',
  'q.edad.p': '¿En qué rango está tu edad?',
  'q.edad.lbl': 'Edad',
  'q.edad.de18a29': '18 a 29 años',
  'q.edad.de30a39': '30 a 39 años',
  'q.edad.de40a49': '40 a 49 años',
  'q.edad.de50a59': '50 a 59 años',
  'q.edad.de60omas': '60 años o más',
  'q.tab.p': '¿Fumas tabaco?',
  'q.tab.lbl': 'Tabaco',
  'q.tab.actual': 'Sí, actualmente',
  'q.tab.exFumador': 'Fumé antes, pero ya no',
  'q.tab.nunca': 'Nunca he fumado',
  'q.tab.noResponde': 'Prefiero no responder',
  'q.lena.p': '¿Te expones al humo de leña (por ejemplo, al cocinar)?',
  'q.lena.lbl': 'Humo de leña',
  'q.lena.aDiario': 'A diario',
  'q.lena.aVeces': 'A veces',
  'q.lena.nunca': 'Nunca',
  'q.lena.noResponde': 'Prefiero no responder',
  'q.tos.p': '¿Desde cuándo tienes tos?',
  'q.tos.lbl': 'Tos desde',
  'q.tos.sinTos': 'No tengo tos',
  'q.tos.menosDe3Semanas': 'Menos de 3 semanas',
  'q.tos.de3a8Semanas': 'De 3 a 8 semanas',
  'q.tos.masDe8Semanas': 'Más de 8 semanas',
  'q.sint.p': '¿Tienes alguno de estos síntomas? Puedes marcar varios.',
  'q.sint.lbl': 'Síntomas',
  'q.sint.faltaAire': 'Falta de aire o dificultad para respirar',
  'q.sint.silbidos': 'Silbidos al respirar',
  'q.sint.dolorPecho': 'Dolor en el pecho',
  'q.sint.fiebre': 'Fiebre',
  'q.sint.flema': 'Tos con flema',
  'q.sint.sangre': 'Tos con sangre',
  'q.continuar': 'Continuar a la grabación',
  'q.omitir': 'Omitir cuestionario',
  'q.res.titulo': 'Lo que indicaste',
  'q.res.aviso': 'Estas respuestas no cambian la puntuación ni la categoría del modelo.',
  'q.res.alarma': 'Indicaste síntomas que requieren atención: consulta a un profesional de la '
      'salud sin esperar, aunque el resultado del modelo sea otro.',
  'voz.escuchar.q': 'Escuchar preguntas',

  // Idioma
  'idioma.titulo': 'Idioma',
};

