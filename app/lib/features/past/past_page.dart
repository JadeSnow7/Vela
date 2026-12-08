import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../l10n/app_localizations.dart';
import '../journal/presentation/journal_controller.dart';
import '../journal/presentation/widgets/entry_feedback.dart';

class PastPage extends ConsumerWidget {
  const PastPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final journal = ref.watch(journalProvider);
    if (journal.hasError) {
      return const Scaffold(
        body: SafeArea(child: Center(child: JournalReadError())),
      );
    }
    final entries = journal.requireValue;
    if (entries.isEmpty) return Scaffold(body: EmptyState(l.pastEmpty));
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 24,
          ),
          itemCount: entries.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              onTap: () => context.push('/journal/${entry.id}'),
              title: Text(
                DateFormat.yMMMd(l.localeName)
                    .format(DateTime.parse(entry.localDateKey)),
                style: text.titleLarge,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.moods.isNotEmpty)
                    Text(
                      entry.moods.map((m) => l.journalMood(m.name)).join(' · '),
                      style: text.labelMedium,
                    ),
                  Text(
                    entry.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
