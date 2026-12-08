// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'یلا خلیجی';

  @override
  String get actionContinue => 'جاری رکھیں';

  @override
  String get actionStart => 'شروع کریں';

  @override
  String get actionDone => 'ہو گیا';

  @override
  String get actionCheck => 'چیک کریں';

  @override
  String get actionTryAgain => 'دوبارہ کوشش کریں';

  @override
  String get onbLanguageTitle => 'اپنی زبان چنیں';

  @override
  String get onbJobTitle => 'آپ کا کام کیا ہے؟';

  @override
  String get onbCountryTitle => 'آپ کہاں کام کرتے ہیں؟';

  @override
  String get onbFirstPhraseTitle => 'آپ کا پہلا جملہ';

  @override
  String get onbFirstPhraseHint => 'سنیں، پھر اونچی آواز میں بولیں۔';

  @override
  String get onbReminderTitle => 'ہم آپ کو کب یاد دلائیں؟';

  @override
  String get onbReminderBody =>
      'روز ایک چھوٹا سبق۔ ہم دن میں صرف ایک بار یاد دلاتے ہیں۔';

  @override
  String get reminderTimeLabel => 'یاد دہانی کا وقت';

  @override
  String get jobDriver => 'ڈرائیور';

  @override
  String get jobConstruction => 'تعمیراتی کام';

  @override
  String get jobDomestic => 'گھریلو ملازم';

  @override
  String get jobShop => 'دکان / ریستوران';

  @override
  String get jobOther => 'دیگر';

  @override
  String get countryOm => 'عمان';

  @override
  String get countrySa => 'سعودی عرب';

  @override
  String get countryAe => 'متحدہ عرب امارات';

  @override
  String get countryKw => 'کویت';

  @override
  String get countryQa => 'قطر';

  @override
  String get countryBh => 'بحرین';

  @override
  String get countryNotYet => 'ابھی نہیں، جلد جانا ہے';

  @override
  String get tabHome => 'ہوم';

  @override
  String get tabLearn => 'سیکھیں';

  @override
  String get tabSayIt => 'بولیں';

  @override
  String get tabPhrasebook => 'جملے';

  @override
  String get tabProfile => 'پروفائل';

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن کا سلسلہ',
      one: '1 دن کا سلسلہ',
      zero: 'آج سے اپنا سلسلہ شروع کریں',
    );
    return '$_temp0';
  }

  @override
  String get homeGoalDone => 'آج کا ہدف پورا ہو گیا';

  @override
  String get homeGoalTodo => 'آج کا ہدف: 1 سبق';

  @override
  String get homeTodaysLesson => 'آج کا سبق';

  @override
  String get homeAllDone => 'آپ نے تمام اسباق مکمل کر لیے۔ شاباش!';

  @override
  String get sayItForMe => 'میرے لیے بولیں';

  @override
  String get sayItNeedsInternet =>
      '\'میرے لیے بولیں\' کے لیے انٹرنیٹ ضروری ہے۔';

  @override
  String learnLessonNumber(int number) {
    return 'سبق $number';
  }

  @override
  String get lessonLocked => 'پہلے پچھلا سبق مکمل کریں';

  @override
  String get lessonNeedsUpgrade => 'یہ سبق کھولنے کے لیے اَن لاک کریں';

  @override
  String get phrasebookSearch => 'جملے تلاش کریں';

  @override
  String get phrasebookEmpty => 'کوئی جملہ نہیں ملا';

  @override
  String get categoryEmergency => 'ایمرجنسی';

  @override
  String get categoryPolice => 'پولیس اور شناختی کارڈ';

  @override
  String get categoryHospital => 'ہسپتال اور دوا خانہ';

  @override
  String get categorySalary => 'تنخواہ اور بینک';

  @override
  String get categoryHousing => 'رہائش';

  @override
  String get categoryTransport => 'سواری';

  @override
  String get categoryPhone => 'فون اور سِم';

  @override
  String get categoryNumbers => 'گنتی اور پیسے';

  @override
  String get categoryShopping => 'خریداری';

  @override
  String get categoryPolite => 'شائستہ جملے';

  @override
  String get play => 'سنیں';

  @override
  String get playSlow => 'آہستہ سنیں';

  @override
  String get audioNotAvailable => 'ابھی آواز دستیاب نہیں';

  @override
  String get showArabic => 'عربی لکھائی دکھائیں';

  @override
  String get speakerYou => 'آپ';

  @override
  String get speakerOther => 'دوسرا شخص';

  @override
  String get stepListenTitle => 'سنیں';

  @override
  String get stepChooseMeaningTitle => 'اس کا کیا مطلب ہے؟';

  @override
  String get stepChooseReplyTitle => 'جواب چنیں';

  @override
  String get stepSpeakTitle => 'اونچی آواز میں بولیں';

  @override
  String get stepBuildTitle => 'الفاظ ترتیب سے لگائیں';

  @override
  String get stepRoleplayTitle => 'اب آپ کی باری';

  @override
  String get stepTipTitle => 'جاننا اچھا ہے';

  @override
  String get speakSaidIt => 'میں نے بول دیا';

  @override
  String get speakAgain => 'دوبارہ';

  @override
  String get answerCorrect => 'درست';

  @override
  String get answerWrong => 'ٹھیک نہیں';

  @override
  String get answerIs => 'درست جواب:';

  @override
  String get lessonExitTitle => 'سبق چھوڑ دیں؟';

  @override
  String get lessonExitBody =>
      'آپ کی جگہ محفوظ ہے۔ آپ بعد میں جاری رکھ سکتے ہیں۔';

  @override
  String get lessonExitLeave => 'چھوڑیں';

  @override
  String get lessonExitStay => 'جاری رکھیں';

  @override
  String get lessonFinishTitle => 'سبق مکمل';

  @override
  String lessonFinishPhrases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جملوں کی مشق کی',
      one: '1 جملے کی مشق کی',
    );
    return '$_temp0';
  }

  @override
  String lessonProgressLabel(int current, int total) {
    return 'مرحلہ $current از $total';
  }

  @override
  String get lessonClose => 'سبق بند کریں';

  @override
  String get profileLanguage => 'زبان';

  @override
  String get profileJob => 'کام';

  @override
  String get profileCountry => 'ملک';

  @override
  String get profileUpgrade => 'اَپ گریڈ';

  @override
  String get paywallTitle => 'سب کچھ اَن لاک کریں';

  @override
  String get paywallLifetime => 'ہمیشہ کے لیے';

  @override
  String get paywallLifetimeBody =>
      'ایک بار ادائیگی۔ تمام اسباق، ہمیشہ کے لیے۔';

  @override
  String get paywallWeek => '7 دن کا پاس';

  @override
  String get paywallWeekBody =>
      '7 دن کے لیے تمام اسباق۔ خود بخود تجدید نہیں ہوتی۔';

  @override
  String get paywallUnavailable => 'اس ورژن میں خریداری ابھی دستیاب نہیں۔';

  @override
  String get closeLabel => 'بند کریں';
}
