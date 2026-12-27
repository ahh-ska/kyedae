import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'app_database.dart';
import 'audio_service.dart';
import 'device.dart';
import 'expressive.dart';
import 'languages.dart';
import 'learn_screen.dart';
import 'quiz_screen.dart';
import 'theme/kyedae_theme.dart';
import 'theme/shapes.dart';
import 'word_widgets.dart';

const _tiers = [
  ('Operations', 100),
  ('Things · General', 400),
  ('Things · Picturable', 200),
  ('Qualities', 100),
  ('Qualities · Opposites', 50),
];

const _activeShape = BorderRadius.only(
  topLeft: Radius.circular(28),
  bottomRight: Radius.circular(28),
  topRight: Radius.circular(24),
  bottomLeft: Radius.circular(24),
);

TextStyle _head(double size, Color color, [FontWeight w = FontWeight.w600]) =>
    TextStyle(
        fontFamily: KyedaeTheme.display,
        fontSize: size,
        fontWeight: w,
        height: 1.2,
        color: color);

/// Ogden categories of one language, or the lessons of one category.
class BrowseScreen extends StatefulWidget {
  final AppDatabase db;
  final AudioService audio;
  final String code;
  final int? tier;
  const BrowseScreen(
      {super.key,
      required this.db,
      required this.audio,
      required this.code,
      this.tier});
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  Set<String> _learned = {};
  final Set<int> _marking = {}, _expanded = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = widget.db;
    final rows = await (db.select(db.cardProgress)
          ..where((t) => t.langCode.equals(widget.code)))
        .get();
    if (mounted) {
      setState(() => _learned = {
            for (final r in rows)
              if (r.reps > 0) r.vocabUid
          });
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await _load();
  }

  // Word ids run in order: tier, then lesson.
  int _count(int firstId, int length) => [
        for (var id = firstId; id < firstId + length; id++)
          if (_learned.contains('${widget.code}_$id')) id
      ].length;

  int _firstId(int tier) =>
      _tiers.take(tier - 1).fold(1, (s, t) => s + t.$2);

  Future<void> _study(int tier, int lesson, bool quiz) async {
    final words = await widget.db
        .getLessonWords(langCode: widget.code, tier: tier, lesson: lesson);
    if (!mounted || words.isEmpty) return;
    await _open(quiz
        ? QuizScreen(db: widget.db, audio: widget.audio, cards: words)
        : LearnScreen(db: widget.db, audio: widget.audio, words: words));
  }

  /// Due cards first, otherwise the first unfinished lesson.
  Future<void> _practice() async {
    final due = await widget.db.getDueCards(widget.code);
    if (!mounted) return;
    if (due.isNotEmpty) {
      await _open(QuizScreen(
          db: widget.db,
          audio: widget.audio,
          cards: [for (final d in due) d.entry]));
      return;
    }
    for (var t = 1; t <= _tiers.length; t++) {
      for (var n = 1; n <= _tiers[t - 1].$2 ~/ 10; n++) {
        if (_count(_firstId(t) + (n - 1) * 10, 10) < 10) {
          return _study(t, n, true);
        }
      }
    }
  }

