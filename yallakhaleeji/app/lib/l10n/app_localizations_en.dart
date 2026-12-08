// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Yalla Khaleeji';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionStart => 'Start';

  @override
  String get actionDone => 'Done';

  @override
  String get actionCheck => 'Check';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get onbLanguageTitle => 'Choose your language';

  @override
  String get onbJobTitle => 'What is your job?';

  @override
  String get onbCountryTitle => 'Where do you work?';

  @override
  String get onbFirstPhraseTitle => 'Your first phrase';

  @override
  String get onbFirstPhraseHint => 'Listen, then say it out loud.';

  @override
  String get onbReminderTitle => 'When should we remind you?';

  @override
  String get onbReminderBody =>
      'One short lesson a day. We remind you once, never more.';

  @override
  String get reminderTimeLabel => 'Reminder time';

  @override
  String get jobDriver => 'Driver';

  @override
  String get jobConstruction => 'Construction';

  @override
  String get jobDomestic => 'Domestic worker';

  @override
  String get jobShop => 'Shop / Restaurant';

  @override
  String get jobOther => 'Other';

  @override
  String get countryOm => 'Oman';

  @override
  String get countrySa => 'Saudi Arabia';

  @override
  String get countryAe => 'UAE';

  @override
  String get countryKw => 'Kuwait';

  @override
  String get countryQa => 'Qatar';

  @override
  String get countryBh => 'Bahrain';

  @override
  String get countryNotYet => 'Not yet, going soon';

  @override
  String get tabHome => 'Home';

  @override
  String get tabLearn => 'Learn';

  @override
  String get tabSayIt => 'Say it';

  @override
  String get tabPhrasebook => 'Phrasebook';

  @override
  String get tabProfile => 'Profile';

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
      one: '1 day streak',
      zero: 'Start your streak today',
    );
    return '$_temp0';
  }

  @override
  String get homeGoalDone => 'Today\'s goal is done';

  @override
  String get homeGoalTodo => 'Today\'s goal: 1 lesson';

  @override
  String get homeTodaysLesson => 'Today\'s lesson';

  @override
  String get homeAllDone => 'You finished every lesson. Well done!';

  @override
  String get sayItForMe => 'Say it for me';

  @override
  String get sayItNeedsInternet =>
      'Say it for me needs an internet connection.';

  @override
  String learnLessonNumber(int number) {
    return 'Lesson $number';
  }

  @override
  String get lessonLocked => 'Finish the lesson before this one first';

  @override
  String get lessonNeedsUpgrade => 'Unlock to open this lesson';

  @override
  String get phrasebookSearch => 'Search phrases';

  @override
  String get phrasebookEmpty => 'No phrases found';

  @override
  String get categoryEmergency => 'Emergency';

  @override
  String get categoryPolice => 'Police and ID';

  @override
  String get categoryHospital => 'Hospital and pharmacy';

  @override
  String get categorySalary => 'Salary and bank';

  @override
  String get categoryHousing => 'Housing';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryPhone => 'Phone and SIM';

  @override
  String get categoryNumbers => 'Numbers and money';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryPolite => 'Polite phrases';

  @override
  String get play => 'Play';

  @override
  String get playSlow => 'Play slowly';

  @override
  String get audioNotAvailable => 'No recording yet';

  @override
  String get showArabic => 'Show Arabic writing';

  @override
  String get speakerYou => 'You';

  @override
  String get speakerOther => 'Other person';

  @override
  String get stepListenTitle => 'Listen';

  @override
  String get stepChooseMeaningTitle => 'What does it mean?';

  @override
  String get stepChooseReplyTitle => 'Choose the reply';

  @override
  String get stepSpeakTitle => 'Say it out loud';

  @override
  String get stepBuildTitle => 'Put the words in order';

  @override
  String get stepRoleplayTitle => 'Your turn to talk';

  @override
  String get stepTipTitle => 'Good to know';

  @override
  String get speakSaidIt => 'I said it';

  @override
  String get speakAgain => 'Again';

  @override
  String get answerCorrect => 'Correct';

  @override
  String get answerWrong => 'Not quite';

  @override
  String get answerIs => 'The answer is:';

  @override
  String get lessonExitTitle => 'Leave this lesson?';

  @override
  String get lessonExitBody => 'Your place is saved. You can continue later.';

  @override
  String get lessonExitLeave => 'Leave';

  @override
  String get lessonExitStay => 'Keep going';

  @override
  String get lessonFinishTitle => 'Lesson finished';

  @override
  String lessonFinishPhrases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phrases practised',
      one: '1 phrase practised',
    );
    return '$_temp0';
  }

  @override
  String lessonProgressLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get lessonClose => 'Close lesson';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileJob => 'Job';

  @override
  String get profileCountry => 'Country';

  @override
  String get profileUpgrade => 'Upgrade';

  @override
  String get paywallTitle => 'Unlock everything';

  @override
  String get paywallLifetime => 'Lifetime';

  @override
  String get paywallLifetimeBody => 'Pay once. All lessons, forever.';

  @override
  String get paywallWeek => '7-day pass';

  @override
  String get paywallWeekBody => 'All lessons for 7 days. Does not renew.';

  @override
  String get paywallUnavailable =>
      'Buying is not available in this version yet.';

  @override
  String get closeLabel => 'Close';
}
