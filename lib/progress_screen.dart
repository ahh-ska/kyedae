import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';
import 'expressive.dart';
import 'languages.dart';
import 'nav_bar.dart';
import 'settings_screen.dart';
import 'streak.dart';
import 'theme/shapes.dart';
import 'theme/kyedae_theme.dart';
import 'theme/theme_controller.dart';
import 'word_widgets.dart';

/// Words a day for a bar to count as on target.
const dailyTarget = 20;

const _tiers = [
  ('Operations', 100),
  ('Things · Gen', 400),
  ('Things · Picturable', 200),
  ('Qualities', 100),
  ('Opposites', 50),
];

class ProgressScreen extends StatefulWidget {
  final AppDatabase db;
  final ThemeController theme;
  const ProgressScreen({super.key, required this.db, required this.theme});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<String>? _langs;
  String? _lang;
  List<int> _done = List.filled(5, 0);
  Map<String, Set<String>> _words = {};
  Set<String> _days = {};
  int _streak = 0, _best = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load([String? pick]) async {
    final db = widget.db;
    final langs = [for (final p in await db.getInstalledPacks()) p.code];
    final prefs = await SharedPreferences.getInstance();
    var lang = pick ?? prefs.getString('active_lang');
    if (!langs.contains(lang)) lang = langs.firstOrNull;
    final done = List.filled(5, 0);
    if (lang != null) {
      final code = lang;
      final rows = await (db.select(db.cardProgress)
            ..where((t) => t.langCode.equals(code)))
          .get();
      final learned = {
        for (final r in rows)
          if (r.reps > 0) r.vocabUid
      };
      final entries = await (db.select(db.vocabEntries)
            ..where((t) => t.langCode.equals(code)))
          .get();
      for (final e in entries) {
        if (learned.contains(e.uid)) done[e.tier - 1]++;
      }
    }
    await Streak.keepOnly({
      for (final r in await db.select(db.cardProgress).get()) r.vocabUid
    });
    final words = await Streak.words();
    final days = await Streak.activeDays();
    final streak = await Streak.current();
    final best = await Streak.best();
    if (!mounted) return;
    setState(() {
      _langs = langs;
      _lang = lang;
      _done = done;
      _words = words;
      _days = days;
      _streak = streak;
      _best = best;
    });
  }

  TextStyle _head(double size, Color color, [FontWeight w = FontWeight.w600]) =>
      TextStyle(
          fontFamily: KyedaeTheme.display,
          fontSize: size,
          fontWeight: w,
          height: 1.2,
          color: color);

