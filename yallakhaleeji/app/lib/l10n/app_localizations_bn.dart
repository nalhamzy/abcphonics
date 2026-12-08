// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'ইয়াল্লা খালিজি';

  @override
  String get actionContinue => 'এগিয়ে যান';

  @override
  String get actionStart => 'শুরু করুন';

  @override
  String get actionDone => 'হয়ে গেছে';

  @override
  String get actionCheck => 'যাচাই করুন';

  @override
  String get actionTryAgain => 'আবার চেষ্টা করুন';

  @override
  String get onbLanguageTitle => 'আপনার ভাষা বেছে নিন';

  @override
  String get onbJobTitle => 'আপনার কাজ কী?';

  @override
  String get onbCountryTitle => 'আপনি কোথায় কাজ করেন?';

  @override
  String get onbFirstPhraseTitle => 'আপনার প্রথম বাক্য';

  @override
  String get onbFirstPhraseHint => 'শুনুন, তারপর জোরে বলুন।';

  @override
  String get onbReminderTitle => 'কখন আপনাকে মনে করিয়ে দেব?';

  @override
  String get onbReminderBody =>
      'প্রতিদিন একটি ছোট পাঠ। আমরা দিনে মাত্র একবার মনে করিয়ে দিই।';

  @override
  String get reminderTimeLabel => 'মনে করানোর সময়';

  @override
  String get jobDriver => 'ড্রাইভার';

  @override
  String get jobConstruction => 'নির্মাণ কাজ';

  @override
  String get jobDomestic => 'গৃহকর্মী';

  @override
  String get jobShop => 'দোকান / রেস্তোরাঁ';

  @override
  String get jobOther => 'অন্যান্য';

  @override
  String get countryOm => 'ওমান';

  @override
  String get countrySa => 'সৌদি আরব';

  @override
  String get countryAe => 'সংযুক্ত আরব আমিরাত';

  @override
  String get countryKw => 'কুয়েত';

  @override
  String get countryQa => 'কাতার';

  @override
  String get countryBh => 'বাহরাইন';

  @override
  String get countryNotYet => 'এখনো না, শিগগিরই যাব';

  @override
  String get tabHome => 'হোম';

  @override
  String get tabLearn => 'শিখুন';

  @override
  String get tabSayIt => 'বলুন';

  @override
  String get tabPhrasebook => 'বাক্য';

  @override
  String get tabProfile => 'প্রোফাইল';

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিনের ধারা',
      one: '1 দিনের ধারা',
      zero: 'আজ থেকে আপনার ধারা শুরু করুন',
    );
    return '$_temp0';
  }

  @override
  String get homeGoalDone => 'আজকের লক্ষ্য পূরণ হয়েছে';

  @override
  String get homeGoalTodo => 'আজকের লক্ষ্য: 1টি পাঠ';

  @override
  String get homeTodaysLesson => 'আজকের পাঠ';

  @override
  String get homeAllDone => 'আপনি সব পাঠ শেষ করেছেন। শাবাশ!';

  @override
  String get sayItForMe => 'আমার হয়ে বলো';

  @override
  String get sayItNeedsInternet =>
      '\'আমার হয়ে বলো\' ব্যবহার করতে ইন্টারনেট লাগবে।';

  @override
  String learnLessonNumber(int number) {
    return 'পাঠ $number';
  }

  @override
  String get lessonLocked => 'আগে আগের পাঠটি শেষ করুন';

  @override
  String get lessonNeedsUpgrade => 'এই পাঠ খুলতে আনলক করুন';

  @override
  String get phrasebookSearch => 'বাক্য খুঁজুন';

  @override
  String get phrasebookEmpty => 'কোনো বাক্য পাওয়া যায়নি';

  @override
  String get categoryEmergency => 'জরুরি অবস্থা';

  @override
  String get categoryPolice => 'পুলিশ ও পরিচয়পত্র';

  @override
  String get categoryHospital => 'হাসপাতাল ও ফার্মেসি';

  @override
  String get categorySalary => 'বেতন ও ব্যাংক';

  @override
  String get categoryHousing => 'বাসস্থান';

  @override
  String get categoryTransport => 'যাতায়াত';

  @override
  String get categoryPhone => 'ফোন ও সিম';

  @override
  String get categoryNumbers => 'সংখ্যা ও টাকা';

  @override
  String get categoryShopping => 'কেনাকাটা';

  @override
  String get categoryPolite => 'ভদ্র বাক্য';

  @override
  String get play => 'শুনুন';

  @override
  String get playSlow => 'ধীরে শুনুন';

  @override
  String get audioNotAvailable => 'এখনো রেকর্ডিং নেই';

  @override
  String get showArabic => 'আরবি লেখা দেখান';

  @override
  String get speakerYou => 'আপনি';

  @override
  String get speakerOther => 'অন্য ব্যক্তি';

  @override
  String get stepListenTitle => 'শুনুন';

  @override
  String get stepChooseMeaningTitle => 'এর মানে কী?';

  @override
  String get stepChooseReplyTitle => 'উত্তর বেছে নিন';

  @override
  String get stepSpeakTitle => 'জোরে বলুন';

  @override
  String get stepBuildTitle => 'শব্দগুলো ঠিক ক্রমে সাজান';

  @override
  String get stepRoleplayTitle => 'এবার আপনার পালা';

  @override
  String get stepTipTitle => 'জেনে রাখা ভালো';

  @override
  String get speakSaidIt => 'আমি বলেছি';

  @override
  String get speakAgain => 'আবার';

  @override
  String get answerCorrect => 'সঠিক';

  @override
  String get answerWrong => 'ঠিক হয়নি';

  @override
  String get answerIs => 'সঠিক উত্তর:';

  @override
  String get lessonExitTitle => 'পাঠ ছেড়ে যাবেন?';

  @override
  String get lessonExitBody =>
      'আপনার জায়গা সেভ করা আছে। পরে আবার চালিয়ে যেতে পারবেন।';

  @override
  String get lessonExitLeave => 'ছেড়ে যান';

  @override
  String get lessonExitStay => 'চালিয়ে যান';

  @override
  String get lessonFinishTitle => 'পাঠ শেষ';

  @override
  String lessonFinishPhrases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বাক্য অনুশীলন করেছেন',
    );
    return '$_temp0';
  }

  @override
  String lessonProgressLabel(int current, int total) {
    return 'ধাপ $current / $total';
  }

  @override
  String get lessonClose => 'পাঠ বন্ধ করুন';

  @override
  String get profileLanguage => 'ভাষা';

  @override
  String get profileJob => 'কাজ';

  @override
  String get profileCountry => 'দেশ';

  @override
  String get profileUpgrade => 'আপগ্রেড';

  @override
  String get paywallTitle => 'সবকিছু আনলক করুন';

  @override
  String get paywallLifetime => 'আজীবন';

  @override
  String get paywallLifetimeBody => 'একবার টাকা দিন। সব পাঠ, চিরদিনের জন্য।';

  @override
  String get paywallWeek => '7 দিনের পাস';

  @override
  String get paywallWeekBody => '7 দিনের জন্য সব পাঠ। নিজে থেকে নবায়ন হয় না।';

  @override
  String get paywallUnavailable => 'এই সংস্করণে কেনাকাটা এখনো চালু হয়নি।';

  @override
  String get closeLabel => 'বন্ধ করুন';
}
