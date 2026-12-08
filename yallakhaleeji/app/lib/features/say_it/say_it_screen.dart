import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// "Say it for me" (SPEC F6) needs the `/translate` and `/stt` functions,
/// which arrive in sprint 4. Until then this tab shows the state a learner
/// sees whenever the service cannot be reached.
class SayItScreen extends StatelessWidget {
  const SayItScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sayItForMe)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 72,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.sayItNeedsInternet,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
