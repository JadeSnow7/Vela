import 'dart:developer' as developer;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

class UnlockPage extends StatefulWidget {
  const UnlockPage({super.key});
  @override
  State<UnlockPage> createState() => _UnlockPageState();
}

class _UnlockPageState extends State<UnlockPage> {
  @override
  void initState() {
    super.initState();
    developer.Timeline.instantSync('tarot_unlock_viewed');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l.unlockReading, style: t.headlineLarge),
            const SizedBox(height: 12),
            Text(l.freeExhausted),
            for (final (title, detail) in [
              (l.monthlyOffer, l.monthlyDetail),
              (l.packOffer, l.packDetail),
              (l.rewardOffer, l.rewardDetail),
            ]) ...[
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              Text(title, style: t.titleLarge),
              const SizedBox(height: 8),
              Text(detail),
            ],
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/tomorrow'),
              child: Text(l.backToCards),
            ),
          ],
        ),
      ),
    );
  }
}
