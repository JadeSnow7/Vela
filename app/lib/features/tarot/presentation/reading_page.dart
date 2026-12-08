import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../data/tarot_repository.dart';
import '../domain/tarot_reading.dart';
import 'tarot_labels.dart';

class ReadingPage extends ConsumerStatefulWidget {
  const ReadingPage(this.id, {super.key, this.generate = false});
  final String id;
  final bool generate;
  @override
  ConsumerState<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends ConsumerState<ReadingPage> {
  bool busy = false, adding = false;
  String? error;
  @override
  void initState() {
    super.initState();
    if (widget.generate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) generate();
      });
    }
  }

  Future<void> generate() async {
    if (busy) return;
    final l = AppLocalizations.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final repo = ref.read(tarotRepositoryProvider);
      final draws = await ref.read(tarotHistoryProvider.future);
      if (!mounted) return;
      final draw = draws.firstWhere((r) => r.id == widget.id);
      if (draw.crisis) {
        context.replace('/crisis-support');
        return;
      }
      if (draw.deep != null) return;
      if (repo.client == null) {
        setState(() => error = l.cloudNeeded);
        return;
      }
      final crisis = await repo.generate(
        draw,
        l.localeName,
        ref.read(userProfileProvider),
      );
      if (!mounted) return;
      ref.invalidate(tarotHistoryProvider);
      ref.invalidate(entitlementsProvider);
      if (crisis) {
        context.replace('/crisis-support');
        return;
      }
      developer.Timeline.instantSync(
        'tarot_reading_completed',
        arguments: {'spread': draw.spread},
      );
    } on FunctionException catch (e) {
      if (!mounted) return;
      ref.invalidate(entitlementsProvider);
      if (e.status == 402) {
        context.replace('/tarot/unlock');
        return;
      }
      setState(
        () => error = switch (e.status) {
          429 => l.dailyLimit,
          409 => l.readingInProgress,
          502 => l.modelFailure,
          _ => l.syncFailure,
        },
      );
    } catch (_) {
      if (mounted) setState(() => error = l.syncFailure);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> addAction(TarotReading r) async {
    setState(() => adding = true);
    try {
      await ref
          .read(tarotRepositoryProvider)
          .addAction(r.deep!.optionalAction, readingId: r.id);
      if (mounted) ref.invalidate(tarotActionsProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).syncFailure)),
        );
      }
    } finally {
      if (mounted) setState(() => adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), t = Theme.of(context).textTheme;
    final history = ref.watch(tarotHistoryProvider);
    final actions = ref.watch(tarotActionsProvider);
    final r = history.asData?.value.where((r) => r.id == widget.id).firstOrNull;
    final title = r == null
        ? ''
        : r.cards.length == 1
        ? r.cards.first.card.name(l)
        : l.threeReading;
    final deep = r?.deep;
    final added =
        actions.asData?.value.any((a) => a.sourceId == widget.id) ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            if (history.hasError)
              TextButton(
                onPressed: () => ref.invalidate(tarotHistoryProvider),
                child: Text('${l.syncFailure} ${l.retryJournal}'),
              )
            else if (r == null) ...[
              if (history.isLoading)
                const LinearProgressIndicator()
              else
                Text(l.tarotMissing),
            ] else if (r.crisis)
              TextButton(
                onPressed: () => context.replace('/crisis-support'),
                child: Text(l.crisisHeading),
              )
            else ...[
              if (r.question.isNotEmpty)
                Text(r.question, style: t.headlineLarge),
              if (error != null) ...[
                Text(error!),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: busy ? null : generate,
                    child: Text(l.retryJournal),
                  ),
                ),
              ],
              if (r.cards.length == 3)
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Chip(
                        label: Text(
                          '${slotLabel(l, i)} · ${cardLabel(l, r.cards[i])}',
                          softWrap: true,
                        ),
                      ),
                  ],
                ),
              if (deep == null) ...[
                for (final c in r.cards) ...[
                  const SizedBox(height: 16),
                  Text(cardLabel(l, c), style: t.titleLarge),
                  Text(c.card.meaning(l, c.reversed)),
                ],
                const SizedBox(height: 24),
                if (busy) ...[
                  const LinearProgressIndicator(),
                  Text(l.readingBusy),
                ] else if (error == null) ...[
                  FilledButton(
                    onPressed: generate,
                    child: Text(
                      error != null
                          ? l.retryJournal
                          : r.cards.length == 1
                          ? l.readOne
                          : l.readThree,
                    ),
                  ),
                ],
              ] else ...[
                const SizedBox(height: 24),
                Text(l.journalCitations, style: t.titleLarge),
                if (deep.citations.isEmpty) ...[
                  Text(deep.noMemoryNote!),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => context.push('/journal/new'),
                      child: Text(l.writeEntry),
                    ),
                  ),
                ] else
                  for (final citation in deep.citations)
                    Card(
                      elevation: 0,
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      child: ListTile(
                        title: Text(
                          DateFormat.yMMMd(l.localeName)
                              .format(DateTime.parse(citation.localDateKey)),
                        ),
                        subtitle: Text(citation.excerpt),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            context.push('/journal/${citation.journalId}'),
                      ),
                    ),
                const SizedBox(height: 20),
                Text(l.readingSummary, style: t.titleLarge),
                Text(deep.summary),
                const SizedBox(height: 20),
                Text(l.chartMonth, style: t.titleLarge),
                Text(deep.monthPerspective),
                const SizedBox(height: 20),
                const Divider(),
                Text(l.readingAction, style: t.titleLarge),
                Text(deep.optionalAction),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: added || adding ? null : () => addAction(r),
                  child: Text(added ? l.addedTomorrow : l.addTomorrow),
                ),
                FilledButton(
                  onPressed: () => context.push('/companion/tarot/${r.id}'),
                  child: Text(l.followUp),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
