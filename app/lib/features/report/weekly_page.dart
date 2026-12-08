import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../core/supabase/vela_supabase.dart';
import '../../l10n/app_localizations.dart';
import '../companion/suggested_action.dart';
import '../journal/domain/journal_entry.dart';
import '../journal/presentation/journal_controller.dart';

class ReportWeek {
  ReportWeek(DateTime end)
    : end = DateTime(end.year, end.month, end.day),
      start = DateTime(end.year, end.month, end.day - 6);
  final DateTime start, end;
  String get startKey => journalDateKey(start);
  String get endKey => journalDateKey(end);
  bool contains(String key) =>
      key.compareTo(startKey) >= 0 && key.compareTo(endKey) <= 0;
}

typedef WeekOverview = ({int days, String? summary});
final weekOverviewProvider = FutureProvider.autoDispose
    .family<WeekOverview, String>((ref, endKey) async {
      final week = ReportWeek(DateTime.parse(endKey));
      final entries = ref.watch(journalProvider).requireValue;
      final cloud = ref.watch(velaSupabaseProvider);
      if (cloud == null) {
        return (
          days: entries
              .where((e) => !e.crisisTriggered && week.contains(e.localDateKey))
              .map((e) => e.localDateKey)
              .toSet()
              .length,
          summary: null,
        );
      }
      // Other devices may have written entries that aren't in this device's timeline.
      final days = <String>{};
      for (var offset = 0; ; offset += 500) {
        final page = await cloud
            .from('journal_entries')
            .select('local_date_key')
            .eq('crisis_triggered', false)
            .gte('local_date_key', week.startKey)
            .lte('local_date_key', week.endKey)
            .order('id')
            .range(offset, offset + 499);
        days.addAll(page.map((r) => r['local_date_key'] as String));
        if (page.length < 500) break;
      }
      final cached = await cloud
          .from('weekly_reports')
          .select('summary')
          .eq('week_start_date', week.startKey)
          .maybeSingle();
      return (days: days.length, summary: cached?['summary'] as String?);
    });

typedef _WeekRequest = ({String end, String locale});
Future<Map<String, dynamic>?> _fetch(
  SupabaseClient client,
  ReportWeek week,
  String locale,
  bool refresh,
) async {
  final response = await client.functions.invoke(
    'weekly-report',
    body: {
      'weekStartDate': week.startKey,
      'weekEndDate': week.endKey,
      'locale': locale,
      'forceRefresh': refresh,
      'startOffsetMinutes': week.start.timeZoneOffset.inMinutes,
      'endOffsetMinutes': DateTime(
        week.end.year,
        week.end.month,
        week.end.day + 1,
      ).timeZoneOffset.inMinutes,
    },
  );
  return response.data['report'] as Map<String, dynamic>?;
}

final _report = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, _WeekRequest>((ref, r) async {
      final cloud = ref.watch(velaSupabaseProvider)!;
      return _fetch(cloud, ReportWeek(DateTime.parse(r.end)), r.locale, false);
    });
final _history = FutureProvider.autoDispose((ref) async {
  final cloud = ref.watch(velaSupabaseProvider)!;
  final rows = <Map<String, dynamic>>[];
  for (var offset = 0; ; offset += 500) {
    final page = await cloud
        .from('weekly_reports')
        .select('week_start_date,week_end_date')
        .order('week_start_date', ascending: false)
        .range(offset, offset + 499);
    rows.addAll(page);
    if (page.length < 500) return rows;
  }
});

class WeeklyPage extends ConsumerStatefulWidget {
  const WeeklyPage({super.key});
  @override
  ConsumerState<WeeklyPage> createState() => _WeeklyPageState();
}

