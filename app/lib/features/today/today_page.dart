import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../onboarding/presentation/onboarding_controller.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final profile = ref.watch(userProfileProvider);
    final inset = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 24.0;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(inset, 32, inset, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    DateFormat('dd', locale).format(now),
                    style: text.displayMedium,
                  ),
                ),
                IconButton(
                  tooltip: l.openProfile,
                  onPressed: () => context.push('/profile-card'),
                  icon: const Icon(Icons.account_circle_outlined),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat.MMMM(locale).addPattern('EEEE', ' · ').format(now),
              style: text.labelMedium,
            ),
            if (profile != null) ...[
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 12),
              Text(l.visionHeading, style: text.labelMedium),
              const SizedBox(height: 8),
              Text(profile.vision90Days, style: text.titleLarge),
            ],
          ],
        ),
      ),
    );
  }
}
