import 'package:flutter/services.dart';

import '../domain/learner.dart';
import '../domain/pack.dart';
import 'db/app_database.dart';

/// Imports the tiny development packs bundled in `assets/seed/` (one Survival
/// lesson per language) so the app is usable before the backend exists.
///
/// DEV ONLY: the seed content is unreviewed. Sprint 2 replaces this with the
/// catalog and pack download (SPEC F11); only the onboarding phrase stays
/// bundled.
Future<void> importSeedPacks(AppDatabase db, {AssetBundle? bundle}) async {
  final assets = bundle ?? rootBundle;
  for (final language in LearnerLanguage.values) {
    final lang = language.code;
    final json = await assets.loadString('assets/seed/survival_$lang.json');
    final pack = PackContent.parse(json);
    final installed = await db.installedPackVersion(pack.track.id, lang);
    if (installed == null || installed < pack.version) {
      await db.importPack(pack);
    }
  }
}

/// The phrase taught in onboarding: "as-salaamu alaykum" (SPEC §4 Flow A).
const String firstPhraseId = 'ph_0001';
