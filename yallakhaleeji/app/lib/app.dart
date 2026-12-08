import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/settings.dart';
import 'domain/learner.dart';
import 'l10n/app_localizations.dart';

class YallaApp extends ConsumerWidget {
  const YallaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      routerConfig: ref.watch(routerProvider),
      // Null follows the phone's locale until the learner picks a language.
      // Changing it re-renders every screen in place, with no restart, and
      // flips the layout direction for Urdu (SPEC F1, §12).
      locale: language == null ? null : Locale(language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final active =
            LearnerLanguage.fromCode(
              Localizations.localeOf(context).languageCode,
            ) ??
            LearnerLanguage.en;
        return Theme(data: buildTheme(active), child: child!);
      },
    );
  }
}
