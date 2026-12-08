import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/access.dart';
import '../../l10n/app_localizations.dart';

/// Opens a lesson, or explains why it cannot be opened (SPEC §4 Flow E).
void openLesson(BuildContext context, String lessonId, LessonLock lock) {
  switch (lock) {
    case LessonLock.open:
      context.push('/lesson/$lessonId');
    case LessonLock.paywall:
      context.push('/paywall?trigger=locked_lesson');
    case LessonLock.previousLesson:
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).lessonLocked)),
        );
  }
}
