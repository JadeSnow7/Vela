import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme_controller.dart';
import '../theme/vela_theme_visuals.dart';
import '../theme/vela_theme.dart';
import '../widgets/vela_chrome.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final barTheme = shell.currentIndex == 3
        ? VelaTheme.nightFor(ref.watch(velaThemeProvider).style)
        : Theme.of(context);
    final colors = barTheme.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final overlays = dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Platform.isAndroid
          ? overlays.copyWith(
              systemNavigationBarColor: colors.surface,
              systemNavigationBarIconBrightness: dark
                  ? Brightness.light
                  : Brightness.dark,
              systemNavigationBarContrastEnforced: false,
            )
          : overlays,
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Theme(
          data: barTheme,
          child: CupertinoTabBar(
            currentIndex: shell.currentIndex,
            onTap: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            backgroundColor: colors.surface,
            activeColor: colors.primary,
            inactiveColor: colors.onSurfaceVariant,
            border: Border(
              top: BorderSide(color: colors.outlineVariant, width: 0.5),
            ),
            items: [
              for (final (kind, label) in [
                (VelaIconKind.home, l10n.tabHome),
                (VelaIconKind.quill, l10n.tabRecord),
                (VelaIconKind.journal, l10n.tabReview),
                (VelaIconKind.compass, l10n.tabExplore),
              ])
                BottomNavigationBarItem(
                  icon: VelaThemeIcon(kind: kind, active: false),
                  activeIcon: VelaThemeIcon(kind: kind, active: true),
                  label: label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
