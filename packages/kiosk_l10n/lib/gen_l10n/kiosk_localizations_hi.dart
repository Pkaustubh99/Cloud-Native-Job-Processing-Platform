// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'kiosk_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class KioskLocalizationsHi extends KioskLocalizations {
  KioskLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'कियोस्क';

  @override
  String get login => 'लॉग इन';

  @override
  String get email => 'ईमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get enterParticipantId => 'प्रतिभागी आईडी दर्ज करें';

  @override
  String get continueLabel => 'जारी रखें';

  @override
  String get languageEnglish => 'अंग्रेज़ी';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get phq9Title => 'PHQ-9';

  @override
  String get gad7Title => 'GAD-7';

  @override
  String get asrmTitle => 'ASRM (जल्द उपलब्ध)';

  @override
  String questionProgress(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String get phq9Prompt =>
      'पिछले 2 सप्ताह में, आपको निम्नलिखित से कितनी बार परेशानी हुई?';

  @override
  String get gad7Prompt =>
      'पिछले 2 सप्ताह में, आपको निम्नलिखित समस्याओं से कितनी बार परेशानी हुई?';

  @override
  String get likertNotAtAll => 'बिल्कुल नहीं';

  @override
  String get likertSeveralDays => 'कुछ दिन';

  @override
  String get likertMoreThanHalf => 'आधे से अधिक दिन';

  @override
  String get likertNearlyEveryDay => 'लगभग हर दिन';

  @override
  String get sessionComplete => 'सत्र पूर्ण। धन्यवाद।';

  @override
  String get next => 'आगे';

  @override
  String get finish => 'समाप्त';
}
