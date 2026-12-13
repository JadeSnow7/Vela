import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/vela_assets.dart';
import '../../core/theme/vela_theme.dart';
import '../../core/theme/vela_theme_visuals.dart';
import '../../core/widgets/vela_chrome.dart';
import '../../l10n/app_localizations.dart';
import '../journal/domain/crisis_detector.dart';
import '../tarot/data/tarot_repository.dart';
import '../tarot/domain/tarot_reading.dart';
import '../tarot/presentation/tarot_labels.dart';
import '../tarot/presentation/widgets/tarot_card_widget.dart';

class TomorrowPage extends ConsumerStatefulWidget {
  const TomorrowPage({super.key});
  @override
  ConsumerState<TomorrowPage> createState() => _TomorrowPageState();
}

class _TomorrowPageState extends ConsumerState<TomorrowPage> {
  final question = TextEditingController();
  final action = TextEditingController();
  bool three = false, saving = false, saved = false, writingAction = false;
  String? error;
  late TarotReading draw = TarotReading.draw(false, '');
  final revealed = <int>{};
  int selected = 0;
  @override
  void dispose() {
    question.dispose();
    action.dispose();
    super.dispose();
  }

  void shuffle(bool spread) {
    setState(() {
      three = spread;
      draw = TarotReading.draw(three, question.text.trim());
      selected = 0;
      revealed.clear();
      saved = false;
      error = null;
    });
  }

  bool crisis() {
    if (!CrisisDetector.detect(question.text)) return false;
    question.clear();
    shuffle(three);
    context.push('/crisis-support');
    return true;
  }

