import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 12,
          ),
          children: [
            Semantics(
              header: true,
              child: Text(l.aboutTitle, style: theme.headlineLarge),
            ),
            for (final (heading, body) in [
              (l.privacyDataHeading, l.privacyDataBody),
              (l.privacyServiceHeading, l.privacyServiceBody),
              (l.privacyProtectionHeading, l.privacyProtectionBody),
              (l.privacyControlHeading, l.privacyControlBody),
              (l.disclaimerHeading, l.disclaimerBody),
            ]) ...[
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(heading, style: theme.titleLarge),
              ),
              const SizedBox(height: 8),
              Text(body, style: theme.bodyLarge),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
