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

  @override
  String get writeEntry => 'Write an entry';

  @override
  String get writeAnother => 'Write another entry';

  @override
  String get viewEntry => 'Read entry';

  @override
  String get journalPrompt => 'What stayed with you today?';

  @override
  String get journalHint => 'Write what happened today…';

  @override
  String get journalMoodHeading => 'How did you feel?';

  @override
  String get journalOptional => 'Choose any that fit, or skip.';

  @override
  String get startDictation => 'Start dictation';

  @override
  String get stopDictation => 'Stop';

  @override
  String get listening => 'Listening';

  @override
  String get speechPermission =>
      'Allow speech and microphone access in Settings.';

  @override
  String get speechUnavailable =>
      'Dictation is unavailable. You can keep typing.';

  @override
  String get speechLanguage =>
      'Speech recognition is unavailable in this language.';

  @override
  String get saveEntry => 'Save entry';

  @override
  String get savingEntry => 'Saving your entry…';

  @override
  String get retryJournal => 'Retry';

  @override
  String get emptyJournal => 'Write a few words first.';

  @override
  String get journalStorageError =>
      'Couldn’t write to storage. Check available space.';

  @override
  String get journalReadError => 'Couldn’t read the journal file.';

  @override
  String get journalFeedbackError => 'Couldn’t prepare your reflection.';

  @override
  String get missingEntry => 'This entry could not be found.';

  @override
  String get affirmationHeading => 'Today’s affirmation';

  @override
  String get actionHeading => 'Micro-action';

  @override
  String get crisisHeading => 'Support is here';

  @override
  String get crisisCare =>
      'You deserve support. Reach out to someone you trust.';

  @override
  String get crisisImmediate =>
      'If you’re in immediate danger, call local emergency services now.';

  @override
  String get openSupport => 'Find support';

  @override
  String get returnToday => 'Return to Today';

  @override
  String get contactError =>
      'Couldn’t open this contact. Copy the details below.';

  @override
  String get reminderHeading => 'Morning reminder';

  @override
  String get reminderTime => 'Set reminder time';

  @override
  String get reminderDenied =>
      'Allow notifications in Settings to receive reminders.';

  @override
  String get reminderError => 'Couldn’t update your reminder. Try again.';

  @override
  String get reminderNoticeTitle => 'Your morning journal';

  @override
  String get reminderNoticeBody =>
      'Take a moment to write down what’s on your mind.';

  @override
  String journalMood(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'calm': 'Calm',
      'hopeful': 'Hopeful',
      'tense': 'Tense',
      'tired': 'Tired',
      'relieved': 'Relieved',
      'low': 'Low',
      'scattered': 'Distracted',
      'grateful': 'Grateful',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String journalAffirmation(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'calm': 'I can carry this quiet moment with me.',
      'hopeful': 'I can give one hope a little room today.',
      'tense': 'I can pause before deciding what comes next.',
      'tired': 'I can give myself a moment of rest.',
      'relieved': 'I can notice what feels easier now.',
      'low': 'I can take today at my own pace.',
      'scattered': 'I can return to one thing at a time.',
      'grateful': 'I can hold on to one thing I appreciate.',
      'balanced': 'I can make space for what I feel today.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String journalAction(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wood': 'Write down one thing you want to try today.',
      'fire': 'Send someone a short thank-you.',
      'earth': 'Put one thing on your desk back in place.',
      'metal': 'Cross one optional task off today’s list.',
      'water': 'Pour a glass of water and take a sip.',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String crisisService(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'mainland': 'Mainland China · Mental health support',
      'hope': 'Mainland China · Hope 24 crisis support',
      'hongkong': 'Hong Kong · The Samaritan Befrienders',
      'taiwan': 'Taiwan · Emotional support',
      'us': 'United States · Suicide and crisis support',
      'canada': 'Canada · Suicide crisis support',
      'samaritans': 'UK · Samaritans listening service',
      'nhs': 'Great Britain · Urgent NHS advice',
      'directory': 'Find a helpline by country',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get startingDictation => 'Preparing dictation…';

  @override
  String get finishingDictation => 'Finishing dictation…';

  @override
  String get selectedMood => 'Selected';
}
