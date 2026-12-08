import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/birth_cities.dart';

class CityPickerSheet extends StatefulWidget {
  const CityPickerSheet({super.key});
  @override
  State<CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<CityPickerSheet> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final cities = searchBirthCities(query);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: .85,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  l.chooseCity,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextField(
                  decoration: InputDecoration(
                    labelText: l.searchCity,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
                if (cities.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(l.noCities),
                  ),
                Expanded(
                  child: ListView.builder(
                    key: ValueKey(query),
                    itemCount: cities.length,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemBuilder: (context, index) {
                      final c = cities[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(zh ? c.zhName : c.enName),
                        subtitle: Text(zh ? c.zhRegion : c.enRegion),
                        onTap: () => Navigator.pop(context, c),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
