import 'dart:math' as math;

import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'bazi_models.dart';

bool _timeZonesInitialized = false;

void ensureTimeZonesInitialized() {
  if (_timeZonesInitialized) return;
  tzdata.initializeTimeZones();
  _timeZonesInitialized = true;
}

DateTime localToUtc(BirthInput input) {
  ensureTimeZonesInitialized();
  final hour = input.hour ?? 12;
  final minute = input.minute ?? 0;
  final second = input.hasBirthTime ? input.second : 0;
  final local = tz.TZDateTime(
    tz.getLocation(input.timeZoneId),
    input.year,
    input.month,
    input.day,
    hour,
    minute,
    second,
  );
  // 日期溢出或夏令时跳过的钟点会被 TZDateTime 自动进位。
  if (local.year != input.year ||
      local.month != input.month ||
      local.day != input.day ||
      local.hour != hour ||
      local.minute != minute ||
      local.second != second) {
    throw ArgumentError('出生地不存在输入的日期或时间');
  }
  return local.toUtc().native;
}

/// NOAA / Spencer 均时差（分钟），正值表示真太阳时领先于平太阳时。
double equationOfTimeMinutes(DateTime utc) {
  final time = utc.toUtc();
  final startOfYear = DateTime.utc(time.year);
  final dayOfYear = time.difference(startOfYear).inDays + 1;
  final daysInYear = DateTime.utc(time.year + 1).difference(startOfYear).inDays;
  final fractionalHour = time.hour + time.minute / 60.0 + time.second / 3600.0;
  final gamma =
      2 *
      math.pi /
      daysInYear *
      (dayOfYear - 1 + (fractionalHour - 12.0) / 24.0);
  return 229.18 *
      (0.000075 +
          0.001868 * math.cos(gamma) -
          0.032077 * math.sin(gamma) -
          0.014615 * math.cos(2 * gamma) -
          0.040849 * math.sin(2 * gamma));
}

/// 返回当地真太阳时的钟面读数，以 UTC 类型保存日期和时间分量。
DateTime calculateTrueSolarTime(DateTime utc, double longitude) {
  if (!(longitude >= -180 && longitude <= 180)) {
    throw RangeError.range(longitude, -180, 180, 'longitude');
  }
  final time = utc.toUtc();
  final seconds =
      (longitude * 240.0).round() +
      (equationOfTimeMinutes(time) * 60.0).round();
  return time.add(Duration(seconds: seconds));
}
