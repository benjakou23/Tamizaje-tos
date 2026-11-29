import 'package:flutter/material.dart';

/// Paleta de salud: azul petróleo (confianza, calma), verde azulado (bienestar)
/// y ámbar (atención sin alarmar). Fondo claro y tarjetas blancas.
/// Los pares de color de texto/fondo cumplen contraste WCAG AA (4.5:1); lo
/// comprueba test/tema_salud_test.dart.
class ColoresSalud {
  const ColoresSalud._();

  static const Color primario = Color(0xFF0A5F7A);
  static const Color primarioContenedor = Color(0xFFD6EEF5);
  static const Color sobrePrimarioContenedor = Color(0xFF052F3D);

  static const Color secundario = Color(0xFF0F766E);

  static const Color fondo = Color(0xFFF3F8FA);
  static const Color tarjeta = Colors.white;
  static const Color texto = Color(0xFF10303F);
  static const Color textoSuave = Color(0xFF4A6572);
  static const Color borde = Color(0xFFD3E2E8);

  /// "Posible anomalía respiratoria": ámbar, llama la atención sin alarmar.
  static const Color alerta = Color(0xFFB45309);
  static const Color alertaContenedor = Color(0xFFFFF1DB);
  static const Color sobreAlertaContenedor = Color(0xFF5C2A00);

  /// "Sin patrón de alerta": verde azulado, tranquilo, sin sugerir que no hay nada.
  static const Color sinAlerta = Color(0xFF0F766E);
  static const Color sinAlertaContenedor = Color(0xFFDDF3EF);
  static const Color sobreSinAlertaContenedor = Color(0xFF06403B);

  static const Color error = Color(0xFFB3261E);
}

/// Radios y espacios comunes.
class MedidasSalud {
  const MedidasSalud._();

  static const double radioTarjeta = 20;
  static const double radioBoton = 16;
  static const double alturaBoton = 56;
  static const double margen = 20;
}

/// Tema claro de la app. Tipografía: la del sistema (Roboto en Android), con
/// pesos e interlineado ajustados para lectura cómoda de textos de salud.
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
    outline: const Color(0xFF7A929E),
    outlineVariant: ColoresSalud.borde,
    surfaceContainerLowest: ColoresSalud.tarjeta,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: esquema);

  final texto = base.textTheme
      .apply(bodyColor: ColoresSalud.texto, displayColor: ColoresSalud.texto)
      .copyWith(
        displayMedium: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, height: 1.1),
        headlineMedium: const TextStyle(
            fontSize: 26, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.2),
        titleLarge: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, height: 1.25),
        titleMedium: const TextStyle(
            fontSize: 17, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.1),
        titleSmall: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.3),
        bodyLarge: const TextStyle(fontSize: 16, height: 1.5),
        bodyMedium: const TextStyle(fontSize: 14.5, height: 1.45),
        bodySmall: const TextStyle(fontSize: 12.5, height: 1.4, color: ColoresSalud.textoSuave),
        labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.2),
      );

  final formaBoton = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(MedidasSalud.radioBoton));
  const tamanoBoton = Size.fromHeight(MedidasSalud.alturaBoton);

  return base.copyWith(
    scaffoldBackgroundColor: ColoresSalud.fondo,
    textTheme: texto,
    appBarTheme: AppBarTheme(
      backgroundColor: ColoresSalud.fondo,
      foregroundColor: ColoresSalud.texto,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: texto.titleLarge,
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
        side: const BorderSide(color: ColoresSalud.borde, width: 1.5),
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
      contentTextStyle: texto.bodyMedium?.copyWith(color: Colors.white),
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
  );
}
