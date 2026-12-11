import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/vela_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../bazi/bazi.dart';
import '../../domain/bazi_profile_copy.dart';
import '../../domain/user_profile.dart';

class ChartCardView extends StatelessWidget {
  const ChartCardView({
    super.key,
    required this.profile,
    required this.chart,
    required this.month,
    this.includeBirthDetails = false,
  });
  final UserProfile profile;
  final BaziChart chart;
  final DateTime month;
  final bool includeBirthDetails;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final element = chart.dayMasterElement;
    return ExcludeSemantics(
      excluding: MediaQuery.textScalerOf(context).scale(17) > 17,
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: [
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _ElementLandscape(
                      element,
                      colors.surface,
                      VelaTheme.elementColors[element]!,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: LayoutBuilder(
                  builder: (context, constraints) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: constraints.maxWidth - 32,
                          child: MediaQuery.withNoTextScaling(
                            child: ChartCardText(
                              profile: profile,
                              chart: chart,
                              month: month,
                              includeBirthDetails: includeBirthDetails,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// In large type the printed card is accompanied by the same text in reading order.
class ChartCardText extends StatelessWidget {
  const ChartCardText({
    super.key,
    required this.profile,
    required this.chart,
    required this.month,
    this.includeBirthDetails = false,
  });
  final UserProfile profile;
  final BaziChart chart;
  final DateTime month;
  final bool includeBirthDetails;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context);
    final date = DateFormat.yMd(locale.toLanguageTag());
    if (profile.hasBirthTime) date.add_Hm();
    final copy = BaziProfileCopy.forChart(chart, month.toUtc());
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(
              l.elementName(chart.dayMasterElement.name),
              style: text.titleLarge,
            ),
            Text(
              DateFormat.yMMM(locale.toLanguageTag()).format(month),
              style: text.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final id in copy.keywordIds)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  child: Text(
                    l.chartKeyword(id),
                    style: text.labelMedium?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l.chartMonth, style: text.labelMedium),
        Text(l.monthTone(copy.monthToneId), style: text.bodyLarge),
        const Divider(height: 14),
        Text(l.visionHeading, style: text.labelMedium),
        Text(profile.vision90Days, style: text.bodyLarge),
        if (includeBirthDetails) ...[
          const SizedBox(height: 8),
          Text(
            '${locale.languageCode == 'zh' ? profile.birthCityZhName : profile.birthCityEnName} · ${date.format(DateTime.utc(profile.birthYear, profile.birthMonth, profile.birthDay, profile.birthHour ?? 0, profile.birthMinute ?? 0))}',
            style: text.labelMedium,
          ),
        ],
      ],
    );
  }
}

class _ElementLandscape extends CustomPainter {
  const _ElementLandscape(this.element, this.paper, this.ink);
  final WuXing element;
  final Color paper, ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 320, size.height / 160);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 320, 160));
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 320, 160),
      Paint()..color = Color.alphaBlend(ink.withValues(alpha: .15), paper),
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = ink;
    const moon = Offset(209, 49);
    canvas.drawCircle(moon, 24, Paint()..color = paper);
    canvas.drawCircle(moon, 24, pen);
    canvas.drawArc(
      Rect.fromCenter(center: moon, width: 165, height: 92),
      3.35,
      2.6,
      false,
      pen,
    );
    for (var i = 0; i < 5; i++) {
      final angle = 3.55 + i * .42;
      final p = moon + Offset(82.5 * math.cos(angle), 46 * math.sin(angle));
      canvas.drawCircle(p, 1.35, Paint()..color = ink);
    }
    // Each element has its own engraved silhouette beneath the moon.
    for (var i = 0; i < 9; i++) {
      final y = 89.0 + i * 5;
      final path = Path()..moveTo(-12, y + 16);
      switch (element) {
        case WuXing.water:
          path.cubicTo(52, y - 31, 109, y + 38, 176, y + 6);
          path.cubicTo(235, y - 26, 278, y - 5, 332, y + 14);
        case WuXing.earth:
          path.lineTo(84, y - 32);
          path.lineTo(174, y + 12);
          path.lineTo(247, y - 16);
          path.lineTo(332, y + 15);
        case WuXing.fire:
          path.cubicTo(79, y + 24, 99, y + 12, 157 + i * 2, 41 + i * 4);
          path.quadraticBezierTo(131, y + 3, 332, y + 21);
        case WuXing.wood:
          path.quadraticBezierTo(86, y + 31, 160, y - 41);
          path.moveTo(61 + i * 3, y + 10);
          path.quadraticBezierTo(107, y - 4, 111 + i * 3, y - 30);
          path.moveTo(162, y + 43);
          path.quadraticBezierTo(226, y + 42, 295, y - 11);
        case WuXing.metal:
          path.reset();
          path.addOval(
            Rect.fromCenter(
              center: const Offset(128, 170),
              width: 220 + i * 10,
              height: 149 + i * 7,
            ),
          );
      }
      canvas.drawPath(path, pen);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ElementLandscape old) =>
      old.element != element || old.paper != paper || old.ink != ink;
}
