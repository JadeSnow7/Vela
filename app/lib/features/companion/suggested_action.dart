import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tarot/data/tarot_repository.dart';

class SuggestedAction extends ConsumerStatefulWidget {
  const SuggestedAction(this.type, this.id, this.text, {super.key});
  final String type, id, text;
  @override
  ConsumerState<SuggestedAction> createState() => _SuggestedActionState();
}

class _SuggestedActionState extends ConsumerState<SuggestedAction> {
  bool adding = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final actions = ref.watch(tarotActionsProvider);
    final added =
        actions.value?.any(
          (a) =>
              a.sourceId == widget.id &&
              a.sourceType == widget.type &&
              a.text == widget.text,
        ) ??
        false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.text),
        const SizedBox(height: 8),
        if (actions.hasError)
          TextButton(
            onPressed: () => ref.invalidate(tarotActionsProvider),
            child: Text('${l.syncFailure} ${l.retryJournal}'),
          )
        else
          OutlinedButton(
            onPressed: added || adding || actions.isLoading
                ? null
                : () async {
                    setState(() => adding = true);
                    try {
                      await ref
                          .read(tarotRepositoryProvider)
                          .addAction(
                            widget.text,
                            sourceId: widget.id,
                            sourceType: widget.type,
                          );
                      if (!mounted) return;
                      ref.invalidate(tarotActionsProvider);
                      developer.Timeline.instantSync(
                        'tomorrow_action_added',
                        arguments: {'source': widget.type},
                      );
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(l.syncFailure)));
                      }
                    } finally {
                      if (mounted) setState(() => adding = false);
                    }
                  },
            child: Text(added ? l.addedTomorrow : l.addTomorrow),
          ),
      ],
    );
  }
}
