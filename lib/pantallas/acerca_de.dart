import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../idioma/idioma.dart';
import '../servicios/acceso_herramientas.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';
import 'textos.dart';

class AcercaDe extends StatefulWidget {
  /// [alAbrirHerramientas]: se llama tras [toquesNecesarios] toques seguidos
  /// sobre la versión. Si es null, el acceso no existe.
  const AcercaDe({super.key, this.alAbrirHerramientas});

  final VoidCallback? alAbrirHerramientas;

  @override
  State<AcercaDe> createState() => _AcercaDeState();
}

class _AcercaDeState extends State<AcercaDe> {
  final ContadorToques _toques = ContadorToques();

  void _tocarVersion() {
    if (_toques.registrar(DateTime.now())) widget.alAbrirHerramientas?.call();
  }

  /// Prefijo de claves e icono: `clave.t` es el título y `clave.b` el cuerpo.
  static const List<(String, IconData)> _secciones = [
    ('acerca.s1', Icons.flag_outlined),
    ('acerca.s2', Icons.memory),
    ('acerca.s3', Icons.fact_check_outlined),
    ('acerca.s4', Icons.audiotrack_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('acerca.titulo')),
        actions: const [BotonIdioma(sobreBarra: true), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MedidasSalud.margen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (clave, icono) in _secciones) ...[
                TarjetaSeccion(
                  titulo: context.t('$clave.t'),
                  icono: icono,
                  child: SelectableText(context.t('$clave.b'), style: tema.textTheme.bodyLarge),
                ),
                const SizedBox(height: 12),
              ],
              BannerInformativo(texto: context.t('aviso')),
              if (!traduccionQuechuaRevisada) ...[
                const SizedBox(height: 12),
                BannerInformativo(
                    texto: context.t('acerca.traduccion'), icono: Icons.translate),
              ],
              const SizedBox(height: 24),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _tocarVersion,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(context.t('acerca.version', {'v': versionApp}),
                      textAlign: TextAlign.center, style: tema.textTheme.bodySmall),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
