import 'package:flutter/material.dart';

import '../tema/tema_salud.dart';

/// Una página de bienvenida: título en dos tonos (el segundo, resaltado) y texto.
class PaginaBienvenida {
  const PaginaBienvenida(this.tituloInicio, this.tituloResaltado, this.texto);

  final String tituloInicio;
  final String tituloResaltado;
  final String texto;
}

/// Textos de la bienvenida. Respetan las reglas de redacción: alerta
/// orientativa, sin diagnóstico y sin prometer fiabilidad.
const List<PaginaBienvenida> paginasBienvenida = [
  PaginaBienvenida(
    'Analiza tu tos de forma ',
    'rápida y privada',
    'Un modelo de inteligencia artificial analiza patrones acústicos de tu tos y '
        'emite una alerta orientativa.',
  ),
  PaginaBienvenida(
    'Tu audio se queda ',
    'en tu teléfono',
    'Se procesa sin internet y no se guarda ni se envía. No pedimos nombre ni DNI.',
  ),
  PaginaBienvenida(
    'Un resultado ',
    'orientativo',
    'No diagnostica ni reemplaza una evaluación médica, y puede equivocarse. '
        'Si tienes síntomas, consulta a un profesional de la salud.',
  ),
];

/// Pantalla de bienvenida de tres páginas. [alTerminar] se llama al tocar
/// "Comenzar" en la última página o "Omitir" en cualquiera.
class Onboarding extends StatefulWidget {
  const Onboarding({super.key, required this.alTerminar});

  final VoidCallback alTerminar;

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final PageController _controlador = PageController();
  int _pagina = 0;

  bool get _esUltima => _pagina == paginasBienvenida.length - 1;

  void _siguiente() {
    if (_esUltima) {
      widget.alTerminar();
    } else {
      _controlador.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const _FondoOndas(),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: widget.alTerminar, child: const Text('Omitir')),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controlador,
                    itemCount: paginasBienvenida.length,
                    onPageChanged: (i) => setState(() => _pagina = i),
                    itemBuilder: (_, i) => _Pagina(indice: i, pagina: paginasBienvenida[i]),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < paginasBienvenida.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        width: i == _pagina ? 26 : 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: i == _pagina
                              ? ColoresSalud.primario
                              : const Color(0xFFBFD6F6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: FilledButton(
                    onPressed: _siguiente,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_esUltima ? 'Comenzar' : 'Siguiente',
                            style: tema.textTheme.titleMedium?.copyWith(color: Colors.white)),
                        const SizedBox(width: 10),
                        const Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FondoOndas extends StatelessWidget {
  const _FondoOndas();

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    return Stack(
      children: [
        Positioned(
          left: -ancho * 0.35,
          top: -ancho * 0.30,
          child: Container(
            width: ancho * 0.9,
            height: ancho * 0.9,
            decoration: const BoxDecoration(color: Color(0xFFEAF2FD), shape: BoxShape.circle),
          ),
        ),
        Positioned(
          right: -ancho * 0.30,
          top: ancho * 0.45,
          child: Container(
            width: ancho * 0.7,
            height: ancho * 0.7,
            decoration: const BoxDecoration(color: Color(0xFFEFF5FE), shape: BoxShape.circle),
          ),
        ),
      ],
    );
  }
}

class _Pagina extends StatelessWidget {
  const _Pagina({required this.indice, required this.pagina});

  final int indice;
  final PaginaBienvenida pagina;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final titulo = tema.textTheme.headlineMedium?.copyWith(
        fontSize: 27, fontWeight: FontWeight.w800, height: 1.2, color: ColoresSalud.sobrePrimarioContenedor);
    return LayoutBuilder(builder: (context, c) {
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (indice == 0) const _Marca(),
                if (indice == 0) const SizedBox(height: 8),
                _Ilustracion(indice: indice),
                const SizedBox(height: 20),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: pagina.tituloInicio),
                    TextSpan(
                        text: pagina.tituloResaltado,
                        style: const TextStyle(color: ColoresSalud.primario)),
                  ]),
                  textAlign: TextAlign.center,
                  style: titulo,
                ),
                const SizedBox(height: 12),
                Text(pagina.texto,
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodyLarge?.copyWith(color: ColoresSalud.textoSuave)),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// Logo y nombre de la aplicación (solo en la primera página).
class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      children: [
        Image.asset('assets/imagenes/logo.png', width: 92, height: 92),
        const SizedBox(height: 8),
        Text.rich(
          const TextSpan(children: [
            TextSpan(text: 'Tamizaje '),
            TextSpan(text: 'por tos', style: TextStyle(color: ColoresSalud.primario)),
          ]),
          style: tema.textTheme.headlineMedium?.copyWith(
              fontSize: 30, fontWeight: FontWeight.w800, color: ColoresSalud.sobrePrimarioContenedor),
        ),
        Text('Alerta orientativa a partir del sonido de la tos',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(color: ColoresSalud.textoSuave)),
      ],
    );
  }
}

class _Ilustracion extends StatelessWidget {
  const _Ilustracion({required this.indice});

  final int indice;

  @override
  Widget build(BuildContext context) {
    if (indice == 0) {
      // La imagen se desvanece arriba y abajo para fundirse con el fondo.
      return ShaderMask(
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
          stops: [0.0, 0.12, 0.88, 1.0],
        ).createShader(r),
        blendMode: BlendMode.dstIn,
        child: Image.asset('assets/imagenes/onboarding_1.png', fit: BoxFit.fitWidth),
      );
    }
    final esPrivacidad = indice == 1;
    return SizedBox(
      height: 260,
      width: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 230,
            height: 230,
            decoration: const BoxDecoration(color: Color(0xFFE6F0FD), shape: BoxShape.circle),
          ),
          Icon(esPrivacidad ? Icons.smartphone : Icons.assignment_outlined,
              size: 120, color: ColoresSalud.primario),
          Positioned(
            right: 36,
            bottom: 34,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: esPrivacidad ? ColoresSalud.primario : ColoresSalud.secundario,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Icon(esPrivacidad ? Icons.lock_outline : Icons.check,
                  color: Colors.white, size: 32),
            ),
          ),
        ],
      ),
    );
  }
}
