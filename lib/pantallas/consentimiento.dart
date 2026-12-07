import 'package:flutter/material.dart';

import '../idioma/ambito.dart';
import '../servicios/almacenamiento.dart';
import '../tema/componentes.dart';
import '../tema/tema_salud.dart';

class Consentimiento extends StatefulWidget {
  const Consentimiento({super.key, required this.almacenamiento});

  final Almacenamiento almacenamiento;

  @override
  State<Consentimiento> createState() => _ConsentimientoState();
}

class _Seccion {
  const _Seccion(this.clave, this.icono);

  /// Prefijo de las claves: `clave.t` (título) y `clave.b` (cuerpo).
  final String clave;
  final IconData icono;
}

class _ConsentimientoState extends State<Consentimiento> {
  bool _mayorDeEdad = false;

  static const List<_Seccion> _secciones = [
    _Seccion('cons.s1', Icons.science_outlined),
    _Seccion('cons.s2', Icons.mic_none),
    _Seccion('cons.s3', Icons.block),
    _Seccion('cons.s4', Icons.lock_outline),
    _Seccion('cons.s5', Icons.volunteer_activism_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('cons.titulo')),
        actions: const [BotonIdioma(sobreBarra: true), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(MedidasSalud.margen),
                itemCount: _secciones.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final s = _secciones[i];
                  return TarjetaSeccion(
                    titulo: context.t('${s.clave}.t'),
                    icono: s.icono,
                    child: Text(context.t('${s.clave}.b'), style: tema.textTheme.bodyLarge),
                  );
                },
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: ColoresSalud.tarjeta,
                border: Border(top: BorderSide(color: ColoresSalud.borde)),
              ),
              padding: const EdgeInsets.fromLTRB(MedidasSalud.margen, 8, MedidasSalud.margen, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    value: _mayorDeEdad,
                    onChanged: (v) => setState(() => _mayorDeEdad = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.t('cons.check')),
                  ),
                  const SizedBox(height: 4),
                  FilledButton(
                    onPressed: _mayorDeEdad
                        ? () async {
                            final nav = Navigator.of(context);
                            await widget.almacenamiento.guardarConsentimiento();
                            nav.pop(true);
                          }
                        : null,
                    child: Text(context.t('cons.acepto')),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(context.t('cons.noacepto')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
