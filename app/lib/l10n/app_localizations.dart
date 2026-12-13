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

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get tabRecord;

  /// No description provided for @tabReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get tabReview;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @returnHome.
  ///
  /// In en, this message translates to:
  /// **'Return home'**
  String get returnHome;

  /// No description provided for @arcIntro.
  ///
  /// In en, this message translates to:
  /// **'Explore one concern over four short reflections.'**
  String get arcIntro;

  /// No description provided for @arcStart.
  ///
  /// In en, this message translates to:
  /// **'Start a reflection'**
  String get arcStart;

  /// No description provided for @arcNew.
  ///
  /// In en, this message translates to:
  /// **'New reflection'**
  String get arcNew;

  /// No description provided for @arcTopic.
  ///
  /// In en, this message translates to:
  /// **'What’s on your mind?'**
  String get arcTopic;

  /// No description provided for @arcInput.
  ///
  /// In en, this message translates to:
  /// **'What feels important right now?'**
  String get arcInput;

  /// No description provided for @arcContext.
  ///
  /// In en, this message translates to:
  /// **'Background (optional)'**
  String get arcContext;

  /// No description provided for @arcSend.
  ///
  /// In en, this message translates to:
  /// **'Submit reflection'**
  String get arcSend;

  /// No description provided for @arcSending.
  ///
  /// In en, this message translates to:
  /// **'Preparing your reflection…'**
  String get arcSending;

  /// No description provided for @arcContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue reflection'**
  String get arcContinue;

  /// No description provided for @arcView.
  ///
  /// In en, this message translates to:
  /// **'View reflection'**
  String get arcView;

  /// No description provided for @arcJournal.
  ///
  /// In en, this message translates to:
  /// **'Write an observation'**
  String get arcJournal;

  /// No description provided for @arcWait.
  ///
  /// In en, this message translates to:
  /// **'Continue after {time}'**
  String arcWait(String time);

  /// No description provided for @arcStepOne.
  ///
  /// In en, this message translates to:
  /// **'Name the concern'**
  String get arcStepOne;

  /// No description provided for @arcStepTwo.
  ///
  /// In en, this message translates to:
  /// **'Notice a situation'**
  String get arcStepTwo;

  /// No description provided for @arcStepThree.
  ///
  /// In en, this message translates to:
  /// **'Try a small action'**
  String get arcStepThree;

  /// No description provided for @arcStepFour.
  ///
  /// In en, this message translates to:
  /// **'Look back'**
  String get arcStepFour;

  /// No description provided for @arcPromptTwo.
  ///
  /// In en, this message translates to:
  /// **'What happened in one recent situation?'**
  String get arcPromptTwo;

  /// No description provided for @arcPromptThree.
  ///
  /// In en, this message translates to:
  /// **'What small change would you like to try?'**
  String get arcPromptThree;

  /// No description provided for @arcPromptFour.
  ///
  /// In en, this message translates to:
  /// **'What did you notice over these days?'**
  String get arcPromptFour;

  /// No description provided for @arcPrevious.
  ///
  /// In en, this message translates to:
  /// **'A question to revisit'**
  String get arcPrevious;

  /// No description provided for @arcArchive.
  ///
  /// In en, this message translates to:
  /// **'Past reflections'**
  String get arcArchive;

  /// No description provided for @arcShelve.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get arcShelve;

  /// No description provided for @arcShelveAsk.
  ///
  /// In en, this message translates to:
  /// **'Set this reflection aside?'**
  String get arcShelveAsk;

  /// No description provided for @arcShelveNote.
  ///
  /// In en, this message translates to:
  /// **'You can revisit these steps in Review.'**
  String get arcShelveNote;

  /// No description provided for @arcKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep reflection'**
  String get arcKeep;

  /// No description provided for @arcShelved.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get arcShelved;

  /// No description provided for @arcCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get arcCompleted;

  /// No description provided for @arcFeedback.
  ///
  /// In en, this message translates to:
  /// **'How do you feel now?'**
  String get arcFeedback;

  /// No description provided for @arcClearer.
  ///
  /// In en, this message translates to:
  /// **'Clearer'**
  String get arcClearer;

  /// No description provided for @arcLighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get arcLighter;

  /// No description provided for @arcThinking.
  ///
  /// In en, this message translates to:
  /// **'Still thinking'**
  String get arcThinking;

  /// No description provided for @arcUnhelpful.
  ///
  /// In en, this message translates to:
  /// **'Not helpful'**
  String get arcUnhelpful;

  /// No description provided for @arcNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get arcNote;

  /// No description provided for @arcSaveFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get arcSaveFeedback;

  /// No description provided for @arcSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get arcSkip;

  /// No description provided for @arcJournalSource.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get arcJournalSource;

  /// No description provided for @arcTurnSource.
  ///
  /// In en, this message translates to:
  /// **'Earlier step'**
  String get arcTurnSource;

  /// No description provided for @arcProfileSource.
  ///
  /// In en, this message translates to:
  /// **'Profile background'**
  String get arcProfileSource;

  /// No description provided for @arcOffline.
  ///
  /// In en, this message translates to:
  /// **'Working offline. Saved reflections are available.'**
  String get arcOffline;

  /// No description provided for @arcMissing.
  ///
  /// In en, this message translates to:
  /// **'This reflection is unavailable.'**
  String get arcMissing;

  /// No description provided for @arcSyncError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t refresh your reflections.'**
  String get arcSyncError;

  /// No description provided for @arcCacheError.
  ///
  /// In en, this message translates to:
  /// **'Saved reflections could not be read.'**
  String get arcCacheError;

  /// No description provided for @arcInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check your entries and try again.'**
  String get arcInvalid;

  /// No description provided for @arcZoneError.
  ///
  /// In en, this message translates to:
  /// **'Check your device time zone.'**
  String get arcZoneError;

  /// No description provided for @arcEntitlement.
  ///
  /// In en, this message translates to:
  /// **'Access is required to start this reflection.'**
  String get arcEntitlement;

  /// No description provided for @arcConflict.
  ///
  /// In en, this message translates to:
  /// **'The reflection changed. Reopen it to continue.'**
  String get arcConflict;

  /// No description provided for @arcBusy.
  ///
  /// In en, this message translates to:
  /// **'This step is processing. Try again shortly.'**
  String get arcBusy;

  /// No description provided for @arcActiveExists.
  ///
  /// In en, this message translates to:
  /// **'Continue your open reflection from Home.'**
  String get arcActiveExists;

  /// No description provided for @arcLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached. Try again tomorrow.'**
  String get arcLimit;

  /// No description provided for @arcGenerationError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t finish this reflection. Try again.'**
  String get arcGenerationError;

  /// No description provided for @arcReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reflection reminder'**
  String get arcReminderTitle;

  /// No description provided for @arcReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your next step is ready whenever you are.'**
  String get arcReminderBody;

  /// No description provided for @arcRequired.
  ///
  /// In en, this message translates to:
  /// **'Add your concern and how things feel now.'**
  String get arcRequired;

  /// No description provided for @arcResponse.
  ///
  /// In en, this message translates to:
  /// **'Your observation'**
  String get arcResponse;

  /// No description provided for @arcCare.
  ///
  /// In en, this message translates to:
  /// **'Let’s pause and find some support.'**
  String get arcCare;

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

  /// No description provided for @enterHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get enterHome;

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

  /// No description provided for @unknownBirthTime.
  ///
  /// In en, this message translates to:
  /// **'I’m unsure of my birth time'**
  String get unknownBirthTime;

  /// No description provided for @threePillars.
  ///
  /// In en, this message translates to:
  /// **'Three pillars'**
  String get threePillars;

  /// No description provided for @dateOnlyChart.
  ///
  /// In en, this message translates to:
  /// **'Calculated by birth date without a specific birth time.'**
  String get dateOnlyChart;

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

  /// No description provided for @writeEntry.
  ///
  /// In en, this message translates to:
  /// **'Write an entry'**
  String get writeEntry;

  /// No description provided for @writeAnother.
  ///
  /// In en, this message translates to:
  /// **'Write another entry'**
  String get writeAnother;

  /// No description provided for @viewEntry.
  ///
  /// In en, this message translates to:
  /// **'Read entry'**
  String get viewEntry;

  /// No description provided for @journalPrompt.
  ///
  /// In en, this message translates to:
  /// **'What stayed with you today?'**
  String get journalPrompt;

  /// No description provided for @journalHint.
  ///
  /// In en, this message translates to:
  /// **'Write what happened today…'**
  String get journalHint;

  /// No description provided for @journalMoodHeading.
  ///
  /// In en, this message translates to:
  /// **'How did you feel?'**
  String get journalMoodHeading;

  /// No description provided for @journalOptional.
  ///
  /// In en, this message translates to:
  /// **'Choose any that fit, or skip.'**
  String get journalOptional;

  /// No description provided for @startDictation.
  ///
  /// In en, this message translates to:
  /// **'Start dictation'**
  String get startDictation;

  /// No description provided for @stopDictation.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopDictation;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get listening;

  /// No description provided for @speechPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow speech and microphone access in Settings.'**
  String get speechPermission;

  /// No description provided for @speechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Dictation is unavailable. You can keep typing.'**
  String get speechUnavailable;

  /// No description provided for @speechLanguage.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is unavailable in this language.'**
  String get speechLanguage;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get saveEntry;

  /// No description provided for @savingEntry.
  ///
  /// In en, this message translates to:
  /// **'Saving your entry…'**
  String get savingEntry;

  /// No description provided for @retryJournal.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryJournal;

  /// No description provided for @emptyJournal.
  ///
  /// In en, this message translates to:
  /// **'Write a few words first.'**
  String get emptyJournal;

  /// No description provided for @journalStorageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t write to storage. Check available space.'**
  String get journalStorageError;

  /// No description provided for @journalReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the journal file.'**
  String get journalReadError;

  /// No description provided for @journalFeedbackError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t prepare your reflection.'**
  String get journalFeedbackError;

  /// No description provided for @missingEntry.
  ///
  /// In en, this message translates to:
  /// **'This entry could not be found.'**
  String get missingEntry;

  /// No description provided for @affirmationHeading.
  ///
  /// In en, this message translates to:
  /// **'Today’s affirmation'**
  String get affirmationHeading;

  /// No description provided for @actionHeading.
  ///
  /// In en, this message translates to:
  /// **'Micro-action'**
  String get actionHeading;

  /// No description provided for @crisisHeading.
  ///
  /// In en, this message translates to:
  /// **'Support is here'**
  String get crisisHeading;

  /// No description provided for @crisisCare.
  ///
  /// In en, this message translates to:
  /// **'You deserve support. Reach out to someone you trust.'**
  String get crisisCare;

  /// No description provided for @crisisImmediate.
  ///
  /// In en, this message translates to:
  /// **'If you’re in immediate danger, call local emergency services now.'**
  String get crisisImmediate;

  /// No description provided for @openSupport.
  ///
  /// In en, this message translates to:
  /// **'Find support'**
  String get openSupport;

  /// No description provided for @contactError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open this contact. Copy the details below.'**
  String get contactError;

  /// No description provided for @reminderHeading.
  ///
  /// In en, this message translates to:
  /// **'Morning reminder'**
  String get reminderHeading;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Set reminder time'**
  String get reminderTime;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications in Settings to receive reminders.'**
  String get reminderDenied;

  /// No description provided for @reminderError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update your reminder. Try again.'**
  String get reminderError;

  /// No description provided for @reminderNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your morning journal'**
  String get reminderNoticeTitle;

  /// No description provided for @reminderNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Take a moment to write down what’s on your mind.'**
  String get reminderNoticeBody;

  /// No description provided for @journalMood.
  ///
  /// In en, this message translates to:
  /// **'{id, select, calm{Calm} hopeful{Hopeful} tense{Tense} tired{Tired} relieved{Relieved} low{Low} scattered{Distracted} grateful{Grateful} other{—}}'**
  String journalMood(String id);

  /// No description provided for @journalAffirmation.
  ///
  /// In en, this message translates to:
  /// **'{id, select, calm{I can carry this quiet moment with me.} hopeful{I can give one hope a little room today.} tense{I can pause before deciding what comes next.} tired{I can give myself a moment of rest.} relieved{I can notice what feels easier now.} low{I can take today at my own pace.} scattered{I can return to one thing at a time.} grateful{I can hold on to one thing I appreciate.} balanced{I can make space for what I feel today.} other{—}}'**
  String journalAffirmation(String id);

  /// No description provided for @journalAction.
  ///
  /// In en, this message translates to:
  /// **'{id, select, wood{Write down one thing you want to try today.} fire{Send someone a short thank-you.} earth{Put one thing on your desk back in place.} metal{Cross one optional task off today’s list.} water{Pour a glass of water and take a sip.} other{—}}'**
  String journalAction(String id);

  /// No description provided for @crisisService.
  ///
  /// In en, this message translates to:
  /// **'{id, select, mainland{Mainland China · Mental health support} hope{Mainland China · Hope 24 crisis support} hongkong{Hong Kong · The Samaritan Befrienders} taiwan{Taiwan · Emotional support} us{United States · Suicide and crisis support} canada{Canada · Suicide crisis support} samaritans{UK · Samaritans listening service} nhs{Great Britain · Urgent NHS advice} directory{Find a helpline by country} other{—}}'**
  String crisisService(String id);

  /// No description provided for @startingDictation.
  ///
  /// In en, this message translates to:
  /// **'Preparing dictation…'**
  String get startingDictation;

  /// No description provided for @finishingDictation.
  ///
  /// In en, this message translates to:
  /// **'Finishing dictation…'**
  String get finishingDictation;

  /// No description provided for @selectedMood.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedMood;

  /// No description provided for @manualAction.
  ///
  /// In en, this message translates to:
  /// **'Add your own action'**
  String get manualAction;

  /// No description provided for @singleSpread.
  ///
  /// In en, this message translates to:
  /// **'One card'**
  String get singleSpread;

  /// No description provided for @threeSpread.
  ///
  /// In en, this message translates to:
  /// **'Three cards'**
  String get threeSpread;

  /// No description provided for @shuffleCards.
  ///
  /// In en, this message translates to:
  /// **'Shuffle again'**
  String get shuffleCards;

  /// No description provided for @tarotQuestion.
  ///
  /// In en, this message translates to:
  /// **'What’s on your mind? (optional)'**
  String get tarotQuestion;

  /// No description provided for @revealAll.
  ///
  /// In en, this message translates to:
  /// **'Reveal all'**
  String get revealAll;

  /// No description provided for @revealCard.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal'**
  String get revealCard;

  /// No description provided for @tarotPresent.
  ///
  /// In en, this message translates to:
  /// **'① Present'**
  String get tarotPresent;

  /// No description provided for @tarotKey.
  ///
  /// In en, this message translates to:
  /// **'② Focus'**
  String get tarotKey;

  /// No description provided for @tarotNext.
  ///
  /// In en, this message translates to:
  /// **'③ Next step'**
  String get tarotNext;

  /// No description provided for @tarotUpright.
  ///
  /// In en, this message translates to:
  /// **'Upright'**
  String get tarotUpright;

  /// No description provided for @tarotReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get tarotReversed;

  /// No description provided for @readOne.
  ///
  /// In en, this message translates to:
  /// **'Read with my journal'**
  String get readOne;

  /// No description provided for @readThree.
  ///
  /// In en, this message translates to:
  /// **'Read all three with my journal'**
  String get readThree;

  /// No description provided for @freeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} free remaining'**
  String freeCount(int count);

  /// No description provided for @creditCount.
  ///
  /// In en, this message translates to:
  /// **'{count} credits left'**
  String creditCount(int count);

  /// No description provided for @subActive.
  ///
  /// In en, this message translates to:
  /// **'Subscribed'**
  String get subActive;

  /// No description provided for @unlockReading.
  ///
  /// In en, this message translates to:
  /// **'Unlock readings'**
  String get unlockReading;

  /// No description provided for @threeReading.
  ///
  /// In en, this message translates to:
  /// **'Three-card reading'**
  String get threeReading;

  /// No description provided for @journalCitations.
  ///
  /// In en, this message translates to:
  /// **'From your journal'**
  String get journalCitations;

  /// No description provided for @readingAction.
  ///
  /// In en, this message translates to:
  /// **'An optional step'**
  String get readingAction;

  /// No description provided for @addTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Add to tomorrow'**
  String get addTomorrow;

  /// No description provided for @addedTomorrow.
  ///
  /// In en, this message translates to:
  /// **'✓ Added to tomorrow'**
  String get addedTomorrow;

  /// No description provided for @tomorrowActions.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow’s actions'**
  String get tomorrowActions;

  /// No description provided for @cloudNeeded.
  ///
  /// In en, this message translates to:
  /// **'Connect to the cloud service to read with your journal.'**
  String get cloudNeeded;

  /// No description provided for @dailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached today’s reading limit. Try again tomorrow.'**
  String get dailyLimit;

  /// No description provided for @readingBusy.
  ///
  /// In en, this message translates to:
  /// **'Reading with your journal…'**
  String get readingBusy;

  /// No description provided for @readingInProgress.
  ///
  /// In en, this message translates to:
  /// **'This reading is still being prepared. Try again shortly.'**
  String get readingInProgress;

  /// No description provided for @modelFailure.
  ///
  /// In en, this message translates to:
  /// **'The reading service couldn’t complete this reading. Try again.'**
  String get modelFailure;

  /// No description provided for @syncFailure.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sync this record. Check your connection and retry.'**
  String get syncFailure;

  /// No description provided for @freeExhausted.
  ///
  /// In en, this message translates to:
  /// **'You’ve used your three free readings. Journaling, drawing cards and basic meanings stay free.'**
  String get freeExhausted;

  /// No description provided for @monthlyOffer.
  ///
  /// In en, this message translates to:
  /// **'Vela Pro monthly'**
  String get monthlyOffer;

  /// No description provided for @monthlyDetail.
  ///
  /// In en, this message translates to:
  /// **'Unlock deep readings and follow-ups during your subscription.'**
  String get monthlyDetail;

  /// No description provided for @packOffer.
  ///
  /// In en, this message translates to:
  /// **'Reading packs'**
  String get packOffer;

  /// No description provided for @packDetail.
  ///
  /// In en, this message translates to:
  /// **'One-time purchases. Reading credits never expire.'**
  String get packDetail;

  /// No description provided for @rewardOffer.
  ///
  /// In en, this message translates to:
  /// **'Exchange a short ad for a reading'**
  String get rewardOffer;

  /// No description provided for @rewardDetail.
  ///
  /// In en, this message translates to:
  /// **'Once per day. Coming soon. Journaling and drawing cards are banner-free.'**
  String get rewardDetail;

  /// No description provided for @backToCards.
  ///
  /// In en, this message translates to:
  /// **'Back to card meanings'**
  String get backToCards;

  /// No description provided for @tarotMissing.
  ///
  /// In en, this message translates to:
  /// **'This draw could not be found.'**
  String get tarotMissing;

  /// No description provided for @readingSummary.
  ///
  /// In en, this message translates to:
  /// **'Your reflection'**
  String get readingSummary;

  /// No description provided for @tarotName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, fool{The Fool} magician{The Magician} high_priestess{The High Priestess} empress{The Empress} emperor{The Emperor} hierophant{The Hierophant} lovers{The Lovers} chariot{The Chariot} strength{Strength} hermit{The Hermit} wheel_of_fortune{Wheel of Fortune} justice{Justice} hanged_man{The Hanged Man} death{Death} temperance{Temperance} devil{The Devil} tower{The Tower} star{The Star} moon{The Moon} sun{The Sun} judgement{Judgement} world{The World} wands_1{Ace of Wands} wands_2{Two of Wands} wands_3{Three of Wands} wands_4{Four of Wands} wands_5{Five of Wands} wands_6{Six of Wands} wands_7{Seven of Wands} wands_8{Eight of Wands} wands_9{Nine of Wands} wands_10{Ten of Wands} wands_11{Page of Wands} wands_12{Knight of Wands} wands_13{Queen of Wands} wands_14{King of Wands} cups_1{Ace of Cups} cups_2{Two of Cups} cups_3{Three of Cups} cups_4{Four of Cups} cups_5{Five of Cups} cups_6{Six of Cups} cups_7{Seven of Cups} cups_8{Eight of Cups} cups_9{Nine of Cups} cups_10{Ten of Cups} cups_11{Page of Cups} cups_12{Knight of Cups} cups_13{Queen of Cups} cups_14{King of Cups} swords_1{Ace of Swords} swords_2{Two of Swords} swords_3{Three of Swords} swords_4{Four of Swords} swords_5{Five of Swords} swords_6{Six of Swords} swords_7{Seven of Swords} swords_8{Eight of Swords} swords_9{Nine of Swords} swords_10{Ten of Swords} swords_11{Page of Swords} swords_12{Knight of Swords} swords_13{Queen of Swords} swords_14{King of Swords} pentacles_1{Ace of Pentacles} pentacles_2{Two of Pentacles} pentacles_3{Three of Pentacles} pentacles_4{Four of Pentacles} pentacles_5{Five of Pentacles} pentacles_6{Six of Pentacles} pentacles_7{Seven of Pentacles} pentacles_8{Eight of Pentacles} pentacles_9{Nine of Pentacles} pentacles_10{Ten of Pentacles} pentacles_11{Page of Pentacles} pentacles_12{Knight of Pentacles} pentacles_13{Queen of Pentacles} pentacles_14{King of Pentacles} other{}}'**
  String tarotName(String id);

  /// No description provided for @tarotUp.
  ///
  /// In en, this message translates to:
  /// **'{id, select, fool{Try a small step into something unfamiliar.} magician{Put one skill you already have to work.} high_priestess{Leave room for a thought you have yet to voice.} empress{Tend to something that is beginning to grow.} emperor{A clear boundary can make cooperation easier.} hierophant{Ask someone you trust about an established practice.} lovers{Name the value you want your choice to reflect.} chariot{Choose a direction before gathering momentum.} strength{Hold a boundary with a gentle voice.} hermit{Take a quiet moment to notice your own guidance.} wheel_of_fortune{Notice the choices a change has opened.} justice{Weigh the facts alongside your feelings.} hanged_man{Pause and look at the situation from another angle.} death{Notice which chapter is ready to close.} temperance{Experiment with a balance between two needs.} devil{Notice a habit that keeps pulling your attention.} tower{Look for stable support during a change.} star{Notice a small sign that makes hope tangible.} moon{Allow uncertainty while more details emerge.} sun{Share a moment of uncomplicated joy.} judgement{Look back for a lesson you can carry forward.} world{Mark the completion of a meaningful chapter.} wands_1{Follow a spark with a small experiment.} wands_2{Choose one of two directions to explore.} wands_3{See what came back from your first effort.} wands_4{Celebrate a milestone with your companions.} wands_5{Look for a fresh idea among differing views.} wands_6{Accept recognition for work you have done.} wands_7{Stand up for something you value.} wands_8{Communicate the next step while details are clear.} wands_9{Save some strength for the final stretch.} wands_10{Take stock of tasks that could be shared.} wands_11{Let curiosity lead you to a new experiment.} wands_12{Give your enthusiasm a clear direction.} wands_13{Invite someone in with genuine warmth.} wands_14{Describe a vision others can contribute to.} cups_1{Name a feeling as it emerges.} cups_2{Build connection by listening closely.} cups_3{Share a small celebration with friends.} cups_4{Check your interest before accepting an invitation.} cups_5{Acknowledge a loss and notice support still present.} cups_6{Recall a kindness that helped you feel safe.} cups_7{Set appealing options side by side.} cups_8{Make space by leaving a draining arrangement.} cups_9{Notice a satisfaction already within reach.} cups_10{Discuss a shared hope with people close to you.} cups_11{Meet an unexpected expression with curiosity.} cups_12{Turn goodwill into a thoughtful invitation.} cups_13{Listen to someone while noticing your own feelings.} cups_14{Settle your emotions before responding.} swords_1{Write the central question in one clear sentence.} swords_2{Gather one detail that could clarify a choice.} swords_3{Name a hurt without rushing past it.} swords_4{Take a quiet break before responding.} swords_5{Consider the cost of winning an argument.} swords_6{Take needed support with you through a transition.} swords_7{Give a private plan room to develop.} swords_8{Distinguish an actual constraint from an assumption.} swords_9{Put a recurring worry into words.} swords_10{Recognize the close of a demanding chapter.} swords_11{Check what you heard with curiosity.} swords_12{Act on a clear idea while it is timely.} swords_13{Express a need directly and kindly.} swords_14{Apply a consistent standard to the choice ahead.} pentacles_1{Notice a practical opportunity within reach.} pentacles_2{Find a sustainable rhythm between responsibilities.} pentacles_3{Improve a project with complementary skills.} pentacles_4{Notice how resources shape your sense of safety.} pentacles_5{Specify the kind of practical help you need.} pentacles_6{Allow choice on both sides of an exchange.} pentacles_7{Observe what a long investment has produced.} pentacles_8{Refine one detail through focused practice.} pentacles_9{Enjoy a comfort your own effort made possible.} pentacles_10{Discuss the support you hope will last.} pentacles_11{Approach a practical skill as a beginner.} pentacles_12{Finish the task at hand at a steady pace.} pentacles_13{Improve daily life with a concrete act of care.} pentacles_14{Use existing resources to support a lasting goal.} other{}}'**
  String tarotUp(String id);

  /// No description provided for @tarotDown.
  ///
  /// In en, this message translates to:
  /// **'{id, select, fool{Check your footing before setting off.} magician{Choose one practical use for your scattered energy.} high_priestess{Separate your own impressions from outside expectations.} empress{Include yourself in the care you offer others.} emperor{Consider where an old rule could bend.} hierophant{Check whether an inherited custom still fits.} lovers{Make space to discuss needs that differ.} chariot{Slow down enough to check your course.} strength{Try a gentler approach when effort feels heavy.} hermit{Share a recurring thought with someone you trust.} wheel_of_fortune{Focus on one part of the situation you can adjust.} justice{Listen for a perspective you may have missed.} hanged_man{Choose a time to revisit what feels suspended.} death{Loosen one commitment that no longer fits.} temperance{Reduce one demand that has tipped the balance.} devil{Reclaim a small choice within a familiar pattern.} tower{Make room for an adjustment you have postponed.} star{Bring a distant hope closer with one small step.} moon{Separate an assumption from something you know.} sun{A quiet improvement deserves your attention too.} judgement{Revisit an earlier attempt with less self-blame.} world{Choose one loose end to attend to before closing.} wands_1{Let an idea settle before committing.} wands_2{Narrow the plan to make choosing easier.} wands_3{Give a delayed response a little more time.} wands_4{Mark progress in a way that fits your pace.} wands_5{Bring a disagreement back to a shared question.} wands_6{Measure progress by a standard of your own.} wands_7{Decide which argument you can set down.} wands_8{Sort competing messages before responding.} wands_9{Ask someone to share the load when tired.} wands_10{Release a task someone else can take on.} wands_11{Write the idea down before making promises.} wands_12{Check the timing before spending your energy.} wands_13{Keep a little creative space for yourself.} wands_14{Invite feedback about the direction you have set.} cups_1{Notice an emotion you have put aside.} cups_2{Clarify one point you understand differently.} cups_3{Choose a gathering that fits your energy.} cups_4{Reconsider an invitation you overlooked.} cups_5{Ease back into a familiar routine.} cups_6{Consider an old memory in today\'s context.} cups_7{Investigate one option you can verify.} cups_8{Ask what still feels worth staying for.} cups_9{Distinguish fulfillment from public approval.} cups_10{Allow for different pictures of happiness.} cups_11{Put a tender feeling into simple words.} cups_12{Check an expectation against the situation.} cups_13{Keep some of your care for yourself.} cups_14{Find a safe setting for a feeling you held back.} swords_1{Check a fact that remains unclear.} swords_2{Acknowledge hesitation and narrow your options.} swords_3{Allow a difficult connection time to mend.} swords_4{Notice a physical cue that asks for rest.} swords_5{Try reopening a conversation more gently.} swords_6{Notice what makes a transition hard to finish.} swords_7{Replace an unnecessary detour with honesty.} swords_8{Test a boundary that may be more flexible.} swords_9{Share a concern with someone trustworthy.} swords_10{Start with one small act of recovery.} swords_11{Organize a question before speaking.} swords_12{Check that you understood before rushing ahead.} swords_13{Make room for empathy alongside clear judgment.} swords_14{Ask someone to point out a gap in your reasoning.} pentacles_1{Estimate the time an opportunity requires.} pentacles_2{Simplify a task you have been juggling.} pentacles_3{Clarify responsibilities within a collaboration.} pentacles_4{Share something you can comfortably spare.} pentacles_5{Notice a source of support within reach.} pentacles_6{Check whether an exchange feels fair to both people.} pentacles_7{Reassess the cost of waiting.} pentacles_8{Find a small improvement in a routine task.} pentacles_9{Define what enough feels like for you.} pentacles_10{Consider whether an inherited expectation fits.} pentacles_11{Break a learning goal into one exercise.} pentacles_12{Allow a little flexibility in a fixed routine.} pentacles_13{Include your own routines in the care you offer.} pentacles_14{Explore a source of security beyond accumulation.} other{}}'**
  String tarotDown(String id);

  /// No description provided for @followUp.
  ///
  /// In en, this message translates to:
  /// **'Continue reflection'**
  String get followUp;

  /// No description provided for @followHeading.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get followHeading;

  /// No description provided for @followNotice.
  ///
  /// In en, this message translates to:
  /// **'AI-generated replies for personal reflection.'**
  String get followNotice;

  /// No description provided for @turnsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 turn left} other{{count} turns left}}'**
  String turnsLeft(int count);

  /// No description provided for @threadEnded.
  ///
  /// In en, this message translates to:
  /// **'This reflection is complete.'**
  String get threadEnded;

  /// No description provided for @followInput.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get followInput;

  /// No description provided for @sendQuestion.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get sendQuestion;

  /// No description provided for @yourMessage.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get yourMessage;

  /// No description provided for @aiMessage.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiMessage;

  /// No description provided for @cloudReflection.
  ///
  /// In en, this message translates to:
  /// **'Connect to the cloud to continue.'**
  String get cloudReflection;

  /// No description provided for @weekOverview.
  ///
  /// In en, this message translates to:
  /// **'The past seven days'**
  String get weekOverview;

  /// No description provided for @weekCounts.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{1 journal day} other{{days} journal days}} · {draws, plural, one{1 card draw} other{{draws} card draws}}'**
  String weekCounts(int days, int draws);

  /// No description provided for @weeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'7-day report'**
  String get weeklyTitle;

  /// No description provided for @viewWeekly.
  ///
  /// In en, this message translates to:
  /// **'View weekly report'**
  String get viewWeekly;

  /// No description provided for @weekEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write about one moment from this week.'**
  String get weekEmpty;

  /// No description provided for @limitedWeek.
  ///
  /// In en, this message translates to:
  /// **'This week has limited journal material.'**
  String get limitedWeek;

  /// No description provided for @weekAction.
  ///
  /// In en, this message translates to:
  /// **'An action for next week'**
  String get weekAction;

  /// No description provided for @updateWeek.
  ///
  /// In en, this message translates to:
  /// **'Update report'**
  String get updateWeek;

  /// No description provided for @previousWeeks.
  ///
  /// In en, this message translates to:
  /// **'Other reports'**
  String get previousWeeks;

  /// No description provided for @weekRefreshLimit.
  ///
  /// In en, this message translates to:
  /// **'This report has reached its update limit.'**
  String get weekRefreshLimit;

  /// No description provided for @reflectionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Still processing. Try again shortly.'**
  String get reflectionInProgress;

  /// No description provided for @reflectionLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached. Try again tomorrow.'**
  String get reflectionLimit;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account & about'**
  String get accountSection;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & about'**
  String get aboutTitle;

  /// No description provided for @exportAccount.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile, journals, readings, conversations, reports and actions will be erased from this device and your Vela cloud account. You cannot recover them. Export a copy first if you want to keep them. Manage any active subscription separately in your store settings.'**
  String get deleteConfirmBody;

  /// No description provided for @keepAccount.
  ///
  /// In en, this message translates to:
  /// **'Keep account'**
  String get keepAccount;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// No description provided for @appleDeleteRequiresIos.
  ///
  /// In en, this message translates to:
  /// **'This account uses Apple sign-in. Delete it on an iOS device.'**
  String get appleDeleteRequiresIos;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Deletion failed. Your local records are still here. Check your connection and try again.'**
  String get accountDeleteFailed;

  /// No description provided for @cleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'Your cloud account was deleted. Retry to finish clearing this device.'**
  String get cleanupFailed;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed. Try exporting again.'**
  String get exportFailed;

  /// No description provided for @localExportNotice.
  ///
  /// In en, this message translates to:
  /// **'Cloud unavailable. This export contains the records available on this device.'**
  String get localExportNotice;

  /// No description provided for @privacyDataHeading.
  ///
  /// In en, this message translates to:
  /// **'What Vela stores'**
  String get privacyDataHeading;

  /// No description provided for @privacyDataBody.
  ///
  /// In en, this message translates to:
  /// **'Vela stores your birth details, answers about your situation and 90-day vision to build your profile. It keeps the journals, mood tags, cards, questions, conversations and actions you choose to save. Dictation uses system speech recognition. Your reminder time is stored on this device. If you link a contact, Vela uses it to send codes and recover your account.'**
  String get privacyDataBody;

  /// No description provided for @privacyServiceHeading.
  ///
  /// In en, this message translates to:
  /// **'How services use data'**
  String get privacyServiceHeading;

  /// No description provided for @privacyServiceBody.
  ///
  /// In en, this message translates to:
  /// **'When cloud features are connected, Supabase hosts your account and synced records. Vela sends relevant text and selected memories to OpenAI or Google to generate feedback, readings and reports. Model usage and estimated cost are recorded by account. RevenueCat purchase events update credits and subscriptions. When analytics is enabled, PostHog receives an identifier and activity such as feature use, counts, and whether a safety screen was triggered. Analytics excludes journal text, birth details, personal answers and questions.'**
  String get privacyServiceBody;

  /// No description provided for @privacyProtectionHeading.
  ///
  /// In en, this message translates to:
  /// **'How records are protected'**
  String get privacyProtectionHeading;

  /// No description provided for @privacyProtectionBody.
  ///
  /// In en, this message translates to:
  /// **'Hosted cloud connections use transport encryption (TLS). Cloud records are encrypted at rest. Database rules called row-level security (RLS) restrict which records each signed-in user can read. Authorized server functions can read the records needed for AI features.'**
  String get privacyProtectionBody;

  /// No description provided for @privacyControlHeading.
  ///
  /// In en, this message translates to:
  /// **'Your records and choices'**
  String get privacyControlHeading;

  /// No description provided for @privacyControlBody.
  ///
  /// In en, this message translates to:
  /// **'In Account & about, export a JSON copy or permanently delete your Vela account and its records. Cloud deletion requires a connection. An offline export includes locally available records. Copies you have shared or saved elsewhere stay with their recipients. Store subscriptions are managed in the store.'**
  String get privacyControlBody;

  /// No description provided for @disclaimerHeading.
  ///
  /// In en, this message translates to:
  /// **'AI guidance and urgent help'**
  String get disclaimerHeading;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'Vela is a reflection journal. AI suggestions and card interpretations can be inaccurate. They cannot predict outcomes or provide professional medical, financial or legal advice. You decide whether to act on a suggestion. Vela cannot monitor your safety or dispatch help. If you may be in immediate danger, contact local emergency services or someone nearby who can stay with you.'**
  String get disclaimerBody;

  /// No description provided for @themeSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance & theme'**
  String get themeSection;

  /// No description provided for @themeStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Visual theme'**
  String get themeStyleLabel;

  /// No description provided for @themeStyleCeladon.
  ///
  /// In en, this message translates to:
  /// **'Celadon Paper'**
  String get themeStyleCeladon;

  /// No description provided for @themeStylePineInk.
  ///
  /// In en, this message translates to:
  /// **'Pine Ink'**
  String get themeStylePineInk;

  /// No description provided for @themeStyleMoonlight.
  ///
  /// In en, this message translates to:
  /// **'Moonlight Manuscript'**
  String get themeStyleMoonlight;

  /// No description provided for @themeStyleGarden.
  ///
  /// In en, this message translates to:
  /// **'Wish Garden'**
  String get themeStyleGarden;

  /// No description provided for @themeStyleLunarAir.
  ///
  /// In en, this message translates to:
  /// **'Lunar Lens Air'**
  String get themeStyleLunarAir;

  /// No description provided for @moonRhythmHeading.
  ///
  /// In en, this message translates to:
  /// **'My rhythm'**
  String get moonRhythmHeading;

  /// No description provided for @moonRhythmPosition.
  ///
  /// In en, this message translates to:
  /// **'Phase {phase} of 7'**
  String moonRhythmPosition(int phase);

  /// No description provided for @themeStyleStarry.
  ///
  /// In en, this message translates to:
  /// **'Starry Archive'**
  String get themeStyleStarry;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeModeLabel;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @guestAccount.
  ///
  /// In en, this message translates to:
  /// **'Guest account'**
  String get guestAccount;

  /// No description provided for @appleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get appleSignIn;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleSignIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccount;

  /// No description provided for @switchNotice.
  ///
  /// In en, this message translates to:
  /// **'This sign-in belongs to another Vela account. Switch to see its records? Your current records will stay separate. Guest records may become inaccessible.'**
  String get switchNotice;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t finish. Check your connection and account settings, then retry.'**
  String get authFailed;

  /// No description provided for @hydrationNotice.
  ///
  /// In en, this message translates to:
  /// **'Finish syncing to open your records.'**
  String get hydrationNotice;

  /// No description provided for @billingBenefit.
  ///
  /// In en, this message translates to:
  /// **'Choose how to unlock readings with your journal.'**
  String get billingBenefit;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store is unavailable. Try again later.'**
  String get storeUnavailable;

  /// No description provided for @subscribePrice.
  ///
  /// In en, this message translates to:
  /// **'Subscribe · {price}/month'**
  String subscribePrice(String price);

  /// No description provided for @buyReadings.
  ///
  /// In en, this message translates to:
  /// **'{count} readings · {price}'**
  String buyReadings(String price, int count);

  /// No description provided for @renewalNotice.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly. Renews automatically until cancelled. Cancel anytime in your Apple Account settings.'**
  String get renewalNotice;

  /// No description provided for @renewalNoticeAndroid.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly. Renews automatically until cancelled. Cancel anytime in your Google Play subscription settings.'**
  String get renewalNoticeAndroid;

  /// No description provided for @trialPrice.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get trialPrice;

  /// No description provided for @introOffer.
  ///
  /// In en, this message translates to:
  /// **'If eligible: {price} per {period}, for {cycles, plural, one{one period} other{{cycles} periods}}. The monthly price follows.'**
  String introOffer(String price, String period, int cycles);

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @purchaseAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is awaiting App Store approval.'**
  String get purchaseAwaitingApproval;

  /// No description provided for @purchaseAwaitingApprovalAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is awaiting Google Play approval.'**
  String get purchaseAwaitingApprovalAndroid;

  /// No description provided for @restoredNotice.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is available.'**
  String get restoredNotice;

  /// No description provided for @purchaseNotice.
  ///
  /// In en, this message translates to:
  /// **'Your readings are ready.'**
  String get purchaseNotice;

  /// No description provided for @pendingNotice.
  ///
  /// In en, this message translates to:
  /// **'The store confirmed your purchase. Your access is syncing.'**
  String get pendingNotice;

  /// No description provided for @noRestoreNotice.
  ///
  /// In en, this message translates to:
  /// **'No active subscription to restore.'**
  String get noRestoreNotice;

  /// No description provided for @transactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t confirm with the store. Check your purchase history before retrying.'**
  String get transactionFailed;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the link. Try again later.'**
  String get linkFailed;

  /// No description provided for @purchaseDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI readings support reflection. You decide how to act.'**
  String get purchaseDisclaimer;

  /// No description provided for @storeDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 day} other{{n} days}}'**
  String storeDays(int n);

  /// No description provided for @storeWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 week} other{{n} weeks}}'**
  String storeWeeks(int n);

  /// No description provided for @storeMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 month} other{{n} months}}'**
  String storeMonths(int n);

  /// No description provided for @storeYears.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 year} other{{n} years}}'**
  String storeYears(int n);

  /// No description provided for @otpBindEmail.
  ///
  /// In en, this message translates to:
  /// **'Link email'**
  String get otpBindEmail;

  /// No description provided for @otpBindPhone.
  ///
  /// In en, this message translates to:
  /// **'Link phone'**
  String get otpBindPhone;

  /// No description provided for @otpEmailLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get otpEmailLogin;

  /// No description provided for @otpPhoneLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone'**
  String get otpPhoneLogin;

  /// No description provided for @otpEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get otpEmail;

  /// No description provided for @otpPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get otpPhone;

  /// No description provided for @otpCode.
  ///
  /// In en, this message translates to:
  /// **'Six-digit code'**
  String get otpCode;

  /// No description provided for @otpBack.
  ///
  /// In en, this message translates to:
  /// **'Change or resend'**
  String get otpBack;

  /// No description provided for @otpVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get otpVerify;

  /// No description provided for @otpSend.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get otpSend;

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the format and try again.'**
  String get otpInvalid;

  /// No description provided for @otpSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send a code. Check the address or number, then try again.'**
  String get otpSendFailed;

  /// No description provided for @otpVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the code. Check it or request a new one.'**
  String get otpVerifyFailed;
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
