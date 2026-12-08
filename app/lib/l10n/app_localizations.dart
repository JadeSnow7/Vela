import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @tabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tabPast;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tabTomorrow;

  /// No description provided for @pastEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your entries will appear here.'**
  String get pastEmpty;

  /// No description provided for @tomorrowEmpty.
  ///
  /// In en, this message translates to:
  /// **'When a decision weighs on you, draw a card here.'**
  String get tomorrowEmpty;

  /// No description provided for @birthHeading.
  ///
  /// In en, this message translates to:
  /// **'Your birth details'**
  String get birthHeading;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose birth date'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose birth time'**
  String get chooseTime;

  /// No description provided for @chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose birth city'**
  String get chooseCity;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search cities or regions'**
  String get searchCity;

  /// No description provided for @noCities.
  ///
  /// In en, this message translates to:
  /// **'Try another city or region.'**
  String get noCities;

  /// No description provided for @confirmChoice.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmChoice;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get nextStep;

  /// No description provided for @aiNote.
  ///
  /// In en, this message translates to:
  /// **'AI-assisted content for personal reflection only.'**
  String get aiNote;

  /// No description provided for @invalidBirthTime.
  ///
  /// In en, this message translates to:
  /// **'This time skips ahead locally. Choose another time.'**
  String get invalidBirthTime;

  /// No description provided for @realityHeading.
  ///
  /// In en, this message translates to:
  /// **'Life right now'**
  String get realityHeading;

  /// No description provided for @optionalAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answer any that feel relevant.'**
  String get optionalAnswers;

  /// No description provided for @focusQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would you like to move forward?'**
  String get focusQuestion;

  /// No description provided for @drainQuestion.
  ///
  /// In en, this message translates to:
  /// **'What keeps taking your energy?'**
  String get drainQuestion;

  /// No description provided for @changeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would you like to change?'**
  String get changeQuestion;

  /// No description provided for @visionHeading.
  ///
  /// In en, this message translates to:
  /// **'Your 90-day vision'**
  String get visionHeading;

  /// No description provided for @visionHint.
  ///
  /// In en, this message translates to:
  /// **'I want to finish my first sketchbook.'**
  String get visionHint;

  /// No description provided for @generateCard.
  ///
  /// In en, this message translates to:
  /// **'Create my card'**
  String get generateCard;

  /// No description provided for @chartHeading.
  ///
  /// In en, this message translates to:
  /// **'Your chart card'**
  String get chartHeading;

  /// No description provided for @chartDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get chartDetails;

  /// No description provided for @shareCard.
  ///
  /// In en, this message translates to:
  /// **'Share card'**
  String get shareCard;

  /// No description provided for @startJournal.
  ///
  /// In en, this message translates to:
  /// **'Start journaling'**
  String get startJournal;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveProfile;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'View my card'**
  String get openProfile;

  /// No description provided for @chartMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get chartMonth;

  /// No description provided for @sharePreview.
  ///
  /// In en, this message translates to:
  /// **'Share preview'**
  String get sharePreview;

  /// No description provided for @birthHidden.
  ///
  /// In en, this message translates to:
  /// **'Exact birth details are hidden.'**
  String get birthHidden;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImage;

  /// No description provided for @detailsHeading.
  ///
  /// In en, this message translates to:
  /// **'Chart details'**
  String get detailsHeading;

  /// No description provided for @pillars.
  ///
  /// In en, this message translates to:
  /// **'Four pillars'**
  String get pillars;

  /// No description provided for @yearPillar.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get yearPillar;

  /// No description provided for @monthPillar.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthPillar;

  /// No description provided for @dayPillar.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayPillar;

  /// No description provided for @hourPillar.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get hourPillar;

  /// No description provided for @distribution.
  ///
  /// In en, this message translates to:
  /// **'Element counts'**
  String get distribution;

  /// No description provided for @birthLocal.
  ///
  /// In en, this message translates to:
  /// **'Birthplace clock time'**
  String get birthLocal;

  /// No description provided for @solarTime.
  ///
  /// In en, this message translates to:
  /// **'True solar time'**
  String get solarTime;

  /// No description provided for @solarShift.
  ///
  /// In en, this message translates to:
  /// **'Date correction'**
  String get solarShift;

  /// No description provided for @sameDay.
  ///
  /// In en, this message translates to:
  /// **'Same date'**
  String get sameDay;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Following day'**
  String get nextDay;

  /// No description provided for @longitudeOffset.
  ///
  /// In en, this message translates to:
  /// **'Longitude offset from UTC'**
  String get longitudeOffset;

  /// No description provided for @equationOffset.
  ///
  /// In en, this message translates to:
  /// **'Equation of time'**
  String get equationOffset;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Try saving again.'**
  String get saveError;

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t share. Try again.'**
  String get shareError;

  /// No description provided for @chartKeyword.
  ///
  /// In en, this message translates to:
  /// **'{id, select, direct{Direct} persistent{Persistent} gentle{Gentle} adaptable{Adaptable} warm{Warm} expressive{Expressive} attentive{Attentive} thoughtful{Thoughtful} steady{Steady} patient{Patient} caring{Caring} practical{Practical} decisive{Decisive} frank{Frank} precise{Precise} discerning{Discerning} curious{Curious} open{Open-minded} observant{Observant} reflective{Reflective} inventive{Inventive} enthusiastic{Enthusiastic} dependable{Dependable} organized{Organized} receptive{Receptive} other{—}}'**
  String chartKeyword(String id);

  /// No description provided for @monthTone.
  ///
  /// In en, this message translates to:
  /// **'{id, select, same{You might revisit a rhythm that feels like your own.} express{Try giving one idea a small, visible form.} shape{Choose one thing you can shape at your own pace.} pressure{Leave some space between a request and your answer.} support{Notice who or what helps you feel replenished.} other{—}}'**
  String monthTone(String id);

  /// No description provided for @elementName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, wood{Wood} fire{Fire} earth{Earth} metal{Metal} water{Water} other{—}}'**
  String elementName(String id);

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(String minutes);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
