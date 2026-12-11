import 'package:flutter/widgets.dart';

import '../tomorrow/tomorrow_page.dart';

abstract class ExploreTool {
  const ExploreTool();
  String get id;
  Widget build();
}

class _TarotTool extends ExploreTool {
  const _TarotTool();
  @override
  String get id => 'tarot';
  @override
  Widget build() => const TomorrowPage();
}

const exploreTools = <ExploreTool>[_TarotTool()];
