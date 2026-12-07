// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get tabPast => '往日';

  @override
  String get tabToday => '今日';

  @override
  String get tabTomorrow => '明日';

  @override
  String get pastEmpty => '你写下的日记会出现在这里。';

  @override
  String get tomorrowEmpty => '有事拿不定主意时，来这里抽一张牌。';
}
