import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/journal_entry.dart';
import '../journal_controller.dart';

class EntryFeedback extends ConsumerStatefulWidget {
  const EntryFeedback(this.entry, {super.key});
  final JournalEntry entry;
  @override
  ConsumerState<EntryFeedback> createState() => _EntryFeedbackState();
}

class _EntryFeedbackState extends ConsumerState<EntryFeedback> {
  bool busy = false;
  bool failed = false;

  Future<void> toggle() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      await ref
          .read(journalProvider.notifier)
          .toggleMicroAction(widget.entry.id);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entry.crisisTriggered) ...[
          Text(l.crisisCare, style: text.bodyLarge),
          TextButton(
            onPressed: () => context.push('/crisis-support'),
            child: Text(l.openSupport),
          ),
        ] else if (entry.affirmation != null) ...[
          Text(l.affirmationHeading, style: text.labelMedium),
          const SizedBox(height: 8),
          Text(entry.affirmation!, style: text.titleLarge),
          const SizedBox(height: 16),
          Text(l.actionHeading, style: text.labelMedium),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: entry.microActionDone,
            onChanged: busy ? null : (_) => toggle(),
            title: Text(entry.microAction!),
          ),
          if (failed)
            Text(
              l.journalStorageError,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ],
    );
  }
}

class JournalReadError extends ConsumerWidget {
  const JournalReadError({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.journalReadError),
        TextButton(
          onPressed: () => ref.invalidate(journalProvider),
          child: Text(l.retryJournal),
        ),
      ],
    );
  }
}
