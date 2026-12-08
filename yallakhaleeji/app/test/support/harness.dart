import 'dart:io';

import 'package:drift/native.dart';
import 'package:yallakhaleeji/data/audio.dart';
import 'package:yallakhaleeji/data/db/app_database.dart';
import 'package:yallakhaleeji/domain/learner.dart';
import 'package:yallakhaleeji/domain/pack.dart';

/// An in-memory database with the bundled seed packs imported.
Future<AppDatabase> seededDatabase() async {
  final db = AppDatabase(NativeDatabase.memory());
  for (final language in LearnerLanguage.values) {
    await db.importPack(
      PackContent.parse(
        File('assets/seed/survival_${language.code}.json').readAsStringSync(),
      ),
    );
  }
  return db;
}

/// Records what would have been played.
class FakePhraseAudio implements PhraseAudio {
  final List<(String, bool)> played = [];

  @override
  bool canPlay(PhraseView phrase) => phrase.audio.isNotEmpty;

  @override
  Future<void> play(PhraseView phrase, {bool slow = false}) async =>
      played.add((phrase.id, slow));
}