  Future<void> _markComplete(int tier, int lesson) async {
    if (!_marking.add(lesson)) return;
    setState(() {});
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final words = await widget.db
          .getLessonWords(langCode: widget.code, tier: tier, lesson: lesson);
      final undo = await widget.db.markLearned(words);
      // Let the check finish popping before the card moves to Completed.
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await _load();
      messenger.showSnackBar(SnackBar(
        content: Text('Lesson $lesson marked complete'),
        persist: false,
        action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await undo();
              if (mounted) await _load();
            }),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
    }
    if (mounted) setState(() => _marking.remove(lesson));
  }

  Future<void> _uncheck(int tier, int lesson) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Uncheck lesson $lesson?'),
        content: const Text(
            'This resets all 10 words to not learned and clears their review history.'),
        actions: [
          TextButton(
              onPressed: buzz(() => Navigator.of(context).pop(false)),
              child: const Text('Cancel')),
          TextButton(
              onPressed: buzz(() => Navigator.of(context).pop(true)),
              child: const Text('Uncheck')),
        ],
      ),
    );
    if (ok != true) return;
    final words = await widget.db
        .getLessonWords(langCode: widget.code, tier: tier, lesson: lesson);
    await widget.db.resetProgress(words);
    _expanded.remove(lesson);
    if (mounted) await _load();
  }

  Widget _header(List<Widget> children) {
    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The header is the inverse of the page, so the status bar icons are too.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The header is light in both modes.
      value: SystemUiOverlayStyle.dark,
      child: Container(
        decoration: BoxDecoration(
            color: c.inverseSurface,
            border: dark ? null : Border.fromBorderSide(cardSide(context)),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(28))),
        // 12 on the left, as in the mockup; rows below the arrow add 8 to reach 20.
        padding: EdgeInsets.fromLTRB(
            12, MediaQuery.paddingOf(context).top + 20, 20, 24),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              children.first,
              for (final child in children.skip(1))
                Padding(padding: const EdgeInsets.only(left: 8), child: child),
            ]),
      ),
    );
  }

  Widget _back() => IconButton(
        tooltip: 'Back',
        iconSize: 20,
        style: IconButton.styleFrom(fixedSize: const Size(44, 44)),
        color: Theme.of(context).colorScheme.onInverseSurface,
        onPressed: buzz(() => Navigator.of(context).pop()),
        icon: const Icon(Symbols.arrow_back),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
      body: widget.tier == null ? _categories() : _lessons(widget.tier!));

  Widget _categories() {
    final c = Theme.of(context).colorScheme;
    final ink = c.onInverseSurface;
    final total = _learned.length;
    return ListView(padding: const EdgeInsets.only(bottom: 40), children: [
      _header([
        Row(children: [
          _back(),
          const SizedBox(width: 8),
          Expanded(
              child: Text('${Languages.name(widget.code)} · 850',
                  style: _head(22, ink))),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                backgroundColor: c.inversePrimary,
                foregroundColor: c.inverseSurface),
            onPressed: buzz(_practice),
            icon: const Icon(Symbols.bolt, size: 18),
            label: const Text('Practice'),
          ),
        ]),
        const SizedBox(height: 20),
        Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$total', style: _head(44, ink, FontWeight.w800)),
              const SizedBox(width: 8),
              Text('/ 850 WORDS', style: mono(ink, 14)),
              const Spacer(),
              Text('${(total / 8.5).toStringAsFixed(1)}%',
                  style: mono(c.inversePrimary)),
            ]),
        const SizedBox(height: 12),
        Wavy(total / 850,
            thick: true,
            color: c.inversePrimary, track: ink.withValues(alpha: .2)),
      ]),
      const SizedBox(height: 24),
      for (var t = 1; t <= _tiers.length; t++) _category(t),
    ]);
  }

  Widget _category(int t) {
    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (name, size) = _tiers[t - 1];
    final done = _count(_firstId(t), size);
    final fg = c.onSurface;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Material(
        color: cardFill(context, c.surfaceContainerHigh),
        shape: cardShape(context, Shapes.leaf),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: buzz(() => _open(BrowseScreen(
              db: widget.db,
              audio: widget.audio,
              code: widget.code,
              tier: t))),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Row(children: [
                Text('0$t', style: mono(c.onSurfaceVariant, 14)),
                const SizedBox(width: 12),
                Expanded(child: Text(name, style: _head(22, fg))),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: ShapeDecoration(
                      color: dark
                          ? c.surfaceContainerHighest
                          : t == 1
                              ? c.primaryContainer
                              : c.surfaceContainer,
                      shape: const StadiumBorder()),
                  child: Text('${(done * 100 / size).round()}%',
                      style: mono(fg)),
                ),
              ]),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                  value: done / size,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                  color: c.primary,
                  backgroundColor: fg.withValues(alpha: .15)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                    child: Text('$size WORDS · ${size ~/ 10} LESSONS',
                        style: mono(c.onSurfaceVariant))),
                Text('$done / $size', style: mono(fg)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _lessons(int tier) {
    final c = Theme.of(context).colorScheme;
    final ink = c.onInverseSurface;
    final (name, size) = _tiers[tier - 1];
    final first = _firstId(tier);
    final open = <(int, int)>[], complete = <int>[];
    for (var n = 1; n <= size ~/ 10; n++) {
      final done = _count(first + (n - 1) * 10, 10);
      done == 10 ? complete.add(n) : open.add((n, done));
    }
    return ListView(padding: const EdgeInsets.only(bottom: 48), children: [
      _header([
        Row(children: [
          _back(),
          const Spacer(),
          Text('GROUP 0$tier · $size WORDS',
              style: mono(ink.withValues(alpha: .8))),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Text(name, style: _head(18, ink, FontWeight.w800))),
          Text('${_count(first, size)} / $size',
              style: mono(c.inversePrimary, 14)),
        ]),
      ]),
      const SizedBox(height: 24),
      if (open.isNotEmpty) _section('In Progress', open.length, c.onSurface, c.primary),
      for (final (i, (n, done)) in open.indexed)
        _lessonCard(tier, n, done, i == 0),
      if (complete.isNotEmpty) ...[
        const SizedBox(height: 8),
        _section('Completed', complete.length, c.onSurfaceVariant, c.tertiary),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            color: cardFill(context, c.surfaceContainerHigh),
            shape: cardShape(context, Shapes.leaf),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (final (i, n) in complete.indexed) ...[
                if (i > 0)
                  Divider(
                      height: 1,
                      color: c.outlineVariant.withValues(alpha: .25)),
                _completedRow(tier, n),
              ],
            ]),
          ),
        ),
      ],
    ]);
  }

  String _range(int n) => 'Words ${(n - 1) * 10 + 1}–${n * 10}';

  String _lessonName(int n) => 'Lesson ${'$n'.padLeft(2, '0')}';

  Widget _section(String label, int count, Color color, Color accent) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Row(children: [
          Expanded(child: Text(label, style: _head(20, color, FontWeight.w500))),
          Text('$count ${count == 1 ? 'LESSON' : 'LESSONS'}',
              style: mono(accent)),
        ]),
      );

  Widget _lessonCard(int tier, int n, int done, bool active) {
    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final checked = _marking.contains(n);
    final bg = cardFill(context,
        active ? c.surfaceContainerHighest : c.surfaceContainerHigh);
    final track = !dark
        ? c.surfaceContainerHigh
        : active
            ? c.surfaceContainerHighest
            : c.surfaceBright;
    final quizBg = active
        ? c.primary
        : (dark ? c.surfaceContainerHighest : c.surfaceContainer);

    Widget button(String label, IconData icon, Color bg, Color fg, bool quiz) =>
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: bg,
                foregroundColor: fg),
            onPressed: buzz(() => _study(tier, n, quiz)),
            icon: Icon(icon, size: 18),
            label: Text(label),
          ),
        );

    return Padding(
      key: ValueKey(n),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: bg,
            border: dark
                ? null
                : Border.all(
                    color: active
                        ? c.primary.withValues(alpha: .25)
                        : c.outlineVariant.withValues(alpha: .55)),
            borderRadius: active ? _activeShape : Shapes.leaf),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_range(n).toUpperCase(),
                        style: mono(active ? c.primary : c.onSurfaceVariant)),
                    Text(_lessonName(n), style: _head(22, c.onSurface)),
                  ]),
            ),
            SizedBox(
              height: 44,
              child: Center(
                child: Text('$done / 10',
                    style: mono(
                        active ? c.onSurface : c.onSurfaceVariant, 14)),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Mark ${_lessonName(n)} complete',
              style: IconButton.styleFrom(
                  shape: Shapes.burst, fixedSize: const Size(44, 44)),
              onPressed: buzz(checked ? null : () => _markComplete(tier, n)),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: Icon(
                    Symbols.check_circle,
                    fill: checked ? 1 : 0,
                    key: ValueKey(checked),
                    size: 26,
                    color: checked ? c.tertiary : c.onSurfaceVariant),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Semantics(
            value: '$done of 10',
            child: Container(
              height: 8,
              alignment: Alignment.centerLeft,
              decoration: ShapeDecoration(
                  color: track, shape: const StadiumBorder()),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: checked ? 1 : done / 10),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => FractionallySizedBox(
                  widthFactor: v,
                  heightFactor: 1,
                  child: DecoratedBox(
                      decoration: ShapeDecoration(
                          color: c.primary, shape: const StadiumBorder())),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            button('Learn', Symbols.menu_book, c.secondaryContainer,
                c.onSecondaryContainer, false),
            const SizedBox(width: 12),
            button('Quiz', Symbols.bolt, quizBg,
                active ? c.onPrimary : c.onSurface, true),
          ]),
        ]),
      ),
    );
  }

  Widget _completedRow(int tier, int n) {
    final c = Theme.of(context).colorScheme;
    final expanded = _expanded.contains(n);
    const duration = Duration(milliseconds: 240);
    const curve = Cubic(0.2, 0, 0, 1);
    return Column(key: ValueKey(n), children: [
      Semantics(
        expanded: expanded,
        child: InkWell(
          onTap: buzz(() => setState(
              () => expanded ? _expanded.remove(n) : _expanded.add(n))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 20, 2),
            child: Row(children: [
              IconButton(
                tooltip: 'Uncheck ${_lessonName(n)}',
                onPressed: buzz(() => _uncheck(tier, n)),
                icon: Icon(Symbols.check_circle,
                    fill: 1, size: 22, color: c.tertiary),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text('${_lessonName(n)} · ${_range(n)}',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              Text('10 / 10', style: mono(c.tertiary)),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: expanded ? .5 : 0,
                duration: duration,
                curve: curve,
                child: Icon(Symbols.expand_more,
                    size: 20, color: c.onSurfaceVariant),
              ),
            ]),
          ),
        ),
      ),
      AnimatedSize(
        duration: duration,
        curve: curve,
        alignment: Alignment.topCenter,
        child: expanded
            ? Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
                child: Row(children: [
                  Expanded(
                    child: Text('All 10 words learned',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: c.onSurfaceVariant)),
                  ),
                  TextButton(
                      onPressed: buzz(() => _study(tier, n, true)),
                      child: const Text('Review')),
                ]),
              )
            : const SizedBox(width: double.infinity),
      ),
    ]);
  }
}
