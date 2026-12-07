// Regresión: ninguna pantalla debe desbordarse en teléfonos angostos, en ninguno
// de los dos idiomas ni con letra agrandada (el quechua tiene palabras largas).
import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/modelos/cuestionario.dart';
import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/pantallas/acerca_de.dart';
import 'package:epoc_tos/pantallas/centro_salud.dart';
import 'package:epoc_tos/pantallas/cuestionario.dart';
import 'package:epoc_tos/pantallas/onboarding.dart';
import 'package:epoc_tos/pantallas/resultado.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _alerta = ResultadoTos(
    puntuacion: 0.81, alerta: true, umbral: 0.6199, preprocesoMs: 120, inferenciaMs: 130);
const _sin = ResultadoTos(
    puntuacion: 0.41, alerta: false, umbral: 0.6199, preprocesoMs: 120, inferenciaMs: 130);

final Map<String, Widget Function()> _pantallas = {
  'bienvenida': () => Onboarding(alTerminar: () {}),
  'resultado con alerta': () => const PantallaResultado(resultado: _alerta),
  'resultado sin alerta': () => const PantallaResultado(resultado: _sin),
  'centro de salud': () => const CentroSalud(),
  'cuestionario': () => const Cuestionario(),
  'resultado con cuestionario y alarma': () => const PantallaResultado(
        resultado: _alerta,
        respuestas: RespuestasCuestionario(
          edad: RangoEdad.de60omas,
          tabaquismo: Tabaquismo.exFumador,
          humoLena: HumoLena.aDiario,
          duracionTos: DuracionTos.masDe8Semanas,
          sintomas: {Sintoma.faltaAire, Sintoma.dolorPecho, Sintoma.sangre},
        ),
      ),
  'acerca de': () => const AcercaDe(),
};

void main() {
  for (final ancho in [320.0, 360.0]) {
    for (final idioma in Idioma.values) {
      for (final escala in [1.0, 1.3]) {
        _pantallas.forEach((nombre, crear) {
          testWidgets('$nombre · ${ancho.toInt()} dp · ${idioma.codigo} · letra x$escala',
              (tester) async {
            tester.view.physicalSize = Size(ancho * 3, 780 * 3);
            tester.view.devicePixelRatio = 3;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(Ambito(
              controlador: ControladorIdioma(idioma),
              voz: VozNula(),
              lanzador: LanzadorNulo(),
              child: MaterialApp(
                theme: construirTema(),
                builder: (context, hijo) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(escala)),
                  child: hijo!,
                ),
                home: crear(),
              ),
            ));
            await tester.pump();
            expect(tester.takeException(), isNull);
          });
        });
      }
    }
  }
}
