import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/vela_assets.dart';
import '../theme/vela_theme_visuals.dart';

class VelaThemeIcon extends StatelessWidget {
  const VelaThemeIcon({
    super.key,
    required this.kind,
    required this.active,
    this.size = 24,
    this.tintOverride,
  });

  final VelaIconKind kind;
  final bool active;
  final double size;
  final Color? tintOverride;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = VelaThemeVisuals.of(context).iconStyle;
    final dark = colors.brightness == Brightness.dark;
    final path = switch (style) {
      VelaIconStyle.monochrome => switch (kind) {
        VelaIconKind.home => VelaAssets.iconStarburst(night: dark),
        VelaIconKind.journal => VelaAssets.iconJournal(night: dark),
        VelaIconKind.quill => VelaAssets.iconQuill(night: dark),
        VelaIconKind.compass => VelaAssets.iconCompass(night: dark),
        VelaIconKind.profile => VelaAssets.iconProfile(night: dark),
      },
      VelaIconStyle.watercolor => switch (kind) {
        VelaIconKind.home => VelaAssets.iconStarburst(night: dark),
        VelaIconKind.journal => VelaAssets.gardenIcJournal,
        VelaIconKind.quill => VelaAssets.gardenIcQuill,
        VelaIconKind.compass => VelaAssets.gardenIcCompass,
        VelaIconKind.profile => VelaAssets.gardenIcProfile,
      },
      VelaIconStyle.brushedGold => switch (kind) {
        VelaIconKind.home => VelaAssets.iconStarburst(night: dark),
        VelaIconKind.journal => VelaAssets.starryIcJournal,
        VelaIconKind.quill => VelaAssets.starryIcQuill,
        VelaIconKind.compass => VelaAssets.starryIcCompass,
        VelaIconKind.profile => VelaAssets.starryIcProfile,
      },
    };
    if (kind == VelaIconKind.home || style == VelaIconStyle.monochrome) {
      return Image.asset(
        path,
        width: size,
        height: size,
        color:
            tintOverride ?? (active ? colors.primary : colors.onSurfaceVariant),
        colorBlendMode: BlendMode.srcIn,
        excludeFromSemantics: true,
      );
    }
    final watercolor = style == VelaIconStyle.watercolor;
    return Opacity(
      opacity: active ? 1 : (watercolor ? .58 : .52),
      child: Transform.scale(
        scale: watercolor && active ? 1.06 : 1,
        child: Image.asset(
          path,
          width: size,
          height: size,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class VelaPageBackdrop extends StatelessWidget {
  const VelaPageBackdrop({super.key, required this.showHeader});
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final visuals = VelaThemeVisuals.of(context);
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final style = visuals.backdropStyle;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    Widget art(String path, double opacity, {BoxFit fit = BoxFit.contain}) =>
        Opacity(
          opacity: largeText ? opacity * .24 : opacity,
          child: Image.asset(path, fit: fit, alignment: Alignment.topCenter),
        );

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (visuals.pageGradient case final gradient?)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  ),
                ),
              )
            else ...[
              ColoredBox(color: colors.surface),
              if (style == VelaBackdropStyle.starryArch && dark)
                art(VelaAssets.bgTarotDeepSpace, .07, fit: BoxFit.cover)
              else
                art(
                  dark ? VelaAssets.bgPaperNight : VelaAssets.bgPaperWarm,
                  dark ? .16 : .26,
                  fit: BoxFit.cover,
                ),
            ],
            if (showHeader) const VelaPageHeader(),
          ],
        ),
      ),
    );
  }
}

class VelaPageHeader extends StatelessWidget {
  const VelaPageHeader({super.key, this.opacity = 1});
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final visuals = VelaThemeVisuals.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final style = visuals.backdropStyle;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    Widget art(String path, double strength, {BoxFit fit = BoxFit.contain}) =>
        Opacity(
          opacity: strength * opacity * (largeText ? .24 : 1),
          child: Image.asset(path, fit: fit, alignment: Alignment.topCenter),
        );
    Widget fade(Widget child, Alignment begin, Alignment end, double stop) =>
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => LinearGradient(
            begin: begin,
            end: end,
            colors: const [Colors.transparent, Colors.white],
            stops: [0, stop],
          ).createShader(bounds),
          child: child,
        );
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (style == VelaBackdropStyle.paperMountain ||
                style == VelaBackdropStyle.moonlightBotanical ||
                (style == VelaBackdropStyle.starryArch && !dark))
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 220,
                child: art(
                  VelaAssets.bgPaperMountainHeader,
                  style == VelaBackdropStyle.paperMountain
                      ? (dark ? .16 : .65)
                      : (dark ? .08 : .18),
                  fit: BoxFit.cover,
                ),
              ),
            if (style == VelaBackdropStyle.starryArch && dark)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 245,
                child: fade(
                  art(VelaAssets.starryArchMoonHeader, 1, fit: BoxFit.cover),
                  Alignment.centerLeft,
                  Alignment.centerRight,
                  .8,
                ),
              ),
            if (style == VelaBackdropStyle.moonlightBotanical)
              Positioned(
                top: 12,
                right: -16,
                width: 168,
                child: art(
                  VelaAssets.moonlightBotanicalBranch,
                  dark ? .32 : .85,
                ),
              ),
            if (style == VelaBackdropStyle.gardenGreenhouse)
              Positioned(
                top: 0,
                right: -18,
                width: 215,
                child: fade(
                  fade(
                    art(VelaAssets.gardenGreenhouseHeader, dark ? .28 : .85),
                    Alignment.centerLeft,
                    Alignment.centerRight,
                    .55,
                  ),
                  Alignment.bottomCenter,
                  Alignment.topCenter,
                  .32,
                ),
              ),
            if (style == VelaBackdropStyle.lunarAir)
              Positioned(
                top: 26,
                right: -18,
                width: 186,
                child: art(VelaAssets.lunarAirLunarOrb3D, dark ? .85 : .95),
              ),
          ],
        ),
      ),
    );
  }
}

