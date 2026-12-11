import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../bazi/bazi.dart';
import '../../domain/user_profile.dart';
import 'chart_card_view.dart';

class ChartDetailSheet extends StatelessWidget {
  const ChartDetailSheet({
    super.key,
    required this.profile,
    required this.chart,
  });
  final UserProfile profile;
  final BaziChart chart;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final date = DateFormat.yMd(locale.toLanguageTag()).add_Hms();
    final birthFormat = DateFormat.yMd(locale.toLanguageTag());
    if (profile.hasBirthTime) birthFormat.add_Hms();
    final number = NumberFormat('0.##', locale.toLanguageTag());
    final birth = profile.toBirthInput();
    final city = locale.languageCode == 'zh'
        ? profile.birthCityZhName
        : profile.birthCityEnName;
    final rows = [
      (l.yearPillar, chart.yearPillar.ganZhi),
      (l.monthPillar, chart.monthPillar.ganZhi),
      (l.dayPillar, chart.dayPillar.ganZhi),
      if (chart.hourPillar case final hour?) (l.hourPillar, hour.ganZhi),
    ];
    final text = Theme.of(context).textTheme;
    return _SheetBody(
      title: l.detailsHeading,
      children: [
        Text(
          chart.hasHourPillar ? l.pillars : l.threePillars,
          style: text.titleLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            for (final (name, value) in rows)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name, style: text.labelMedium),
                  Text(value, style: text.titleLarge),
                ],
              ),
          ],
        ),
        const Divider(height: 32),
        Text(l.distribution, style: text.titleLarge),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final e in chart.fiveElementCounts.entries)
              Text('${l.elementName(e.key.name)} ${e.value}'),
          ],
        ),
        const Divider(height: 32),
        for (final (name, value) in [
          (
            l.birthLocal,
            '$city · ${profile.birthTimeZoneId}\n${birthFormat.format(DateTime.utc(birth.year, birth.month, birth.day, birth.hour ?? 0, birth.minute ?? 0))}',
          ),
          if (chart.hasHourPillar) ...[
            (
              l.longitudeOffset,
              l.minutesValue(number.format(chart.longitudeOffsetMinutes!)),
            ),
            (
              l.equationOffset,
              l.minutesValue(number.format(chart.equationOfTimeMinutes!)),
            ),
            (l.solarTime, date.format(chart.trueSolarTime!)),
            (
              l.solarShift,
              chart.dayShift == 0
                  ? l.sameDay
                  : chart.dayShift! < 0
                  ? l.previousDay
                  : l.nextDay,
            ),
          ],
        ]) ...[
          Text(name, style: text.labelMedium),
          Text(value, style: text.bodyLarge),
          const SizedBox(height: 12),
        ],
        if (!chart.hasHourPillar) Text(l.dateOnlyChart),
      ],
    );
  }
}

class ChartSharePreviewSheet extends StatefulWidget {
  const ChartSharePreviewSheet({
    super.key,
    required this.profile,
    required this.chart,
    required this.month,
  });
  final UserProfile profile;
  final BaziChart chart;
  final DateTime month;
  @override
  State<ChartSharePreviewSheet> createState() => _ChartSharePreviewSheetState();
}

class _ChartSharePreviewSheetState extends State<ChartSharePreviewSheet> {
  final cardKey = GlobalKey();
  bool sharing = false;
  bool failed = false;
  Future<void> share(BuildContext anchor) async {
    final box = anchor.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    setState(() {
      sharing = true;
      failed = false;
    });
    try {
      final boundary =
          cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      late final ByteData data;
      try {
        data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      } finally {
        image.dispose();
      }
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              mimeType: 'image/png',
              name: 'vela-chart.png',
            ),
          ],
          fileNameOverrides: const ['vela-chart.png'],
          sharePositionOrigin: origin,
        ),
      );
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _SheetBody(
      title: l.sharePreview,
      children: [
        RepaintBoundary(
          key: cardKey,
          child: ChartCardView(
            profile: widget.profile,
            chart: widget.chart,
            month: widget.month,
            includeBirthDetails: false,
          ),
        ),
        const SizedBox(height: 12),
        Text(l.birthHidden, style: Theme.of(context).textTheme.labelMedium),
        if (MediaQuery.textScalerOf(context).scale(17) > 17) ...[
          const SizedBox(height: 16),
          ChartCardText(
            profile: widget.profile,
            chart: widget.chart,
            month: widget.month,
          ),
        ],
        const SizedBox(height: 16),
        if (failed) Text(l.shareError),
        Builder(
          builder: (anchor) => FilledButton(
            onPressed: sharing ? null : () => share(anchor),
            child: Text(l.shareImage),
          ),
        ),
      ],
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(inset, 12, inset, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
                CloseButton(onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class ProfileChartSection extends StatelessWidget {
  const ProfileChartSection({super.key, required this.profile});
  final UserProfile profile;
  @override
  Widget build(BuildContext context) {
    final chart = profile.calculateChart();
    final month = DateTime.now();
    final l = AppLocalizations.of(context);
    void open(Widget sheet) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => sheet,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChartCardView(profile: profile, chart: chart, month: month),
        if (MediaQuery.textScalerOf(context).scale(17) > 17) ...[
          const SizedBox(height: 16),
          ChartCardText(profile: profile, chart: chart, month: month),
        ],
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () =>
                  open(ChartDetailSheet(profile: profile, chart: chart)),
              child: Text(l.chartDetails),
            ),
            TextButton(
              onPressed: () => open(
                ChartSharePreviewSheet(
                  profile: profile,
                  chart: chart,
                  month: month,
                ),
              ),
              child: Text(l.shareCard),
            ),
          ],
        ),
      ],
    );
  }
}
