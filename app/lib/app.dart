import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/theme_controller.dart';
import 'core/theme/vela_theme.dart';
import 'l10n/app_localizations.dart';
import 'features/arc/arc_controller.dart';
import 'features/onboarding/presentation/onboarding_controller.dart';

class VelaApp extends ConsumerWidget {
  const VelaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reconcile this account's reminder even when a deep link opens outside Home.
    if (ref.watch(userProfileProvider.select((profile) => profile != null))) {
      ref.watch(arcStateProvider.notifier);
    }
    final themeState = ref.watch(velaThemeProvider);
    return MaterialApp.router(
      title: 'Vela',
      theme: VelaTheme.lightFor(themeState.style),
      darkTheme: VelaTheme.darkFor(themeState.style),
      themeMode: themeState.mode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
