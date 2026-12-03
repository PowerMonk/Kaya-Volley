import 'package:flutter/material.dart';

abstract final class KayaColors {
  static const canvas = Color(0xFFFFF8FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceTint = Color(0xFFFFEEF2);
  static const ink = Color(0xFF17183F);
  static const muted = Color(0xFF77768B);
  static const line = Color(0xFFEADFE7);
  static const blue = Color(0xFF4D61E8);
  static const blueSoft = Color(0xFFE9ECFF);
  static const courtWoodLight = Color(0xFFD9A66C);
  static const courtWood = Color(0xFFC58A51);
  static const courtWoodDark = Color(0xFFB9783E);
  static const courtLine = Color(0xFFFFF8EC);
  static const orange = Color(0xFFF1744E);
  static const olive = Color(0xFF788E35);
  static const green = Color(0xFF25856E);
  static const red = Color(0xFFC65354);
  static const redSoft = Color(0xFFFFE6E3);
}

abstract final class KayaSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

class KayaTheme {
  const KayaTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: KayaColors.blue,
      brightness: Brightness.light,
      surface: KayaColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme.copyWith(
        primary: KayaColors.blue,
        onPrimary: Colors.white,
        secondary: KayaColors.orange,
        onSurface: KayaColors.ink,
        error: KayaColors.red,
      ),
      scaffoldBackgroundColor: KayaColors.canvas,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          color: KayaColors.ink,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleMedium: TextStyle(
          color: KayaColors.ink,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(color: KayaColors.ink),
        bodySmall: TextStyle(color: KayaColors.muted),
        labelLarge: TextStyle(
          color: KayaColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );
  }
}
