import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../journal/domain/journal_entry.dart';
import '../journal/presentation/journal_controller.dart';
import '../journal/presentation/widgets/entry_feedback.dart';
import '../onboarding/presentation/onboarding_controller.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final profile = ref.watch(userProfileProvider);
    final journal = ref.watch(journalProvider);
    final entry = journal.asData?.value
        .where((e) => e.localDateKey == journalDateKey(now))
        .firstOrNull;
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(inset, 32, inset, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    DateFormat('dd', locale).format(now),
                    style: text.displayMedium,
                  ),
                ),
                IconButton(
                  tooltip: l.openProfile,
                  onPressed: () => context.push('/profile-card'),
                  icon: const Icon(Icons.account_circle_outlined),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat.MMMM(locale).addPattern('EEEE', ' · ').format(now),
              style: text.labelMedium,
            ),
            const SizedBox(height: 24),
            if (journal.hasError)
              const JournalReadError()
            else if (entry == null) ...[
              Text(l.journalPrompt, style: text.bodyLarge),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.push('/journal/new'),
                child: Text(l.writeEntry),
              ),
            ] else ...[
              EntryFeedback(entry, key: ValueKey(entry.id)),
              TextButton(
                onPressed: () => context.push('/journal/${entry.id}'),
                child: Text(l.viewEntry),
              ),
              OutlinedButton(
                onPressed: () => context.push('/journal/new'),
                child: Text(l.writeAnother),
              ),
            ],
            if (profile != null) ...[
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 12),
              Text(l.visionHeading, style: text.labelMedium),
              const SizedBox(height: 8),
              Text(profile.vision90Days, style: text.titleLarge),
            ],
          ],
        ),
      ),
    );
  }
}
