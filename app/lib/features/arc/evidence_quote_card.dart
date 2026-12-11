import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'arc_models.dart';

class EvidenceQuoteCard extends StatelessWidget {
  const EvidenceQuoteCard(this.citation, {super.key});
  final ArcCitation citation;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), theme = Theme.of(context);
    final journal = citation.sourceType == 'journal';
    final source = journal
        ? l.arcJournalSource
        : citation.sourceType == 'arc_turn'
        ? l.arcTurnSource
        : l.arcProfileSource;
    final date = DateFormat.yMMMd(l.localeName)
        .format(DateTime.parse(citation.dateKey));
    return Card(
      child: InkWell(
        onTap: journal
            ? () => context.push('/journal/${citation.refId}')
            : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('$source · $date', style: theme.textTheme.labelMedium),
              const SizedBox(height: 4),
              Text(citation.excerpt),
            ],
          ),
        ),
      ),
    );
  }
}
