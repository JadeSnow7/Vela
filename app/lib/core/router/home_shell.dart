import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: shell,
      bottomNavigationBar: CupertinoTabBar(
        currentIndex: shell.currentIndex,
        onTap: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        backgroundColor: colors.surface,
        activeColor: colors.primary,
        inactiveColor: colors.onSurfaceVariant,
        border: Border(
          top: BorderSide(color: colors.outlineVariant, width: 0.5),
        ),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.book),
            activeIcon: const Icon(CupertinoIcons.book_fill),
            label: l10n.tabPast,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.sun_max),
            activeIcon: const Icon(CupertinoIcons.sun_max_fill),
            label: l10n.tabToday,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.moon_stars),
            activeIcon: const Icon(CupertinoIcons.moon_stars_fill),
            label: l10n.tabTomorrow,
          ),
        ],
      ),
    );
  }
}
