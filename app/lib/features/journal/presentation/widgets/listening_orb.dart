import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/vela_assets.dart';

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
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _breath,
        builder: (context, child) {
          final scale = reduced ? 1.0 : 0.94 + 0.12 * _breath.value;
          return Transform.scale(scale: scale, child: child);
        },
        child: Image.asset(
          reduced ? VelaAssets.btnVoiceOrbIdle : VelaAssets.btnVoiceOrbActive,
          width: 60,
          height: 60,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
