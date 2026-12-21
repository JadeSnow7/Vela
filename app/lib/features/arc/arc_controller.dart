import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/analytics/vela_analytics.dart';
import '../../core/notifications/vela_notifications.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/data/profile_repository.dart';
import 'arc_models.dart';
import 'arc_reminder_service.dart';
import 'arc_repository.dart';

final arcTimeZoneProvider = FutureProvider.autoDispose<String>((ref) async {
  if (!Platform.isAndroid && !Platform.isIOS) return 'UTC';
  try {
    final zone = await const MethodChannel('vela/journal')
        .invokeMethod<String>('timeZone');
    return zone == null || zone.isEmpty ? 'UTC' : zone;
  } on MissingPluginException {
    return 'UTC';
  } on PlatformException {
    return 'UTC';
  }
});

class ArcState {
  ArcState(this.arcs, this.turns, {this.issue, this.serverDeadline});
  final List<ReflectionArc> arcs;
  final Map<String, List<ArcTouchpoint>> turns;
  final String? issue;
  final DateTime? serverDeadline;
  ReflectionArc? get active =>
      arcs.where((a) => a.status == ArcStatus.active).firstOrNull;
  List<ReflectionArc> get archive =>
      arcs
          .where(
            (a) =>
                a.status == ArcStatus.completed ||
                a.status == ArcStatus.shelved,
          )
          .toList()
        ..sort((a, b) => b.closedAt!.compareTo(a.closedAt!));
  DateTime? get eligibleAt => serverDeadline ?? active?.nextEligibleAt;
  bool get waiting => eligibleAt?.isAfter(DateTime.now()) ?? false;
}

final arcStateProvider = NotifierProvider<ArcController, ArcState>(
  ArcController.new,
);

class ArcController extends Notifier<ArcState> {
  late ArcRepository repo;
  Map<String, dynamic>? draft;
  Timer? _boundary;
  DateTime? _serverDeadline;
  (String, int)? _deadlineFor;
  late AppLocalizations _l;
  @override
  ArcState build() {
    repo = ref.watch(arcRepositoryProvider);
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    _l = lookupAppLocalizations(
      Locale(locale.languageCode == 'zh' ? 'zh' : 'en'),
    );
    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref.onDispose(lifecycle.dispose);
    ref.onDispose(() => _boundary?.cancel());
    final initial = _cached(repo.client == null ? 'offline' : null);
    Future.microtask(() async {
      if (!ref.mounted) return;
      _reconcile(initial);
      if (repo.client != null) await refresh();
    });
    return initial;
  }

  ArcState _cached(String? issue) {
    try {
      final arcs = repo
          .cached('reflection_arcs')
          .map(ReflectionArc.fromRow)
          .toList();
      final turns = <String, List<ArcTouchpoint>>{};
      for (final row in repo.cached('arc_touchpoints')) {
        final point = ArcTouchpoint.fromRow(row);
        (turns[point.arcId] ??= []).add(point);
      }
      for (final group in turns.values) {
        group.sort((a, b) => a.step.compareTo(b.step));
      }
      final active = arcs
          .where((a) => a.status == ArcStatus.active)
          .firstOrNull;
      if (active == null || _deadlineFor != (active.id, active.step)) {
        _serverDeadline = null;
      }
      return ArcState(
        arcs,
        turns,
        issue: issue,
        serverDeadline: _serverDeadline,
      );
    } on Exception {
      return ArcState([], {}, issue: 'cache');
    } on TypeError {
      return ArcState([], {}, issue: 'cache');
    }
  }

  void _reconcile(ArcState value) {
    _boundary?.cancel();
    final at = value.eligibleAt;
    if (at != null && at.isAfter(DateTime.now())) {
      _boundary = Timer(
        at.difference(DateTime.now()),
        () => _publish(state.issue),
      );
    }
    if (value.issue != 'cache' && repo.current) {
      unawaited(
        ArcReminderService.reconcile(
          ref.read(sharedPreferencesProvider),
          value.active,
          at,
          _l,
        ),
      );
    }
  }

