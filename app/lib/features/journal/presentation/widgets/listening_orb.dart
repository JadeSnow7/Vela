import 'package:material_ui/material_ui.dart';

class ListeningOrb extends StatefulWidget {
  const ListeningOrb({super.key});
  @override
  State<ListeningOrb> createState() => _ListeningOrbState();
}

class _ListeningOrbState extends State<ListeningOrb>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath.stop();
      _breath.value = .5;
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size.square(52),
      painter: _OrbPainter(_breath, Theme.of(context).colorScheme),
    ),
  );
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.animation, this.colors) : super(repaint: animation);
  final Animation<double> animation;
  final ColorScheme colors;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * (.39 + .08 * animation.value);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          colors.onPrimary,
          colors.primary.withValues(alpha: .48),
          colors.primary.withValues(alpha: 0),
        ],
        stops: const [0, .55, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      colors != old.colors || animation != old.animation;
}
