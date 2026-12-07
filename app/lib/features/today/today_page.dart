import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('dd', locale).format(now),
                style: text.displayMedium,
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat.MMMM(locale).addPattern('EEEE', ' · ').format(now),
                style: text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
