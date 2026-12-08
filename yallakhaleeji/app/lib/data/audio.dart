import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'db/app_database.dart';

/// Slow mode when a phrase has no separate slow recording (SPEC F3).
const double slowPlaybackSpeed = 0.75;

/// Plays phrase recordings from downloaded packs.
abstract interface class PhraseAudio {
  /// Whether [phrase] has any recording to play.
  bool canPlay(PhraseView phrase);

  Future<void> play(PhraseView phrase, {bool slow = false});
}

class PackPhraseAudio implements PhraseAudio {
  PackPhraseAudio({Future<Directory> Function()? packsDirectory})
    : _packsDirectory = packsDirectory ?? _defaultPacksDirectory;

  final Future<Directory> Function() _packsDirectory;
  final AudioPlayer _player = AudioPlayer();

  static Future<Directory> _defaultPacksDirectory() async {
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'packs'));
  }

  @override
  bool canPlay(PhraseView phrase) => phrase.audio.isNotEmpty;

  @override
  Future<void> play(PhraseView phrase, {bool slow = false}) async {
    final slowPath = slow ? phrase.audioPath(speed: 'slow') : null;
    final path = slowPath ?? phrase.audioPath(speed: 'normal');
    if (path == null) return;
    final stretch = slow && slowPath == null;
    await _player.stop();
    await _player.setFilePath(p.join((await _packsDirectory()).path, path));
    await _player.setSpeed(stretch ? slowPlaybackSpeed : 1.0);
    await _player.play();
  }

  Future<void> dispose() => _player.dispose();
}

final phraseAudioProvider = Provider<PhraseAudio>((ref) {
  final audio = PackPhraseAudio();
  ref.onDispose(audio.dispose);
  return audio;
});