  void _nav(int i) {
    if (i == 0) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) => SettingsScreen(db: widget.db, theme: widget.theme)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: _langs == null
          ? const Loader()
          : Stack(children: [
              SafeArea(
                bottom: false,
                child: ListView(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 112 + bottom),
                    children: [
                      _title(c),
                      const SizedBox(height: 16),
                      _summary(c),
                      const SizedBox(height: 12),
                      _week(c),
                      const SizedBox(height: 12),
                      _pair(c, 0, 1),
                      const SizedBox(height: 12),
                      _category(c, 2, wide: true),
                      const SizedBox(height: 12),
                      _pair(c, 3, 4),
                    ]),
              ),
              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 20 + bottom,
                  child: Center(child: NavPill(index: 1, onTap: _nav))),
            ]),
    );
  }

  Widget _title(ColorScheme c) => Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Progress', style: _head(22, c.onSurface, FontWeight.w800)),
          ]),
        ),
        if (_lang != null)
          PopupMenuButton<String>(
            tooltip: 'Choose language',
            initialValue: _lang,
            onSelected: _load,
            itemBuilder: (_) => [
              for (final l in _langs!)
                PopupMenuItem(value: l, child: Text(Languages.name(l)))
            ],
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              decoration: ShapeDecoration(
                  color: cardFill(context, c.surfaceContainerHigh),
                  shape: StadiumBorder(side: cardSide(context))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(Languages.name(_lang!), style: mono(c.onSurface)),
                const SizedBox(width: 6),
                Icon(Symbols.expand_more, size: 18, color: c.onSurfaceVariant),
              ]),
            ),
          ),
      ]);

  Widget _summary(ColorScheme c) {
    final total = _done.fold(0, (a, b) => a + b);
    Widget card(Color bg, Color fg, BorderRadius shape, String label,
            Widget badge, String value, String note) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: bg, borderRadius: shape),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(label, style: mono(fg))),
                badge,
              ]),
              const SizedBox(height: 28),
              Text(value, style: _head(40, fg, FontWeight.w800)),
              Text(note, style: mono(fg)),
            ]),
          ),
        );
    const r = Radius.circular(28), s = Radius.circular(8);
    return Row(children: [
      card(
          c.primaryContainer,
          c.onPrimaryContainer,
          const BorderRadius.only(
              topLeft: r, topRight: r, bottomRight: r, bottomLeft: s),
          'STREAK',
          Icon(Symbols.local_fire_department,
              fill: 1, size: 18, color: c.onPrimaryContainer),
          '${_streak}d',
          'BEST ${_best}D'),
      const SizedBox(width: 12),
      card(
          c.tertiaryContainer,
          c.onTertiaryContainer,
          const BorderRadius.only(
              topLeft: r, topRight: r, bottomLeft: r, bottomRight: s),
          'MASTERED',
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: ShapeDecoration(
                color: c.onTertiaryContainer, shape: const StadiumBorder()),
            child: Text('${(total / 8.5).toStringAsFixed(1)}%',
                style: mono(c.tertiaryContainer)),
          ),
          '$total',
          'OF 850 WORDS'),
    ]);
  }

  Widget _week(ColorScheme c) {
    final dates = [for (var i = 6; i >= 0; i--) Streak.daysAgo(i)];
    final counts = [
      for (final d in dates)
        (_words[Streak.day(d)] ?? {})
            .where((u) => u.startsWith('${_lang}_'))
            .length
    ];
    final top = counts.fold(dailyTarget, (a, b) => a > b ? a : b);
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    final strip = [for (var i = 8; i >= 0; i--) Streak.daysAgo(i)];
    final a = strip.first, b = strip.last;
    final range = a.month == b.month
        ? '${months[a.month - 1]} ${a.day}–${b.day}'
        : '${months[a.month - 1]} ${a.day}–${months[b.month - 1]} ${b.day}';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: cardFill(context, c.surfaceContainerHigh),
          border: Border.fromBorderSide(cardSide(context)),
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
              topRight: Radius.circular(10),
              bottomLeft: Radius.circular(10))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Last 7 Days',
            style: _head(20, c.onSurface, FontWeight.w500)),
        const SizedBox(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Semantics(
                label: '${counts[i]} words',
                child: Column(children: [
                  Text('${counts[i]}',
                      style: mono(i == 6 ? c.primary : c.onSurfaceVariant, 11)),
                  const SizedBox(height: 4),
                  Container(
                    width: 20,
                    height: 8 + 72 * counts[i] / top,
                    decoration: ShapeDecoration(
                        color: c.primary.withValues(
                            alpha: i == 6 || counts[i] >= dailyTarget ? 1 : .4),
                        shape: const StadiumBorder()),
                  ),
                  const SizedBox(height: 4),
                  Text(letters[dates[i].weekday - 1],
                      style: mono(i == 6 ? c.primary : c.onSurfaceVariant)),
                ]),
              ),
            ),
        ]),
        Divider(height: 24, color: c.onSurfaceVariant.withValues(alpha: .2)),
        // Scales down on narrow phones.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(children: [
            Text(range, style: mono(c.onSurfaceVariant)),
            const SizedBox(width: 12),
            for (final (i, d) in strip.indexed)
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(left: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == 8
                        ? c.primary
                        : _days.contains(Streak.day(d))
                            ? c.tertiaryContainer
                            : c.surfaceContainerHighest),
                child: Text('${d.day}',
                    style: mono(
                        i == 8
                            ? c.onPrimary
                            : _days.contains(Streak.day(d))
                                ? c.onTertiaryContainer
                                : c.onSurfaceVariant,
                        10)),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _pair(ColorScheme c, int a, int b) => Row(children: [
        Expanded(child: _category(c, a)),
        const SizedBox(width: 12),
        Expanded(child: _category(c, b)),
      ]);

  Widget _category(ColorScheme c, int i, {bool wide = false}) {
    final (name, size) = _tiers[i];
    final done = _done[i];
    final color = [c.primary, c.tertiary, c.secondary, c.primary, c.tertiary][i];
    final title = Text(name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _head(16, c.onSurface));
    final bar = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LinearProgressIndicator(
          value: done / size,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          color: color,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? c.surfaceBright
              : c.surfaceContainerHigh),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: cardFill(context, c.surfaceContainerHigh),
          border: Border.fromBorderSide(cardSide(context)),
          borderRadius: BorderRadius.circular(28)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (wide)
          Row(children: [
            Expanded(child: title),
            Text('$done / $size', style: mono(color)),
          ])
        else ...[
          title,
        ],
        bar,
        if (!wide) Text('$done / $size', style: mono(c.onSurfaceVariant)),
      ]),
    );
  }
}
