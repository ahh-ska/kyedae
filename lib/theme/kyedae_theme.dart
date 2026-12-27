import 'package:material_ui/material_ui.dart';
import 'theme_controller.dart';

class KyedaeTheme {
  static const display = 'PlusJakartaSans';
  static const mono = 'SourceCodePro';
  static const signature = Color(0xFF9B3B5A);

  static ThemeData build({
    required Color seedColor,
    required Brightness brightness,
    required DynamicSchemeVariant variant,
  }) {
    final dark = brightness == Brightness.dark;
    final preset =
        ThemeController.presets.where((p) => p.seed == seedColor).firstOrNull;
    final soft = variant == DynamicSchemeVariant.tonalSpot;
    // Grey presets would turn colourful under the default style.
    final grey = preset?.name == 'Fog' || preset?.name == 'Obsidian';
    var c = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      dynamicSchemeVariant:
          soft && grey ? DynamicSchemeVariant.neutral : variant,
    );
    // The default preset uses the exact colours from the mockups.
    if (soft && seedColor == signature) {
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
    // Light mode: white cards on a tinted page, with pale tonal fills.
    if (!dark) {
      Color pale(int color, double amount) =>
          Color.alphaBlend(Color(color).withValues(alpha: amount), Colors.white);
      if (soft && seedColor == signature) {
        final rose = pale(0xFFFC7B89, .25);
        c = c.copyWith(
          primaryContainer: rose,
          secondaryContainer: rose,
          onSecondaryContainer: const Color(0xFF721126),
          tertiaryContainer: pale(0xFF36B974, .22),
        );
      } else if (soft && preset != null) {
        final ink = Color.lerp(preset.seed, Colors.black, .5)!;
        c = c.copyWith(
          primary: preset.seed,
          onPrimary: Colors.white,
          primaryContainer: preset.light,
          onPrimaryContainer: ink,
          secondaryContainer: preset.middle,
          onSecondaryContainer: ink,
          tertiaryContainer: preset.light,
          onTertiaryContainer: ink,
        );
      }
      // Headers and the quiz card are white here, not inverted.
      c = c.copyWith(
        surfaceContainerLowest: Colors.white,
        inverseSurface: Colors.white,
        onInverseSurface: c.onSurface,
        inversePrimary: c.primary,
      );
    }

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: c,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor:
          dark ? c.surfaceContainer : c.surfaceContainerLow,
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
