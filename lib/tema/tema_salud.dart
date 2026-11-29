import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

/// Paleta: azul vivo, azul marino para el texto, verde azulado y ámbar, sobre
/// fondo azul muy claro y tarjetas blancas con borde fino.
/// Los pares de color de texto/fondo cumplen contraste WCAG AA (4.5:1); lo
/// comprueba test/tema_salud_test.dart.
class ColoresSalud {
  const ColoresSalud._();

  static const Color primario = Color(0xFF0B5CCB);
  static const Color primarioContenedor = Color(0xFFE6F0FD);
  static const Color sobrePrimarioContenedor = Color(0xFF0A2A66);

  static const Color secundario = Color(0xFF00796B);

  static const Color fondo = Color(0xFFF3F7FD);
  static const Color tarjeta = Colors.white;
  static const Color texto = Color(0xFF0F2A55);
  static const Color textoSuave = Color(0xFF4B5C7A);
  static const Color borde = Color(0xFFD3E0F2);

  /// "Posible anomalía respiratoria": ámbar, llama la atención sin alarmar.
  static const Color alerta = Color(0xFFB45309);
  static const Color alertaContenedor = Color(0xFFFFF4E0);
  static const Color sobreAlertaContenedor = Color(0xFF5C2A00);

  /// "Sin patrón de alerta": verde azulado, tranquilo, sin sugerir que no hay nada.
  static const Color sinAlerta = Color(0xFF00796B);
  static const Color sinAlertaContenedor = Color(0xFFE0F2EF);
  static const Color sobreSinAlertaContenedor = Color(0xFF04403A);

  static const Color error = Color(0xFFB3261E);
}

/// Radios y espacios comunes (esquinas discretas, estilo informe).
class MedidasSalud {
  const MedidasSalud._();

  static const double radioTarjeta = 10;
  static const double radioBoton = 8;

  /// Botones principales en forma de píldora, como en el diseño de bienvenida.
  static const double radioPildora = 28;
  static const double alturaBoton = 56;
  static const double margen = 16;
}

/// Tema claro de la app. Tipografía: la del sistema (Roboto en Android).
/// Todos los estilos de texto llevan color explícito (ver test).
ThemeData construirTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: ColoresSalud.primario,
    brightness: Brightness.light,
  ).copyWith(
    primary: ColoresSalud.primario,
    onPrimary: Colors.white,
    primaryContainer: ColoresSalud.primarioContenedor,
    onPrimaryContainer: ColoresSalud.sobrePrimarioContenedor,
    secondary: ColoresSalud.secundario,
    onSecondary: Colors.white,
    secondaryContainer: ColoresSalud.sinAlertaContenedor,
    onSecondaryContainer: ColoresSalud.sobreSinAlertaContenedor,
    tertiary: ColoresSalud.alerta,
    onTertiary: Colors.white,
    tertiaryContainer: ColoresSalud.alertaContenedor,
    onTertiaryContainer: ColoresSalud.sobreAlertaContenedor,
    error: ColoresSalud.error,
    onError: Colors.white,
    surface: ColoresSalud.fondo,
    onSurface: ColoresSalud.texto,
    onSurfaceVariant: ColoresSalud.textoSuave,
    outline: const Color(0xFF7A8794),
    outlineVariant: ColoresSalud.borde,
    surfaceContainerLowest: ColoresSalud.tarjeta,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: esquema);
  // Estilos ya coloreados; se ajustan con copyWith para no perder el color.
  final t = base.textTheme.apply(bodyColor: ColoresSalud.texto, displayColor: ColoresSalud.texto);

  final texto = t.copyWith(
    displayMedium: t.displayMedium!.copyWith(fontSize: 44, fontWeight: FontWeight.w700, height: 1.1),
    headlineMedium: t.headlineMedium!
        .copyWith(fontSize: 24, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.1),
    titleLarge: t.titleLarge!.copyWith(fontSize: 20, fontWeight: FontWeight.w600, height: 1.25),
    titleMedium: t.titleMedium!
        .copyWith(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.1),
    titleSmall: t.titleSmall!.copyWith(fontSize: 15, fontWeight: FontWeight.w600, height: 1.3),
    bodyLarge: t.bodyLarge!.copyWith(fontSize: 16, height: 1.5),
    bodyMedium: t.bodyMedium!.copyWith(fontSize: 14.5, height: 1.45),
    bodySmall: t.bodySmall!
        .copyWith(fontSize: 12.5, height: 1.4, color: ColoresSalud.textoSuave),
    labelLarge: t.labelLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.2),
  );

  final formaBoton =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(MedidasSalud.radioPildora));
  const tamanoBoton = Size.fromHeight(MedidasSalud.alturaBoton);

  return base.copyWith(
    scaffoldBackgroundColor: ColoresSalud.fondo,
    textTheme: texto,
    // Barra superior azul institucional, como en una aplicación clínica.
    appBarTheme: AppBarTheme(
      backgroundColor: ColoresSalud.primario,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: texto.titleLarge!.copyWith(color: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: ColoresSalud.tarjeta,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MedidasSalud.radioTarjeta),
        side: const BorderSide(color: ColoresSalud.borde),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: tamanoBoton,
        shape: formaBoton,
        textStyle: texto.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: tamanoBoton,
        shape: formaBoton,
        foregroundColor: ColoresSalud.primario,
        side: const BorderSide(color: ColoresSalud.primario, width: 1.2),
        backgroundColor: ColoresSalud.tarjeta,
        textStyle: texto.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ColoresSalud.primario,
        minimumSize: const Size(48, 48),
        shape: formaBoton,
        textStyle: texto.labelLarge,
      ),
    ),
    dividerTheme: const DividerThemeData(color: ColoresSalud.borde, space: 1, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ColoresSalud.texto,
      contentTextStyle: texto.bodyMedium!.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MedidasSalud.radioBoton)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: ColoresSalud.primario,
      linearTrackColor: ColoresSalud.primarioContenedor,
      circularTrackColor: ColoresSalud.primarioContenedor,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: ColoresSalud.tarjeta,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MedidasSalud.radioTarjeta)),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: ColoresSalud.primario,
      textColor: ColoresSalud.texto,
    ),
  );
}