  Future<void> reveal(Iterable<int> positions) async {
    if (saving || crisis()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (revealed.isEmpty) {
      draw = TarotReading(
        draw.id,
        draw.created,
        question.text.trim(),
        draw.cards,
      );
    }
    setState(() {
      selected = positions.first;
      revealed.addAll(positions);
    });
    if (revealed.length != draw.cards.length || saved) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await ref.read(tarotRepositoryProvider).saveDraw(draw);
      if (!mounted) return;
      ref.invalidate(tarotHistoryProvider);
      developer.Timeline.instantSync(
        'tarot_draw_saved',
        arguments: {'spread': draw.spread},
      );
      setState(() => saved = true);
    } catch (_) {
      if (mounted) {
        setState(() => error = AppLocalizations.of(context).syncFailure);
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> read() async {
    if (crisis()) return;
    if (!saved) {
      await reveal([selected]);
      if (!saved || !mounted) return;
    }
    final prior = ref
        .read(tarotHistoryProvider)
        .asData
        ?.value
        .where((r) => r.id == draw.id)
        .firstOrNull;
    if (prior?.deep != null) {
      context.push('/tarot/reading/${draw.id}');
      return;
    }
    final e = ref.read(entitlementsProvider).asData?.value;
    if (e != null && !e.available) {
      context.push('/tarot/unlock');
      return;
    }
    context.push('/tarot/reading/${draw.id}', extra: true);
  }

  Future<void> editAction(Future<void> Function() change) async {
    setState(() => writingAction = true);
    try {
      await change();
      if (!mounted) return;
      action.clear();
      ref.invalidate(tarotActionsProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).syncFailure)),
        );
      }
    } finally {
      if (mounted) setState(() => writingAction = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(tarotActionsProvider),
        ent = ref.watch(entitlementsProvider);
    ref.listen(tarotHistoryProvider, (_, history) {
      if (history.asData?.value.any((r) => r.id == draw.id && r.crisis) ??
          false) {
        question.clear();
        shuffle(three);
      }
    });
    final l = AppLocalizations.of(context), text = Theme.of(context).textTheme;
    final current = draw.cards[selected];
    final largeSpreadLabels = MediaQuery.textScalerOf(context).scale(14) > 18;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: revealed.isEmpty ? constraints.minHeight : 0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VelaSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 4,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final (value, label) in [
                                (false, l.singleSpread),
                                (true, l.threeSpread),
                              ])
                                ChoiceChip(
                                  labelStyle: TextStyle(
                                    fontSize: text.labelMedium!.fontSize,
                                    height: text.labelMedium!.height,
                                  ),
                                  padding: EdgeInsets.zero,
                                  labelPadding: EdgeInsets.zero,
                                  showCheckmark: false,
                                  label: _SpreadLabel(
                                    label,
                                    selected: value == three,
                                  ),
                                  selected: value == three,
                                  onSelected: saving
                                      ? null
                                      : (_) {
                                          if (three != value) shuffle(value);
                                        },
                                ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  foregroundColor:
                                      VelaThemeVisuals.of(context).cardStyle ==
                                          VelaCardStyle.glass
                                      ? Theme.of(context).colorScheme.onSurface
                                      : null,
                                ),
                                onPressed: saving ? null : () => shuffle(three),
                                icon: const Icon(Icons.shuffle, size: 18),
                                label: Text(l.shuffleCards),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: question,
                            readOnly: revealed.isNotEmpty,
                            maxLength: 1000,
                            minLines: 1,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: l.tarotQuestion,
                              counterText: '',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _TarotTable(
                      child: Builder(
                        builder: (context) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!three)
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 160,
                                  ),
                                  child: TarotCardWidget(
                                    key: ValueKey(draw.id),
                                    draw: current,
                                    revealed: revealed.contains(0),
                                    onTap: () => reveal([0]),
                                    slotLabel: l.singleSpread,
                                  ),
                                ),
                              )
                            else
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < 3; i++) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          TarotCardWidget(
                                            key: ValueKey('${draw.id}-$i'),
                                            draw: draw.cards[i],
                                            revealed: revealed.contains(i),
                                            onTap: () => reveal([i]),
                                            slotLabel: slotLabel(l, i),
                                          ),
                                          if (!largeSpreadLabels) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                              slotLabel(l, i),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium,
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            if (three && largeSpreadLabels) ...[
                              const SizedBox(height: 12),
                              for (var i = 0; i < 3; i++)
                                Text(
                                  slotLabel(l, i),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium,
                                ),
                            ],
                            if (three && revealed.length < 3)
                              TextButton(
                                onPressed: () => reveal([0, 1, 2]),
                                child: Text(l.revealAll),
                              ),
                            if (revealed.isEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                l.revealCard,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (three && revealed.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 8,
                          children: [
                            for (final i in [0, 1, 2])
                              ChoiceChip(
                                labelStyle: TextStyle(
                                  fontSize: text.labelMedium!.fontSize,
                                  height: text.labelMedium!.height,
                                ),
                                padding: EdgeInsets.zero,
                                labelPadding: EdgeInsets.zero,
                                showCheckmark: false,
                                label: _SpreadLabel(
                                  slotLabel(l, i),
                                  selected: selected == i,
                                ),
                                selected: selected == i,
                                onSelected: revealed.contains(i)
                                    ? (_) => setState(() => selected = i)
                                    : null,
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (revealed.contains(selected)) ...[
                      Text(
                        '${current.card.number} · ${cardLabel(l, current)}',
                        textAlign: TextAlign.center,
                        style: text.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        current.card.meaning(l, current.reversed),
                        textAlign: TextAlign.center,
                        style: text.bodyLarge,
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (error != null) Text(error!),
                    VelaPrimaryButton(
                      onPressed: revealed.length == draw.cards.length && !saving
                          ? read
                          : null,
                      label: error != null
                          ? l.retryJournal
                          : three
                          ? l.readThree
                          : l.readOne,
                    ),
                    if (ent.asData?.value case final e?)
                      Text(
                        entitlementLabel(l, e),
                        textAlign: TextAlign.center,
                        style: text.labelMedium,
                      ),
                    if (ent.hasError)
                      TextButton(
                        onPressed: () => ref.invalidate(entitlementsProvider),
                        child: Text('${l.syncFailure} ${l.retryJournal}'),
                      ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: VelaThemeDivider(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(l.tomorrowActions),
            children: [
              for (final a in actions.asData?.value ?? <TomorrowAction>[])
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(a.text),
                  value: a.done,
                  onChanged: writingAction
                      ? null
                      : (done) => editAction(
                          () => ref
                              .read(tarotRepositoryProvider)
                              .setDone(a, done!),
                        ),
                ),
              if (actions.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(tarotActionsProvider),
                  child: Text(l.retryJournal),
                ),
              TextField(
                controller: action,
                maxLength: 140,
                decoration: InputDecoration(
                  labelText: l.manualAction,
                  counterText: '',
                  suffixIcon: IconButton(
                    tooltip: l.addTomorrow,
                    icon: const Icon(Icons.add),
                    onPressed: writingAction
                        ? null
                        : () {
                            final value = action.text.trim();
                            if (value.isNotEmpty) {
                              editAction(
                                () => ref
                                    .read(tarotRepositoryProvider)
                                    .addAction(value),
                              );
                            }
                          },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpreadLabel extends StatelessWidget {
  const _SpreadLabel(this.label, {required this.selected});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) => Padding(
    // Chip measures before subtracting its own padding. Keep spacing inside
    // the label so wrapped text is measured with its final width.
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(label, softWrap: true, maxLines: 3)),
        if (selected) ...[
          const SizedBox(width: 6),
          const Icon(Icons.check, size: 17),
        ],
      ],
    ),
  );
}

class _TarotTable extends StatelessWidget {
  const _TarotTable({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = VelaThemeVisuals.of(context).style;
    final pageTheme = Theme.of(context);
    final dark = pageTheme.brightness == Brightness.dark;
    final colors = pageTheme.colorScheme;
    final table = dark
        ? VelaTheme.nightFor(style)
        : pageTheme.copyWith(
            colorScheme: colors.copyWith(
              surface: Color.alphaBlend(
                colors.primary.withValues(alpha: .06),
                colors.surface,
              ),
            ),
            textTheme: pageTheme.textTheme.copyWith(
              labelMedium: pageTheme.textTheme.labelMedium!.copyWith(
                color: colors.onSurface,
              ),
            ),
          );
    return Theme(
      data: table,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: ColoredBox(
                  color: table.colorScheme.surface,
                  child: Opacity(
                    opacity: dark ? .10 : .025,
                    child: Image.asset(
                      VelaAssets.bgTarotDeepSpace,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            if (dark)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 100,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x30ffffff)],
                      ).createShader,
                      child: Image.asset(
                        VelaAssets.bgTarotMountainMist,
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(padding: const EdgeInsets.all(16), child: child),
          ],
        ),
      ),
    );
  }
}
