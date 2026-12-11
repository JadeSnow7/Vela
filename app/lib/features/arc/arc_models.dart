import 'package:timezone/timezone.dart' as tz;

import '../bazi/true_solar_time.dart';

enum ArcClosureFeedback {
  clearer('clearer'),
  lighter('lighter'),
  stillThinking('still_thinking'),
  notHelpful('not_helpful');

  const ArcClosureFeedback(this.tag);
  final String tag;
  static ArcClosureFeedback parse(String tag) => values.firstWhere(
    (v) => v.tag == tag,
    orElse: () => throw const FormatException('Invalid closure feedback'),
  );
}

enum ArcStatus { active, completed, shelved, crisisLocked }

DateTime nextArcEligibleAt(
  String timeZoneId,
  String lastStepLocalDate,
  DateTime lastStepAt,
) {
  ensureTimeZonesInitialized();
  final day = DateTime.parse(lastStepLocalDate);
  final zone = tz.getLocation(timeZoneId);
  final midnight = tz.TZDateTime(zone, day.year, day.month, day.day + 1);
  // Midnight can repeat. The instant following the previous day selects its first occurrence.
  final boundary = tz.TZDateTime(
    zone,
    day.year,
    day.month,
    day.day,
    23,
    59,
    59,
    999,
    999,
  ).add(const Duration(microseconds: 1));
  final nextDay = boundary.isBefore(midnight) ? boundary : midnight;
  final eightHours = lastStepAt.toUtc().add(const Duration(hours: 8));
  return (nextDay.isAfter(eightHours) ? nextDay : eightHours).toUtc();
}

class ReflectionArc {
  ReflectionArc.fromRow(Map<String, dynamic> row)
    : id = row['id'] as String,
      topic = row['topic'] as String,
      selfContext = row['self_context'] as String?,
      timeZoneId = row['time_zone_id'] as String,
      step = row['last_completed_step'] as int,
      status = switch (row['status']) {
        'active' => ArcStatus.active,
        'completed' => ArcStatus.completed,
        'shelved' => ArcStatus.shelved,
        'crisis_locked' => ArcStatus.crisisLocked,
        _ => throw const FormatException('Invalid arc status'),
      },
      lastStepLocalDate = row['last_step_local_date'] as String?,
      lastStepAt = _instant(row['last_step_at']),
      closedAt = _instant(row['closed_at']),
      feedback = row['closure_feedback'] == null
          ? null
          : ArcClosureFeedback.parse(row['closure_feedback'] as String) {
    if (step < 0 ||
        step > 4 ||
        (step == 0) != (lastStepAt == null) ||
        (step == 0) != (lastStepLocalDate == null) ||
        (status == ArcStatus.active) != (closedAt == null) ||
        (status == ArcStatus.active && step == 4)) {
      throw const FormatException('Invalid Arc progress');
    }
    if (lastStepLocalDate != null) DateTime.parse(lastStepLocalDate!);
    ensureTimeZonesInitialized();
    tz.getLocation(timeZoneId);
  }
  final String id, topic, timeZoneId;
  final String? selfContext, lastStepLocalDate;
  final int step;
  final ArcStatus status;
  final DateTime? lastStepAt, closedAt;
  final ArcClosureFeedback? feedback;
  DateTime? get nextEligibleAt => status == ArcStatus.active && step > 0
      ? nextArcEligibleAt(timeZoneId, lastStepLocalDate!, lastStepAt!)
      : null;
  int? daysSincePrev(DateTime instant) {
    if (lastStepLocalDate == null) return null;
    ensureTimeZonesInitialized();
    final now = tz.TZDateTime.from(instant, tz.getLocation(timeZoneId));
    return DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.parse('${lastStepLocalDate}T00:00:00Z')).inDays;
  }
}

DateTime? _instant(Object? value) =>
    value == null ? null : DateTime.parse(value as String).toUtc();

class ArcTouchpoint {
  ArcTouchpoint.fromRow(Map<String, dynamic> row)
    : id = row['id'] as String,
      arcId = row['arc_id'] as String,
      step = row['step_number'] as int,
      userInput = row['user_input'] as String,
      payload = row['ai_payload'] == null
          ? null
          : ArcAiPayload.fromJson(row['ai_payload']) {
    if (step < 1 || step > 4 || payload != null && payload!.step != step) {
      throw const FormatException('Invalid touchpoint step');
    }
  }
  final String id, arcId, userInput;
  final int step;
  final ArcAiPayload? payload;
}

class ArcAiPayload {
  ArcAiPayload.fromJson(Map<String, dynamic> json)
    : step = json['step'] as int,
      reflection = json['reflection'] as String,
      question = json['question'] as String?,
      suggestedAction = json['suggestedAction'] as String?,
      limitedContext = json['limitedContext'] as bool,
      limitedContextNote = json['limitedContextNote'] as String?,
      citations = (json['citations'] as List)
          .cast<Map<String, dynamic>>()
          .map(ArcCitation.fromJson)
          .toList() {
    if (json['schemaVersion'] != 1) {
      throw const FormatException('Unknown Arc payload version');
    }
  }
  final int step;
  final String reflection;
  final String? question, suggestedAction, limitedContextNote;
  final bool limitedContext;
  final List<ArcCitation> citations;
}

class ArcCitation {
  ArcCitation.fromJson(Map<String, dynamic> json)
    : refId = json['refId'] as String,
      sourceType = json['sourceType'] as String,
      dateKey = json['dateKey'] as String,
      excerpt = json['excerpt'] as String {
    DateTime.parse(dateKey);
    if (!const {
      'journal',
      'arc_turn',
      'profile_context',
    }.contains(sourceType)) {
      throw const FormatException('Invalid citation source');
    }
  }
  final String refId, sourceType, dateKey, excerpt;
}
