import 'package:material_ui/material_ui.dart';

class KyedaeTheme {
  static const display = 'PlusJakartaSans';
  static const mono = 'SourceCodePro';
  static const rose = Color(0xFFB56E82);

  static ThemeData build({
    required Color seedColor,
    required Brightness brightness,
    required DynamicSchemeVariant variant,
  }) {
    final dark = brightness == Brightness.dark;
    var c = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      dynamicSchemeVariant: variant,
    );
    // The default preset uses the exact colours from the mockups.
    if (seedColor == rose) {
      Color m(int light, int night) => Color(dark ? night : light);
      c = c.copyWith(
        primary: m(0xFFA43848, 0xFFFFB2B8),
        onPrimary: m(0xFFFFFFFF, 0xFF65051D),
        primaryContainer: const Color(0xFFFC7B89),
        onPrimaryContainer: const Color(0xFF721126),
        secondaryContainer: m(0xFFFEB7BB, 0xFF6D3A3F),
        onSecondaryContainer: m(0xFF7A454A, 0xFFECA6AB),
        tertiary: m(0xFF006D3E, 0xFF60DE95),
        surfaceBright: m(0xFFFBF8FC, 0xFF39393C),
        tertiaryContainer: const Color(0xFF36B974),
        onTertiaryContainer: const Color(0xFF004324),
        surface: m(0xFFFBF8FC, 0xFF131316),
        onSurface: m(0xFF1B1B1E, 0xFFE4E1E6),
        onSurfaceVariant: m(0xFF47464A, 0xFFC8C6C9),
        surfaceContainerLow: m(0xFFF6F2F7, 0xFF1B1B1E),
        surfaceContainer: m(0xFFF0EDF1, 0xFF1F1F22),
        surfaceContainerHigh: m(0xFFEAE7EB, 0xFF2A2A2D),
        surfaceContainerHighest: m(0xFFE4E1E6, 0xFF353438),
        inverseSurface: m(0xFF303033, 0xFFE4E1E6),
        onInverseSurface: m(0xFFF3F0F4, 0xFF303033),
        inversePrimary: m(0xFFFFB2B8, 0xFFA43848),
      );
    }

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: c,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: dark ? c.surfaceContainer : c.surface,
    );
    TextStyle? head(TextStyle? s) =>
        s?.copyWith(fontFamily: display, fontWeight: FontWeight.w700);
    final t = base.textTheme;

    return base.copyWith(
      textTheme: t.copyWith(
        displayLarge: head(t.displayLarge),
        displayMedium: head(t.displayMedium),
        displaySmall: head(t.displaySmall),
        headlineLarge: head(t.headlineLarge),
        headlineMedium: head(t.headlineMedium),
        headlineSmall: head(t.headlineSmall),
        titleLarge: head(t.titleLarge),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 56),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 56),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}
