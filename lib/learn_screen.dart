import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'app_database.dart';
import 'audio_service.dart';
import 'device.dart';
import 'expressive.dart';
import 'quiz_screen.dart';
import 'theme/kyedae_theme.dart';
import 'theme/shapes.dart';
import 'word_widgets.dart';

class LearnScreen extends StatefulWidget {
  final AppDatabase db;
  final AudioService audio;
  final List<VocabEntry> words;
  const LearnScreen(
      {super.key, required this.db, required this.audio, required this.words});
  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  int _i = 0;
  int _dir = 1;
  bool _table = false;
  Set<String> _known = {};

  static const _duration = Duration(milliseconds: 280);
  static const _curve = Cubic(0.2, 0, 0, 1);

  @override
  void initState() {
    super.initState();
    _loadKnown();
  }

  Future<void> _loadKnown() async {
    final db = widget.db;
    final rows = await (db.select(db.cardProgress)
          ..where((t) => t.langCode.equals(widget.words.first.langCode)))
        .get();
    if (mounted) {
      setState(() => _known = {
            for (final r in rows)
              if (r.reps > 0) r.vocabUid
          });
    }
  }

  Future<void> _toggleKnown(VocabEntry w) async {
    if (_known.contains(w.uid)) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Move back to Learning?'),
          content: const Text('This clears the review history for this word.'),
          actions: [
            TextButton(
                onPressed: buzz(() => Navigator.of(context).pop(false)),
                child: const Text('Cancel')),
            TextButton(
                onPressed: buzz(() => Navigator.of(context).pop(true)),
                child: const Text('Move')),
          ],
        ),
      );
      if (ok != true) return;
      await widget.db.resetProgress([w]);
    } else {
      HapticFeedback.lightImpact();
      await widget.db.markLearned([w]);
    }
    await _loadKnown();
  }

  void _go(int i) {
    HapticFeedback.selectionClick();
    setState(() {
      _dir = i < _i ? -1 : 1;
      _i = i;
      _table = false;
    });
  }

  void _next() {
    if (_i < widget.words.length - 1) {
      _go(_i + 1);
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
            db: widget.db, audio: widget.audio, cards: widget.words)));
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final total = widget.words.length;
    final last = _i == total - 1;
    final raised = cardFill(context, c.surfaceContainerHighest);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 20, 12),
            child: Row(children: [
              IconButton(
                tooltip: 'Close learn session',
                iconSize: 20,
                style: IconButton.styleFrom(
                    shape: Shapes.clover, fixedSize: const Size(44, 44)),
                color: c.onSurfaceVariant,
                onPressed: buzz(() => Navigator.of(context).pop()),
                icon: const Icon(Symbols.close),
              ),
              Expanded(child: Center(child: _switch(raised))),
              const SizedBox(width: 8),
              Text('${_i + 1} / $total', style: mono(c.onSurface)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wavy((_i + 1) / total,
                thick: true,
                track: dark ? c.surfaceBright : c.surfaceContainerHighest),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: _duration,
              child: _table ? _wordTable() : _walkthrough(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Row(children: [
              IconButton(
                tooltip: 'Previous word',
                style: IconButton.styleFrom(
                    fixedSize: const Size(56, 56),
                    backgroundColor: raised,
                    foregroundColor: c.onSurface,
                    disabledBackgroundColor: raised.withValues(alpha: .5),
                    shape: const RoundedRectangleBorder(
                        borderRadius: Shapes.leaf)),
                onPressed: buzz(_i == 0 ? null : () => _go(_i - 1)),
                icon: const Icon(Symbols.arrow_back),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: buzz(_next),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(last ? 'Start Quiz' : 'Next Word'),
                    const SizedBox(width: 8),
                    const Icon(Symbols.arrow_forward, size: 18),
                  ]),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  /// Pill switch whose highlight slides between the two views.
  Widget _switch(Color background) {
    final c = Theme.of(context).colorScheme;
    Widget tab(String label, bool table) => Expanded(
          child: Semantics(
            selected: _table == table,
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: buzz(() => setState(() => _table = table)),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: _duration,
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                        color: _table == table
                            ? c.onPrimary
                            : c.onSurfaceVariant),
                    child: Text(label),
                  ),
                ),
              ),
            ),
          ),
        );

    return Container(
      constraints: const BoxConstraints(maxWidth: 232),
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration:
          ShapeDecoration(color: background, shape: const StadiumBorder()),
      child: Stack(children: [
        AnimatedAlign(
          duration: _duration,
          curve: _curve,
          alignment: _table ? Alignment.centerRight : Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: .5,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(6),
                ),
              ),
            ),
          ),
        ),
        Row(children: [tab('Walkthrough', false), tab('10-Word Table', true)]),
      ]),
    );
  }

  Widget _walkthrough() {
    final w = widget.words[_i];
    return GestureDetector(
      key: const ValueKey('walkthrough'),
      behavior: HitTestBehavior.opaque,
      // Swipe left for the next word, right for the previous one.
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -200 && _i < widget.words.length - 1) _go(_i + 1);
        if (v > 200 && _i > 0) _go(_i - 1);
      },
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minHeight: (box.maxHeight - 32).clamp(0.0, double.infinity)),
            child: Center(
              child: AnimatedSwitcher(
                duration: _duration,
                switchInCurve: _curve,
                switchOutCurve: _curve,
                transitionBuilder: (child, a) {
                  final incoming = child.key == ValueKey(w.uid);
                  return FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                              begin: Offset(
                                  (incoming ? .25 : -.25) * _dir, 0),
                              end: Offset.zero)
                          .animate(a),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(key: ValueKey(w.uid), child: _card(w)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(VocabEntry w) {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    Widget label(String s) => Text(s, style: mono(c.onSurfaceVariant));
    return Material(
      color: cardFill(context, c.surfaceContainerHigh),
      shape: cardShape(
          context,
          const BorderRadius.vertical(
              top: Radius.circular(44), bottom: Radius.circular(18))),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: c.primaryContainer,
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  backgroundColor: c.onPrimaryContainer,
                  foregroundColor: c.primaryContainer),
              onPressed: buzz(() => _toggleKnown(w)),
              icon: const Icon(Symbols.check, size: 14),
              label: Text(_known.contains(w.uid) ? 'Known' : 'Learning',
                  style: mono(c.primaryContainer)),
            ),
            const SizedBox(height: 8),
            WordHeading(
                w, widget.audio, c.onPrimaryContainer, c.primaryContainer),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label('ENGLISH'),
            Text(w.meaning,
                style: text.headlineSmall?.copyWith(fontSize: 22)),
            const SizedBox(height: 16),
            Divider(height: 1, color: c.outlineVariant.withValues(alpha: .25)),
            const SizedBox(height: 12),
            label('EXAMPLE'),
            const SizedBox(height: 4),
            Text(
                w.kana != null ? w.exampleReading ?? w.example : w.example,
                style: text.titleMedium),
            if (w.exampleReading != null) ...[
              const SizedBox(height: 4),
              w.kana != null
                  ? Text(w.example,
                      style: text.bodyMedium
                          ?.copyWith(color: c.onSurfaceVariant))
                  : Text(w.exampleReading!, style: mono(c.onSurfaceVariant)),
            ],
            const SizedBox(height: 4),
            Text(w.exampleEn,
                style:
                    text.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
          ]),
        ),
      ]),
    );
  }

  /// Word and reading on top, English underneath.
  Widget _wordLines(VocabEntry e) {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final jp = e.kana != null;
    final title = jp ? e.reading ?? e.word : e.word;
    final detail = jp ? japaneseDetail(e) : e.reading ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text.rich(
        TextSpan(children: [
          TextSpan(
              text: title,
              style: text.titleMedium?.copyWith(
                  fontFamily: KyedaeTheme.display,
                  fontWeight: FontWeight.w700,
                  color: c.primary)),
          TextSpan(
              text: '  $detail',
              style: text.bodySmall?.copyWith(color: c.onSurfaceVariant)),
        ]),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Text(e.meaning, style: text.bodySmall?.copyWith(color: c.onSurface)),
    ]);
  }

  Widget _wordTable() {
    final c = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    //final text = Theme.of(context).textTheme;
    return ListView(
        key: const ValueKey('table'),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          Material(
            color: cardFill(context, c.surfaceContainerHigh),
            shape: cardShape(context, Shapes.leaf),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (final (i, e) in widget.words.indexed) ...[
                if (i > 0)
                  Divider(
                      height: 1,
                      color: c.outlineVariant.withValues(alpha: .25)),
                Ink(
                  color: i != _i
                      ? null
                      : dark
                          ? c.surfaceContainerHighest
                          : c.primaryContainer.withValues(alpha: .5),
                  child: InkWell(
                    onTap: buzz(() => _go(i)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
                      child: Row(children: [
                        Text('${i + 1}'.padLeft(2, '0'),
                            style: mono(c.onSurfaceVariant)),
                        const SizedBox(width: 12),
                        Expanded(child: _wordLines(e)),
                        const SizedBox(width: 8),
                        Text(_known.contains(e.uid) ? 'KNOWN' : 'LEARN',
                            style: mono(_known.contains(e.uid)
                                ? c.tertiary
                                : c.onSurfaceVariant)),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Play ${e.meaning}',
                          style: IconButton.styleFrom(
                              shape: Shapes.clover,
                              backgroundColor: c.primaryContainer,
                              foregroundColor: c.onPrimaryContainer),
                          onPressed: buzz(() =>
                              playWord(context, widget.audio, e)),
                          icon: const Icon(Symbols.volume_up, fill: 1, size: 18),
                        ),
                      ]),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ]);
  }
}
