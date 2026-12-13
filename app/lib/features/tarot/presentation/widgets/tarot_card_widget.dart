import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/vela_assets.dart';
import '../../../../core/theme/vela_theme.dart';
import '../../../../core/theme/vela_theme_visuals.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/tarot_reading.dart';

class TarotCardWidget extends StatefulWidget {
  const TarotCardWidget({
    super.key,
    required this.draw,
    required this.revealed,
    required this.onTap,
    required this.slotLabel,
  });
  final DrawnCard draw;
  final bool revealed;
  final VoidCallback onTap;
  final String slotLabel;
  @override
  State<TarotCardWidget> createState() => _TarotCardWidgetState();
}

class _TarotCardWidgetState extends State<TarotCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController flip =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 420),
        value: widget.revealed ? 1 : 0,
      )..addStatusListener((s) {
        if (s == AnimationStatus.completed) HapticFeedback.lightImpact();
      });
  @override
  void didUpdateWidget(TarotCardWidget old) {
    super.didUpdateWidget(old);
    if (widget.revealed != old.revealed) {
      if (MediaQuery.disableAnimationsOf(context)) {
        flip.value = widget.revealed ? 1 : 0;
      } else if (widget.revealed) {
        flip.forward();
      } else {
        flip.reverse();
      }
    }
  }

  @override
  void dispose() {
    flip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = widget.draw;
    final style = VelaThemeVisuals.of(context).style;
    final colors = VelaTheme.darkColors(style);
    final label = widget.revealed
        ? '${c.card.name(l)} · ${c.reversed ? l.tarotReversed : l.tarotUpright}'
        : l.revealCard;
    return Semantics(
      button: true,
      liveRegion: true,
      label: '${widget.slotLabel} $label',
      child: GestureDetector(
        onTap: widget.onTap,
        child: AspectRatio(
          aspectRatio: 2 / 3,
          child: AnimatedBuilder(
            animation: flip,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(flip.value);
              final front = t >= .5;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0013)
                  ..rotateY((front ? t - 1 : t) * math.pi),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Transform.rotate(
                    angle: front && c.reversed ? math.pi * t : 0,
                    child: front
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              if (c.card.id == 'moon')
                                Image.asset(
                                  VelaAssets.tarotMoonFront,
                                  fit: BoxFit.cover,
                                  excludeFromSemantics: true,
                                )
                              else
                                CustomPaint(
                                  painter: TarotPainter(
                                    c.card.id,
                                    colors.primary,
                                  ),
                                ),
                              Image.asset(
                                VelaAssets.bgCardTarotFrame,
                                fit: BoxFit.fill,
                                color: colors.primary,
                                colorBlendMode: BlendMode.srcIn,
                                excludeFromSemantics: true,
                              ),
                            ],
                          )
                        : CustomPaint(
                            painter: TarotPainter(
                              null,
                              colors.primary,
                              background: colors.surfaceContainer,
                            ),
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class TarotPainter extends CustomPainter {
  const TarotPainter(this.id, this.brass, {this.background = ink});
  final String? id;
  final Color brass;
  final Color background;
  static const ink = Color(0xff101520),
      ridge = Color(0xff202a35),
      pearl = Color(0xffefe2c5);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 300);
    final area = const Rect.fromLTWH(0, 0, 200, 300);
    canvas.drawRect(area, Paint()..color = background);
    if (id == null) {
      canvas.translate(100, 150);
      // Draw each directional mark twice around the same center to conceal orientation.
      for (var side = 0; side < 2; side++) {
        final line = _line(.56);
        canvas.drawLine(const Offset(0, -111), Offset.zero, line);
        canvas.drawLine(const Offset(-66, 0), Offset.zero, line);
        canvas.drawPath(
          Path()
            ..moveTo(-14, -84)
            ..quadraticBezierTo(0, -108, 14, -84)
            ..quadraticBezierTo(0, -96, -14, -84),
          Paint()..color = brass,
        );
        for (var i = 0; i < 30; i++) {
          final a = math.pi * i / 30;
          Offset point(double r) => Offset(r * math.cos(a), r * math.sin(a));
          canvas.drawLine(point(i % 5 == 0 ? 54 : 58), point(61), line);
        }
        canvas.rotate(math.pi);
      }
      for (final r in [62.0, 44.0, 7.0]) {
        canvas.drawCircle(Offset.zero, r, _line(.65));
      }
      for (final angle in [-.61, .61]) {
        canvas.save();
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 124, height: 42),
          _line(.48),
        );
        canvas.restore();
      }
      canvas.drawCircle(Offset.zero, 2.5, Paint()..color = brass);
      canvas.translate(-100, -150);
      for (final inset in [7.0, 12.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            area.deflate(inset),
            const Radius.circular(7),
          ),
          _line(inset == 7 ? .9 : .4, inset == 7 ? 2 : 1),
        );
      }
    } else {
      canvas.drawRect(
        area,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, -.36),
            radius: .78,
            colors: [Color(0xff39424a), ink, Color(0xff0b1017)],
          ).createShader(area),
      );
      for (var i = 0; i < 30; i++) {
        canvas.drawCircle(
          Offset((17 + i * 41) % 160 + 20.0, (i * 37) % 156 + 16.0),
          i % 5 == 0 ? 1.1 : .6,
          Paint()..color = brass.withValues(alpha: .65),
        );
      }
      _landscape(canvas);
      _motif(canvas, id!);
    }
    canvas.restore();
  }

  Paint _line(double alpha, [double width = 1]) => Paint()
    ..color = brass.withValues(alpha: alpha)
    ..strokeWidth = width
    ..style = PaintingStyle.stroke;
  void _landscape(Canvas c) {
    final hill = Path()
      ..moveTo(19, 222)
      ..lineTo(46, 161)
      ..lineTo(84, 204)
      ..lineTo(102, 196)
      ..lineTo(151, 155)
      ..quadraticBezierTo(165, 186, 181, 219);
    c.drawPath(hill, _line(.45));
    hill.quadraticBezierTo(100, 226, 19, 222);
    hill.close();
    c.drawPath(hill, Paint()..color = ridge);
    c.save();
    c.clipPath(hill);
    for (var x = -80; x < 240; x += 5) {
      c.drawLine(
        Offset(x.toDouble(), 159),
        Offset(x + 40, 225),
        _line(.22, .75),
      );
    }
    c.restore();
    for (var i = 0; i < 13; i++) {
      final w = 38 - i * 2.2;
      c.drawLine(
        Offset(100 - w, 231 + i * 3.1),
        Offset(100 + w, 231 + i * 3.1),
        _line(.48 - i * .025),
      );
    }
  }

  void _motif(Canvas c, String id) {
    const center = Offset(100, 106);
    final light = Paint()..color = pearl;
    c.drawCircle(center, 47, _line(.3));
    switch (id) {
      case 'moon':
        c.drawCircle(center, 32, light);
        c.drawCircle(
          const Offset(112, 98),
          24,
          Paint()..color = ridge.withValues(alpha: .22),
        );
        for (final (p, r) in [
          (const Offset(89, 96), 4.0),
          (const Offset(105, 121), 6.0),
          (const Offset(86, 114), 2.5),
        ]) {
          c.drawCircle(p, r, Paint()..color = ridge.withValues(alpha: .25));
        }
      case 'sun':
        c.drawCircle(center, 24, light);
        for (var i = 0; i < 16; i++) {
          final a = i * math.pi / 8;
          final v = Offset(math.cos(a), math.sin(a));
          c.drawLine(
            center + v * 29,
            center + v * (i.isEven ? 44 : 38),
            _line(.9, 1.5),
          );
        }
      case 'star':
        final star = Path();
        for (var i = 0; i < 16; i++) {
          final a = i * math.pi / 8;
          final r = i.isOdd
              ? 8
              : i % 4 == 0
              ? 38
              : 22;
          final p = center + Offset(math.cos(a) * r, math.sin(a) * r);
          if (i == 0) {
            star.moveTo(p.dx, p.dy);
          } else {
            star.lineTo(p.dx, p.dy);
          }
        }
        c.drawPath(star..close(), light);
      case 'hermit':
        final hood = Path()
          ..moveTo(58, 173)
          ..quadraticBezierTo(65, 99, 89, 88)
          ..quadraticBezierTo(110, 78, 112, 110)
          ..lineTo(100, 121)
          ..lineTo(116, 173)
          ..close();
        c.drawPath(hood, Paint()..color = ridge);
        c.drawPath(hood, _line(.9));
        c.drawLine(
          const Offset(110, 123),
          const Offset(138, 107),
          _line(.9, 2),
        );
        c.drawLine(const Offset(139, 88), const Offset(139, 157), _line(.8));
        c.drawPath(
          Path()
            ..moveTo(139, 104)
            ..lineTo(149, 119)
            ..lineTo(139, 133)
            ..lineTo(129, 119)
            ..close(),
          _line(1),
        );
        c.drawCircle(const Offset(139, 119), 5, light);
      default:
        final suit = id.split('_').first;
        final icon = switch (suit) {
          'wands' => Icons.spa_outlined,
          'swords' => Icons.hardware_outlined,
          'cups' => Icons.wine_bar_outlined,
          'pentacles' => Icons.stars_outlined,
          _ => switch (id) {
            'fool' => Icons.hiking,
            'magician' => Icons.auto_fix_high,
            'high_priestess' => Icons.nightlight_outlined,
            'empress' => Icons.local_florist_outlined,
            'emperor' => Icons.castle_outlined,
            'hierophant' => Icons.key,
            'lovers' => Icons.favorite_border,
            'chariot' => Icons.directions_car_outlined,
            'strength' => Icons.pets_outlined,
            'wheel_of_fortune' => Icons.change_circle_outlined,
            'justice' => Icons.balance,
            'hanged_man' => Icons.hourglass_empty,
            'death' => Icons.eco_outlined,
            'temperance' => Icons.water_drop_outlined,
            'devil' => Icons.link,
            'tower' => Icons.flash_on_outlined,
            'judgement' => Icons.campaign_outlined,
            _ => Icons.public,
          },
        };
        if (suit == 'swords' || suit == 'wands') {
          final blade = Path()
            ..moveTo(100, 70)
            ..lineTo(105, 85)
            ..lineTo(102, 125)
            ..lineTo(98, 125)
            ..lineTo(96, 86)
            ..close();
          if (suit == 'swords') {
            c.drawPath(blade, light);
            c.drawLine(
              const Offset(87, 126),
              const Offset(114, 126),
              _line(1, 3),
            );
            c.drawLine(
              const Offset(100, 126),
              const Offset(100, 141),
              _line(1, 4),
            );
          } else {
            c.drawLine(
              const Offset(87, 143),
              const Offset(110, 74),
              _line(1, 4),
            );
            c.drawPath(
              Path()
                ..moveTo(103, 96)
                ..quadraticBezierTo(121, 75, 123, 81)
                ..quadraticBezierTo(122, 99, 103, 96),
              light,
            );
          }
        } else {
          final glyph = TextPainter(
            textDirection: TextDirection.ltr,
            text: TextSpan(
              text: String.fromCharCode(icon.codePoint),
              style: TextStyle(
                fontFamily: icon.fontFamily,
                package: icon.fontPackage,
                fontSize: 58,
                color: pearl,
              ),
            ),
          )..layout();
          glyph.paint(c, center - Offset(glyph.width / 2, glyph.height / 2));
        }
        if (id.contains(RegExp(r'_\d+$'))) {
          final count = int.parse(id.split('_').last);
          for (var i = 0; i < count; i++) {
            final a = math.pi * (i + .5) / count;
            c.drawCircle(
              center + Offset(math.cos(a) * 54, math.sin(a) * 54),
              2,
              light,
            );
          }
        }
    }
  }

  @override
  bool shouldRepaint(TarotPainter old) =>
      old.id != id || old.brass != brass || old.background != background;
}
