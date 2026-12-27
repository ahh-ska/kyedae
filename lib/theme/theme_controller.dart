import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemePreset {
  final String name;
  final Color seed, light, middle;
  const ThemePreset(this.name, this.light, this.middle, this.seed);
}

class ThemeController extends ChangeNotifier {
  static const _kModeKey = 'theme_mode';
  static const _kSeedKey = 'theme_seed';
  static const _kVariantKey = 'theme_variant';

  /// Name, tertiary container, secondary, primary (also the seed).
  static const List<ThemePreset> presets = [
    ThemePreset('Hibiscus', Color(0xFFFFD9E2), Color(0xFFF4B6C9),
        Color(0xFFB3265A)),
    ThemePreset('Pistachio', Color(0xFFE3EBC7), Color(0xFFC3D49E),
        Color(0xFF5A7236)),
    ThemePreset('Frost', Color(0xFFD9ECFA), Color(0xFFB2D2EA),
        Color(0xFF3B6B8C)),
    ThemePreset('Canyon', Color(0xFFF9DCCF), Color(0xFFE8B8A4),
        Color(0xFFA3482B)),
    ThemePreset('Olive', Color(0xFFDCE5D6), Color(0xFFBAC8B2),
        Color(0xFF576750)),
    ThemePreset('Fog', Color(0xFFE3E7ED), Color(0xFFC4CBD4),
        Color(0xFF5A626D)),
    ThemePreset('Obsidian', Color(0xFFD9DDE4), Color(0xFFA9AEB8),
        Color(0xFF3B3E44)),
    ThemePreset('Bay', Color(0xFFD4E8FB), Color(0xFFA9CEF0),
        Color(0xFF2B6496)),
    ThemePreset('Iris', Color(0xFFEADDFF), Color(0xFFCCC2DC),
        Color(0xFF6750A4)),
    ThemePreset('Lemongrass', Color(0xFFECF0BF), Color(0xFFD0D88C),
        Color(0xFF6E7823)),
    ThemePreset('Porcelain', Color(0xFFF3E6D8), Color(0xFFDECBB7),
        Color(0xFF7D6954)),
    ThemePreset('Kyedae', Color(0xFFF7DCE4), Color(0xFFE6B8C6),
        Color(0xFF9B3B5A)),
  ];

  ThemeMode _themeMode = ThemeMode.dark;
  Color _seedColor = const Color(0xFF9B3B5A); // Default: Kyedae
  DynamicSchemeVariant _schemeVariant = DynamicSchemeVariant.tonalSpot;

  ThemeMode get themeMode => _themeMode;
  Color get seedColor => _seedColor;
  DynamicSchemeVariant get schemeVariant => _schemeVariant;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final modeIndex = prefs.getInt(_kModeKey);
    if (modeIndex != null && modeIndex >= 0 && modeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[modeIndex];
    }

    final seedValue = prefs.getInt(_kSeedKey);
    // 0xFFB56E82 was the old default; it is now the Kyedae preset.
    if (seedValue != null && seedValue != 0xFFB56E82) {
      _seedColor = Color(seedValue);
    }

    final variantIndex = prefs.getInt(_kVariantKey);
    if (variantIndex != null &&
        variantIndex >= 0 &&
        variantIndex < DynamicSchemeVariant.values.length) {
      final saved = DynamicSchemeVariant.values[variantIndex];
      // Monochrome is no longer offered.
      if (saved != DynamicSchemeVariant.monochrome) _schemeVariant = saved;
    }

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kModeKey, mode.index);
  }

  Future<void> setSeedColor(Color color) async {
    if (_seedColor == color) return;
    _seedColor = color;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSeedKey, color.toARGB32());
  }

  Future<void> setSchemeVariant(DynamicSchemeVariant variant) async {
    if (_schemeVariant == variant) return;
    _schemeVariant = variant;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kVariantKey, variant.index);
  }
}