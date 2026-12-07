import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';

/// Cantidad de páginas de bienvenida. Los textos de la página `n` están en las
/// claves `onb.n.a` (inicio del título), `onb.n.b` (parte resaltada) y `onb.n.c`.
const int paginasBienvenida = 3;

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

  bool get _esUltima => _pagina == paginasBienvenida - 1;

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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Padding(padding: EdgeInsets.only(left: 8), child: BotonIdioma()),
                    TextButton(onPressed: widget.alTerminar, child: Text(context.t('onb.omitir'))),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controlador,
                    itemCount: paginasBienvenida,
                    onPageChanged: (i) => setState(() => _pagina = i),
                    itemBuilder: (_, i) => _Pagina(indice: i),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < paginasBienvenida; i++)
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
                        Text(context.t(_esUltima ? 'onb.comenzar' : 'onb.siguiente'),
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
  const _Pagina({required this.indice});

  /// Posición de la página, desde 0.
  final int indice;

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
                    TextSpan(text: context.t('onb.${indice + 1}.a')),
                    TextSpan(
                        text: context.t('onb.${indice + 1}.b'),
                        style: const TextStyle(color: ColoresSalud.primario)),
                  ]),
                  textAlign: TextAlign.center,
                  style: titulo,
                ),
                const SizedBox(height: 12),
                Text(context.t('onb.${indice + 1}.c'),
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
          textAlign: TextAlign.center,
          style: tema.textTheme.headlineMedium?.copyWith(
              fontSize: 30, fontWeight: FontWeight.w800, color: ColoresSalud.sobrePrimarioContenedor),
        ),
        Text(context.t('onb.marca'),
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
