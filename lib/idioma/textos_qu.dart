// BORRADOR de traducción al quechua sureño (runasimi). NO está revisado por un
// hablante: no usar con personas hasta que lo revise (ver traduccionQuechuaRevisada
// en idioma.dart). Donde no hay certeza del término se usó el préstamo del español.
// Las claves deben ser exactamente las de textos_es.dart (lo comprueba
// test/idioma_test.dart). Se usan comillas dobles porque el quechua lleva apóstrofes.
import '../pantallas/textos.dart';

const Map<String, String> textosQu = {
  // General
  'aviso': "Kayqa pusaq willakuymi. Mana hampikamayuq qhawariytaqa rantinchu.",
  'app.subtitulo': "Ujuyniykiq uyariyninmanta pusaq willakuy. Yachay maskaypaq ñawpaq aplikasyun.",

  // Bienvenida
  'onb.marca': "Ujuyniykiq uyariyninmanta pusaq willakuy",
  'onb.omitir': "Saqiy",
  'onb.siguiente': "Qatiq",
  'onb.comenzar': "Qallariy",
  'onb.1.a': "Ujuyniykita ",
  'onb.1.b': "usqhayta, pakallata qhawariy",
  'onb.1.c': "Yuyay ruwana (inteligencia artificial) ujuyniykiq uyariyninta qhawan, "
      "pusaq willakuytataq quwan.",
  'onb.2.a': "Uyarisqayki ",
  'onb.2.b': "telefonuykipi qhipakun",
  'onb.2.c': "Internet mana kaptinpas qhawakun. Manam waqaychakunchu nitaq kachakunchu. "
      "Manam sutiykita nitaq DNI-ykita mañakunchu.",
  'onb.3.a': "Pusaq ",
  'onb.3.b': "willakuylla",
  'onb.3.c': "Manam ima unquyniykichus kasqanta niynichu, hampikamayuq qhawariytapas mana "
      "rantinchu, pantaytapas atin. Unquy rikch'aykuna kaptinqa, hampikamayuqwan rimay.",

  // Inicio
  'inicio.analizar': "Ujuyta qhawariy",
  'inicio.historial': "Ñawpaq qhawariykuna",
  'inicio.centro': "Hampina wasi",
  'inicio.acerca': "Kay aplikasyunmanta",
  'inicio.idioma': "Simi",

  // Consentimiento
  'cons.titulo': "Arí niy",
  'cons.s1.t': "Yachay maskaypaq ñawpaq ruwasqa",
  'cons.s1.b': "Kay aplikasyunqa yachay maskay tesis nisqapa ñawpaq ruwasqanmi, "
      "$tesistaNombre ($tesistaInstitucion) apaykachasqan. Tinkinapaq: $tesistaCorreo.",
  'cons.s2.t': "Imatam ruwan",
  'cons.s2.b': "Ujuyniykita grabanmi, yuyay ruwanataq (inteligencia artificial) pusaq "
      "willakuyta quwan.",
  'cons.s3.t': "Imatam mana ruwanchu",
  'cons.s3.b': "• Manam unquyta niynichu, manam ima unquychus kanman niynichu.\n"
      "• Hampikamayuq qhawariytaqa mana rantinchu.\n"
      "• Panta ruwayta atin iskaynin ladupi: mana imapas kaptin willakuyta quwayta atin, "
      "hinallataq kaptinpas mana quwayta atin.\n"
      "• Yuyay ruwanaqa huk llaqtakunap kicharisqa willakuyninwan yachachisqa karqan.",
  'cons.s4.t': "Willakuykikuna",
  'cons.s4.b': "• Uyariyqa kay telefonupim qhawakun, internet mana kaptinpas. Manam "
      "waqaychakunchu nitaq kachakunchu.\n"
      "• Manam sutiykita nitaq DNI-ykita mañakunchu.\n"
      "• Telefonupiqa lluqsisqan, p'unchaw, unay, qhawariy tiempokunallam waqaychasqa kan.\n"
      "• Ñawpaq qhawariykunata ima pachapas pichayta atiyki.\n"
      "• Willakuykunaq ruwayninqa Ley 29733 (Willakuy Waqaychay Kamachikuy) nisqamanmi "
      "qhawarisqa.",
  'cons.s5.t': "Yanapakuy",
  'cons.s5.b': "• Munasqaykiwanmi. Kay aplikasyunta ima pachapas saqiyta atiyki.\n"
      "• Samayniykipi sasachakuyniyuq kaspaqa, qhasi sonqo nanayniyuq kaspaqa, otaq huk "
      "manchakuypaq unquy rikch'aykunayuq kaspaqa, lluqsisqanta mana suyaspa "
      "hampikamayuqwan rimay.",
  'cons.check': "18 watayuq utaq aswan hatun kani, munasqaymanta yanapakuni.",
  'cons.acepto': "Arí, allinmi",
  'cons.noacepto': "Manam",

  // Grabación
  'grab.titulo': "Grabay",
  'grab.nivel': "Uyariy kallpa",
  'grab.guia.grabando': "Ujuyniykita micrófono qayllapi ujuy. Tukuspaqa «Sayachiy» ñit'iy "
      "(pisipaqpas 3 s).",
  'grab.guia.reposo': "Telefonuykita qayllaman apamuy, chaymanta botonta ñit'ispa qallariy.",
  'grab.detener': "Sayachiy",
  'grab.grabar': "Grabay",
  'grab.permiso': "Ujuyniykita grabanapaq micrófono permiso necesitakun.",
  'grab.corta': "Pisipaqpas kimsa sikundu ujuy necesitakun. Musuqmanta grabaytam ruway.",
  'grab.silencio': "Mana allin uyarikunchu. Astawan upallaq kitipi musuqmanta grabay, "
      "telefonutapas astawan qayllaman apamuy.",
  'grab.sintos': "Grabaypi ujuy mana uyarikurqanchu. Telefonuykiman qayllaman iskay utaq kimsa kutita ujuy, chaymanta musuqmanta grabay.",

  // Resultado
  'res.titulo': "Lluqsisqan",
  'res.tarjeta': "Pusaq willakuy",
  'cat.posibleAnomalia': "Samayninpi mana allin kanman",
  'cat.sinPatronDeAlerta': "Mana willakuq rikch'ay",
  'res.msg.alerta': "Yuyay ruwanaqa grabasqayki ujuypi samay unquy rikch'aykunayuq "
      "runakunapi rikusqa uyariykunata tarirqan. Hampikamayuqwan rimay.",
  'res.msg.sin': "Yuyay ruwanaqa grabasqayki ujuypi mana willakuq uyariykunata tarirqanchu. "
      "Kayqa manam ima unquytapas «mana kanchu» ninchu. Unquy rikch'aykuna kaptinqa, "
      "hampikamayuqwan rimay.",
  'res.detalle': "Yuyay ruwanamanta",
  'res.puntuacion': "Yuyay ruwanaq yupasqan: {p} (umbral {u})",
  'res.nota': "Kay yupayqa manam unquyniyuq kaymanta ñawpaq niyninchu, nitaq "
      "hampikamayuqpa ch'uyanchasqan yuyaychu. Yuyay ruwanaq allin ruwayninqa pisi.",
  'res.tiempos': "Preproceso {a} ms · inferencia {b} ms",
  'res.marca': "Yana marka: umbral {u}",
  'res.volver': "Qallariyman kutiy",
  'res.centro': "Hampina wasiman riy",

  // Historial
  'hist.titulo': "Ñawpaq qhawariykuna",
  'hist.vacio': "Manaraqmi waqaychasqa qhawariykuna kanchu.",
  'hist.antiguo': "Ñawpaq qhawariy (ruwasqa yuyay ruwana)",
  'hist.chip.punt': "Yupay {p}",
  'hist.chip.pre': "preproceso {a} ms",
  'hist.chip.inf': "inferencia {b} ms",
  'hist.exportar': "CSV copiay",
  'hist.borrar': "Tukuy ñawpaq qhawariykunata pichay",
  'hist.dlg.titulo': "Ñawpaq qhawariykunata pichay",
  'hist.dlg.texto': "Kay telefonupi waqaychasqa lluqsisqankunaqa tukuy pichasqa kanqa.",
  'hist.dlg.cancelar': "Manam",
  'hist.dlg.confirmar': "Tukuyta pichay",
  'hist.csv': "CSV copiasqa ({n} qillqa; ñawpaq kaqkuna mana churasqachu).",

  // Acerca de
  'acerca.titulo': "Kay aplikasyunmanta",
  'acerca.s1.t': "Imapaq, hinallataq mayk'aqkama",
  'acerca.s1.b': "$nombreApp nisqaqa yachay maskaypaq pusaq qhawariy aplikasyunmi. Manam "
      "unquy qhawariychu, manam ima unquychus kanman niynichu, hampikamayuq qhawariytapas "
      "mana rantinchu.",
  'acerca.s2.t': "Yuyay ruwana",
  'acerca.s2.b': "Kikin ruwasqa muyuy sipas yuyay ruwanam (CNN), COUGHVID willakuy huñuwan "
      "yachachisqa (CC BY 4.0 lisinsya).\n"
      "• Qillqa: https://www.nature.com/articles/s41597-021-00937-4\n"
      "• DOI: 10.5281/zenodo.7024894",
  'acerca.s3.t': "Hawa qhawariy",
  'acerca.s3.b': "Coswara willakuywan (CC BY-NC-ND 4.0 lisinsya) qhawarisqa karqan, hawa "
      "willakuykunawan imayna ruwasqanta rikunapaq; allin ruwayninqa pisi karqan.\n"
      "https://github.com/iiscleap/Coswara-Data\n"
      "Kay aplikasyunpiqa Coswara uyariykunaqa mana kanchu.",
  'acerca.s4.t': "Pruebapaq uyariykuna",
  'acerca.s4.b': "Kay aplikasyunpi pruebapaq uyariykunaqa COUGHVID-manta "
      "(CC BY 4.0 lisinsya).",
  'acerca.version': "Versión {v}",
  'acerca.traduccion': "Runasimi tikray manaraqmi hamut'asqachu; runasimi rimaqpa "
      "qhawarinanta suyan.",

  // Centro de salud
  'centro.titulo': "Hampina wasi",
  'centro.intro': "Samayniykipi sasachakuyniyuq kaspaqa, qhasi sonqo nanayniyuq kaspaqa, otaq "
      "huk manchakuypaq unquy rikch'aykunayuq kaspaqa, mana suyaspa hampina wasiman riy.",
  'centro.buscar': "Qayllapi hampina wasikunata maskay",
  'centro.privacidad': "Telefonuykipi mapa aplikasyun kichakunqa. Kay aplikasyunqa manam "
      "maypi kasqaykitapas willakuykikunatapas kachanchu.",
  'centro.lineas': "Yanapay telefonokuna",
  'centro.samu': "SAMU (usqhay hampikuy yanapay)",
  'centro.infosalud': "Infosalud (MINSA)",
  'centro.llamar': "Waqyay",
  'centro.error': "Kay ruwayta telefonuykipi kichayta mana atirqanchu.",

  // Voz
  'voz.escuchar.grab': "Willakuykunata uyariy",
  'voz.escuchar.res': "Lluqsisqanta uyariy",
  'voz.detener': "Rimayta sayachiy",
  'voz.guia.grab': "Grabanapaq, Grabay botonta ñit'iy, chaymanta micrófono qayllapi "
      "ujuyniykita ujuy. Tukuspaqa Sayachiy botonta ñit'iy. Grabayqa pisipaqpas kimsa "
      "sikundum kanan.",
  'voz.resultado': "{c}. {m} {a}",
  'voz.aprox': "Kay simipi rimaq mana kachkanchu telefonuykipi; español rimaywan "
      "ñawinchasqa, chayrayku mana allinchu rimasqan.",
  'voz.nodisp': "Rimaq mana kachkanchu telefonuykipi.",

  // Cuestionario (BORRADOR de traducción, sin revisar)
  'q.titulo': "Tapuykuna",
  'q.intro': "Grabanaykita ñawpaqtam kutichiyta atiyki. Mana kutichiyqa allinmi: "
      "kutichisqaykikunaqa manam waqaychasqachu nitaq kachasqachu, yuyay ruwanaq "
      "yupasqantapas rikch'ayninpas manam tikranchu.",
  'q.edad.p': "Hayk'a watayuqmi kanki?",
  'q.edad.lbl': "Wata",
  'q.edad.de18a29': "18 manta 29 watakama",
  'q.edad.de30a39': "30 manta 39 watakama",
  'q.edad.de40a49': "40 manta 49 watakama",
  'q.edad.de50a59': "50 manta 59 watakama",
  'q.edad.de60omas': "60 watayuq utaq aswan",
  'q.tab.p': "Tabakutachu qhaqchakunki?",
  'q.tab.lbl': "Tabaku",
  'q.tab.actual': "Arí, kunanpas",
  'q.tab.exFumador': "Ñawpaqta qhaqchakurqani, kunanqa manam",
  'q.tab.nunca': "Manaraq qhaqchakurqanichu",
  'q.tab.noResponde': "Mana kutichiyta munanichu",
  'q.lena.p': "Llant'a q'usñiwanchu tupanki (ñawpaqtaqa mikhuy wayk'uspa)?",
  'q.lena.lbl': "Llant'a q'usñi",
  'q.lena.aDiario': "Sapa p'unchaw",
  'q.lena.aVeces': "Wakin kutipi",
  'q.lena.nunca': "Manam hayk'aqpas",
  'q.lena.noResponde': "Mana kutichiyta munanichu",
  'q.tos.p': "Haykaqmantam ujuyniyuq kanki?",
  'q.tos.lbl': "Ujuy",
  'q.tos.sinTos': "Manam ujuyniyuqchu kani",
  'q.tos.menosDe3Semanas': "3 semanamanta pisi",
  'q.tos.de3a8Semanas': "3 manta 8 semanakama",
  'q.tos.masDe8Semanas': "8 semanamanta aswan",
  'q.sint.p': "Kay unquy rikch'aykunamanta maychus kanki? Achkatapas churayta atiyki.",
  'q.sint.lbl': "Rikch'aykuna",
  'q.sint.faltaAire': "Samayta mana atiy, samay sasachakuy",
  'q.sint.silbidos': "Samayta ch'illiyuq",
  'q.sint.dolorPecho': "Qhasi sonqo nanay",
  'q.sint.fiebre': "Rupay (fiebre)",
  'q.sint.flema': "Ujuy flemayuq",
  'q.sint.sangre': "Ujuywan yawar lluqsiq",
  'q.continuar': "Grabayman riy",
  'q.omitir': "Tapuykunata saqiy",
  'q.res.titulo': "Kutichisqaykikuna",
  'q.res.aviso': "Kay kutichiykunaqa yuyay ruwanaq yupasqantapas rikch'ayninpas manam tikranchu.",
  'q.res.alarma': "Mana allin rikch'aykunatam willarqanki: hampikamayuqwan rimay, mana suyaspa, "
      "yuyay ruwanaq huk niptinpas.",
  'voz.escuchar.q': "Tapuykunata uyariy",

  // Idioma
  'idioma.titulo': "Simi",
};
