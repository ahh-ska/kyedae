import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';
import 'audio_service.dart';
import 'device.dart';
import 'expressive.dart';
import 'languages.dart';
import 'settings_screen.dart';
import 'nav_bar.dart';
import 'progress_screen.dart';
import 'streak.dart';
import 'theme/theme_controller.dart';
import 'browse_screen.dart';
import 'pack_manager.dart';
import 'packs_screen.dart';
import 'theme/kyedae_theme.dart';
import 'theme/shapes.dart';
import 'word_widgets.dart';

typedef _Deck = ({String code, int learned});

const _scripts = {
  'ja': 'KANA & KANJI',
  'ko': 'HANGUL SCRIPT',
  'ru': 'CYRILLIC SCRIPT',
  'zh': 'HANZI & PINYIN',
};

class HomeScreen extends StatefulWidget {
  final AppDatabase db;
  final AudioService audioService;
  final ThemeController theme;
  const HomeScreen({
    super.key,
    required this.db,
    required this.audioService,
    required this.theme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<_Deck>? _decks;
  String? _active;
  Object? _error;
  int _streak = 0;
  int _updates = 0;
  Map<String, PackInfo>? _manifest;
  late final PackManager _packManager = PackManager(widget.db);
  bool _covered = false;

  /// Reload when another screen closes, however the person got back here.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (!current) {
      _covered = true;
    } else if (_covered) {
      _covered = false;
      _load();
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
    _checkForUpdates();
    Languages.refresh().then((_) {
      if (mounted) setState(() {});
    });
  }

  /// Once per launch. Offline, the app simply carries on.
  Future<void> _checkForUpdates() async {
    try {
      _manifest = await _packManager.fetchManifest();
      final count = await _packManager.updateCount(_manifest!);
      if (mounted) setState(() => _updates = count);
    } catch (e) {
      debugPrint('Update check failed: $e');
    }
  }

  Future<void> _load() async {
    try {
      final db = widget.db;
      final packs = await db.getInstalledPacks();
      final decks = <_Deck>[];
      for (final p in packs) {
        final rows = await (db.select(db.cardProgress)
              ..where((t) => t.langCode.equals(p.code)))
            .get();
        decks.add((code: p.code, learned: rows.where((r) => r.reps > 0).length));
      }
      decks.sort(
          (a, b) => Languages.name(a.code).compareTo(Languages.name(b.code)));
      final prefs = await SharedPreferences.getInstance();
      var active = prefs.getString('active_lang');
      if (!decks.any((d) => d.code == active)) {
        active = decks.isEmpty ? null : decks.first.code;
      }
      await Streak.keepOnly({
        for (final r in await db.select(db.cardProgress).get()) r.vocabUid
      });
      final streak = await Streak.current();
      final updates = _manifest == null
          ? 0
          : await _packManager.updateCount(_manifest!);
      if (!mounted) return;
      setState(() {
        _streak = streak;
        _updates = updates;
        _decks = decks;
        _active = active;
        _error = null;
      });
    } catch (e, st) {
      debugPrint('Home load failed: $e\n$st');
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await _load();
  }

  Future<void> _select(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_lang', code);
    if (!mounted) return;
    await _push(BrowseScreen(
        db: widget.db, audio: widget.audioService, code: code));
  }

  @override
  Widget build(BuildContext context) {
    final decks = _decks;
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Could not load your decks.\n$_error'),
            const SizedBox(height: 16),
            FilledButton(onPressed: buzz(_load), child: const Text('Try again')),
          ]),
        ),
      );
    }
    if (decks == null) return const Loader();

    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final active = _active;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Stack(children: [
        SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(children: [
                Expanded(
                    child: Text('Kyedae',
                        style: _display(28, c.onSurface, FontWeight.w800))),
                IconButton(
                  tooltip: 'Language packs',
                  style: IconButton.styleFrom(
                      backgroundColor: c.primary,
                      foregroundColor: c.onPrimary,
                      fixedSize: const Size(40, 40),
                      shape: Shapes.burst),
                  onPressed: buzz(() => _push(PacksScreen(db: widget.db))),
                  icon: const Icon(Symbols.add, size: 20),
                ),
              ]),
            ),
            Divider(height: 1, color: c.onSurfaceVariant.withValues(alpha: .15)),
            Expanded(
              child: ListView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 112 + bottom),
                  children: [
                    _activeCard(context, active),
                    if (_updates > 0) _updateBanner(context),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(children: [
                        Expanded(
                            child: Text('Offline Decks',
                                style: _display(
                                    20, c.onSurface, FontWeight.w500))),
                        Text('${decks.length} INSTALLED',
                            style: mono(c.onSurfaceVariant)),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    if (decks.isEmpty)
                      const Text('No language packs installed yet.'),
                    for (final (i, d) in decks.indexed) _deck(context, d, i),
                  ]),
            ),
          ]),
        ),
        Positioned(
            left: 0,
            right: 0,
            bottom: 20 + bottom,
            child: Center(
                child: NavPill(
                    index: 0,
                    onTap: (i) => _push(i == 1
                        ? ProgressScreen(db: widget.db, theme: widget.theme)
                        : SettingsScreen(db: widget.db, theme: widget.theme))))),
      ]),
    );
  }

  Widget _updateBanner(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: c.secondaryContainer,
        borderRadius: Shapes.leaf,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: Icon(Symbols.download, color: c.onSecondaryContainer),
          title: Text(
              _updates == 1
                  ? '1 language update available'
                  : '$_updates language updates available',
              style: TextStyle(color: c.onSecondaryContainer)),
          trailing:
              Icon(Symbols.chevron_right, color: c.onSecondaryContainer),
          onTap: buzz(() => _push(PacksScreen(db: widget.db))),
        ),
      ),
    );
  }

  TextStyle _display(double size, Color color, FontWeight weight) => TextStyle(
      fontFamily: KyedaeTheme.display,
      fontSize: size,
      fontWeight: weight,
      height: 1.2,
      color: color);

  Widget _activeCard(BuildContext context, String? active) {
    final c = Theme.of(context).colorScheme;
    final on = c.onPrimaryContainer;
    final light = Theme.of(context).brightness == Brightness.light;
    final pill = light ? c.primary : on;
    final onPill = light ? c.onPrimary : c.primaryContainer;
    return Material(
      color: c.primaryContainer,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: light
              ? BorderSide(color: c.primary.withValues(alpha: .2))
              : BorderSide.none),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: buzz(active == null ? null : () => _select(active)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ACTIVE DECK', style: mono(on)),
                    const SizedBox(height: 4),
                    Text(
                        active == null
                            ? 'Install a pack'
                            : Languages.name(active),
                        style: _display(32, on, FontWeight.w800)),
                  ]),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration:
                  ShapeDecoration(color: pill, shape: const StadiumBorder()),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Symbols.local_fire_department,
                    fill: 1, size: 14, color: onPill),
                const SizedBox(width: 6),
                Text('${_streak}D STREAK', style: mono(onPill)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _deck(BuildContext context, _Deck d, int i) {
    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Green, red, green, red: fixed, so it holds in every theme.
    final (badge, onBadge) = i.isEven
        ? (Color(dark ? 0xFF36B974 : 0xFFCBEEDB), const Color(0xFF004324))
        : (Color(dark ? 0xFFFC7B89 : 0xFFFEDEE2), const Color(0xFF721126));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cardFill(context, c.surfaceContainerLow),
        shape: cardShape(context, BorderRadius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: buzz(() => _select(d.code)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration:
                    BoxDecoration(color: badge, shape: BoxShape.circle),
                child: Text('${(d.learned / 8.5).round()}%',
                    style: mono(onBadge)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Languages.name(d.code),
                          style: _display(16, c.onSurface, FontWeight.w600)),
                      Text(
                          '${_scripts[d.code] ?? 'LATIN SCRIPT'} · ${d.learned} / 850',
                          style: mono(c.onSurfaceVariant)),
                    ]),
              ),
              Icon(Symbols.chevron_right, color: c.onSurfaceVariant),
            ]),
          ),
        ),
      ),
    );
  }
}
