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

  @override
  String get birthHeading => 'Your birth details';

  @override
  String get chooseDate => 'Choose birth date';

  @override
  String get chooseTime => 'Choose birth time';

  @override
  String get chooseCity => 'Choose birth city';

  @override
  String get searchCity => 'Search cities or regions';

  @override
  String get noCities => 'Try another city or region.';

  @override
  String get confirmChoice => 'Confirm';

  @override
  String get nextStep => 'Continue';

  @override
  String get aiNote => 'AI-assisted content for personal reflection only.';

  @override
  String get invalidBirthTime =>
      'This time skips ahead locally. Choose another time.';

  @override
  String get realityHeading => 'Life right now';

  @override
  String get optionalAnswers => 'Answer any that feel relevant.';

  @override
  String get focusQuestion => 'What would you like to move forward?';

  @override
  String get drainQuestion => 'What keeps taking your energy?';

  @override
  String get changeQuestion => 'What would you like to change?';

  @override
  String get visionHeading => 'Your 90-day vision';

  @override
  String get visionHint => 'I want to finish my first sketchbook.';

  @override
  String get generateCard => 'Create my card';

  @override
  String get chartHeading => 'Your chart card';

  @override
  String get chartDetails => 'View details';

  @override
  String get shareCard => 'Share card';

  @override
  String get startJournal => 'Start journaling';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get saveProfile => 'Save changes';

  @override
  String get openProfile => 'View my card';

  @override
  String get chartMonth => 'This month';

  @override
  String get sharePreview => 'Share preview';

  @override
  String get birthHidden => 'Exact birth details are hidden.';

  @override
  String get shareImage => 'Share image';

  @override
  String get detailsHeading => 'Chart details';

  @override
  String get pillars => 'Four pillars';

  @override
  String get yearPillar => 'Year';

  @override
  String get monthPillar => 'Month';

  @override
  String get dayPillar => 'Day';

  @override
  String get hourPillar => 'Hour';

  @override
  String get distribution => 'Element counts';

  @override
  String get birthLocal => 'Birthplace clock time';

  @override
  String get solarTime => 'True solar time';

  @override
  String get solarShift => 'Date correction';

  @override
  String get sameDay => 'Same date';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Following day';

  @override
  String get longitudeOffset => 'Longitude offset from UTC';

  @override
  String get equationOffset => 'Equation of time';

  @override
  String get saveError => 'Couldn’t save. Try saving again.';

  @override
  String get shareError => 'Couldn’t share. Try again.';

  @override
  String chartKeyword(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'direct': 'Direct',
      'persistent': 'Persistent',
      'gentle': 'Gentle',
      'adaptable': 'Adaptable',
      'warm': 'Warm',
      'expressive': 'Expressive',
      'attentive': 'Attentive',
      'thoughtful': 'Thoughtful',
      'steady': 'Steady',
      'patient': 'Patient',
      'caring': 'Caring',
      'practical': 'Practical',
      'decisive': 'Decisive',
      'frank': 'Frank',
      'precise': 'Precise',
      'discerning': 'Discerning',
      'curious': 'Curious',
      'open': 'Open-minded',
      'observant': 'Observant',
      'reflective': 'Reflective',
      'inventive': 'Inventive',
      'enthusiastic': 'Enthusiastic',
      'dependable': 'Dependable',
      'organized': 'Organized',
      'receptive': 'Receptive',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String monthTone(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'same': 'You might revisit a rhythm that feels like your own.',
      'express': 'Try giving one idea a small, visible form.',
      'shape': 'Choose one thing you can shape at your own pace.',
      'pressure': 'Leave some space between a request and your answer.',
      'support': 'Notice who or what helps you feel replenished.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String elementName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wood': 'Wood',
      'fire': 'Fire',
      'earth': 'Earth',
      'metal': 'Metal',
      'water': 'Water',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String minutesValue(String minutes) {
    return '$minutes min';
  }
}
