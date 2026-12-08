// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'यल्ला ख़लीजी';

  @override
  String get actionContinue => 'आगे बढ़ें';

  @override
  String get actionStart => 'शुरू करें';

  @override
  String get actionDone => 'हो गया';

  @override
  String get actionCheck => 'जाँचें';

  @override
  String get actionTryAgain => 'फिर कोशिश करें';

  @override
  String get onbLanguageTitle => 'अपनी भाषा चुनें';

  @override
  String get onbJobTitle => 'आपका काम क्या है?';

  @override
  String get onbCountryTitle => 'आप कहाँ काम करते हैं?';

  @override
  String get onbFirstPhraseTitle => 'आपका पहला वाक्य';

  @override
  String get onbFirstPhraseHint => 'सुनें, फिर ज़ोर से बोलें।';

  @override
  String get onbReminderTitle => 'हम आपको कब याद दिलाएँ?';

  @override
  String get onbReminderBody =>
      'रोज़ एक छोटा पाठ। हम दिन में सिर्फ़ एक बार याद दिलाते हैं।';

  @override
  String get reminderTimeLabel => 'याद दिलाने का समय';

  @override
  String get jobDriver => 'ड्राइवर';

  @override
  String get jobConstruction => 'निर्माण कार्य';

  @override
  String get jobDomestic => 'घरेलू कामगार';

  @override
  String get jobShop => 'दुकान / रेस्टोरेंट';

  @override
  String get jobOther => 'अन्य';

  @override
  String get countryOm => 'ओमान';

  @override
  String get countrySa => 'सऊदी अरब';

  @override
  String get countryAe => 'यूएई';

  @override
  String get countryKw => 'कुवैत';

  @override
  String get countryQa => 'क़तर';

  @override
  String get countryBh => 'बहरीन';

  @override
  String get countryNotYet => 'अभी नहीं, जल्द जाना है';

  @override
  String get tabHome => 'होम';

  @override
  String get tabLearn => 'सीखें';

  @override
  String get tabSayIt => 'बोलें';

  @override
  String get tabPhrasebook => 'वाक्य';

  @override
  String get tabProfile => 'प्रोफ़ाइल';

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन की स्ट्रीक',
      one: '1 दिन की स्ट्रीक',
      zero: 'आज से अपनी स्ट्रीक शुरू करें',
    );
    return '$_temp0';
  }

  @override
  String get homeGoalDone => 'आज का लक्ष्य पूरा हो गया';

  @override
  String get homeGoalTodo => 'आज का लक्ष्य: 1 पाठ';

  @override
  String get homeTodaysLesson => 'आज का पाठ';

  @override
  String get homeAllDone => 'आपने सभी पाठ पूरे कर लिए। शाबाश!';

  @override
  String get sayItForMe => 'मेरे लिए बोलो';

  @override
  String get sayItNeedsInternet =>
      '\'मेरे लिए बोलो\' के लिए इंटरनेट ज़रूरी है।';

  @override
  String learnLessonNumber(int number) {
    return 'पाठ $number';
  }

  @override
  String get lessonLocked => 'पहले पिछला पाठ पूरा करें';

  @override
  String get lessonNeedsUpgrade => 'यह पाठ खोलने के लिए अनलॉक करें';

  @override
  String get phrasebookSearch => 'वाक्य खोजें';

  @override
  String get phrasebookEmpty => 'कोई वाक्य नहीं मिला';

  @override
  String get categoryEmergency => 'आपातकाल';

  @override
  String get categoryPolice => 'पुलिस और पहचान पत्र';

  @override
  String get categoryHospital => 'अस्पताल और दवा दुकान';

  @override
  String get categorySalary => 'वेतन और बैंक';

  @override
  String get categoryHousing => 'रहने की जगह';

  @override
  String get categoryTransport => 'यातायात';

  @override
  String get categoryPhone => 'फ़ोन और सिम';

  @override
  String get categoryNumbers => 'गिनती और पैसे';

  @override
  String get categoryShopping => 'ख़रीदारी';

  @override
  String get categoryPolite => 'विनम्र वाक्य';

  @override
  String get play => 'सुनें';

  @override
  String get playSlow => 'धीरे सुनें';

  @override
  String get audioNotAvailable => 'अभी रिकॉर्डिंग उपलब्ध नहीं';

  @override
  String get showArabic => 'अरबी लिखावट दिखाएँ';

  @override
  String get speakerYou => 'आप';

  @override
  String get speakerOther => 'दूसरा व्यक्ति';

  @override
  String get stepListenTitle => 'सुनें';

  @override
  String get stepChooseMeaningTitle => 'इसका क्या मतलब है?';

  @override
  String get stepChooseReplyTitle => 'जवाब चुनें';

  @override
  String get stepSpeakTitle => 'ज़ोर से बोलें';

  @override
  String get stepBuildTitle => 'शब्दों को सही क्रम में लगाएँ';

  @override
  String get stepRoleplayTitle => 'अब आपकी बारी';

  @override
  String get stepTipTitle => 'जानना अच्छा है';

  @override
  String get speakSaidIt => 'मैंने बोल दिया';

  @override
  String get speakAgain => 'फिर से';

  @override
  String get answerCorrect => 'सही';

  @override
  String get answerWrong => 'ठीक नहीं';

  @override
  String get answerIs => 'सही जवाब:';

  @override
  String get lessonExitTitle => 'पाठ छोड़ दें?';

  @override
  String get lessonExitBody => 'आपकी जगह सेव है। आप बाद में जारी रख सकते हैं।';

  @override
  String get lessonExitLeave => 'छोड़ें';

  @override
  String get lessonExitStay => 'जारी रखें';

  @override
  String get lessonFinishTitle => 'पाठ पूरा हुआ';

  @override
  String lessonFinishPhrases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वाक्यों का अभ्यास किया',
      one: '1 वाक्य का अभ्यास किया',
    );
    return '$_temp0';
  }

  @override
  String lessonProgressLabel(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String get lessonClose => 'पाठ बंद करें';

  @override
  String get profileLanguage => 'भाषा';

  @override
  String get profileJob => 'काम';

  @override
  String get profileCountry => 'देश';

  @override
  String get profileUpgrade => 'अपग्रेड';

  @override
  String get paywallTitle => 'सब कुछ अनलॉक करें';

  @override
  String get paywallLifetime => 'लाइफ़टाइम';

  @override
  String get paywallLifetimeBody => 'एक बार भुगतान। सभी पाठ, हमेशा के लिए।';

  @override
  String get paywallWeek => '7 दिन का पास';

  @override
  String get paywallWeekBody =>
      '7 दिन के लिए सभी पाठ। अपने आप रिन्यू नहीं होता।';

  @override
  String get paywallUnavailable => 'इस वर्शन में ख़रीदारी अभी उपलब्ध नहीं है।';

  @override
  String get closeLabel => 'बंद करें';
}
