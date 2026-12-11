import 'package:lunar/lunar.dart';

import 'bazi_models.dart';
import 'true_solar_time.dart';

abstract final class BaziCalculator {
  static BaziChart calculate(BirthInput input, {int sect = 2}) {
    RangeError.checkValueInInterval(sect, 1, 2, 'sect');
    final utc = localToUtc(input);
    final beijing = _beijingTime(utc);
    final seasonal = _eightChar(beijing, sect);
    if (!input.hasBirthTime) {
      return BaziChart(
        utcTime: null,
        beijingTime: null,
        trueSolarTime: null,
        longitudeOffsetMinutes: null,
        equationOfTimeMinutes: null,
        dayShift: null,
        yearPillar: _pillar(seasonal.getYearGan(), seasonal.getYearZhi()),
        monthPillar: _pillar(seasonal.getMonthGan(), seasonal.getMonthZhi()),
        dayPillar: flowDayOn(DateTime.utc(input.year, input.month, input.day)),
        hourPillar: null,
        sect: sect,
      );
    }
    final solar = calculateTrueSolarTime(utc, input.longitude);

    // 节气表使用固定东八区，日界和时辰则取决于出生地的太阳时。
    final local = _eightChar(solar, sect);
    final solarDate = DateTime.utc(solar.year, solar.month, solar.day);
    final birthDate = DateTime.utc(input.year, input.month, input.day);
    return BaziChart(
      utcTime: utc,
      beijingTime: beijing,
      trueSolarTime: solar,
      longitudeOffsetMinutes: input.longitude * 4,
      equationOfTimeMinutes: equationOfTimeMinutes(utc),
      dayShift: solarDate.difference(birthDate).inDays,
      yearPillar: _pillar(seasonal.getYearGan(), seasonal.getYearZhi()),
      monthPillar: _pillar(seasonal.getMonthGan(), seasonal.getMonthZhi()),
      dayPillar: _pillar(local.getDayGan(), local.getDayZhi()),
      hourPillar: _pillar(local.getTimeGan(), local.getTimeZhi()),
      sect: sect,
    );
  }

  // Journal days follow the device calendar used to file each entry.
  static GanZhiPillar flowDayOn(DateTime localDate) {
    final day = _eightChar(
      DateTime.utc(localDate.year, localDate.month, localDate.day, 12),
      2,
    );
    return _pillar(day.getDayGan(), day.getDayZhi());
  }

  static GanZhiPillar flowMonthAt(DateTime utc) {
    final seasonal = _eightChar(_beijingTime(utc), 2);
    return _pillar(seasonal.getMonthGan(), seasonal.getMonthZhi());
  }

  static DateTime _beijingTime(DateTime utc) =>
      utc.toUtc().add(const Duration(hours: 8));

  static EightChar _eightChar(DateTime time, int sect) => Solar.fromYmdHms(
    time.year,
    time.month,
    time.day,
    time.hour,
    time.minute,
    time.second,
  ).getLunar().getEightChar()..setSect(sect);

  static final _elements = {for (final e in WuXing.values) e.zhName: e};

  static GanZhiPillar _pillar(String gan, String zhi) => GanZhiPillar(
    gan,
    zhi,
    _elements[LunarUtil.WU_XING_GAN[gan]]!,
    _elements[LunarUtil.WU_XING_ZHI[zhi]]!,
  );
}
