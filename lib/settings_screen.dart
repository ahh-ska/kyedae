import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';
import 'backup.dart';
import 'device.dart';
import 'languages.dart';
import 'nav_bar.dart';
import 'pack_manager.dart';
import 'packs_screen.dart';
import 'progress_screen.dart';
import 'quiz_screen.dart';
import 'theme/kyedae_theme.dart';
import 'theme/shapes.dart';
import 'theme/theme_controller.dart';
import 'word_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final AppDatabase db;
  final ThemeController theme;
  const SettingsScreen({super.key, required this.db, required this.theme});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<String> _langs = [];
  String? _lang;
  int? _bytes;
  DateTime? _savedAt;
  bool _targetFirst = false;
  bool _palette = false;
  bool _feedback = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load([String? pick]) async {
    final prefs = await SharedPreferences.getInstance();
    final langs = [for (final p in await widget.db.getInstalledPacks()) p.code]
      ..sort((a, b) => Languages.name(a).compareTo(Languages.name(b)));
    var lang = pick ?? _lang ?? prefs.getString('active_lang');
    if (!langs.contains(lang)) lang = langs.firstOrNull;
    final bytes = lang == null
        ? null
        : await PackManager(widget.db).installedBytes(lang);
    final savedAt = lang == null ? null : await Backup.savedAt(lang);
    final feedback = await Device.feedbackEnabled();
    if (!mounted) return;
    setState(() {
      _feedback = feedback;
      _langs = langs;
      _lang = lang;
      _bytes = bytes;
      _savedAt = savedAt;
      _targetFirst = prefs.getBool(QuizScreen.targetFirstKey) ?? false;
    });
  }

  void _say(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _backup(String code) async {
    try {
      final file = await Backup.export(widget.db, code);
      if (file == null) return;
      await _load();
      if (mounted) _say('Saved $file to your device');
    } catch (e) {
      if (mounted) _say('Backup failed: $e');
    }
  }

  Future<void> _restore(String code) async {
    final name = Languages.name(code);
    try {
      final text = await Device.pickFile();
      if (text == null || !mounted) return;
      final snapshot = Backup.parse(text);
      if (snapshot.code != code) {
        _say('That backup is for ${Languages.name(snapshot.code)}. '
            'Choose that language above first.');
        return;
      }
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Restore $name?'),
          content: Text('Your current $name progress will be replaced by '
              '${snapshot.cards.length} words from the file.'),
          actions: [
            TextButton(
                onPressed: buzz(() => Navigator.of(context).pop(false)),
                child: const Text('Cancel')),
            TextButton(
                onPressed: buzz(() => Navigator.of(context).pop(true)),
                child: const Text('Restore')),
          ],
        ),
      );
      if (ok != true) return;
      await Backup.restore(widget.db, snapshot);
      if (mounted) _say('Restored ${snapshot.cards.length} words');
    } on FormatException catch (e) {
      if (mounted) _say(e.message);
    } catch (e) {
      if (mounted) _say('Restore failed: $e');
    }
  }

  Future<void> _toggleFeedback(bool value) async {
    setState(() => _feedback = value);
    await Device.setFeedback(value);
    if (value) await HapticFeedback.mediumImpact();
  }

  Future<void> _swap() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(QuizScreen.targetFirstKey, !_targetFirst);
    if (mounted) setState(() => _targetFirst = !_targetFirst);
  }

  Future<void> _share() async {
    try {
      await Device.share(
          'I am learning the 850 Basic English words with Kyedae.');
    } catch (e) {
      if (mounted) _say('Could not share: $e');
    }
  }

  Future<void> _packs() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PacksScreen(db: widget.db)));
    await _load();
  }

  void _nav(int i) {
    if (i == 0) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) =>
              ProgressScreen(db: widget.db, theme: widget.theme)));
    }
  }

  void _howItWorks() {
    const steps = [
      (
        '850 Core Words',
        'Each pack covers Ogden’s 850 Basic English words across 5 categories. '
            'You learn the words needed for everyday conversation first.'
      ),
      (
        '10-Word Lessons',
        'Learn in quick batches with translations, pronunciation, and native '
            'audio.'
      ),
      (
        'Flashcard Recall',
        'Flip cards to test yourself and mark what you know. Swap '
            'English/target direction anytime in Settings.'
      ),
      (
        'Track Progress',
        'Your streak, daily reviews, and category mastery update '
            'automatically in the Progress tab.'
      ),
      (
        'Offline & Private',
        'No account, no internet needed. Everything stays on your device.'
      ),
      (
        'Backup & Restore',
        'In Settings, Offline Data & Backup, pick a language to export your '
            'progress as a local file, or import one to pick up where you '
            'left off.'
      ),
    ];
    showDialog<void>(
      context: context,
      builder: (context) {
        final c = Theme.of(context).colorScheme;
        return AlertDialog(
          shape: const RoundedRectangleBorder(borderRadius: Shapes.leaf),
          scrollable: true,
          title: const Text('How Kyedae Works'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final (i, (title, body)) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('0${i + 1}', style: mono(c.primary)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(TextSpan(children: [
                          TextSpan(
                              text: '$title: ',
                              style: TextStyle(
                                  color: c.onSurface,
                                  fontWeight: FontWeight.w600)),
                          TextSpan(text: body),
                        ])),
                      ),
                    ]),
              ),
          ]),
          actions: [
            FilledButton(
                onPressed: buzz(() => Navigator.of(context).pop()),
                child: const Text('Got it')),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final lang = _lang;
    final name = lang == null ? null : Languages.name(lang);
    final saved = _savedAt;

    return Scaffold(
      body: Stack(children: [
        SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(children: [
                Expanded(
                  child: Text('Settings',
                      style: TextStyle(
                          fontFamily: KyedaeTheme.display,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: c.onSurface)),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40)),
                  onPressed: buzz(_howItWorks),
                  icon: const Icon(Symbols.info, fill: 1, size: 16),
                  label: const Text('How it works'),
                ),
              ]),
            ),
            Expanded(
              child: ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 112 + bottom),
                  children: [
                    _label('Offline Data & Backup',
                        trailing: lang == null ? null : _languageMenu()),
                    _card([
                      _row(
                        name == null ? 'Get a language pack' : 'Manage $name Pack',
                        subtitle: name == null || _bytes == null
                            ? null
                            : '${(_bytes! / 1000000).toStringAsFixed(1)} MB · DOWNLOADED',
                        code: true,
                        trailing: _icon(Symbols.chevron_right),
                        onTap: _packs,
                      ),
                      if (lang != null) ...[
                        _row(
                          'Backup Review History',
                          subtitle: saved == null
                              ? 'Save $name progress to Downloads'
                              : 'Last saved ${saved.day}/${saved.month}/${saved.year}',
                          trailing: Icon(Symbols.save,
                              size: 18, color: c.primary),
                          onTap: () => _backup(lang),
                        ),
                        _row(
                          'Import Local Backup',
                          subtitle: 'Restore $name progress from a file',
                          trailing: _icon(Symbols.upload_file),
                          onTap: () => _restore(lang),
                        ),
                      ],
                    ]),
                    _label('Study Preferences'),
                    _card([
                      _row(
                        'Flashcard Direction',
                        subtitle: _targetFirst
                            ? 'Target → English'
                            : 'English → Target',
                        code: true,
                        accent: true,
                        trailing: FilledButton(
                          style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(18),
                                      topRight: Radius.circular(18),
                                      bottomRight: Radius.circular(18),
                                      bottomLeft: Radius.circular(6)))),
                          onPressed: buzz(_swap),
                          child: const Text('Swap'),
                        ),
                      ),
                      _row(
                        'Haptics & Tap Sounds',
                        subtitle: 'Vibration and click when you tap',
                        trailing: Switch(
                            value: _feedback, onChanged: _toggleFeedback),
                        onTap: () => _toggleFeedback(!_feedback),
                      ),
                    ]),
                    ListenableBuilder(
                      listenable: widget.theme,
                      builder: (context, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _label('Theme Mode'),
                            _card([_modes()]),
                            _label('Theme Color Palette'),
                            _card([_seeds()]),
                          ]),
                    ),
                    _label('About Kyedae'),
                    _card([
                      _row('Rate Kyedae',
                          subtitle: 'Available once the app is published',
                          trailing: _icon(Symbols.star)),
                      _row('Share Kyedae',
                          trailing: _icon(Symbols.share), onTap: _share),
                      _row('App Version',
                          trailing: Text('v1.0.0 (Ogden 850)',
                              style: mono(c.onSurfaceVariant))),
                    ]),
                  ]),
            ),
          ]),
        ),
        Positioned(
            left: 0,
            right: 0,
            bottom: 20 + bottom,
            child: Center(child: NavPill(index: 2, onTap: _nav))),
      ]),
    );
  }

  Widget _icon(IconData icon) => Icon(icon,
      size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant);

  Widget _label(String label, {Widget? trailing}) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Row(children: [
          Expanded(
              child: Text(label.toUpperCase(),
                  style: mono(
                      Theme.of(context).colorScheme.onSurfaceVariant))),
          ?trailing,
        ]),
      );

  Widget _card(List<Widget> rows) {
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: cardFill(context, c.surfaceContainerHigh),
        shape: cardShape(context, Shapes.leaf),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              Divider(
                  height: 1, color: c.outlineVariant.withValues(alpha: .25)),
            row,
          ],
        ]),
      ),
    );
  }

  Widget _row(String title,
      {String? subtitle,
      bool code = false,
      bool accent = false,
      Widget? trailing,
      VoidCallback? onTap}) {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final muted = accent ? c.primary : c.onSurfaceVariant;
    return InkWell(
      onTap: buzz(onTap),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: text.bodyLarge),
              if (subtitle != null)
                Text(subtitle,
                    style: code
                        ? mono(muted)
                        : text.bodySmall?.copyWith(color: muted)),
            ]),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing],
        ]),
      ),
    );
  }

  Widget _languageMenu() {
    final c = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: 'Offline data language',
      initialValue: _lang,
      onSelected: _load,
      itemBuilder: (_) => [
        for (final l in _langs)
          PopupMenuItem(value: l, child: Text(Languages.name(l)))
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
        decoration: ShapeDecoration(
            shape: StadiumBorder(
                side: BorderSide(
                    color: c.outlineVariant.withValues(alpha: .6)))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(Languages.name(_lang!), style: mono(c.onSurface)),
          const SizedBox(width: 4),
          Icon(Symbols.expand_more, size: 16, color: c.onSurfaceVariant),
        ]),
      ),
    );
  }

  Widget _modes() {
    final c = Theme.of(context).colorScheme;
    const modes = [
      (ThemeMode.system, 'System', Symbols.brightness_auto),
      (ThemeMode.light, 'Light', Symbols.light_mode),
      (ThemeMode.dark, 'Dark', Symbols.dark_mode),
    ];
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
            shape: StadiumBorder(
                side: BorderSide(
                    color: c.outlineVariant.withValues(alpha: .6)))),
        child: Row(children: [
          for (final (mode, label, icon) in modes)
            Expanded(
              child: Semantics(
                selected: widget.theme.themeMode == mode,
                child: InkWell(
                  onTap: buzz(() => widget.theme.setThemeMode(mode)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 40,
                    color: widget.theme.themeMode == mode
                        ? c.secondaryContainer
                        : c.secondaryContainer.withValues(alpha: 0),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                              widget.theme.themeMode == mode
                                  ? Symbols.check
                                  : icon,
                              size: 16),
                          const SizedBox(width: 6),
                          Text(label,
                              style: Theme.of(context).textTheme.labelMedium),
                        ]),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _seeds() {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final seed = widget.theme.seedColor;
    final current =
        ThemeController.presets.where((p) => p.seed == seed).firstOrNull;
    const styles = {
      DynamicSchemeVariant.tonalSpot: 'Soft',
      DynamicSchemeVariant.vibrant: 'Vibrant',
      DynamicSchemeVariant.expressive: 'Expressive',
      DynamicSchemeVariant.fidelity: 'True colour',
    };

    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: buzz(() => setState(() => _palette = !_palette)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(children: [
              _Swatch(current?.light ?? seed, current?.middle ?? seed, seed,
                  size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Select Seed Color', style: text.bodyLarge),
                      Text(current?.name ?? 'Custom', style: mono(c.primary)),
                    ]),
              ),
              AnimatedRotation(
                turns: _palette ? .5 : 0,
                duration: const Duration(milliseconds: 240),
                child: _icon(Symbols.expand_more),
              ),
            ]),
          ),
        ),
        if (_palette)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(
                            'PIXEL 11 PALETTES',
                            style: mono(c.onSurfaceVariant))),
                    TextButton.icon(
                      onPressed: buzz(_custom),
                      icon: const Icon(Symbols.colorize, size: 16),
                      label: const Text('Custom'),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  for (var i = 0; i < ThemeController.presets.length; i += 4)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(children: [
                        for (final p
                            in ThemeController.presets.skip(i).take(4))
                          Expanded(child: _preset(p)),
                      ]),
                    ),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final s in styles.entries)
                      ChoiceChip(
                        label: Text(s.value),
                        selected: widget.theme.schemeVariant == s.key,
                        onSelected: (_) =>
                            widget.theme.setSchemeVariant(s.key),
                      ),
                  ]),
                ]),
          ),
      ]),
    );
  }

  Widget _preset(ThemePreset p) {
    final c = Theme.of(context).colorScheme;
    final selected = widget.theme.seedColor == p.seed;
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: buzz(() => widget.theme.setSeedColor(p.seed)),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    width: 2,
                    color: selected
                        ? c.primary
                        : c.primary.withValues(alpha: 0))),
            child: Stack(alignment: Alignment.center, children: [
              _Swatch(p.light, p.middle, p.seed, size: 40),
              if (selected)
                CircleAvatar(
                  radius: 10,
                  backgroundColor: c.primary,
                  child: Icon(Symbols.check, size: 14, color: c.onPrimary),
                ),
            ]),
          ),
          const SizedBox(height: 6),
          Text(p.name,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? c.primary : c.onSurfaceVariant)),
        ]),
      ),
    );
  }

  Future<void> _custom() async {
    var hsv = HSVColor.fromColor(widget.theme.seedColor);
    final picked = await showDialog<Color>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          scrollable: true,
          title: const Text('Custom colour'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(radius: 32, backgroundColor: hsv.toColor()),
            const SizedBox(height: 16),
            const Text('Hue'),
            Slider(
                max: 360,
                value: hsv.hue,
                onChanged: (v) => update(() => hsv = hsv.withHue(v))),
            const Text('Saturation'),
            Slider(
                value: hsv.saturation,
                onChanged: (v) => update(() => hsv = hsv.withSaturation(v))),
            const Text('Brightness'),
            Slider(
                value: hsv.value,
                onChanged: (v) => update(() => hsv = hsv.withValue(v))),
          ]),
          actions: [
            TextButton(
                onPressed: buzz(() => Navigator.of(context).pop()),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: buzz(() => Navigator.of(context).pop(hsv.toColor())),
                child: const Text('Use')),
          ],
        ),
      ),
    );
    if (picked != null) await widget.theme.setSeedColor(picked);
  }
}

/// Three-tone circle: two quarters below, one half above.
class _Swatch extends StatelessWidget {
  final Color light, middle, seed;
  final double size;
  const _Swatch(this.light, this.middle, this.seed, {required this.size});

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size), painter: _SwatchPainter(light, middle, seed));
}

class _SwatchPainter extends CustomPainter {
  final Color light, middle, seed;
  _SwatchPainter(this.light, this.middle, this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    void slice(double start, double sweep, Color color) =>
        canvas.drawArc(rect, start, sweep, true, Paint()..color = color);
    slice(0, math.pi / 2, light);
    slice(math.pi / 2, math.pi / 2, middle);
    slice(math.pi, math.pi, seed);
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.light != light || old.middle != middle || old.seed != seed;
}
