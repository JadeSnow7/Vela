import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state.dart';
import '../../l10n/app_localizations.dart';

class TomorrowPage extends StatelessWidget {
  const TomorrowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EmptyState(AppLocalizations.of(context).tomorrowEmpty),
    );
  }
}
