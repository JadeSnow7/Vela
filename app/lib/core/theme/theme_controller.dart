import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/onboarding/data/profile_repository.dart';
import 'vela_theme.dart';

class VelaThemeState {
  const VelaThemeState({
    this.style = VelaThemeStyle.celadonPaper,
    this.mode = ThemeMode.system,
  });

  final VelaThemeStyle style;
  final ThemeMode mode;

  VelaThemeState copyWith({VelaThemeStyle? style, ThemeMode? mode}) =>
      VelaThemeState(style: style ?? this.style, mode: mode ?? this.mode);
}

class VelaThemeController extends Notifier<VelaThemeState> {
  static const _styleKey = 'vela.theme_style';
  static const _modeKey = 'vela.theme_mode';

  @override
  VelaThemeState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final styleName = prefs.getString(_styleKey);
    final modeName = prefs.getString(_modeKey);
    final style = VelaThemeStyle.values.firstWhere(
      (s) => s.name == styleName,
      orElse: () => VelaThemeStyle.celadonPaper,
    );
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return VelaThemeState(style: style, mode: mode);
  }

  Future<void> setStyle(VelaThemeStyle style) async {
    state = state.copyWith(style: style);
    await ref.read(sharedPreferencesProvider).setString(_styleKey, style.name);
  }

  Future<void> setMode(ThemeMode mode) async {
    state = state.copyWith(mode: mode);
    await ref.read(sharedPreferencesProvider).setString(_modeKey, mode.name);
  }
}

final velaThemeProvider = NotifierProvider<VelaThemeController, VelaThemeState>(
  VelaThemeController.new,
);
