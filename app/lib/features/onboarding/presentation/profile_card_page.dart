import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/vela_chrome.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/account_section.dart';
import '../../account/theme_settings_section.dart';
import '../../journal/presentation/widgets/morning_reminder_section.dart';

import 'onboarding_controller.dart';
import 'widgets/chart_sheets.dart';

class ProfileCardPage extends ConsumerWidget {
  const ProfileCardPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final l = AppLocalizations.of(context);
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: VelaPageBackdrop(showHeader: false)),
          SafeArea(
            child: ListView(
              padding: EdgeInsets.fromLTRB(inset, 12, inset, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: BackButton(
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/today'),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l.chartHeading,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 24),
                if (profile != null) ProfileChartSection(profile: profile),
                const SizedBox(height: 16),
                const ThemeSettingsSection(),
                const SizedBox(height: 16),
                const MorningReminderSection(),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.push('/onboarding?edit=1'),
                  child: Text(l.editProfile),
                ),
                const SizedBox(height: 24),
                const AccountSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
