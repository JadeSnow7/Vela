// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabHome => 'Home';

  @override
  String get tabRecord => 'Record';

  @override
  String get tabReview => 'Review';

  @override
  String get tabExplore => 'Explore';

  @override
  String get returnHome => 'Return home';

  @override
  String get arcIntro => 'Explore one concern over four short reflections.';

  @override
  String get arcStart => 'Start a reflection';

  @override
  String get arcNew => 'New reflection';

  @override
  String get arcTopic => 'What’s on your mind?';

  @override
  String get arcInput => 'What feels important right now?';

  @override
  String get arcContext => 'Background (optional)';

  @override
  String get arcSend => 'Submit reflection';

  @override
  String get arcSending => 'Preparing your reflection…';

  @override
  String get arcContinue => 'Continue reflection';

  @override
  String get arcView => 'View reflection';

  @override
  String get arcJournal => 'Write an observation';

  @override
  String arcWait(String time) {
    return 'Continue after $time';
  }

  @override
  String get arcStepOne => 'Name the concern';

  @override
  String get arcStepTwo => 'Notice a situation';

  @override
  String get arcStepThree => 'Try a small action';

  @override
  String get arcStepFour => 'Look back';

  @override
  String get arcPromptTwo => 'What happened in one recent situation?';

  @override
  String get arcPromptThree => 'What small change would you like to try?';

  @override
  String get arcPromptFour => 'What did you notice over these days?';

  @override
  String get arcPrevious => 'A question to revisit';

  @override
  String get arcArchive => 'Past reflections';

  @override
  String get arcShelve => 'Set aside';

  @override
  String get arcShelveAsk => 'Set this reflection aside?';

  @override
  String get arcShelveNote => 'You can revisit these steps in Review.';

  @override
  String get arcKeep => 'Keep reflection';

  @override
  String get arcShelved => 'Set aside';

  @override
  String get arcCompleted => 'Completed';

  @override
  String get arcFeedback => 'How do you feel now?';

  @override
  String get arcClearer => 'Clearer';

  @override
  String get arcLighter => 'Lighter';

  @override
  String get arcThinking => 'Still thinking';

  @override
  String get arcUnhelpful => 'Not helpful';

  @override
  String get arcNote => 'Add a note (optional)';

  @override
  String get arcSaveFeedback => 'Send feedback';

  @override
  String get arcSkip => 'Skip for now';

  @override
  String get arcJournalSource => 'Journal';

  @override
  String get arcTurnSource => 'Earlier step';

  @override
  String get arcProfileSource => 'Profile background';

  @override
  String get arcOffline => 'Working offline. Saved reflections are available.';

  @override
  String get arcMissing => 'This reflection is unavailable.';

  @override
  String get arcSyncError => 'Couldn’t refresh your reflections.';

  @override
  String get arcCacheError => 'Saved reflections could not be read.';

  @override
  String get arcInvalid => 'Check your entries and try again.';

  @override
  String get arcZoneError => 'Check your device time zone.';

  @override
  String get arcEntitlement => 'Access is required to start this reflection.';

  @override
  String get arcConflict => 'The reflection changed. Reopen it to continue.';

  @override
  String get arcBusy => 'This step is processing. Try again shortly.';

  @override
  String get arcActiveExists => 'Continue your open reflection from Home.';

  @override
  String get arcLimit => 'Daily limit reached. Try again tomorrow.';

  @override
  String get arcGenerationError =>
      'Couldn’t finish this reflection. Try again.';

  @override
  String get arcReminderTitle => 'Reflection reminder';

  @override
  String get arcReminderBody => 'Your next step is ready whenever you are.';

  @override
  String get arcRequired => 'Add your concern and how things feel now.';

  @override
  String get arcResponse => 'Your observation';

  @override
  String get arcCare => 'Let’s pause and find some support.';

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
  String get enterHome => 'Go to home';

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
  String get unknownBirthTime => 'I’m unsure of my birth time';

  @override
  String get threePillars => 'Three pillars';

  @override
  String get dateOnlyChart =>
      'Calculated by birth date without a specific birth time.';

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

  @override
  String get manualAction => 'Add your own action';

  @override
  String get singleSpread => 'One card';

  @override
  String get threeSpread => 'Three cards';

  @override
  String get shuffleCards => 'Shuffle again';

  @override
  String get tarotQuestion => 'What’s on your mind? (optional)';

  @override
  String get revealAll => 'Reveal all';

  @override
  String get revealCard => 'Tap to reveal';

  @override
  String get tarotPresent => '① Present';

  @override
  String get tarotKey => '② Focus';

  @override
  String get tarotNext => '③ Next step';

  @override
  String get tarotUpright => 'Upright';

  @override
  String get tarotReversed => 'Reversed';

  @override
  String get readOne => 'Read with my journal';

  @override
  String get readThree => 'Read all three with my journal';

  @override
  String freeCount(int count) {
    return '$count free remaining';
  }

  @override
  String creditCount(int count) {
    return '$count credits left';
  }

  @override
  String get subActive => 'Subscribed';

  @override
  String get unlockReading => 'Unlock readings';

  @override
  String get threeReading => 'Three-card reading';

  @override
  String get journalCitations => 'From your journal';

  @override
  String get readingAction => 'An optional step';

  @override
  String get addTomorrow => 'Add to tomorrow';

  @override
  String get addedTomorrow => '✓ Added to tomorrow';

  @override
  String get tomorrowActions => 'Tomorrow’s actions';

  @override
  String get cloudNeeded =>
      'Connect to the cloud service to read with your journal.';

  @override
  String get dailyLimit =>
      'You’ve reached today’s reading limit. Try again tomorrow.';

  @override
  String get readingBusy => 'Reading with your journal…';

  @override
  String get readingInProgress =>
      'This reading is still being prepared. Try again shortly.';

  @override
  String get modelFailure =>
      'The reading service couldn’t complete this reading. Try again.';

  @override
  String get syncFailure =>
      'Couldn’t sync this record. Check your connection and retry.';

  @override
  String get freeExhausted =>
      'You’ve used your three free readings. Journaling, drawing cards and basic meanings stay free.';

  @override
  String get monthlyOffer => 'Vela Pro monthly';

  @override
  String get monthlyDetail =>
      'Unlock deep readings and follow-ups during your subscription.';

  @override
  String get packOffer => 'Reading packs';

  @override
  String get packDetail => 'One-time purchases. Reading credits never expire.';

  @override
  String get rewardOffer => 'Exchange a short ad for a reading';

  @override
  String get rewardDetail =>
      'Once per day. Coming soon. Journaling and drawing cards are banner-free.';

  @override
  String get backToCards => 'Back to card meanings';

  @override
  String get tarotMissing => 'This draw could not be found.';

  @override
  String get readingSummary => 'Your reflection';

  @override
  String tarotName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'fool': 'The Fool',
      'magician': 'The Magician',
      'high_priestess': 'The High Priestess',
      'empress': 'The Empress',
      'emperor': 'The Emperor',
      'hierophant': 'The Hierophant',
      'lovers': 'The Lovers',
      'chariot': 'The Chariot',
      'strength': 'Strength',
      'hermit': 'The Hermit',
      'wheel_of_fortune': 'Wheel of Fortune',
      'justice': 'Justice',
      'hanged_man': 'The Hanged Man',
      'death': 'Death',
      'temperance': 'Temperance',
      'devil': 'The Devil',
      'tower': 'The Tower',
      'star': 'The Star',
      'moon': 'The Moon',
      'sun': 'The Sun',
      'judgement': 'Judgement',
      'world': 'The World',
      'wands_1': 'Ace of Wands',
      'wands_2': 'Two of Wands',
      'wands_3': 'Three of Wands',
      'wands_4': 'Four of Wands',
      'wands_5': 'Five of Wands',
      'wands_6': 'Six of Wands',
      'wands_7': 'Seven of Wands',
      'wands_8': 'Eight of Wands',
      'wands_9': 'Nine of Wands',
      'wands_10': 'Ten of Wands',
      'wands_11': 'Page of Wands',
      'wands_12': 'Knight of Wands',
      'wands_13': 'Queen of Wands',
      'wands_14': 'King of Wands',
      'cups_1': 'Ace of Cups',
      'cups_2': 'Two of Cups',
      'cups_3': 'Three of Cups',
      'cups_4': 'Four of Cups',
      'cups_5': 'Five of Cups',
      'cups_6': 'Six of Cups',
      'cups_7': 'Seven of Cups',
      'cups_8': 'Eight of Cups',
      'cups_9': 'Nine of Cups',
      'cups_10': 'Ten of Cups',
      'cups_11': 'Page of Cups',
      'cups_12': 'Knight of Cups',
      'cups_13': 'Queen of Cups',
      'cups_14': 'King of Cups',
      'swords_1': 'Ace of Swords',
      'swords_2': 'Two of Swords',
      'swords_3': 'Three of Swords',
      'swords_4': 'Four of Swords',
      'swords_5': 'Five of Swords',
      'swords_6': 'Six of Swords',
      'swords_7': 'Seven of Swords',
      'swords_8': 'Eight of Swords',
      'swords_9': 'Nine of Swords',
      'swords_10': 'Ten of Swords',
      'swords_11': 'Page of Swords',
      'swords_12': 'Knight of Swords',
      'swords_13': 'Queen of Swords',
      'swords_14': 'King of Swords',
      'pentacles_1': 'Ace of Pentacles',
      'pentacles_2': 'Two of Pentacles',
      'pentacles_3': 'Three of Pentacles',
      'pentacles_4': 'Four of Pentacles',
      'pentacles_5': 'Five of Pentacles',
      'pentacles_6': 'Six of Pentacles',
      'pentacles_7': 'Seven of Pentacles',
      'pentacles_8': 'Eight of Pentacles',
      'pentacles_9': 'Nine of Pentacles',
      'pentacles_10': 'Ten of Pentacles',
      'pentacles_11': 'Page of Pentacles',
      'pentacles_12': 'Knight of Pentacles',
      'pentacles_13': 'Queen of Pentacles',
      'pentacles_14': 'King of Pentacles',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tarotUp(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'fool': 'Try a small step into something unfamiliar.',
      'magician': 'Put one skill you already have to work.',
      'high_priestess': 'Leave room for a thought you have yet to voice.',
      'empress': 'Tend to something that is beginning to grow.',
      'emperor': 'A clear boundary can make cooperation easier.',
      'hierophant': 'Ask someone you trust about an established practice.',
      'lovers': 'Name the value you want your choice to reflect.',
      'chariot': 'Choose a direction before gathering momentum.',
      'strength': 'Hold a boundary with a gentle voice.',
      'hermit': 'Take a quiet moment to notice your own guidance.',
      'wheel_of_fortune': 'Notice the choices a change has opened.',
      'justice': 'Weigh the facts alongside your feelings.',
      'hanged_man': 'Pause and look at the situation from another angle.',
      'death': 'Notice which chapter is ready to close.',
      'temperance': 'Experiment with a balance between two needs.',
      'devil': 'Notice a habit that keeps pulling your attention.',
      'tower': 'Look for stable support during a change.',
      'star': 'Notice a small sign that makes hope tangible.',
      'moon': 'Allow uncertainty while more details emerge.',
      'sun': 'Share a moment of uncomplicated joy.',
      'judgement': 'Look back for a lesson you can carry forward.',
      'world': 'Mark the completion of a meaningful chapter.',
      'wands_1': 'Follow a spark with a small experiment.',
      'wands_2': 'Choose one of two directions to explore.',
      'wands_3': 'See what came back from your first effort.',
      'wands_4': 'Celebrate a milestone with your companions.',
      'wands_5': 'Look for a fresh idea among differing views.',
      'wands_6': 'Accept recognition for work you have done.',
      'wands_7': 'Stand up for something you value.',
      'wands_8': 'Communicate the next step while details are clear.',
      'wands_9': 'Save some strength for the final stretch.',
      'wands_10': 'Take stock of tasks that could be shared.',
      'wands_11': 'Let curiosity lead you to a new experiment.',
      'wands_12': 'Give your enthusiasm a clear direction.',
      'wands_13': 'Invite someone in with genuine warmth.',
      'wands_14': 'Describe a vision others can contribute to.',
      'cups_1': 'Name a feeling as it emerges.',
      'cups_2': 'Build connection by listening closely.',
      'cups_3': 'Share a small celebration with friends.',
      'cups_4': 'Check your interest before accepting an invitation.',
      'cups_5': 'Acknowledge a loss and notice support still present.',
      'cups_6': 'Recall a kindness that helped you feel safe.',
      'cups_7': 'Set appealing options side by side.',
      'cups_8': 'Make space by leaving a draining arrangement.',
      'cups_9': 'Notice a satisfaction already within reach.',
      'cups_10': 'Discuss a shared hope with people close to you.',
      'cups_11': 'Meet an unexpected expression with curiosity.',
      'cups_12': 'Turn goodwill into a thoughtful invitation.',
      'cups_13': 'Listen to someone while noticing your own feelings.',
      'cups_14': 'Settle your emotions before responding.',
      'swords_1': 'Write the central question in one clear sentence.',
      'swords_2': 'Gather one detail that could clarify a choice.',
      'swords_3': 'Name a hurt without rushing past it.',
      'swords_4': 'Take a quiet break before responding.',
      'swords_5': 'Consider the cost of winning an argument.',
      'swords_6': 'Take needed support with you through a transition.',
      'swords_7': 'Give a private plan room to develop.',
      'swords_8': 'Distinguish an actual constraint from an assumption.',
      'swords_9': 'Put a recurring worry into words.',
      'swords_10': 'Recognize the close of a demanding chapter.',
      'swords_11': 'Check what you heard with curiosity.',
      'swords_12': 'Act on a clear idea while it is timely.',
      'swords_13': 'Express a need directly and kindly.',
      'swords_14': 'Apply a consistent standard to the choice ahead.',
      'pentacles_1': 'Notice a practical opportunity within reach.',
      'pentacles_2': 'Find a sustainable rhythm between responsibilities.',
      'pentacles_3': 'Improve a project with complementary skills.',
      'pentacles_4': 'Notice how resources shape your sense of safety.',
      'pentacles_5': 'Specify the kind of practical help you need.',
      'pentacles_6': 'Allow choice on both sides of an exchange.',
      'pentacles_7': 'Observe what a long investment has produced.',
      'pentacles_8': 'Refine one detail through focused practice.',
      'pentacles_9': 'Enjoy a comfort your own effort made possible.',
      'pentacles_10': 'Discuss the support you hope will last.',
      'pentacles_11': 'Approach a practical skill as a beginner.',
      'pentacles_12': 'Finish the task at hand at a steady pace.',
      'pentacles_13': 'Improve daily life with a concrete act of care.',
      'pentacles_14': 'Use existing resources to support a lasting goal.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tarotDown(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'fool': 'Check your footing before setting off.',
      'magician': 'Choose one practical use for your scattered energy.',
      'high_priestess':
          'Separate your own impressions from outside expectations.',
      'empress': 'Include yourself in the care you offer others.',
      'emperor': 'Consider where an old rule could bend.',
      'hierophant': 'Check whether an inherited custom still fits.',
      'lovers': 'Make space to discuss needs that differ.',
      'chariot': 'Slow down enough to check your course.',
      'strength': 'Try a gentler approach when effort feels heavy.',
      'hermit': 'Share a recurring thought with someone you trust.',
      'wheel_of_fortune': 'Focus on one part of the situation you can adjust.',
      'justice': 'Listen for a perspective you may have missed.',
      'hanged_man': 'Choose a time to revisit what feels suspended.',
      'death': 'Loosen one commitment that no longer fits.',
      'temperance': 'Reduce one demand that has tipped the balance.',
      'devil': 'Reclaim a small choice within a familiar pattern.',
      'tower': 'Make room for an adjustment you have postponed.',
      'star': 'Bring a distant hope closer with one small step.',
      'moon': 'Separate an assumption from something you know.',
      'sun': 'A quiet improvement deserves your attention too.',
      'judgement': 'Revisit an earlier attempt with less self-blame.',
      'world': 'Choose one loose end to attend to before closing.',
      'wands_1': 'Let an idea settle before committing.',
      'wands_2': 'Narrow the plan to make choosing easier.',
      'wands_3': 'Give a delayed response a little more time.',
      'wands_4': 'Mark progress in a way that fits your pace.',
      'wands_5': 'Bring a disagreement back to a shared question.',
      'wands_6': 'Measure progress by a standard of your own.',
      'wands_7': 'Decide which argument you can set down.',
      'wands_8': 'Sort competing messages before responding.',
      'wands_9': 'Ask someone to share the load when tired.',
      'wands_10': 'Release a task someone else can take on.',
      'wands_11': 'Write the idea down before making promises.',
      'wands_12': 'Check the timing before spending your energy.',
      'wands_13': 'Keep a little creative space for yourself.',
      'wands_14': 'Invite feedback about the direction you have set.',
      'cups_1': 'Notice an emotion you have put aside.',
      'cups_2': 'Clarify one point you understand differently.',
      'cups_3': 'Choose a gathering that fits your energy.',
      'cups_4': 'Reconsider an invitation you overlooked.',
      'cups_5': 'Ease back into a familiar routine.',
      'cups_6': 'Consider an old memory in today\'s context.',
      'cups_7': 'Investigate one option you can verify.',
      'cups_8': 'Ask what still feels worth staying for.',
      'cups_9': 'Distinguish fulfillment from public approval.',
      'cups_10': 'Allow for different pictures of happiness.',
      'cups_11': 'Put a tender feeling into simple words.',
      'cups_12': 'Check an expectation against the situation.',
      'cups_13': 'Keep some of your care for yourself.',
      'cups_14': 'Find a safe setting for a feeling you held back.',
      'swords_1': 'Check a fact that remains unclear.',
      'swords_2': 'Acknowledge hesitation and narrow your options.',
      'swords_3': 'Allow a difficult connection time to mend.',
      'swords_4': 'Notice a physical cue that asks for rest.',
      'swords_5': 'Try reopening a conversation more gently.',
      'swords_6': 'Notice what makes a transition hard to finish.',
      'swords_7': 'Replace an unnecessary detour with honesty.',
      'swords_8': 'Test a boundary that may be more flexible.',
      'swords_9': 'Share a concern with someone trustworthy.',
      'swords_10': 'Start with one small act of recovery.',
      'swords_11': 'Organize a question before speaking.',
      'swords_12': 'Check that you understood before rushing ahead.',
      'swords_13': 'Make room for empathy alongside clear judgment.',
      'swords_14': 'Ask someone to point out a gap in your reasoning.',
      'pentacles_1': 'Estimate the time an opportunity requires.',
      'pentacles_2': 'Simplify a task you have been juggling.',
      'pentacles_3': 'Clarify responsibilities within a collaboration.',
      'pentacles_4': 'Share something you can comfortably spare.',
      'pentacles_5': 'Notice a source of support within reach.',
      'pentacles_6': 'Check whether an exchange feels fair to both people.',
      'pentacles_7': 'Reassess the cost of waiting.',
      'pentacles_8': 'Find a small improvement in a routine task.',
      'pentacles_9': 'Define what enough feels like for you.',
      'pentacles_10': 'Consider whether an inherited expectation fits.',
      'pentacles_11': 'Break a learning goal into one exercise.',
      'pentacles_12': 'Allow a little flexibility in a fixed routine.',
      'pentacles_13': 'Include your own routines in the care you offer.',
      'pentacles_14': 'Explore a source of security beyond accumulation.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get followUp => 'Continue reflection';

  @override
  String get followHeading => 'Follow-up';

  @override
  String get followNotice => 'AI-generated replies for personal reflection.';

  @override
  String turnsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns left',
      one: '1 turn left',
    );
    return '$_temp0';
  }

  @override
  String get threadEnded => 'This reflection is complete.';

  @override
  String get followInput => 'Your question';

  @override
  String get sendQuestion => 'Send question';

  @override
  String get yourMessage => 'You';

  @override
  String get aiMessage => 'AI';

  @override
  String get cloudReflection => 'Connect to the cloud to continue.';

  @override
  String get weekOverview => 'The past seven days';

  @override
  String weekCounts(int days, int draws) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days journal days',
      one: '1 journal day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      draws,
      locale: localeName,
      other: '$draws card draws',
      one: '1 card draw',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get weeklyTitle => '7-day report';

  @override
  String get viewWeekly => 'View weekly report';

  @override
  String get weekEmpty => 'Write about one moment from this week.';

  @override
  String get limitedWeek => 'This week has limited journal material.';

  @override
  String get weekAction => 'An action for next week';

  @override
  String get updateWeek => 'Update report';

  @override
  String get previousWeeks => 'Other reports';

  @override
  String get weekRefreshLimit => 'This report has reached its update limit.';

  @override
  String get reflectionInProgress => 'Still processing. Try again shortly.';

  @override
  String get reflectionLimit => 'Daily limit reached. Try again tomorrow.';

  @override
  String get accountSection => 'Account & about';

  @override
  String get aboutTitle => 'Privacy & about';

  @override
  String get exportAccount => 'Export my data';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteConfirmTitle => 'Permanently delete your account?';

  @override
  String get deleteConfirmBody =>
      'Your profile, journals, readings, conversations, reports and actions will be erased from this device and your Vela cloud account. You cannot recover them. Export a copy first if you want to keep them. Manage any active subscription separately in your store settings.';

  @override
  String get keepAccount => 'Keep account';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get appleDeleteRequiresIos =>
      'This account uses Apple sign-in. Delete it on an iOS device.';

  @override
  String get accountDeleteFailed =>
      'Deletion failed. Your local records are still here. Check your connection and try again.';

  @override
  String get cleanupFailed =>
      'Your cloud account was deleted. Retry to finish clearing this device.';

  @override
  String get exportFailed => 'Export failed. Try exporting again.';

  @override
  String get localExportNotice =>
      'Cloud unavailable. This export contains the records available on this device.';

  @override
  String get privacyDataHeading => 'What Vela stores';

  @override
  String get privacyDataBody =>
      'Vela stores your birth details, answers about your situation and 90-day vision to build your profile. It keeps the journals, mood tags, cards, questions, conversations and actions you choose to save. Dictation uses system speech recognition. Your reminder time is stored on this device. If you link a contact, Vela uses it to send codes and recover your account.';

  @override
  String get privacyServiceHeading => 'How services use data';

  @override
  String get privacyServiceBody =>
      'When cloud features are connected, Supabase hosts your account and synced records. Vela sends relevant text and selected memories to OpenAI or Google to generate feedback, readings and reports. Model usage and estimated cost are recorded by account. RevenueCat purchase events update credits and subscriptions. When analytics is enabled, PostHog receives an identifier and activity such as feature use, counts, and whether a safety screen was triggered. Analytics excludes journal text, birth details, personal answers and questions.';

  @override
  String get privacyProtectionHeading => 'How records are protected';

  @override
  String get privacyProtectionBody =>
      'Hosted cloud connections use transport encryption (TLS). Cloud records are encrypted at rest. Database rules called row-level security (RLS) restrict which records each signed-in user can read. Authorized server functions can read the records needed for AI features.';

  @override
  String get privacyControlHeading => 'Your records and choices';

  @override
  String get privacyControlBody =>
      'In Account & about, export a JSON copy or permanently delete your Vela account and its records. Cloud deletion requires a connection. An offline export includes locally available records. Copies you have shared or saved elsewhere stay with their recipients. Store subscriptions are managed in the store.';

  @override
  String get disclaimerHeading => 'AI guidance and urgent help';

  @override
  String get disclaimerBody =>
      'Vela is a reflection journal. AI suggestions and card interpretations can be inaccurate. They cannot predict outcomes or provide professional medical, financial or legal advice. You decide whether to act on a suggestion. Vela cannot monitor your safety or dispatch help. If you may be in immediate danger, contact local emergency services or someone nearby who can stay with you.';

  @override
  String get themeSection => 'Appearance & theme';

  @override
  String get themeStyleLabel => 'Visual theme';

  @override
  String get themeStyleCeladon => 'Celadon Paper';

  @override
  String get themeStylePineInk => 'Pine Ink';

  @override
  String get themeStyleMoonlight => 'Moonlight Manuscript';

  @override
  String get themeStyleGarden => 'Wish Garden';

  @override
  String get themeStyleLunarAir => 'Lunar Lens Air';

  @override
  String get moonRhythmHeading => 'My rhythm';

  @override
  String moonRhythmPosition(int phase) {
    return 'Phase $phase of 7';
  }

  @override
  String get themeStyleStarry => 'Starry Archive';

  @override
  String get themeModeLabel => 'Appearance';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get guestAccount => 'Guest account';

  @override
  String get appleSignIn => 'Continue with Apple';

  @override
  String get googleSignIn => 'Continue with Google';

  @override
  String get signOut => 'Sign out';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get switchNotice =>
      'This sign-in belongs to another Vela account. Switch to see its records? Your current records will stay separate. Guest records may become inaccessible.';

  @override
  String get authFailed =>
      'Couldn’t finish. Check your connection and account settings, then retry.';

  @override
  String get hydrationNotice => 'Finish syncing to open your records.';

  @override
  String get billingBenefit =>
      'Choose how to unlock readings with your journal.';

  @override
  String get storeUnavailable => 'The store is unavailable. Try again later.';

  @override
  String subscribePrice(String price) {
    return 'Subscribe · $price/month';
  }

  @override
  String buyReadings(String price, int count) {
    return '$count readings · $price';
  }

  @override
  String get renewalNotice =>
      'Billed monthly. Renews automatically until cancelled. Cancel anytime in your Apple Account settings.';

  @override
  String get renewalNoticeAndroid =>
      'Billed monthly. Renews automatically until cancelled. Cancel anytime in your Google Play subscription settings.';

  @override
  String get trialPrice => 'Free trial';

  @override
  String introOffer(String price, String period, int cycles) {
    String _temp0 = intl.Intl.pluralLogic(
      cycles,
      locale: localeName,
      other: '$cycles periods',
      one: 'one period',
    );
    return 'If eligible: $price per $period, for $_temp0. The monthly price follows.';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get purchaseAwaitingApproval =>
      'Your purchase is awaiting App Store approval.';

  @override
  String get purchaseAwaitingApprovalAndroid =>
      'Your purchase is awaiting Google Play approval.';

  @override
  String get restoredNotice => 'Your subscription is available.';

  @override
  String get purchaseNotice => 'Your readings are ready.';

  @override
  String get pendingNotice =>
      'The store confirmed your purchase. Your access is syncing.';

  @override
  String get noRestoreNotice => 'No active subscription to restore.';

  @override
  String get transactionFailed =>
      'Couldn’t confirm with the store. Check your purchase history before retrying.';

  @override
  String get linkFailed => 'Couldn’t open the link. Try again later.';

  @override
  String get purchaseDisclaimer =>
      'AI readings support reflection. You decide how to act.';

  @override
  String storeDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String storeWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String storeMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String storeYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get otpBindEmail => 'Link email';

  @override
  String get otpBindPhone => 'Link phone';

  @override
  String get otpEmailLogin => 'Sign in with email';

  @override
  String get otpPhoneLogin => 'Sign in with phone';

  @override
  String get otpEmail => 'Email address';

  @override
  String get otpPhone => 'Phone number';

  @override
  String get otpCode => 'Six-digit code';

  @override
  String get otpBack => 'Change or resend';

  @override
  String get otpVerify => 'Verify code';

  @override
  String get otpSend => 'Send code';

  @override
  String get otpInvalid => 'Check the format and try again.';

  @override
  String get otpSendFailed =>
      'Could not send a code. Check the address or number, then try again.';

  @override
  String get otpVerifyFailed =>
      'Could not verify the code. Check it or request a new one.';
}