  Future<void> setReminder(ReflectionArc arc, int? minutes) async {
    if (minutes != null) await VelaNotifications.requestPermission();
    if (!ref.mounted ||
        !repo.current ||
        state.active?.id != arc.id ||
        state.active?.step != arc.step ||
        state.eligibleAt == null) {
      throw const ArcFailure('arc_changed');
    }
    final at = state.eligibleAt!;
    if (minutes != null &&
        !arcReminderAt(at, arc.timeZoneId, minutes).isAfter(DateTime.now())) {
      throw const ArcFailure('arc_changed');
    }
    final analytics = ref.read(velaAnalyticsProvider);
    await ArcReminderService.update(
      ref.read(sharedPreferencesProvider),
      arc,
      at,
      minutes,
      _l,
    );
    if (ref.mounted && repo.current) {
      unawaited(analytics.arcReminderChanged(arc.step, minutes != null));
    }
  }

  void _publish([String? issue]) {
    if (!ref.mounted || !repo.current) return;
    state = _cached(issue);
    _reconcile(state);
  }

  Future<void> refresh() async {
    if (repo.client == null) {
      _publish('offline');
      return;
    }
    try {
      await repo.syncFromCloud();
    } on Exception catch (e) {
      _publish(
        e is SocketException || e is TimeoutException ? 'offline' : 'sync',
      );
      return;
    }
    _publish();
  }

  Map<String, dynamic> prepare({
    required Map<String, dynamic> fields,
    required int step,
    String? arcId,
  }) {
    final old = draft;
    // Locale and time zone participate in the backend fingerprint. Freeze them for retries.
    if (old != null &&
        old['step'] == step &&
        (arcId == null || old['arcId'] == arcId) &&
        fields.entries
            .where((e) => e.key != 'locale' && e.key != 'timeZoneId')
            .every((e) => old[e.key] == e.value)) {
      return old;
    }
    return draft = {
      'action': 'submit',
      'arcId': arcId ?? const Uuid().v4(),
      'requestId': const Uuid().v4(),
      'step': step,
      ...fields,
    };
  }

  Future<String> submit(Map<String, dynamic> body) async {
    final analytics = ref.read(velaAnalyticsProvider);
    final days = state.active?.daysSincePrev(DateTime.now());
    try {
      final result = await repo.submit(body);
      if (!ref.mounted || !repo.current) {
        throw const ArcFailure('account_changed');
      }
      draft = null;
      _publish();
      final step = result.point.step, payload = result.point.payload;
      if (!result.replay) {
        if (step == 1) {
          unawaited(
            analytics.arcCreated(
              (body['selfContext'] as String?)?.isNotEmpty == true,
            ),
          );
        }
        if (payload != null) {
          unawaited(
            analytics.arcTouchpointCompleted(
              step,
              days,
              payload.citations.length,
              payload.limitedContext,
            ),
          );
        }
        if (result.arc.status == ArcStatus.completed ||
            result.arc.status == ArcStatus.crisisLocked) {
          unawaited(
            analytics.arcClosed(
              result.arc.status == ArcStatus.completed
                  ? 'completed'
                  : 'crisis_locked',
              result.arc.step,
              null,
            ),
          );
        }
      }
      if (result.replay) await refresh();
      return result.arc.id;
    } on ArcFailure catch (e) {
      if (!ref.mounted) rethrow;
      if (e.code == "offline") _publish("offline");
      if (e.code == 'cooldown' && e.nextEligibleAt != null) {
        _deadlineFor = (body['arcId'] as String, (body['step'] as int) - 1);
        _serverDeadline = e.nextEligibleAt;
        _publish();
      } else if (const {
            'wrong_step',
            'arc_closed',
            'active_arc_exists',
            'arc_changed',
            'not_found',
            'request_conflict',
          }.contains(e.code) ||
          body['step'] == 1) {
        await refresh();
      }
      rethrow;
    } on Exception {
      _publish('sync');
      rethrow;
    }
  }

  Future<void> closeOrRate(
    ReflectionArc arc, {
    ArcClosureFeedback? feedback,
    String? note,
  }) async {
    final analytics = ref.read(velaAnalyticsProvider);
    try {
      await repo.update(arc.id, feedback: feedback, note: note);
    } on ArcFailure catch (e) {
      if (const {
        'not_active',
        'not_completed',
        'feedback_conflict',
      }.contains(e.code)) {
        await refresh();
      }
      rethrow;
    }
    if (!ref.mounted || !repo.current) return;
    _publish();
    if (feedback == null) {
      if (draft?['arcId'] == arc.id) draft = null;
      unawaited(analytics.arcClosed('shelved', arc.step, null));
    }
    await refresh();
  }
}
