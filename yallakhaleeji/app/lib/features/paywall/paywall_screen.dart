import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics.dart';
import '../../l10n/app_localizations.dart';

/// The paywall (SPEC §4 Flow E, §10): Lifetime (highlighted) and the 7-day
/// pass. Prices come from Google Play, and purchasing is wired up with Play
/// Billing and `/billing/verify` in sprint 5; until then the screen says so
/// rather than showing a button that does nothing.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, required this.trigger});

  /// What opened the paywall: `locked_lesson`, `limit_reached` or `profile`.
  final String trigger;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  @override
  void initState() {
    super.initState();
    ref
        .read(analyticsProvider)
        .track(AnalyticsEvent.paywallViewed(widget.trigger));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.closeLabel,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.paywallTitle,
              style: theme.textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 20),
          _ProductCard(
            icon: Icons.all_inclusive_rounded,
            title: l10n.paywallLifetime,
            body: l10n.paywallLifetimeBody,
            highlighted: true,
          ),
          const SizedBox(height: 12),
          _ProductCard(
            icon: Icons.calendar_today_rounded,
            title: l10n.paywallWeek,
            body: l10n.paywallWeekBody,
          ),
          const SizedBox(height: 20),
          Text(
            l10n.paywallUnavailable,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.icon,
    required this.title,
    required this.body,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: highlighted ? scheme.primaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: highlighted ? scheme.primary : scheme.outlineVariant,
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, size: 36, color: scheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(body, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