class VelaPrimaryButton extends StatelessWidget {
  const VelaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final visuals = VelaThemeVisuals.of(context);
    final style = visuals.buttonStyle;
    final title = Text(label, textAlign: TextAlign.center);
    if (style == VelaButtonStyle.classic) {
      return FilledButton(onPressed: onPressed, child: title);
    }
    final manuscript = style == VelaButtonStyle.manuscript;
    final glass = style == VelaButtonStyle.glassPill;
    final archival = style == VelaButtonStyle.archivalPill;
    final radius = BorderRadius.circular(manuscript ? 14 : 28);
    final edge = archival
        ? visuals.accentRibbon!
        : glass
        ? Colors.white
        : c.onPrimary;
    if (onPressed == null) {
      return FilledButton(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onPressed: null,
        child: title,
      );
    }
    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.alphaBlend(
            Colors.white.withValues(alpha: glass ? .10 : .045),
            c.primary,
          ),
          c.primary.withValues(alpha: glass ? .94 : 1),
        ],
      ),
    );
    Widget button = DecoratedBox(
      decoration: decoration,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: c.onPrimary,
          shadowColor: Colors.transparent,
          side: BorderSide(color: edge.withValues(alpha: archival ? .80 : .46)),
          shape: RoundedRectangleBorder(borderRadius: radius),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(switch (style) {
              VelaButtonStyle.archivalPill => Icons.auto_awesome_outlined,
              VelaButtonStyle.gardenPill => Icons.eco_outlined,
              VelaButtonStyle.glassPill => Icons.nightlight_outlined,
              _ => Icons.edit_outlined,
            }, size: 17),
            const SizedBox(width: 8),
            Flexible(child: title),
          ],
        ),
      ),
    );
    if (glass) {
      button = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: button,
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: c.primary.withValues(alpha: .16),
            blurRadius: glass ? 14 : 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SizedBox(width: double.infinity, child: button),
    );
  }
}

class VelaSurfaceCard extends StatelessWidget {
  const VelaSurfaceCard({super.key, required this.child, this.onTap});
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final visuals = VelaThemeVisuals.of(context);
    final c = Theme.of(context).colorScheme;
    final style = visuals.cardStyle;
    final radius = BorderRadius.circular(switch (style) {
      VelaCardStyle.classic => 14,
      VelaCardStyle.manuscript => 10,
      VelaCardStyle.archival => 12,
      VelaCardStyle.scrapbook => 16,
      VelaCardStyle.glass => 18,
    });
    final glass = style == VelaCardStyle.glass;
    final archival = style == VelaCardStyle.archival;
    final manuscript = style == VelaCardStyle.manuscript;
    final scrapbook = style == VelaCardStyle.scrapbook;
    final fill = glass
        ? (c.brightness == Brightness.light ? Colors.white : c.surfaceContainer)
              .withValues(alpha: .58)
        : c.surfaceContainer;
    final border = glass
        ? Colors.white.withValues(alpha: .44)
        : archival
        ? visuals.accentRibbon!.withValues(alpha: .65)
        : c.outlineVariant;

    final content = Stack(
      children: [
        if (manuscript)
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: c.outlineVariant.withValues(alpha: .65),
                  ),
                ),
              ),
            ),
          ),
        if (manuscript || scrapbook)
          Positioned(
            top: 1,
            left: scrapbook ? 18 : 0,
            right: scrapbook ? null : 0,
            child: Center(
              child: Transform.rotate(
                angle: scrapbook ? -.08 : -.025,
                child: Container(
                  width: scrapbook ? 39 : 45,
                  height: 7,
                  color: visuals.accentRibbon!.withValues(alpha: .66),
                ),
              ),
            ),
          ),
        if (archival)
          Positioned(
            top: 1,
            right: 14,
            child: Icon(Icons.bookmark, size: 17, color: visuals.accentRibbon),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, archival ? 22 : 16, 16, 16),
          child: child,
        ),
      ],
    );
    Widget card = Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: border),
      ),
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
    if (glass) {
      card = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: card,
        ),
      );
    }
    if (!glass && !archival) return card;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: (glass ? c.primary : Colors.black).withValues(alpha: .09),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: card,
    );
  }
}

class VelaThemeDivider extends StatelessWidget {
  const VelaThemeDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final visuals = VelaThemeVisuals.of(context);
    return Center(
      child: visuals.useVineDivider
          ? Image.asset(
              VelaAssets.gardenDividerVine,
              height: 22,
              excludeFromSemantics: true,
            )
          : Image.asset(
              colors.brightness == Brightness.dark
                  ? VelaAssets.dividerNightGold
                  : VelaAssets.dividerPaperOrnate,
              height: 16,
              color: colors.primary.withValues(alpha: .55),
              colorBlendMode: BlendMode.srcIn,
              excludeFromSemantics: true,
            ),
    );
  }
}
