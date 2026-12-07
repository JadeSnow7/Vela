// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabPast => 'Past';

  @override
  String get tabToday => 'Today';

  @override
  String get tabTomorrow => 'Tomorrow';

  @override
  String get pastEmpty => 'Your entries will appear here.';

  @override
  String get tomorrowEmpty =>
      'When a decision weighs on you, draw a card here.';
}
