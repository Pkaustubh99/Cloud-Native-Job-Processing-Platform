// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'kiosk_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class KioskLocalizationsEn extends KioskLocalizations {
  KioskLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kiosk';

  @override
  String get login => 'Login';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get logout => 'Logout';

  @override
  String get enterParticipantId => 'Enter Participant ID';

  @override
  String get continueLabel => 'Continue';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get selectLanguage => 'Select language';

  @override
  String get phq9Title => 'PHQ-9';

  @override
  String get gad7Title => 'GAD-7';

  @override
  String get asrmTitle => 'ASRM (coming soon)';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get phq9Prompt =>
      'Over the last 2 weeks, how often have you been bothered by the following?';

  @override
  String get gad7Prompt =>
      'Over the last 2 weeks, how often have you been bothered by the following problems?';

  @override
  String get likertNotAtAll => 'Not at all';

  @override
  String get likertSeveralDays => 'Several days';

  @override
  String get likertMoreThanHalf => 'More than half the days';

  @override
  String get likertNearlyEveryDay => 'Nearly every day';

  @override
  String get sessionComplete => 'Session complete. Thank you.';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';
}
