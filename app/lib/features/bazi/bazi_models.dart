enum WuXing {
  wood('木'),
  fire('火'),
  earth('土'),
  metal('金'),
  water('水');

  const WuXing(this.zhName);
  final String zhName;
}

class BirthInput {
  BirthInput({
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
    this.second = 0,
    required this.timeZoneId,
    required this.longitude,
  }) {
    validateTime(hour, minute);
    if (!(longitude >= -180 && longitude <= 180)) {
      throw RangeError.range(longitude, -180, 180, 'longitude');
    }
  }

  static void validateTime(int? hour, int? minute) {
    if ((hour == null) != (minute == null)) {
      throw ArgumentError('Birth hour and minute must be provided together');
    }
    if (hour != null) RangeError.checkValueInInterval(hour, 0, 23, 'hour');
    if (minute != null) {
      RangeError.checkValueInInterval(minute, 0, 59, 'minute');
    }
  }

  final int year, month, day, second;
  final int? hour, minute;
  bool get hasBirthTime => hour != null && minute != null;
  final String timeZoneId;

  /// 出生地经度，东经为正，西经为负。
  final double longitude;
}

class GanZhiPillar {
  const GanZhiPillar(this.gan, this.zhi, this.ganElement, this.zhiElement);

  final String gan, zhi;
  final WuXing ganElement, zhiElement;
  String get ganZhi => gan + zhi;
}

class BaziChart {
  const BaziChart({
    required this.utcTime,
    required this.beijingTime,
    required this.trueSolarTime,
    required this.longitudeOffsetMinutes,
    required this.equationOfTimeMinutes,
    required this.dayShift,
    required this.yearPillar,
    required this.monthPillar,
    required this.dayPillar,
    required this.hourPillar,
    this.sect = 2,
  });

  /// 出生瞬间，用 UTC 表示。
  final DateTime? utcTime;

  /// 用 UTC 类型承载北京时间的钟面读数，供节气表查询。
  final DateTime? beijingTime;

  /// 用 UTC 类型承载出生地真太阳时的钟面读数，供日柱和时柱计算。
  final DateTime? trueSolarTime;

  /// 相对格林尼治子午线的经度时差，以分钟计（东经为正）。
  final double? longitudeOffsetMinutes;
  final double? equationOfTimeMinutes;

  /// 真太阳日期减去出生地民用日期的天数。
  final int? dayShift;
  final GanZhiPillar yearPillar, monthPillar, dayPillar;
  final GanZhiPillar? hourPillar;
  bool get hasHourPillar => hourPillar != null;
  final int sect;

  String get dayMaster => dayPillar.gan;
  WuXing get dayMasterElement => dayPillar.ganElement;

  Map<WuXing, int> get fiveElementCounts {
    final counts = {for (final element in WuXing.values) element: 0};
    for (final pillar in [yearPillar, monthPillar, dayPillar, ?hourPillar]) {
      counts[pillar.ganElement] = counts[pillar.ganElement]! + 1;
      counts[pillar.zhiElement] = counts[pillar.zhiElement]! + 1;
    }
    return counts;
  }
}
