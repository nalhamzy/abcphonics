import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings.dart';
import '../../domain/learner.dart';
import '../../l10n/app_localizations.dart';
import '../common/labels.dart';

/// Profile and settings (SPEC F1, F12). Language, job and country can be
/// changed at any time; a language change re-renders the whole app at once.
/// Company code, storage, privacy and account deletion come with the
/// features they belong to (sprints 2 and 5).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _SettingTile(
                  icon: Icons.language_rounded,
                  title: l10n.profileLanguage,
                  value: settings.language?.nativeName ?? '',
                  onTap: () => _pick<LearnerLanguage>(
                    context,
                    title: l10n.profileLanguage,
                    values: LearnerLanguage.values,
                    selected: settings.language,
                    label: (v) => v.nativeName,
                    onPicked: notifier.setLanguage,
                  ),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.work_rounded,
                  title: l10n.profileJob,
                  value: settings.job?.label(l10n) ?? '',
                  onTap: () => _pick<Job>(
                    context,
                    title: l10n.profileJob,
                    values: Job.values,
                    selected: settings.job,
                    label: (v) => v.label(l10n),
                    onPicked: notifier.setJob,
                  ),
                ),
                const Divider(height: 1),
                _SettingTile(
                  icon: Icons.place_rounded,
                  title: l10n.profileCountry,
                  value: settings.country?.label(l10n) ?? '',
                  onTap: () => _pick<Country>(
                    context,
                    title: l10n.profileCountry,
                    values: Country.values,
                    selected: settings.country,
                    label: (v) => v.label(l10n),
                    onPicked: notifier.setCountry,
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.text_fields_rounded),
                  title: Text(l10n.showArabic),
                  value: settings.showArabic,
                  onChanged: notifier.setShowArabic,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push('/paywall?trigger=profile'),
            icon: const Icon(Icons.lock_open_rounded),
            label: Text(l10n.profileUpgrade),
          ),
        ],
      ),
    );
  }

  Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required T? selected,
    required String Function(T) label,
    required Future<void> Function(T) onPicked,
  }) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            for (final value in values)
              ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(label(value)),
                selected: value == selected,
                trailing: value == selected
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(context).pop(value),
              ),
          ],
        ),
      ),
    );
    if (picked != null) await onPicked(picked);
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 64,
    leading: Icon(icon),
    title: Text(title),
    subtitle: value.isEmpty ? null : Text(value),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
