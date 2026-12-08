import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ur.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
    Locale('ur'),
  ];

  /// App name.
  ///
  /// In en, this message translates to:
  /// **'Yalla Khaleeji'**
  String get appName;

  /// Primary button: go to the next screen or step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// Button: start a lesson.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// Button: close a finished flow.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// Button: check an answer.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get actionCheck;

  /// Button: retry after a wrong answer.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// Onboarding step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onbLanguageTitle;

  /// Onboarding step 2 title.
  ///
  /// In en, this message translates to:
  /// **'What is your job?'**
  String get onbJobTitle;

  /// Onboarding step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Where do you work?'**
  String get onbCountryTitle;

  /// Onboarding step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Your first phrase'**
  String get onbFirstPhraseTitle;

  /// Instruction under the first phrase.
  ///
  /// In en, this message translates to:
  /// **'Listen, then say it out loud.'**
  String get onbFirstPhraseHint;

  /// Onboarding step 5 title.
  ///
  /// In en, this message translates to:
  /// **'When should we remind you?'**
  String get onbReminderTitle;

  /// Explains the daily reminder.
  ///
  /// In en, this message translates to:
  /// **'One short lesson a day. We remind you once, never more.'**
  String get onbReminderBody;

  /// Label for the reminder time picker.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTimeLabel;

  /// Job.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get jobDriver;

  /// Job.
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get jobConstruction;

  /// Job.
  ///
  /// In en, this message translates to:
  /// **'Domestic worker'**
  String get jobDomestic;

  /// Job.
  ///
  /// In en, this message translates to:
  /// **'Shop / Restaurant'**
  String get jobShop;

  /// Job: none of the listed ones.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get jobOther;

  /// Country.
  ///
  /// In en, this message translates to:
  /// **'Oman'**
  String get countryOm;

  /// Country.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countrySa;

  /// Country.
  ///
  /// In en, this message translates to:
  /// **'UAE'**
  String get countryAe;

  /// Country.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get countryKw;

  /// Country.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get countryQa;

  /// Country.
  ///
  /// In en, this message translates to:
  /// **'Bahrain'**
  String get countryBh;

  /// Country option for a learner who has not travelled yet.
  ///
  /// In en, this message translates to:
  /// **'Not yet, going soon'**
  String get countryNotYet;

  /// Bottom tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Bottom tab.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// Bottom tab for the Say it for me translator.
  ///
  /// In en, this message translates to:
  /// **'Say it'**
  String get tabSayIt;

  /// Bottom tab.
  ///
  /// In en, this message translates to:
  /// **'Phrasebook'**
  String get tabPhrasebook;

  /// Bottom tab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Streak card on Home.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Start your streak today} =1{1 day streak} other{{count} day streak}}'**
  String homeStreak(int count);

  /// Streak card, goal met.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal is done'**
  String get homeGoalDone;

  /// Streak card, goal not met yet.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal: 1 lesson'**
  String get homeGoalTodo;

  /// Card title on Home.
  ///
  /// In en, this message translates to:
  /// **'Today\'s lesson'**
  String get homeTodaysLesson;

  /// Shown on Home when no lesson is left.
  ///
  /// In en, this message translates to:
  /// **'You finished every lesson. Well done!'**
  String get homeAllDone;

  /// Name of the translator feature.
  ///
  /// In en, this message translates to:
  /// **'Say it for me'**
  String get sayItForMe;

  /// Say it tab when the service cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'Say it for me needs an internet connection.'**
  String get sayItNeedsInternet;

  /// Lesson number in the track list.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String learnLessonNumber(int number);

  /// Shown when a lesson is locked by progress.
  ///
  /// In en, this message translates to:
  /// **'Finish the lesson before this one first'**
  String get lessonLocked;

  /// Shown on a paywalled lesson.
  ///
  /// In en, this message translates to:
  /// **'Unlock to open this lesson'**
  String get lessonNeedsUpgrade;

  /// Search field hint.
  ///
  /// In en, this message translates to:
  /// **'Search phrases'**
  String get phrasebookSearch;

  /// Empty search result.
  ///
  /// In en, this message translates to:
  /// **'No phrases found'**
  String get phrasebookEmpty;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get categoryEmergency;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Police and ID'**
  String get categoryPolice;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Hospital and pharmacy'**
  String get categoryHospital;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Salary and bank'**
  String get categorySalary;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get categoryHousing;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Phone and SIM'**
  String get categoryPhone;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Numbers and money'**
  String get categoryNumbers;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// Phrasebook category.
  ///
  /// In en, this message translates to:
  /// **'Polite phrases'**
  String get categoryPolite;

  /// Screen-reader label of the play button.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// Screen-reader label of the slow-play button.
  ///
  /// In en, this message translates to:
  /// **'Play slowly'**
  String get playSlow;

  /// Screen-reader label when a phrase has no audio.
  ///
  /// In en, this message translates to:
  /// **'No recording yet'**
  String get audioNotAvailable;

  /// Toggle: show Arabic script under the pronunciation.
  ///
  /// In en, this message translates to:
  /// **'Show Arabic writing'**
  String get showArabic;

  /// Dialogue speaker label: the learner.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get speakerYou;

  /// Dialogue speaker label: the other side.
  ///
  /// In en, this message translates to:
  /// **'Other person'**
  String get speakerOther;

  /// Step title: listen_intro.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get stepListenTitle;

  /// Step title: listen_choose_meaning.
  ///
  /// In en, this message translates to:
  /// **'What does it mean?'**
  String get stepChooseMeaningTitle;

  /// Step title: listen_choose_reply.
  ///
  /// In en, this message translates to:
  /// **'Choose the reply'**
  String get stepChooseReplyTitle;

  /// Step title: speak.
  ///
  /// In en, this message translates to:
  /// **'Say it out loud'**
  String get stepSpeakTitle;

  /// Step title: build_phrase.
  ///
  /// In en, this message translates to:
  /// **'Put the words in order'**
  String get stepBuildTitle;

  /// Step title: roleplay.
  ///
  /// In en, this message translates to:
  /// **'Your turn to talk'**
  String get stepRoleplayTitle;

  /// Step title: culture_tip.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get stepTipTitle;

  /// Self-rated speaking: the learner said the phrase.
  ///
  /// In en, this message translates to:
  /// **'I said it'**
  String get speakSaidIt;

  /// Self-rated speaking: hear it again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get speakAgain;

  /// Feedback after a right answer.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get answerCorrect;

  /// Feedback after a wrong answer.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get answerWrong;

  /// Label before the correct answer is shown.
  ///
  /// In en, this message translates to:
  /// **'The answer is:'**
  String get answerIs;

  /// Exit confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Leave this lesson?'**
  String get lessonExitTitle;

  /// Exit confirmation body.
  ///
  /// In en, this message translates to:
  /// **'Your place is saved. You can continue later.'**
  String get lessonExitBody;

  /// Exit confirmation: leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get lessonExitLeave;

  /// Exit confirmation: stay.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get lessonExitStay;

  /// Finish screen title.
  ///
  /// In en, this message translates to:
  /// **'Lesson finished'**
  String get lessonFinishTitle;

  /// Finish screen: number of phrases in the lesson.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 phrase practised} other{{count} phrases practised}}'**
  String lessonFinishPhrases(int count);

  /// Screen-reader label of the lesson progress bar.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String lessonProgressLabel(int current, int total);

  /// Screen-reader label of the lesson exit button.
  ///
  /// In en, this message translates to:
  /// **'Close lesson'**
  String get lessonClose;

  /// Setting.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// Setting.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get profileJob;

  /// Setting.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get profileCountry;

  /// Opens the paywall.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get profileUpgrade;

  /// Paywall title.
  ///
  /// In en, this message translates to:
  /// **'Unlock everything'**
  String get paywallTitle;

  /// Product: one-time lifetime unlock.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get paywallLifetime;

  /// Lifetime product description.
  ///
  /// In en, this message translates to:
  /// **'Pay once. All lessons, forever.'**
  String get paywallLifetimeBody;

  /// Product: 7-day pass.
  ///
  /// In en, this message translates to:
  /// **'7-day pass'**
  String get paywallWeek;

  /// 7-day pass description.
  ///
  /// In en, this message translates to:
  /// **'All lessons for 7 days. Does not renew.'**
  String get paywallWeekBody;

  /// Shown on the paywall until Play Billing is wired up (sprint 5).
  ///
  /// In en, this message translates to:
  /// **'Buying is not available in this version yet.'**
  String get paywallUnavailable;

  /// Screen-reader label of a close button.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;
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
      <String>['bn', 'en', 'hi', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
