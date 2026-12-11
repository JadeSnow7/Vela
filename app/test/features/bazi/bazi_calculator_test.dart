import 'package:flutter_test/flutter_test.dart';
import 'package:vela/features/bazi/bazi.dart';

List<String> pillars(BaziChart chart) => [
  chart.yearPillar.ganZhi,
  chart.monthPillar.ganZhi,
  chart.dayPillar.ganZhi,
  chart.hourPillar!.ganZhi,
];

void main() {
  test('unknown birth time uses civil noon only for seasonal lookup', () {
    BirthInput input(
      String zone,
      int year,
      int month,
      int day, [
      int? hour,
      int? minute,
    ]) => BirthInput(
      year: year,
      month: month,
      day: day,
      hour: hour,
      minute: minute,
      timeZoneId: zone,
      longitude: zone == 'Asia/Shanghai' ? 116.4074 : -74.006,
    );
    final beijing = BaziCalculator.calculate(
      input('Asia/Shanghai', 2024, 2, 4),
    );
    final newYork = BaziCalculator.calculate(
      input('America/New_York', 2024, 2, 4),
    );
    expect(beijing.monthPillar.ganZhi, '乙丑');
    expect(newYork.monthPillar.ganZhi, '丙寅');
    expect(beijing.dayPillar.ganZhi, '戊戌');
    expect(newYork.dayPillar.ganZhi, beijing.dayPillar.ganZhi);
    expect(beijing.fiveElementCounts.values.reduce((a, b) => a + b), 6);
    expect(beijing.hasHourPillar, isFalse);
    expect([
      beijing.utcTime,
      beijing.beijingTime,
      beijing.trueSolarTime,
      beijing.longitudeOffsetMinutes,
      beijing.equationOfTimeMinutes,
      beijing.dayShift,
      beijing.hourPillar,
    ], everyElement(isNull));
    expect(
      () => BaziCalculator.calculate(input('Pacific/Apia', 2011, 12, 30)),
      throwsArgumentError,
    );
    for (final (h, m) in [
      (null, 0),
      (12, null),
      (24, 0),
      (0, 60),
      (-1, 30),
      (0, -1),
    ]) {
      expect(
        () => input('Asia/Shanghai', 1995, 8, 15, h, m),
        throwsArgumentError,
      );
    }
  });
  test('北京常规命盘，真太阳时和五行计数', () {
    final chart = BaziCalculator.calculate(
      BirthInput(
        year: 1995,
        month: 8,
        day: 15,
        hour: 10,
        minute: 30,
        timeZoneId: 'Asia/Shanghai',
        longitude: 116.4074,
      ),
    );
    expect(chart.trueSolarTime, DateTime.utc(1995, 8, 15, 10, 10, 41));
    expect(chart.dayShift, 0);
    expect(chart.longitudeOffsetMinutes, closeTo(465.6296, 1e-8));
    expect(chart.equationOfTimeMinutes, closeTo(-4.94741, 0.00001));
    expect(pillars(chart), ['乙亥', '甲申', '戊寅', '丁巳']);
    expect(chart.yearPillar.ganElement, WuXing.wood);
    expect(chart.yearPillar.zhiElement, WuXing.water);
    expect(chart.dayMaster, '戊');
    expect(chart.dayMasterElement, WuXing.earth);
    expect(chart.fiveElementCounts, {
      WuXing.wood: 3,
      WuXing.fire: 2,
      WuXing.earth: 1,
      WuXing.metal: 1,
      WuXing.water: 1,
    });
  });

  test('乌鲁木齐凌晨回退到前一天亥时', () {
    final chart = BaziCalculator.calculate(
      BirthInput(
        year: 2024,
        month: 2,
        day: 5,
        hour: 0,
        minute: 30,
        timeZoneId: 'Asia/Shanghai',
        longitude: 87.6168,
      ),
    );
    expect(chart.trueSolarTime, DateTime.utc(2024, 2, 4, 22, 6, 50));
    expect(chart.dayShift, -1);
    expect(pillars(chart), ['甲辰', '丙寅', '戊戌', '癸亥']);
    expect(chart.fiveElementCounts[WuXing.metal], 0);
  });

  test('抚远夜间进入次日子时', () {
    final chart = BaziCalculator.calculate(
      BirthInput(
        year: 2023,
        month: 11,
        day: 3,
        hour: 22,
        minute: 50,
        timeZoneId: 'Asia/Shanghai',
        longitude: 134.2950,
      ),
    );
    expect(chart.trueSolarTime, DateTime.utc(2023, 11, 4, 0, 3, 33));
    expect(chart.dayShift, 1);
    expect(pillars(chart), ['癸卯', '壬戌', '丙寅', '戊子']);
  });

  test('立春后同一瞬间，乌鲁木齐和纽约共享年月柱，各用当地时柱', () {
    final urumqi = BaziCalculator.calculate(
      BirthInput(
        year: 2024,
        month: 2,
        day: 4,
        hour: 17,
        minute: 0,
        timeZoneId: 'Asia/Shanghai',
        longitude: 87.6168,
      ),
    );
    final newYork = BaziCalculator.calculate(
      BirthInput(
        year: 2024,
        month: 2,
        day: 4,
        hour: 4,
        minute: 0,
        timeZoneId: 'America/New_York',
        longitude: -74.0060,
      ),
    );
    expect(urumqi.utcTime, DateTime.utc(2024, 2, 4, 9));
    expect(newYork.utcTime, urumqi.utcTime);
    expect(newYork.beijingTime, DateTime.utc(2024, 2, 4, 17));
    expect(urumqi.trueSolarTime, DateTime.utc(2024, 2, 4, 14, 36, 53));
    expect(newYork.trueSolarTime, DateTime.utc(2024, 2, 4, 3, 50, 24));
    expect(pillars(urumqi), ['甲辰', '丙寅', '戊戌', '己未']);
    expect(pillars(newYork), ['甲辰', '丙寅', '戊戌', '甲寅']);
  });

  test('1990 年上海夏令时，晚子时切换流派只改变日柱', () {
    final input = BirthInput(
      year: 1990,
      month: 7,
      day: 1,
      hour: 0,
      minute: 20,
      timeZoneId: 'Asia/Shanghai',
      longitude: 121.4737,
    );
    final chart = BaziCalculator.calculate(input);
    expect(chart.utcTime, DateTime.utc(1990, 6, 30, 15, 20));
    expect(chart.trueSolarTime, DateTime.utc(1990, 6, 30, 23, 22, 37));
    expect(chart.dayShift, -1);
    expect(chart.sect, 2);
    expect(pillars(chart), ['庚午', '壬午', '丙寅', '庚子']);
    final sectOne = BaziCalculator.calculate(input, sect: 1);
    expect(sectOne.sect, 1);
    expect(pillars(sectOne), ['庚午', '壬午', '丁卯', '庚子']);
  });

  test('闰年三月初，乌鲁木齐真太阳日期回退到二月二十九日', () {
    final chart = BaziCalculator.calculate(
      BirthInput(
        year: 2024,
        month: 3,
        day: 1,
        hour: 0,
        minute: 30,
        timeZoneId: 'Asia/Shanghai',
        longitude: 87.6168,
      ),
    );
    final solar = chart.trueSolarTime!;
    expect((solar.year, solar.month, solar.day), (2024, 2, 29));
    expect(chart.dayShift, -1);
  });

  test('立春交节前后四分钟内，流月从乙丑变为丙寅', () {
    final before = BaziCalculator.flowMonthAt(DateTime.utc(2024, 2, 4, 8, 25));
    final after = BaziCalculator.flowMonthAt(DateTime.utc(2024, 2, 4, 8, 29));
    expect(before.ganZhi, '乙丑');
    expect(after.ganZhi, '丙寅');
  });
}
