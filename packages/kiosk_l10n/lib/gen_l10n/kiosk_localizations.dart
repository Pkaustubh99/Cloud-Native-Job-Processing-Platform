import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'kiosk_localizations_en.dart';
import 'kiosk_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of KioskLocalizations
/// returned by `KioskLocalizations.of(context)`.
///
/// Applications need to include `KioskLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen_l10n/kiosk_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: KioskLocalizations.localizationsDelegates,
///   supportedLocales: KioskLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the KioskLocalizations.supportedLocales
/// property.
abstract class KioskLocalizations {
  KioskLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static KioskLocalizations? of(BuildContext context) {
    return Localizations.of<KioskLocalizations>(context, KioskLocalizations);
  }

  static const LocalizationsDelegate<KioskLocalizations> delegate =
      _KioskLocalizationsDelegate();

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
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kiosk'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @enterParticipantId.
  ///
  /// In en, this message translates to:
  /// **'Enter Participant ID'**
  String get enterParticipantId;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @phq9Title.
  ///
  /// In en, this message translates to:
  /// **'PHQ-9'**
  String get phq9Title;

  /// No description provided for @gad7Title.
  ///
  /// In en, this message translates to:
  /// **'GAD-7'**
  String get gad7Title;

  /// No description provided for @asrmTitle.
  ///
  /// In en, this message translates to:
  /// **'ASRM (coming soon)'**
  String get asrmTitle;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @phq9Prompt.
  ///
  /// In en, this message translates to:
  /// **'Over the last 2 weeks, how often have you been bothered by the following?'**
  String get phq9Prompt;

  /// No description provided for @gad7Prompt.
  ///
  /// In en, this message translates to:
  /// **'Over the last 2 weeks, how often have you been bothered by the following problems?'**
  String get gad7Prompt;

  /// No description provided for @likertNotAtAll.
  ///
  /// In en, this message translates to:
  /// **'Not at all'**
  String get likertNotAtAll;

  /// No description provided for @likertSeveralDays.
  ///
  /// In en, this message translates to:
  /// **'Several days'**
  String get likertSeveralDays;

  /// No description provided for @likertMoreThanHalf.
  ///
  /// In en, this message translates to:
  /// **'More than half the days'**
  String get likertMoreThanHalf;

  /// No description provided for @likertNearlyEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Nearly every day'**
  String get likertNearlyEveryDay;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete. Thank you.'**
  String get sessionComplete;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;
}

class _KioskLocalizationsDelegate
    extends LocalizationsDelegate<KioskLocalizations> {
  const _KioskLocalizationsDelegate();

  @override
  Future<KioskLocalizations> load(Locale locale) {
    return SynchronousFuture<KioskLocalizations>(
      lookupKioskLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_KioskLocalizationsDelegate old) => false;
}

KioskLocalizations lookupKioskLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return KioskLocalizationsEn();
    case 'hi':
      return KioskLocalizationsHi();
  }

  throw FlutterError(
    'KioskLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
