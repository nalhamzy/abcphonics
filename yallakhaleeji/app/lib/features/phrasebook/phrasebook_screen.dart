import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../common/labels.dart';
import '../common/phrase_card.dart';
import '../shell/app_shell.dart';

/// The offline phrasebook (SPEC F7), grouped by category. Search matches the
/// meaning, the pronunciation spelling and the Latin-letter pronunciation.
class PhrasebookScreen extends ConsumerStatefulWidget {
  const PhrasebookScreen({super.key});

  @override
  ConsumerState<PhrasebookScreen> createState() => _PhrasebookScreenState();
}

class _PhrasebookScreenState extends ConsumerState<PhrasebookScreen> {
  String _query = '';

  bool _matches(PhraseView phrase) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return phrase.translation.toLowerCase().contains(q) ||
        phrase.pronunciation.toLowerCase().contains(q) ||
        phrase.latin.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = ref.watch(phrasebookProvider).value ?? const <PhraseView>[];
    final phrases = all.where(_matches).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabPhrasebook)),
      floatingActionButton: const SayItFab(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: l10n.phrasebookSearch,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Expanded(
            child: phrases.isEmpty
                ? Center(
                    child: Text(
                      l10n.phrasebookEmpty,
                      style: theme.textTheme.titleMedium,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: phrases.length,
                    itemBuilder: (context, i) {
                      final phrase = phrases[i];
                      final newCategory =
                          i == 0 || phrases[i - 1].category != phrase.category;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (newCategory)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 8,
                              ),
                              child: Semantics(
                                header: true,
                                child: Text(
                                  categoryLabel(l10n, phrase.category!),
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            ),
                          PhraseCard(phrase),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
