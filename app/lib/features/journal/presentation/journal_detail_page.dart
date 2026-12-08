import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'journal_controller.dart';
import 'widgets/entry_feedback.dart';

class JournalDetailPage extends ConsumerWidget {
  const JournalDetailPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(journalProvider);
    final entry = entries.asData?.value.where((e) => e.id == id).firstOrNull;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 12,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BackButton(
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/past'),
              ),
            ),
            if (entries.hasError)
              const JournalReadError()
            else if (entry == null)
              Text(l.missingEntry)
            else ...[
              Text(
                DateFormat.yMMMd(l.localeName)
                    .format(DateTime.parse(entry.localDateKey)),
                style: text.headlineLarge,
              ),
              if (entry.moods.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 12,
                    children: [
                      for (final mood in entry.moods)
                        Text(l.journalMood(mood.name), style: text.labelMedium),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              SelectableText(entry.content, style: text.bodyLarge),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              EntryFeedback(entry),
            ],
          ],
        ),
      ),
    );
  }
}
