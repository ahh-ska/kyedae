import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';
import 'audio_service.dart';
import 'device.dart';
import 'expressive.dart';
import 'languages.dart';
import 'srs_engine.dart';
import 'streak.dart';
import 'theme/shapes.dart';
import 'word_widgets.dart';

/// English on the front; recall the translation, then reveal and rate.
class QuizScreen extends StatefulWidget {
  /// Preference: show the foreign word first and recall the English.
  static const targetFirstKey = 'quiz_target_first';

  final AppDatabase db;
  final AudioService audio;
  final List<VocabEntry> cards;
  const QuizScreen(
      {super.key, required this.db, required this.audio, required this.cards});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _i = 0;
  late final List<VocabEntry> _queue = List.of(widget.cards);
  final Set<String> _missed = {};
  int _passed = 0;
  bool _shown = false;
  bool _saving = false;
  bool _targetFirst = false;
  final Map<String, int> _nextDays = {};

  @override
  void initState() {
    super.initState();
    _loadIntervals();
    _loadDirection();
  }

  Future<void> _loadDirection() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(QuizScreen.targetFirstKey) ?? false;
    if (mounted) setState(() => _targetFirst = value);
  }

  /// What "Good" will really schedule, for the button label.
  Future<void> _loadIntervals() async {
    final db = widget.db, now = DateTime.now();
    final rows = await db.select(db.cardProgress).get();
    final saved = {for (final r in rows) r.vocabUid: r};
    for (final w in widget.cards) {
      final r = saved[w.uid];
      final state = r == null
          ? SrsState.initial(now)
          : SrsState(reps: r.reps, intervalDays: r.intervalDays,
              ease: r.ease, lapses: r.lapses, dueAt: r.dueAt);
      _nextDays[w.uid] =
          SrsEngine.review(state, SrsRating.good, now: now).intervalDays;
    }
    if (mounted) setState(() {});
  }

  Widget _rateButton(String label, String when, IconData icon, Color bg,
          Color fg, bool left, SrsRating rating) =>
      Expanded(
        child: FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              minimumSize: const Size.fromHeight(64),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(left ? 32 : 14),
                      right: Radius.circular(left ? 14 : 32)))),
          onPressed: () => _rate(rating),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(label),
              Text(when, style: mono(fg)),
            ]),
          ]),
        ),
      );

  void _reveal() => setState(() => _shown = true);

  Future<void> _rate(SrsRating rating) async {
    if (_saving) return;
    _saving = true;
    rating == SrsRating.again
        ? HapticFeedback.heavyImpact()
        : HapticFeedback.mediumImpact();
    final card = _queue[_i];
    final again = rating == SrsRating.again;
    // Only the first miss counts against the schedule; repeats are practice.
    if (!again || !_missed.contains(card.uid)) {
      await widget.db.saveReview(entry: card, rating: rating);
    }
    await Streak.recordToday(card.uid);
    if (again) {
      _missed.add(card.uid);
      _nextDays[card.uid] = 1;
      _queue.add(card);
    } else {
      _passed++;
    }
    _saving = false;
    if (mounted) {
      setState(() {
        _i++;
        _shown = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final total = widget.cards.length;
    if (_i >= _queue.length) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Quiz complete', style: text.headlineMedium),
            Text('You reviewed $total cards.'),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: buzz(() => Navigator.of(context).pop()),
                child: const Text('Done')),
          ]),
        ),
      );
    }
    final w = _queue[_i];
    final ink = c.onInverseSurface;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 20, 20, 20),
          child: Column(children: [
            Row(children: [
              IconButton(
                  tooltip: 'Close quiz',
                  iconSize: 20,
                  style: IconButton.styleFrom(fixedSize: const Size(44, 44)),
                  onPressed: buzz(() => Navigator.of(context).pop()),
                  icon: const Icon(Symbols.close)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('QUIZ · ${Languages.name(w.langCode).toUpperCase()}',
                        style: mono(c.onSurfaceVariant)),
                    Text('${(_passed + 1).clamp(1, total)} / $total', style: mono(c.onSurface)),
                  ]),
                  Wavy(_passed / total),
                ]),
              ),
            ]),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Center(
                child: SingleChildScrollView(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 280),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                          color: c.inverseSurface, borderRadius: Shapes.leaf),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                style: TextButton.styleFrom(
                                    foregroundColor: ink,
                                    backgroundColor: ink.withValues(alpha: .15)),
                                onPressed: buzz(_shown
                                    ? () => setState(() => _shown = false)
                                    : _reveal),
                                icon: const Icon(Symbols.flip, size: 16),
                                label: Text(_shown ? 'HIDE' : 'FRONT',
                                    style: mono(ink)),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                      !_targetFirst
                                          ? w.meaning
                                          : w.kana != null
                                              ? w.reading ?? w.word
                                              : w.word,
                                      style: text.displayLarge?.copyWith(
                                          fontSize: 56,
                                          fontWeight: FontWeight.w800,
                                          color: ink)),
                                ),
                              ),
                              // The foreign word is up front, so it plays here.
                              if (_targetFirst)
                                IconButton(
                                  tooltip: 'Play pronunciation',
                                  color: c.inversePrimary,
                                  onPressed: buzz(() =>
                                      playWord(context, widget.audio, w)),
                                  icon: const Icon(Symbols.volume_up, fill: 1),
                                ),
                            ]),
                            const SizedBox(height: 24),
                            if (_shown) ...[
                              Divider(color: ink.withValues(alpha: .2)),
                              const SizedBox(height: 12),
                              if (_targetFirst)
                                Text(w.meaning,
                                    style: text.headlineMedium
                                        ?.copyWith(color: ink))
                              else
                                WordHeading(w, widget.audio, c.inversePrimary,
                                    c.inverseSurface),
                            ] else
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                    borderRadius: Shapes.leaf,
                                    border: Border.all(
                                        color: ink.withValues(alpha: .25))),
                                child: Row(children: [
                                  Icon(Symbols.visibility_off, color: ink),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                        _targetFirst
                                            ? 'Recall the English meaning'
                                            : 'Recall the ${Languages.name(w.langCode)} translation',
                                        style: TextStyle(color: ink)),
                                  ),
                                ]),
                              ),
                          ]),
                    ),
                  ),
                ),
              ),
            ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: !_shown
                  ? FilledButton(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    shape: const RoundedRectangleBorder(borderRadius: Shapes.leaf)),
                onPressed: buzz(_reveal),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Icon(Symbols.visibility),
                  const Text('Show answer'),
                  Text('REVEAL', style: mono(c.onPrimary)),
                ]),
              )
                  : Row(children: [
                _rateButton('Again', 'soon', Symbols.replay, c.errorContainer,
                    c.onErrorContainer, true, SrsRating.again),
                const SizedBox(width: 12),
                _rateButton('Good', '${_nextDays[w.uid] ?? 1}d', Symbols.check,
                    c.primaryContainer, c.onPrimaryContainer, false, SrsRating.good),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
