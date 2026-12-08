import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/crisis_detector.dart';

class CrisisSupportPage extends StatelessWidget {
  const CrisisSupportPage({super.key});
  static const _channel = MethodChannel('vela/journal');

  Future<void> _open(BuildContext context, CrisisResource resource) async {
    final l = AppLocalizations.of(context);
    bool opened;
    try {
      opened =
          await _channel.invokeMethod<bool>('openSupport', resource.uri) ==
          true;
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.contactError),
          content: SelectableText(resource.contact),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.confirmChoice),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // App translations resolve to a language only. Keep the system region for contacts.
    final resources = CrisisSupportCatalog.forLocale(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            vertical: 24,
          ),
          children: [
            Semantics(
              header: true,
              child: Text(l.crisisHeading, style: text.headlineLarge),
            ),
            const SizedBox(height: 16),
            Text(l.crisisCare, style: text.bodyLarge),
            const SizedBox(height: 12),
            Text(l.crisisImmediate, style: text.bodyLarge),
            const SizedBox(height: 24),
            for (final resource in resources)
              Card(
                child: ListTile(
                  onTap: () => _open(context, resource),
                  title: Text(l.crisisService(resource.id)),
                  subtitle: Text(resource.contact),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/today'),
              child: Text(l.returnToday),
            ),
          ],
        ),
      ),
    );
  }
}
