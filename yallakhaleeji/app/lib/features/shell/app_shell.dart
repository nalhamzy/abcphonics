import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The five bottom tabs (SPEC §3). Each tab keeps its own navigation state.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_rounded),
            label: l10n.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_rounded),
            label: l10n.tabLearn,
          ),
          NavigationDestination(
            icon: const Icon(Icons.translate_rounded),
            label: l10n.tabSayIt,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_rounded),
            label: l10n.tabPhrasebook,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_rounded),
            label: l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}

/// The floating "Say it for me" button on Home and Phrasebook (SPEC §3).
class SayItFab extends StatelessWidget {
  const SayItFab({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    // Home and Phrasebook are alive at the same time (one per tab), so
    // the default shared hero tag would collide on every route push.
    heroTag: null,
    onPressed: () => context.go('/say'),
    icon: const Icon(Icons.translate_rounded),
    label: Text(AppLocalizations.of(context).sayItForMe),
  );
}
