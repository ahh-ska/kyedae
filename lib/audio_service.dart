import 'dart:io';
import 'package:just_audio/just_audio.dart';
import 'pack_manager.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  final PackManager _packManager;

  AudioService(this._packManager);

  /// Plays a word's local .opus file.
  Future<void> playWord(String langCode, int wordId) async {
    final path = await _packManager.getAudioPath(langCode, wordId);
    final file = File(path);

    if (!await file.exists()) {
      throw Exception(
        'Audio file not found: $path\n'
        'Install the "$langCode" pack first.',
      );
    }

    // Always reload: a pack update replaces the file at the same path.
    await _player.setFilePath(path);
    await _player.play();
  }

  Future<void> stop() => _player.stop();

  Future<void> dispose() => _player.dispose();
}