class _WeeklyPageState extends ConsumerState<WeeklyPage> {
  final today = ReportWeek(DateTime.now());
  late ReportWeek week = today;
  bool updating = false;
  String? error;
  Future<void> update(_WeekRequest request) async {
    final l = AppLocalizations.of(context);
    setState(() {
      updating = true;
      error = null;
    });
    try {
      await _fetch(ref.read(velaSupabaseProvider)!, week, request.locale, true);
      if (!mounted) return;
      ref.invalidate(_report(request));
      ref.invalidate(_history);
      ref.invalidate(weekOverviewProvider(week.endKey));
      developer.Timeline.instantSync('weekly_report_updated');
    } on FunctionException catch (e) {
      if (mounted) {
        setState(
          () => error = e.details is Map && e.details['code'] == 'refresh_limit'
              ? l.weekRefreshLimit
              : e.status == 429
              ? l.reflectionLimit
              : e.status == 409
              ? l.reflectionInProgress
              : l.syncFailure,
        );
      }
    } catch (_) {
      if (mounted) setState(() => error = l.syncFailure);
    } finally {
      if (mounted) setState(() => updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), text = Theme.of(context).textTheme;
    final request = (end: week.endKey, locale: l.localeName);
    final cloud = ref.watch(velaSupabaseProvider);
    final fmt = DateFormat.yMMMd(l.localeName);
    String range(ReportWeek w) =>
        '${fmt.format(w.start)} – ${fmt.format(w.end)}';
    if (cloud != null) {
      ref.listen(_report(request), (previous, next) {
        if (next.hasValue && previous?.hasValue != true) {
          ref.invalidate(_history);
          ref.invalidate(weekOverviewProvider(week.endKey));
          final report = next.value;
          if (report != null) {
            unawaited(
              ref
                  .read(velaAnalyticsProvider)
                  .weeklyReportViewed(
                    report['journal_days'] as int,
                    report['limited_material'] as bool,
                  ),
            );
          }
        }
      });
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.weeklyTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(range(week), style: text.labelMedium),
            const SizedBox(height: 12),
            if (cloud == null)
              Text(l.cloudReflection)
            else ...[
              ...ref
                  .watch(_report(request))
                  .when(
                    loading: () => [const LinearProgressIndicator()],
                    error: (_, _) => [
                      TextButton(
                        onPressed: () => ref.invalidate(_report(request)),
                        child: Text('${l.syncFailure} ${l.retryJournal}'),
                      ),
                    ],
                    data: (r) => [
                      WeekFacts(
                        r?['journal_days'] ?? 0,
                        r?['tarot_count'] ?? 0,
                        limited: r?['limited_material'] == true,
                      ),
                      if (r == null) ...[
                        Text(l.weekEmpty),
                        FilledButton(
                          onPressed: () async {
                            await context.push('/journal/new');
                            if (mounted) ref.invalidate(_report(request));
                          },
                          child: Text(l.writeEntry),
                        ),
                      ] else ...[
                        Text(r['summary']),
                        const SizedBox(height: 16),
                        for (final change in r['changes']) ...[
                          const Divider(),
                          Text(change['title'], style: text.titleLarge),
                          Text(change['description']),
                          for (final c in change['citations'])
                            WeeklyCitation(
                              c['journalId'],
                              c['localDateKey'],
                              c['excerpt'],
                            ),
                        ],
                        const SizedBox(height: 20),
                        Text(l.weekAction, style: text.titleLarge),
                        SuggestedAction(
                          'weekly_report',
                          r['id'],
                          r['next_week_action'],
                        ),
                        const Divider(),
                        if (error != null) Text(error!),
                        if (updating) const LinearProgressIndicator(),
                        if (r['refresh_count'] >= 2)
                          Text(l.weekRefreshLimit)
                        else
                          TextButton(
                            onPressed: updating ? null : () => update(request),
                            child: Text(l.updateWeek),
                          ),
                      ],
                    ],
                  ),
              ...ref
                  .watch(_history)
                  .when(
                    loading: () => [],
                    error: (_, _) => [
                      TextButton(
                        onPressed: () => ref.invalidate(_history),
                        child: Text('${l.syncFailure} ${l.retryJournal}'),
                      ),
                    ],
                    data: (rows) {
                      final choices = {
                        today.endKey,
                        ...rows.map((r) => r['week_end_date'] as String),
                      }..remove(week.endKey);
                      return [
                        if (choices.isNotEmpty) ...[
                          const Divider(),
                          Text(l.previousWeeks, style: text.titleLarge),
                          for (final key in choices)
                            TextButton(
                              onPressed: updating
                                  ? null
                                  : () => setState(() {
                                      week = ReportWeek(DateTime.parse(key));
                                      error = null;
                                    }),
                              child: Text(
                                range(ReportWeek(DateTime.parse(key))),
                              ),
                            ),
                        ],
                      ];
                    },
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

class WeekFacts extends StatelessWidget {
  const WeekFacts(this.days, this.draws, {required this.limited, super.key});
  final int days, draws;
  final bool limited;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.weekCounts(days, draws), style: t.titleLarge),
        const SizedBox(height: 16),
        if (limited) Text(l.limitedWeek, style: t.labelMedium),
      ],
    );
  }
}

class WeeklyCitation extends StatelessWidget {
  const WeeklyCitation(this.id, this.date, this.excerpt, {super.key});
  final String id, date, excerpt;
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: ListTile(
      title: Text(
        DateFormat.yMMMd(AppLocalizations.of(context).localeName)
            .format(DateTime.parse(date)),
      ),
      subtitle: Text(excerpt),
      onTap: () => context.push('/journal/$id'),
    ),
  );
}
