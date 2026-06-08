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

  /// No description provided for @runningTests.
  ///
  /// In en, this message translates to:
  /// **'Running tests…'**
  String get runningTests;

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

  /// No description provided for @phq9Item1.
  ///
  /// In en, this message translates to:
  /// **'Little interest or pleasure in doing things'**
  String get phq9Item1;

  /// No description provided for @phq9Item2.
  ///
  /// In en, this message translates to:
  /// **'Feeling down, depressed, or hopeless'**
  String get phq9Item2;

  /// No description provided for @phq9Item3.
  ///
  /// In en, this message translates to:
  /// **'Trouble falling or staying asleep, or sleeping too much'**
  String get phq9Item3;

  /// No description provided for @phq9Item4.
  ///
  /// In en, this message translates to:
  /// **'Feeling tired or having little energy'**
  String get phq9Item4;

  /// No description provided for @phq9Item5.
  ///
  /// In en, this message translates to:
  /// **'Poor appetite or overeating'**
  String get phq9Item5;

  /// No description provided for @phq9Item6.
  ///
  /// In en, this message translates to:
  /// **'Feeling bad about yourself — or that you are a failure or have let yourself or your family down'**
  String get phq9Item6;

  /// No description provided for @phq9Item7.
  ///
  /// In en, this message translates to:
  /// **'Trouble concentrating on things, such as reading the newspaper or watching television'**
  String get phq9Item7;

  /// No description provided for @phq9Item8.
  ///
  /// In en, this message translates to:
  /// **'Moving or speaking so slowly that other people could have noticed — or the opposite, being so fidgety or restless that you have been moving around a lot more than usual'**
  String get phq9Item8;

  /// No description provided for @phq9Item9.
  ///
  /// In en, this message translates to:
  /// **'Thoughts that you would be better off dead or of hurting yourself in some way'**
  String get phq9Item9;

  /// No description provided for @gad7Item1.
  ///
  /// In en, this message translates to:
  /// **'Feeling nervous, anxious, or on edge'**
  String get gad7Item1;

  /// No description provided for @gad7Item2.
  ///
  /// In en, this message translates to:
  /// **'Not being able to stop or control worrying'**
  String get gad7Item2;

  /// No description provided for @gad7Item3.
  ///
  /// In en, this message translates to:
  /// **'Worrying too much about different things'**
  String get gad7Item3;

  /// No description provided for @gad7Item4.
  ///
  /// In en, this message translates to:
  /// **'Trouble relaxing'**
  String get gad7Item4;

  /// No description provided for @gad7Item5.
  ///
  /// In en, this message translates to:
  /// **'Being so restless that it is hard to sit still'**
  String get gad7Item5;

  /// No description provided for @gad7Item6.
  ///
  /// In en, this message translates to:
  /// **'Becoming easily annoyed or irritable'**
  String get gad7Item6;

  /// No description provided for @gad7Item7.
  ///
  /// In en, this message translates to:
  /// **'Feeling afraid, as if something awful might happen'**
  String get gad7Item7;

  /// No description provided for @pssTitle.
  ///
  /// In en, this message translates to:
  /// **'PSS'**
  String get pssTitle;

  /// No description provided for @pssPrompt.
  ///
  /// In en, this message translates to:
  /// **'In the last month, how often have you…'**
  String get pssPrompt;

  /// No description provided for @pssNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get pssNever;

  /// No description provided for @pssAlmostNever.
  ///
  /// In en, this message translates to:
  /// **'Almost never'**
  String get pssAlmostNever;

  /// No description provided for @pssSometimes.
  ///
  /// In en, this message translates to:
  /// **'Sometimes'**
  String get pssSometimes;

  /// No description provided for @pssFairlyOften.
  ///
  /// In en, this message translates to:
  /// **'Fairly often'**
  String get pssFairlyOften;

  /// No description provided for @pssVeryOften.
  ///
  /// In en, this message translates to:
  /// **'Very often'**
  String get pssVeryOften;

  /// No description provided for @pssItem1.
  ///
  /// In en, this message translates to:
  /// **'Been upset because of something that happened unexpectedly'**
  String get pssItem1;

  /// No description provided for @pssItem2.
  ///
  /// In en, this message translates to:
  /// **'Felt unable to control important things in your life'**
  String get pssItem2;

  /// No description provided for @pssItem3.
  ///
  /// In en, this message translates to:
  /// **'Felt nervous and stressed'**
  String get pssItem3;

  /// No description provided for @pssItem4.
  ///
  /// In en, this message translates to:
  /// **'Felt confident about your ability to handle personal problems'**
  String get pssItem4;

  /// No description provided for @pssItem5.
  ///
  /// In en, this message translates to:
  /// **'Felt that things were going your way'**
  String get pssItem5;

  /// No description provided for @pssItem6.
  ///
  /// In en, this message translates to:
  /// **'Found that you could not cope with all the things you had to do'**
  String get pssItem6;

  /// No description provided for @pssItem7.
  ///
  /// In en, this message translates to:
  /// **'Been able to control irritations in your life'**
  String get pssItem7;

  /// No description provided for @pssItem8.
  ///
  /// In en, this message translates to:
  /// **'Felt that you were on top of things'**
  String get pssItem8;

  /// No description provided for @pssItem9.
  ///
  /// In en, this message translates to:
  /// **'Been angered by things outside of your control'**
  String get pssItem9;

  /// No description provided for @pssItem10.
  ///
  /// In en, this message translates to:
  /// **'Felt difficulties were piling up so high you could not overcome them'**
  String get pssItem10;

  /// No description provided for @rsesTitle.
  ///
  /// In en, this message translates to:
  /// **'RSES'**
  String get rsesTitle;

  /// No description provided for @rsesPrompt.
  ///
  /// In en, this message translates to:
  /// **'How much do you agree with the following?'**
  String get rsesPrompt;

  /// No description provided for @rsesStronglyDisagree.
  ///
  /// In en, this message translates to:
  /// **'Strongly disagree'**
  String get rsesStronglyDisagree;

  /// No description provided for @rsesDisagree.
  ///
  /// In en, this message translates to:
  /// **'Disagree'**
  String get rsesDisagree;

  /// No description provided for @rsesAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get rsesAgree;

  /// No description provided for @rsesStronglyAgree.
  ///
  /// In en, this message translates to:
  /// **'Strongly agree'**
  String get rsesStronglyAgree;

  /// No description provided for @rsesItem1.
  ///
  /// In en, this message translates to:
  /// **'I feel that I am a person of worth, at least on an equal plane with others'**
  String get rsesItem1;

  /// No description provided for @rsesItem2.
  ///
  /// In en, this message translates to:
  /// **'I feel that I have a number of good qualities'**
  String get rsesItem2;

  /// No description provided for @rsesItem3.
  ///
  /// In en, this message translates to:
  /// **'All in all, I am inclined to feel that I am a failure'**
  String get rsesItem3;

  /// No description provided for @rsesItem4.
  ///
  /// In en, this message translates to:
  /// **'I am able to do things as well as most other people'**
  String get rsesItem4;

  /// No description provided for @rsesItem5.
  ///
  /// In en, this message translates to:
  /// **'I feel I do not have much to be proud of'**
  String get rsesItem5;

  /// No description provided for @rsesItem6.
  ///
  /// In en, this message translates to:
  /// **'I take a positive attitude toward myself'**
  String get rsesItem6;

  /// No description provided for @rsesItem7.
  ///
  /// In en, this message translates to:
  /// **'On the whole, I am satisfied with myself'**
  String get rsesItem7;

  /// No description provided for @rsesItem8.
  ///
  /// In en, this message translates to:
  /// **'I wish I could have more respect for myself'**
  String get rsesItem8;

  /// No description provided for @rsesItem9.
  ///
  /// In en, this message translates to:
  /// **'I certainly feel useless at times'**
  String get rsesItem9;

  /// No description provided for @rsesItem10.
  ///
  /// In en, this message translates to:
  /// **'At times I think I am no good at all'**
  String get rsesItem10;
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
