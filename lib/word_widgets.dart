import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'app_database.dart';
import 'audio_service.dart';
import 'device.dart';
import 'theme/kyedae_theme.dart';
import 'theme/shapes.dart';

/// "来る · くる", or just the kana for words that have no kanji.
String japaneseDetail(VocabEntry w) =>
    {w.word, w.kana ?? ''}.where((s) => s.isNotEmpty).join(' · ');

Future<void> playWord(BuildContext context, AudioService audio, VocabEntry w) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await audio.playWord(w.langCode, w.wordId);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Audio error: $e')));
  }
}

TextStyle mono(Color color, [double size = 12]) => TextStyle(
    fontFamily: KyedaeTheme.mono, fontSize: size, color: color,
    fontWeight: FontWeight.w500);

/// Target word, reading and burst play button.
class WordHeading extends StatefulWidget {
  final VocabEntry word;
  final AudioService audio;
  final Color color, onColor;
  const WordHeading(this.word, this.audio, this.color, this.onColor,
      {super.key});
  @override
  State<WordHeading> createState() => _WordHeadingState();
}

class _WordHeadingState extends State<WordHeading> {
  bool _pop = false;

  void _play() {
    setState(() => _pop = true);
    Future<void>.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _pop = false);
    });
    playWord(context, widget.audio, widget.word);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.word, color = widget.color;
    final jp = w.kana != null;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Long words shrink to fit instead of breaking mid-word.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(jp ? w.reading ?? w.word : w.word,
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 44, fontWeight: FontWeight.w800, color: color)),
          ),
          Text(jp ? japaneseDetail(w) : w.reading ?? '',
              style: mono(color, 14)),
        ]),
      ),
      const SizedBox(width: 12),
      AnimatedScale(
        scale: _pop ? .86 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: IconButton(
          tooltip: 'Play pronunciation',
          style: IconButton.styleFrom(
              shape: Shapes.burst,
              fixedSize: const Size(48, 48),
              backgroundColor: color,
              foregroundColor: widget.onColor),
          onPressed: buzz(_play),
          icon: const Icon(Symbols.volume_up, fill: 1),
        ),
      ),
    ]);
  }
}
