import '../../bazi/bazi.dart';

/// The branch of the solar-term month represents the season.
/// The UI translates these choices with the same ARB files as the rest of Vela.
class BaziProfileCopy {
  const BaziProfileCopy._(this.keywordIds, this.monthToneId);
  final List<String> keywordIds;
  final String monthToneId;

  factory BaziProfileCopy.forChart(BaziChart chart, DateTime nowUtc) {
    final month = BaziCalculator.flowMonthAt(nowUtc);
    final counts = chart.fiveElementCounts;
    // Resolve equal counts in the traditional generating-cycle order.
    final strongest = WuXing.values.reduce(
      (a, b) => counts[a]! >= counts[b]! ? a : b,
    );
    final (first, second) = _stemTraits[chart.dayMaster]!;
    final distance =
        (month.zhiElement.index - chart.dayMasterElement.index) % 5;
    return BaziProfileCopy._(
      List.unmodifiable([first, second, _elementTraits[strongest]!]),
      _tones[distance],
    );
  }

  static const _stemTraits = {
    '甲': ('direct', 'persistent'),
    '乙': ('gentle', 'adaptable'),
    '丙': ('warm', 'expressive'),
    '丁': ('attentive', 'thoughtful'),
    '戊': ('steady', 'patient'),
    '己': ('caring', 'practical'),
    '庚': ('decisive', 'frank'),
    '辛': ('precise', 'discerning'),
    '壬': ('curious', 'open'),
    '癸': ('observant', 'reflective'),
  };
  static const _elementTraits = {
    WuXing.wood: 'inventive',
    WuXing.fire: 'enthusiastic',
    WuXing.earth: 'dependable',
    WuXing.metal: 'organized',
    WuXing.water: 'receptive',
  };
  static const _tones = ['same', 'express', 'shape', 'pressure', 'support'];
}
