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

  /// No description provided for @ghq12Title.
  ///
  /// In en, this message translates to:
  /// **'GHQ-12'**
  String get ghq12Title;

  /// No description provided for @ghq12Prompt.
  ///
  /// In en, this message translates to:
  /// **'We should like to know how your health has been in general over the past few weeks. Please answer all questions by selecting the option that best describes how you have been feeling.'**
  String get ghq12Prompt;

  /// No description provided for @ghq12NotAtAll.
  ///
  /// In en, this message translates to:
  /// **'Not at all'**
  String get ghq12NotAtAll;

  /// No description provided for @ghq12NoMoreThanUsual.
  ///
  /// In en, this message translates to:
  /// **'No more than usual'**
  String get ghq12NoMoreThanUsual;

  /// No description provided for @ghq12RatherMoreThanUsual.
  ///
  /// In en, this message translates to:
  /// **'Rather more than usual'**
  String get ghq12RatherMoreThanUsual;

  /// No description provided for @ghq12MuchMoreThanUsual.
  ///
  /// In en, this message translates to:
  /// **'Much more than usual'**
  String get ghq12MuchMoreThanUsual;

  /// No description provided for @ghq12Item1.
  ///
  /// In en, this message translates to:
  /// **'Been able to concentrate on whatever you\'re doing?'**
  String get ghq12Item1;

  /// No description provided for @ghq12Item2.
  ///
  /// In en, this message translates to:
  /// **'Lost much sleep over worry?'**
  String get ghq12Item2;

  /// No description provided for @ghq12Item3.
  ///
  /// In en, this message translates to:
  /// **'Felt that you are playing a useful part in things?'**
  String get ghq12Item3;

  /// No description provided for @ghq12Item4.
  ///
  /// In en, this message translates to:
  /// **'Felt capable of making decisions about things?'**
  String get ghq12Item4;

  /// No description provided for @ghq12Item5.
  ///
  /// In en, this message translates to:
  /// **'Felt constantly under strain?'**
  String get ghq12Item5;

  /// No description provided for @ghq12Item6.
  ///
  /// In en, this message translates to:
  /// **'Felt you couldn\'t overcome your difficulties?'**
  String get ghq12Item6;

  /// No description provided for @ghq12Item7.
  ///
  /// In en, this message translates to:
  /// **'Been able to enjoy your normal day-to-day activities?'**
  String get ghq12Item7;

  /// No description provided for @ghq12Item8.
  ///
  /// In en, this message translates to:
  /// **'Been able to face up to your problems?'**
  String get ghq12Item8;

  /// No description provided for @ghq12Item9.
  ///
  /// In en, this message translates to:
  /// **'Been feeling unhappy and depressed?'**
  String get ghq12Item9;

  /// No description provided for @ghq12Item10.
  ///
  /// In en, this message translates to:
  /// **'Been losing confidence in yourself?'**
  String get ghq12Item10;

  /// No description provided for @ghq12Item11.
  ///
  /// In en, this message translates to:
  /// **'Been thinking of yourself as a worthless person?'**
  String get ghq12Item11;

  /// No description provided for @ghq12Item12.
  ///
  /// In en, this message translates to:
  /// **'Been feeling reasonably happy, all things considered?'**
  String get ghq12Item12;

  /// No description provided for @ghq28Title.
  ///
  /// In en, this message translates to:
  /// **'GHQ-28'**
  String get ghq28Title;

  /// No description provided for @ghq28Prompt.
  ///
  /// In en, this message translates to:
  /// **'Over the last few weeks, have you experienced the following?'**
  String get ghq28Prompt;

  /// No description provided for @ghq28Item1.
  ///
  /// In en, this message translates to:
  /// **'Been feeling perfectly well and in good health?'**
  String get ghq28Item1;

  /// No description provided for @ghq28Item2.
  ///
  /// In en, this message translates to:
  /// **'Been feeling in need of a good tonic?'**
  String get ghq28Item2;

  /// No description provided for @ghq28Item3.
  ///
  /// In en, this message translates to:
  /// **'Been feeling run down and out of sorts?'**
  String get ghq28Item3;

  /// No description provided for @ghq28Item4.
  ///
  /// In en, this message translates to:
  /// **'Felt that you are ill?'**
  String get ghq28Item4;

  /// No description provided for @ghq28Item5.
  ///
  /// In en, this message translates to:
  /// **'Been getting any pains in your head?'**
  String get ghq28Item5;

  /// No description provided for @ghq28Item6.
  ///
  /// In en, this message translates to:
  /// **'Been getting a feeling of tightness or pressure in your head?'**
  String get ghq28Item6;

  /// No description provided for @ghq28Item7.
  ///
  /// In en, this message translates to:
  /// **'Been having hot or cold spells?'**
  String get ghq28Item7;

  /// No description provided for @ghq28Item8.
  ///
  /// In en, this message translates to:
  /// **'Lost much sleep over worry?'**
  String get ghq28Item8;

  /// No description provided for @ghq28Item9.
  ///
  /// In en, this message translates to:
  /// **'Had difficulty in staying asleep once you are off?'**
  String get ghq28Item9;

  /// No description provided for @ghq28Item10.
  ///
  /// In en, this message translates to:
  /// **'Felt constantly under strain?'**
  String get ghq28Item10;

  /// No description provided for @ghq28Item11.
  ///
  /// In en, this message translates to:
  /// **'Been getting edgy and bad-tempered?'**
  String get ghq28Item11;

  /// No description provided for @ghq28Item12.
  ///
  /// In en, this message translates to:
  /// **'Been getting scared or panicky for no good reason?'**
  String get ghq28Item12;

  /// No description provided for @ghq28Item13.
  ///
  /// In en, this message translates to:
  /// **'Found everything getting on top of you?'**
  String get ghq28Item13;

  /// No description provided for @ghq28Item14.
  ///
  /// In en, this message translates to:
  /// **'Been feeling nervous and strung-up all the time?'**
  String get ghq28Item14;

  /// No description provided for @ghq28Item15.
  ///
  /// In en, this message translates to:
  /// **'Been managing to keep yourself busy and occupied?'**
  String get ghq28Item15;

  /// No description provided for @ghq28Item16.
  ///
  /// In en, this message translates to:
  /// **'Been taking longer over the things you do?'**
  String get ghq28Item16;

  /// No description provided for @ghq28Item17.
  ///
  /// In en, this message translates to:
  /// **'Felt on the whole you were doing things well?'**
  String get ghq28Item17;

  /// No description provided for @ghq28Item18.
  ///
  /// In en, this message translates to:
  /// **'Been satisfied with the way you\'ve carried out your task?'**
  String get ghq28Item18;

  /// No description provided for @ghq28Item19.
  ///
  /// In en, this message translates to:
  /// **'Felt that you are playing a useful part in things?'**
  String get ghq28Item19;

  /// No description provided for @ghq28Item20.
  ///
  /// In en, this message translates to:
  /// **'Felt capable of making decisions about things?'**
  String get ghq28Item20;

  /// No description provided for @ghq28Item21.
  ///
  /// In en, this message translates to:
  /// **'Been thinking of yourself as a worthless person?'**
  String get ghq28Item21;

  /// No description provided for @ghq28Item22.
  ///
  /// In en, this message translates to:
  /// **'Felt that life is entirely hopeless?'**
  String get ghq28Item22;

  /// No description provided for @ghq28Item23.
  ///
  /// In en, this message translates to:
  /// **'Felt that life isn\'t worth living?'**
  String get ghq28Item23;

  /// No description provided for @ghq28Item24.
  ///
  /// In en, this message translates to:
  /// **'Thought of the possibility that you might make away with yourself?'**
  String get ghq28Item24;

  /// No description provided for @ghq28Item25.
  ///
  /// In en, this message translates to:
  /// **'Found at times you couldn\'t do anything because your nerves were too bad?'**
  String get ghq28Item25;

  /// No description provided for @ghq28Item26.
  ///
  /// In en, this message translates to:
  /// **'Found yourself wishing you were dead and away from it all?'**
  String get ghq28Item26;

  /// No description provided for @ghq28Item27.
  ///
  /// In en, this message translates to:
  /// **'Found that the idea of taking your own life kept coming into your mind?'**
  String get ghq28Item27;

  /// No description provided for @ghq28Item28.
  ///
  /// In en, this message translates to:
  /// **'Found yourself feeling life is not worth the trouble?'**
  String get ghq28Item28;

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

  /// No description provided for @exitTest.
  ///
  /// In en, this message translates to:
  /// **'Exit test'**
  String get exitTest;

  /// No description provided for @exitTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit this test?'**
  String get exitTestTitle;

  /// No description provided for @exitTestMessage.
  ///
  /// In en, this message translates to:
  /// **'Your answers for this test will not be saved. You will continue to the next test if one is scheduled.'**
  String get exitTestMessage;

  /// No description provided for @exitTestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Exit test'**
  String get exitTestConfirm;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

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
  /// **'Perceived Stress Scale'**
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

  /// No description provided for @k10Title.
  ///
  /// In en, this message translates to:
  /// **'K10'**
  String get k10Title;

  /// No description provided for @k10Prompt.
  ///
  /// In en, this message translates to:
  /// **'In the past 30 days, about how often did you feel the following?'**
  String get k10Prompt;

  /// No description provided for @k10NoneOfTheTime.
  ///
  /// In en, this message translates to:
  /// **'None of the time'**
  String get k10NoneOfTheTime;

  /// No description provided for @k10ALittleOfTheTime.
  ///
  /// In en, this message translates to:
  /// **'A little of the time'**
  String get k10ALittleOfTheTime;

  /// No description provided for @k10SomeOfTheTime.
  ///
  /// In en, this message translates to:
  /// **'Some of the time'**
  String get k10SomeOfTheTime;

  /// No description provided for @k10MostOfTheTime.
  ///
  /// In en, this message translates to:
  /// **'Most of the time'**
  String get k10MostOfTheTime;

  /// No description provided for @k10AllOfTheTime.
  ///
  /// In en, this message translates to:
  /// **'All of the time'**
  String get k10AllOfTheTime;

  /// No description provided for @k10Item1.
  ///
  /// In en, this message translates to:
  /// **'Tired out for no good reason?'**
  String get k10Item1;

  /// No description provided for @k10Item2.
  ///
  /// In en, this message translates to:
  /// **'Nervous?'**
  String get k10Item2;

  /// No description provided for @k10Item3.
  ///
  /// In en, this message translates to:
  /// **'So nervous that nothing could calm you down?'**
  String get k10Item3;

  /// No description provided for @k10Item4.
  ///
  /// In en, this message translates to:
  /// **'Hopeless?'**
  String get k10Item4;

  /// No description provided for @k10Item5.
  ///
  /// In en, this message translates to:
  /// **'Restless or fidgety?'**
  String get k10Item5;

  /// No description provided for @k10Item6.
  ///
  /// In en, this message translates to:
  /// **'So restless you could not sit still?'**
  String get k10Item6;

  /// No description provided for @k10Item7.
  ///
  /// In en, this message translates to:
  /// **'Depressed?'**
  String get k10Item7;

  /// No description provided for @k10Item8.
  ///
  /// In en, this message translates to:
  /// **'That everything was an effort?'**
  String get k10Item8;

  /// No description provided for @k10Item9.
  ///
  /// In en, this message translates to:
  /// **'So sad that nothing could cheer you up?'**
  String get k10Item9;

  /// No description provided for @k10Item10.
  ///
  /// In en, this message translates to:
  /// **'Worthless?'**
  String get k10Item10;

  /// No description provided for @dass21Title.
  ///
  /// In en, this message translates to:
  /// **'DASS-21'**
  String get dass21Title;

  /// No description provided for @dass21Prompt.
  ///
  /// In en, this message translates to:
  /// **'Please read each statement and select how much it applied to you over the past week.'**
  String get dass21Prompt;

  /// No description provided for @dass21NotAtAll.
  ///
  /// In en, this message translates to:
  /// **'Did not apply to me at all'**
  String get dass21NotAtAll;

  /// No description provided for @dass21SomeDegree.
  ///
  /// In en, this message translates to:
  /// **'Applied to me to some degree, or some of the time'**
  String get dass21SomeDegree;

  /// No description provided for @dass21ConsiderableDegree.
  ///
  /// In en, this message translates to:
  /// **'Applied to me to a considerable degree, or a good part of the time'**
  String get dass21ConsiderableDegree;

  /// No description provided for @dass21VeryMuch.
  ///
  /// In en, this message translates to:
  /// **'Applied to me very much, or most of the time'**
  String get dass21VeryMuch;

  /// No description provided for @dass21Item1.
  ///
  /// In en, this message translates to:
  /// **'I found it hard to wind down'**
  String get dass21Item1;

  /// No description provided for @dass21Item2.
  ///
  /// In en, this message translates to:
  /// **'I was aware of dryness of my mouth'**
  String get dass21Item2;

  /// No description provided for @dass21Item3.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t seem to experience any positive feeling at all'**
  String get dass21Item3;

  /// No description provided for @dass21Item4.
  ///
  /// In en, this message translates to:
  /// **'I experienced breathing difficulty (e.g. excessively rapid breathing, breathlessness in the absence of physical exertion)'**
  String get dass21Item4;

  /// No description provided for @dass21Item5.
  ///
  /// In en, this message translates to:
  /// **'I found it difficult to work up the initiative to do things'**
  String get dass21Item5;

  /// No description provided for @dass21Item6.
  ///
  /// In en, this message translates to:
  /// **'I tended to over-react to situations'**
  String get dass21Item6;

  /// No description provided for @dass21Item7.
  ///
  /// In en, this message translates to:
  /// **'I experienced trembling (e.g. in the hands)'**
  String get dass21Item7;

  /// No description provided for @dass21Item8.
  ///
  /// In en, this message translates to:
  /// **'I felt that I was using a lot of nervous energy'**
  String get dass21Item8;

  /// No description provided for @dass21Item9.
  ///
  /// In en, this message translates to:
  /// **'I was worried about situations in which I might panic and make a fool of myself'**
  String get dass21Item9;

  /// No description provided for @dass21Item10.
  ///
  /// In en, this message translates to:
  /// **'I felt that I had nothing to look forward to'**
  String get dass21Item10;

  /// No description provided for @dass21Item11.
  ///
  /// In en, this message translates to:
  /// **'I found myself getting agitated'**
  String get dass21Item11;

  /// No description provided for @dass21Item12.
  ///
  /// In en, this message translates to:
  /// **'I found it difficult to relax'**
  String get dass21Item12;

  /// No description provided for @dass21Item13.
  ///
  /// In en, this message translates to:
  /// **'I felt down-hearted and blue'**
  String get dass21Item13;

  /// No description provided for @dass21Item14.
  ///
  /// In en, this message translates to:
  /// **'I was intolerant of anything that kept me from getting on with what I was doing'**
  String get dass21Item14;

  /// No description provided for @dass21Item15.
  ///
  /// In en, this message translates to:
  /// **'I felt I was close to panic'**
  String get dass21Item15;

  /// No description provided for @dass21Item16.
  ///
  /// In en, this message translates to:
  /// **'I was unable to become enthusiastic about anything'**
  String get dass21Item16;

  /// No description provided for @dass21Item17.
  ///
  /// In en, this message translates to:
  /// **'I felt I wasn\'t worth much as a person'**
  String get dass21Item17;

  /// No description provided for @dass21Item18.
  ///
  /// In en, this message translates to:
  /// **'I felt that I was rather touchy'**
  String get dass21Item18;

  /// No description provided for @dass21Item19.
  ///
  /// In en, this message translates to:
  /// **'I was aware of the action of my heart in the absence of physical exertion (e.g. sense of heart rate increase, heart missing a beat)'**
  String get dass21Item19;

  /// No description provided for @dass21Item20.
  ///
  /// In en, this message translates to:
  /// **'I felt scared without any good reason'**
  String get dass21Item20;

  /// No description provided for @dass21Item21.
  ///
  /// In en, this message translates to:
  /// **'I felt that life was meaningless'**
  String get dass21Item21;

  /// No description provided for @yesNoNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get yesNoNo;

  /// No description provided for @yesNoYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesNoYes;

  /// No description provided for @auditTitle.
  ///
  /// In en, this message translates to:
  /// **'AUDIT'**
  String get auditTitle;

  /// No description provided for @auditPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please answer the following questions about your use of alcoholic beverages during the past year.'**
  String get auditPrompt;

  /// No description provided for @auditFreqNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get auditFreqNever;

  /// No description provided for @auditFreqMonthlyOrLess.
  ///
  /// In en, this message translates to:
  /// **'Monthly or less'**
  String get auditFreqMonthlyOrLess;

  /// No description provided for @auditFreqTwoToFourPerMonth.
  ///
  /// In en, this message translates to:
  /// **'2–4 times a month'**
  String get auditFreqTwoToFourPerMonth;

  /// No description provided for @auditFreqTwoToThreePerWeek.
  ///
  /// In en, this message translates to:
  /// **'2–3 times a week'**
  String get auditFreqTwoToThreePerWeek;

  /// No description provided for @auditFreqFourOrMorePerWeek.
  ///
  /// In en, this message translates to:
  /// **'4 or more times a week'**
  String get auditFreqFourOrMorePerWeek;

  /// No description provided for @auditDrinksOneOrTwo.
  ///
  /// In en, this message translates to:
  /// **'1 or 2'**
  String get auditDrinksOneOrTwo;

  /// No description provided for @auditDrinksThreeOrFour.
  ///
  /// In en, this message translates to:
  /// **'3 or 4'**
  String get auditDrinksThreeOrFour;

  /// No description provided for @auditDrinksFiveOrSix.
  ///
  /// In en, this message translates to:
  /// **'5 or 6'**
  String get auditDrinksFiveOrSix;

  /// No description provided for @auditDrinksSevenToNine.
  ///
  /// In en, this message translates to:
  /// **'7 to 9'**
  String get auditDrinksSevenToNine;

  /// No description provided for @auditDrinksTenOrMore.
  ///
  /// In en, this message translates to:
  /// **'10 or more'**
  String get auditDrinksTenOrMore;

  /// No description provided for @auditConcernNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get auditConcernNo;

  /// No description provided for @auditConcernYesNotLastYear.
  ///
  /// In en, this message translates to:
  /// **'Yes, but not in the last year'**
  String get auditConcernYesNotLastYear;

  /// No description provided for @auditConcernYesLastYear.
  ///
  /// In en, this message translates to:
  /// **'Yes, during the last year'**
  String get auditConcernYesLastYear;

  /// No description provided for @auditItem1.
  ///
  /// In en, this message translates to:
  /// **'How often do you have a drink containing alcohol?'**
  String get auditItem1;

  /// No description provided for @auditItem2.
  ///
  /// In en, this message translates to:
  /// **'How many drinks containing alcohol do you have on a typical day when you are drinking?'**
  String get auditItem2;

  /// No description provided for @auditItem3.
  ///
  /// In en, this message translates to:
  /// **'How often do you have six or more drinks on one occasion?'**
  String get auditItem3;

  /// No description provided for @auditItem4.
  ///
  /// In en, this message translates to:
  /// **'How often during the last year have you found that you were not able to stop drinking once you had started?'**
  String get auditItem4;

  /// No description provided for @auditItem5.
  ///
  /// In en, this message translates to:
  /// **'How often during the last year have you failed to do what was normally expected of you because of drinking?'**
  String get auditItem5;

  /// No description provided for @auditItem6.
  ///
  /// In en, this message translates to:
  /// **'How often during the last year have you needed a first drink in the morning to get yourself going after a heavy drinking session?'**
  String get auditItem6;

  /// No description provided for @auditItem7.
  ///
  /// In en, this message translates to:
  /// **'How often during the last year have you had a feeling of guilt or remorse after drinking?'**
  String get auditItem7;

  /// No description provided for @auditItem8.
  ///
  /// In en, this message translates to:
  /// **'How often during the last year have you been unable to remember what happened the night before because of your drinking?'**
  String get auditItem8;

  /// No description provided for @auditItem9.
  ///
  /// In en, this message translates to:
  /// **'Have you or someone else been injured because of your drinking?'**
  String get auditItem9;

  /// No description provided for @auditItem10.
  ///
  /// In en, this message translates to:
  /// **'Has a relative, friend, doctor, or other health worker been concerned about your drinking or suggested you cut down?'**
  String get auditItem10;

  /// No description provided for @dast10Title.
  ///
  /// In en, this message translates to:
  /// **'DAST-10'**
  String get dast10Title;

  /// No description provided for @dast10Prompt.
  ///
  /// In en, this message translates to:
  /// **'The following questions refer to your use of drugs (not including alcohol or tobacco) during the past 12 months.'**
  String get dast10Prompt;

  /// No description provided for @dast10Item1.
  ///
  /// In en, this message translates to:
  /// **'Have you used drugs other than those required for medical reasons?'**
  String get dast10Item1;

  /// No description provided for @dast10Item2.
  ///
  /// In en, this message translates to:
  /// **'Do you abuse more than one drug at a time?'**
  String get dast10Item2;

  /// No description provided for @dast10Item3.
  ///
  /// In en, this message translates to:
  /// **'Are you always able to stop using drugs when you want to?'**
  String get dast10Item3;

  /// No description provided for @dast10Item4.
  ///
  /// In en, this message translates to:
  /// **'Have you had blackouts or flashbacks as a result of drug use?'**
  String get dast10Item4;

  /// No description provided for @dast10Item5.
  ///
  /// In en, this message translates to:
  /// **'Do you feel bad or guilty about your drug use?'**
  String get dast10Item5;

  /// No description provided for @dast10Item6.
  ///
  /// In en, this message translates to:
  /// **'Does your spouse (or parents) ever complain about your involvement with drugs?'**
  String get dast10Item6;

  /// No description provided for @dast10Item7.
  ///
  /// In en, this message translates to:
  /// **'Have you neglected your family because of your use of drugs?'**
  String get dast10Item7;

  /// No description provided for @dast10Item8.
  ///
  /// In en, this message translates to:
  /// **'Have you engaged in illegal activities in order to obtain drugs?'**
  String get dast10Item8;

  /// No description provided for @dast10Item9.
  ///
  /// In en, this message translates to:
  /// **'Have you ever experienced withdrawal symptoms when you stopped taking drugs?'**
  String get dast10Item9;

  /// No description provided for @dast10Item10.
  ///
  /// In en, this message translates to:
  /// **'Have you had medical problems as a result of your drug use?'**
  String get dast10Item10;

  /// No description provided for @srq20Title.
  ///
  /// In en, this message translates to:
  /// **'SRQ-20'**
  String get srq20Title;

  /// No description provided for @srq20Prompt.
  ///
  /// In en, this message translates to:
  /// **'In the past 30 days, have you experienced the following?'**
  String get srq20Prompt;

  /// No description provided for @srq20Item1.
  ///
  /// In en, this message translates to:
  /// **'Do you often have headaches?'**
  String get srq20Item1;

  /// No description provided for @srq20Item2.
  ///
  /// In en, this message translates to:
  /// **'Is your appetite poor?'**
  String get srq20Item2;

  /// No description provided for @srq20Item3.
  ///
  /// In en, this message translates to:
  /// **'Do you sleep badly?'**
  String get srq20Item3;

  /// No description provided for @srq20Item4.
  ///
  /// In en, this message translates to:
  /// **'Are you easily frightened?'**
  String get srq20Item4;

  /// No description provided for @srq20Item5.
  ///
  /// In en, this message translates to:
  /// **'Do you feel nervous, tense or worried?'**
  String get srq20Item5;

  /// No description provided for @srq20Item6.
  ///
  /// In en, this message translates to:
  /// **'Are your hands shaking?'**
  String get srq20Item6;

  /// No description provided for @srq20Item7.
  ///
  /// In en, this message translates to:
  /// **'Do you have poor digestion?'**
  String get srq20Item7;

  /// No description provided for @srq20Item8.
  ///
  /// In en, this message translates to:
  /// **'Do you have trouble thinking clearly?'**
  String get srq20Item8;

  /// No description provided for @srq20Item9.
  ///
  /// In en, this message translates to:
  /// **'Are you unhappy?'**
  String get srq20Item9;

  /// No description provided for @srq20Item10.
  ///
  /// In en, this message translates to:
  /// **'Do you cry more than usual?'**
  String get srq20Item10;

  /// No description provided for @srq20Item11.
  ///
  /// In en, this message translates to:
  /// **'Do you find it difficult to enjoy your daily activities?'**
  String get srq20Item11;

  /// No description provided for @srq20Item12.
  ///
  /// In en, this message translates to:
  /// **'Do you find it difficult to make decisions?'**
  String get srq20Item12;

  /// No description provided for @srq20Item13.
  ///
  /// In en, this message translates to:
  /// **'Is your daily work suffering? (Include work at home)'**
  String get srq20Item13;

  /// No description provided for @srq20Item14.
  ///
  /// In en, this message translates to:
  /// **'Are you unable to play a useful part in life?'**
  String get srq20Item14;

  /// No description provided for @srq20Item15.
  ///
  /// In en, this message translates to:
  /// **'Have you lost interest in things?'**
  String get srq20Item15;

  /// No description provided for @srq20Item16.
  ///
  /// In en, this message translates to:
  /// **'Do you feel you are a worthless person?'**
  String get srq20Item16;

  /// No description provided for @srq20Item17.
  ///
  /// In en, this message translates to:
  /// **'Does the future look hopeless?'**
  String get srq20Item17;

  /// No description provided for @srq20Item18.
  ///
  /// In en, this message translates to:
  /// **'Do you find it difficult to get on with people?'**
  String get srq20Item18;

  /// No description provided for @srq20Item19.
  ///
  /// In en, this message translates to:
  /// **'Do you feel tired all the time?'**
  String get srq20Item19;

  /// No description provided for @srq20Item20.
  ///
  /// In en, this message translates to:
  /// **'Do you have uncomfortable feelings in your stomach?'**
  String get srq20Item20;

  /// No description provided for @cageAidTitle.
  ///
  /// In en, this message translates to:
  /// **'CAGE-AID'**
  String get cageAidTitle;

  /// No description provided for @cageAidPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please answer the following questions about alcohol and drug use.'**
  String get cageAidPrompt;

  /// No description provided for @cageAidItem1.
  ///
  /// In en, this message translates to:
  /// **'Have you ever felt you ought to cut down on your drinking or drug use?'**
  String get cageAidItem1;

  /// No description provided for @cageAidItem2.
  ///
  /// In en, this message translates to:
  /// **'Have people annoyed you by criticizing your drinking or drug use?'**
  String get cageAidItem2;

  /// No description provided for @cageAidItem3.
  ///
  /// In en, this message translates to:
  /// **'Have you felt bad or guilty about your drinking or drug use?'**
  String get cageAidItem3;

  /// No description provided for @cageAidItem4.
  ///
  /// In en, this message translates to:
  /// **'Have you ever had a drink or used drugs first thing in the morning to steady your nerves or get rid of a hangover?'**
  String get cageAidItem4;

  /// No description provided for @gameStartChallenge.
  ///
  /// In en, this message translates to:
  /// **'Start Challenge'**
  String get gameStartChallenge;

  /// No description provided for @gameTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial {current}'**
  String gameTrial(int current);

  /// No description provided for @gameProgressFraction.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String gameProgressFraction(int current, int total);

  /// No description provided for @gameClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get gameClear;

  /// No description provided for @gameDeleteLast.
  ///
  /// In en, this message translates to:
  /// **'Delete Last'**
  String get gameDeleteLast;

  /// No description provided for @gameEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get gameEdit;

  /// No description provided for @gameSubmitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Submit Answer'**
  String get gameSubmitAnswer;

  /// No description provided for @goNoGoBadge.
  ///
  /// In en, this message translates to:
  /// **'Response Control'**
  String get goNoGoBadge;

  /// No description provided for @goNoGoTitle.
  ///
  /// In en, this message translates to:
  /// **'Go / No-Go'**
  String get goNoGoTitle;

  /// No description provided for @goNoGoInstructions.
  ///
  /// In en, this message translates to:
  /// **'When you see a yellow circle, tap as fast as you can!\n\nWhen you see a black square, do not tap!'**
  String get goNoGoInstructions;

  /// No description provided for @goNoGoTapDemo.
  ///
  /// In en, this message translates to:
  /// **'TAP!'**
  String get goNoGoTapDemo;

  /// No description provided for @goNoGoWaitDemo.
  ///
  /// In en, this message translates to:
  /// **'WAIT!'**
  String get goNoGoWaitDemo;

  /// No description provided for @goNoGoGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus Game'**
  String get goNoGoGameTitle;

  /// No description provided for @goNoGoHint.
  ///
  /// In en, this message translates to:
  /// **'Tap for yellow circle · Do not tap for black square'**
  String get goNoGoHint;

  /// No description provided for @memoryBadge.
  ///
  /// In en, this message translates to:
  /// **'Digit Span'**
  String get memoryBadge;

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Number Memory'**
  String get memoryTitle;

  /// No description provided for @memoryInstructions.
  ///
  /// In en, this message translates to:
  /// **'Watch the numbers appear one by one. Then enter them back in the same order!'**
  String get memoryInstructions;

  /// No description provided for @memorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'The sequence gets longer as you succeed.'**
  String get memorySubtitle;

  /// No description provided for @memoryGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Digit Span Game'**
  String get memoryGameTitle;

  /// No description provided for @memoryWatchDigits.
  ///
  /// In en, this message translates to:
  /// **'{count} digits — watch carefully!'**
  String memoryWatchDigits(int count);

  /// No description provided for @memoryEnterNumbers.
  ///
  /// In en, this message translates to:
  /// **'Enter the numbers ({entered}/{total})'**
  String memoryEnterNumbers(int entered, int total);

  /// No description provided for @memoryPerfectRecall.
  ///
  /// In en, this message translates to:
  /// **'Perfect recall!'**
  String get memoryPerfectRecall;

  /// No description provided for @memoryNotQuiteRight.
  ///
  /// In en, this message translates to:
  /// **'Not quite right'**
  String get memoryNotQuiteRight;

  /// No description provided for @digitSpanBackBadge.
  ///
  /// In en, this message translates to:
  /// **'Digit Span'**
  String get digitSpanBackBadge;

  /// No description provided for @digitSpanBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Digit Span Backward'**
  String get digitSpanBackTitle;

  /// No description provided for @digitSpanBackInstructions.
  ///
  /// In en, this message translates to:
  /// **'Watch the numbers appear one by one. Then enter them in reverse order — last digit first!'**
  String get digitSpanBackInstructions;

  /// No description provided for @digitSpanBackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The sequence gets longer as you succeed.'**
  String get digitSpanBackSubtitle;

  /// No description provided for @digitSpanBackDemoAnswer.
  ///
  /// In en, this message translates to:
  /// **'2, 8, 5'**
  String get digitSpanBackDemoAnswer;

  /// No description provided for @digitSpanBackGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Digit Span Backward'**
  String get digitSpanBackGameTitle;

  /// No description provided for @digitSpanBackWatchDigits.
  ///
  /// In en, this message translates to:
  /// **'{count} digits — watch carefully!'**
  String digitSpanBackWatchDigits(int count);

  /// No description provided for @digitSpanBackEnterNumbers.
  ///
  /// In en, this message translates to:
  /// **'Enter in reverse order ({entered}/{total})'**
  String digitSpanBackEnterNumbers(int entered, int total);

  /// No description provided for @digitSpanBackPerfectRecall.
  ///
  /// In en, this message translates to:
  /// **'Perfect recall!'**
  String get digitSpanBackPerfectRecall;

  /// No description provided for @digitSpanBackNotQuiteRight.
  ///
  /// In en, this message translates to:
  /// **'Not quite right'**
  String get digitSpanBackNotQuiteRight;

  /// No description provided for @attentionBadge.
  ///
  /// In en, this message translates to:
  /// **'Spatial Span'**
  String get attentionBadge;

  /// No description provided for @attentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory Grid'**
  String get attentionTitle;

  /// No description provided for @attentionInstructions.
  ///
  /// In en, this message translates to:
  /// **'Watch the orange squares flash in sequence, then tap them back in the same order!'**
  String get attentionInstructions;

  /// No description provided for @attentionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Test your spatial working memory and attention.'**
  String get attentionSubtitle;

  /// No description provided for @attentionGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Spatial Span Game'**
  String get attentionGameTitle;

  /// No description provided for @attentionWatchSequence.
  ///
  /// In en, this message translates to:
  /// **'Watch carefully! Remember the sequence…'**
  String get attentionWatchSequence;

  /// No description provided for @attentionYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn! Tap squares in order ({entered}/{total})'**
  String attentionYourTurn(int entered, int total);

  /// No description provided for @attentionPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect! Sequence length: {length}'**
  String attentionPerfect(int length);

  /// No description provided for @attentionNotQuite.
  ///
  /// In en, this message translates to:
  /// **'Not quite! Next trial…'**
  String get attentionNotQuite;

  /// No description provided for @countingBadge.
  ///
  /// In en, this message translates to:
  /// **'Focus & Calculation'**
  String get countingBadge;

  /// No description provided for @countingTitle.
  ///
  /// In en, this message translates to:
  /// **'Count Backward'**
  String get countingTitle;

  /// No description provided for @countingInstructions.
  ///
  /// In en, this message translates to:
  /// **'You\'ll start from a number and subtract 7 each time.\n\nTake your time. There is no rush.'**
  String get countingInstructions;

  /// No description provided for @countingSubtractFrom.
  ///
  /// In en, this message translates to:
  /// **'Subtract 7 from'**
  String get countingSubtractFrom;

  /// No description provided for @gameAccuracyPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% accuracy'**
  String gameAccuracyPercent(int percent);

  /// No description provided for @middleFishBadge.
  ///
  /// In en, this message translates to:
  /// **'Attention'**
  String get middleFishBadge;

  /// No description provided for @middleFishTitle.
  ///
  /// In en, this message translates to:
  /// **'Middle Fish'**
  String get middleFishTitle;

  /// No description provided for @middleFishInstructions.
  ///
  /// In en, this message translates to:
  /// **'Keep your eyes on the + at the center of the screen.\n\nRespond quickly to show which way the middle fish is swimming.\n\nTap the left or right side of the screen as soon as the fish appear.'**
  String get middleFishInstructions;

  /// No description provided for @middleFishStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Watch the center'**
  String get middleFishStep1Title;

  /// No description provided for @middleFishStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Keep your eyes on the + at the center of the screen.'**
  String get middleFishStep1Desc;

  /// No description provided for @middleFishStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Find the middle fish'**
  String get middleFishStep2Title;

  /// No description provided for @middleFishStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Blue arrows appear scattered above the +. Only the middle arrow matters — ignore the others.'**
  String get middleFishStep2Desc;

  /// No description provided for @middleFishStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Tap left or right'**
  String get middleFishStep3Title;

  /// No description provided for @middleFishStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the left side of the screen if the middle fish points left. Tap the right side if it points right.'**
  String get middleFishStep3Desc;

  /// No description provided for @middleFishGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Middle Fish'**
  String get middleFishGameTitle;

  /// No description provided for @middleFishHint.
  ///
  /// In en, this message translates to:
  /// **'Tap left or right for the middle fish direction'**
  String get middleFishHint;

  /// No description provided for @middleFishTapLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get middleFishTapLeft;

  /// No description provided for @middleFishTapRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get middleFishTapRight;

  /// No description provided for @middleFishPracticePass.
  ///
  /// In en, this message translates to:
  /// **'Good job! Let\'s start the main task.'**
  String get middleFishPracticePass;

  /// No description provided for @middleFishPracticeRetry.
  ///
  /// In en, this message translates to:
  /// **'Practice again — aim for at least 50% correct.'**
  String get middleFishPracticeRetry;

  /// No description provided for @middleFishTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get middleFishTryAgain;

  /// No description provided for @twoTapBadge.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get twoTapBadge;

  /// No description provided for @twoTapTitle.
  ///
  /// In en, this message translates to:
  /// **'Two Tap'**
  String get twoTapTitle;

  /// No description provided for @twoTapInstructions.
  ///
  /// In en, this message translates to:
  /// **'Close your eyes and tap after every two breaths for about 2 minutes. Breathe as usual.'**
  String get twoTapInstructions;

  /// No description provided for @twoTapTapAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere on the screen'**
  String get twoTapTapAnywhere;

  /// No description provided for @twoTapStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Breathe normally'**
  String get twoTapStep1Title;

  /// No description provided for @twoTapStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Close your eyes and breathe at your normal pace. There is no need to change how you breathe.'**
  String get twoTapStep1Desc;

  /// No description provided for @twoTapStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap every two breaths'**
  String get twoTapStep2Title;

  /// No description provided for @twoTapStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Each time you complete two breaths, tap anywhere on the screen once.'**
  String get twoTapStep2Desc;

  /// No description provided for @twoTapStep3Title.
  ///
  /// In en, this message translates to:
  /// **'One 2-minute round'**
  String get twoTapStep3Title;

  /// No description provided for @twoTapStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Keep tapping after every two breaths until the timer finishes.'**
  String get twoTapStep3Desc;

  /// No description provided for @twoTapGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Two Tap'**
  String get twoTapGameTitle;

  /// No description provided for @twoTapBreak.
  ///
  /// In en, this message translates to:
  /// **'Take a short break'**
  String get twoTapBreak;

  /// No description provided for @twoTapFocusScore.
  ///
  /// In en, this message translates to:
  /// **'{percent}% focus'**
  String twoTapFocusScore(int percent);

  /// No description provided for @twoTapBlockProgress.
  ///
  /// In en, this message translates to:
  /// **'Block {current} of {total}'**
  String twoTapBlockProgress(int current, int total);

  /// No description provided for @twoTapTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap after every two breaths'**
  String get twoTapTapHint;

  /// No description provided for @twoTapTapsRecorded.
  ///
  /// In en, this message translates to:
  /// **'{count} taps recorded'**
  String twoTapTapsRecorded(int count);

  /// No description provided for @twoTapEyesClosed.
  ///
  /// In en, this message translates to:
  /// **'Keep your eyes closed while tapping'**
  String get twoTapEyesClosed;

  /// No description provided for @luckyDoorBadge.
  ///
  /// In en, this message translates to:
  /// **'Decision Making'**
  String get luckyDoorBadge;

  /// No description provided for @luckyDoorTitle.
  ///
  /// In en, this message translates to:
  /// **'Lucky Treasure'**
  String get luckyDoorTitle;

  /// No description provided for @luckyDoorInstructions.
  ///
  /// In en, this message translates to:
  /// **'You will see two treasure chests.\n\nTap left or right to choose a chest.\n\nYou will gain or lose coins at each chest. Choose the lucky treasure.'**
  String get luckyDoorInstructions;

  /// No description provided for @luckyDoorGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Lucky Treasure'**
  String get luckyDoorGameTitle;

  /// No description provided for @luckyDoorPracticeDone.
  ///
  /// In en, this message translates to:
  /// **'Enough practice, let\'s get started!'**
  String get luckyDoorPracticeDone;

  /// No description provided for @luckyDoorTotalCoins.
  ///
  /// In en, this message translates to:
  /// **'You earned {coins} coins!'**
  String luckyDoorTotalCoins(int coins);

  /// No description provided for @luckyDoorMyCoins.
  ///
  /// In en, this message translates to:
  /// **'My coins'**
  String get luckyDoorMyCoins;

  /// No description provided for @luckyDoorStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Two treasure chests'**
  String get luckyDoorStep1Title;

  /// No description provided for @luckyDoorStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'You will see two chests. Tap the left or right side of the screen to choose one.'**
  String get luckyDoorStep1Desc;

  /// No description provided for @luckyDoorStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Gain or lose coins'**
  String get luckyDoorStep2Title;

  /// No description provided for @luckyDoorStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Each chest can add or subtract coins. Try to pick the luckier chest.'**
  String get luckyDoorStep2Desc;

  /// No description provided for @luckyDoorStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Track your coins'**
  String get luckyDoorStep3Title;

  /// No description provided for @luckyDoorStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Your running total is shown after each choice. Earn as many coins as you can.'**
  String get luckyDoorStep3Desc;

  /// No description provided for @luckyDoorBlockStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {block} of {total}'**
  String luckyDoorBlockStartTitle(int block, int total);

  /// No description provided for @luckyDoorBlock2Message.
  ///
  /// In en, this message translates to:
  /// **'A new set of treasure chests is ready. The coin rewards may work differently in this block. Take a moment, then continue when you are ready.'**
  String get luckyDoorBlock2Message;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumber;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Digits only, e.g. 9876543210'**
  String get phoneNumberHint;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number (10–15 digits).'**
  String get invalidPhoneNumber;

  /// No description provided for @exitLabel.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitLabel;

  /// No description provided for @startAssessment.
  ///
  /// In en, this message translates to:
  /// **'Start Assessment'**
  String get startAssessment;

  /// No description provided for @consentWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cognitive Assessment'**
  String get consentWelcomeTitle;

  /// No description provided for @consentWelcomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Your clinician has asked you to complete a short assessment.'**
  String get consentWelcomeIntro;

  /// No description provided for @consentWelcomeDuration.
  ///
  /// In en, this message translates to:
  /// **'It takes about 15–20 minutes.'**
  String get consentWelcomeDuration;

  /// No description provided for @consentWelcomeIncludesTitle.
  ///
  /// In en, this message translates to:
  /// **'This assessment includes:'**
  String get consentWelcomeIncludesTitle;

  /// No description provided for @consentWelcomeIncludesMood.
  ///
  /// In en, this message translates to:
  /// **'Questions about your mood and wellbeing'**
  String get consentWelcomeIncludesMood;

  /// No description provided for @consentWelcomeIncludesTasks.
  ///
  /// In en, this message translates to:
  /// **'Short thinking and memory tasks'**
  String get consentWelcomeIncludesTasks;

  /// No description provided for @consentWelcomeIncludesWritten.
  ///
  /// In en, this message translates to:
  /// **'A few brief written questions'**
  String get consentWelcomeIncludesWritten;

  /// No description provided for @consentWelcomeDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This assessment does not diagnose a condition. It helps your clinician better understand how you are doing today.'**
  String get consentWelcomeDisclaimer;

  /// No description provided for @consentBeforeTitle.
  ///
  /// In en, this message translates to:
  /// **'Before You Begin'**
  String get consentBeforeTitle;

  /// No description provided for @consentBeforeRemember.
  ///
  /// In en, this message translates to:
  /// **'Please remember:'**
  String get consentBeforeRemember;

  /// No description provided for @consentBeforeVoluntary.
  ///
  /// In en, this message translates to:
  /// **'This assessment is voluntary.'**
  String get consentBeforeVoluntary;

  /// No description provided for @consentBeforeSkip.
  ///
  /// In en, this message translates to:
  /// **'You may skip any question.'**
  String get consentBeforeSkip;

  /// No description provided for @consentBeforeStop.
  ///
  /// In en, this message translates to:
  /// **'You may stop at any time.'**
  String get consentBeforeStop;

  /// No description provided for @consentBeforeNoAffectCare.
  ///
  /// In en, this message translates to:
  /// **'Choosing not to continue will not affect your care.'**
  String get consentBeforeNoAffectCare;

  /// No description provided for @consentBeforePersonal.
  ///
  /// In en, this message translates to:
  /// **'Some questions may feel personal. You may skip them if you wish.'**
  String get consentBeforePersonal;

  /// No description provided for @consentBeforeShared.
  ///
  /// In en, this message translates to:
  /// **'Your responses will be shared with your treating clinician as part of your care.'**
  String get consentBeforeShared;

  /// No description provided for @consentBeforeAskStaff.
  ///
  /// In en, this message translates to:
  /// **'If anything is unclear, please ask a member of staff before continuing.'**
  String get consentBeforeAskStaff;

  /// No description provided for @consentResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research Permission (Optional)'**
  String get consentResearchTitle;

  /// No description provided for @consentResearchBody.
  ///
  /// In en, this message translates to:
  /// **'May we use your anonymized assessment results to help improve this assessment through research?'**
  String get consentResearchBody;

  /// No description provided for @consentResearchAnonymized.
  ///
  /// In en, this message translates to:
  /// **'Your name and identifying information will be removed before any research use.'**
  String get consentResearchAnonymized;

  /// No description provided for @consentResearchNoAffect.
  ///
  /// In en, this message translates to:
  /// **'Your decision will not affect your care or treatment.'**
  String get consentResearchNoAffect;

  /// No description provided for @consentResearchYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, I agree'**
  String get consentResearchYes;

  /// No description provided for @consentResearchNo.
  ///
  /// In en, this message translates to:
  /// **'No, thank you'**
  String get consentResearchNo;

  /// No description provided for @consentReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to Begin?'**
  String get consentReadyTitle;

  /// No description provided for @consentReadyConfirm.
  ///
  /// In en, this message translates to:
  /// **'By selecting Start Assessment, you confirm that:'**
  String get consentReadyConfirm;

  /// No description provided for @consentReadyPurpose.
  ///
  /// In en, this message translates to:
  /// **'You understand the purpose of this assessment.'**
  String get consentReadyPurpose;

  /// No description provided for @consentReadyVoluntary.
  ///
  /// In en, this message translates to:
  /// **'You are choosing to complete it voluntarily.'**
  String get consentReadyVoluntary;

  /// No description provided for @consentReadySkipStop.
  ///
  /// In en, this message translates to:
  /// **'You know that you may skip questions or stop at any time.'**
  String get consentReadySkipStop;

  /// No description provided for @consentReadyShared.
  ///
  /// In en, this message translates to:
  /// **'You understand that your responses will be shared with your treating clinician.'**
  String get consentReadyShared;

  /// No description provided for @consentReadyResearchChoice.
  ///
  /// In en, this message translates to:
  /// **'You have made your research choice.'**
  String get consentReadyResearchChoice;

  /// No description provided for @consentRecordedFooter.
  ///
  /// In en, this message translates to:
  /// **'Your consent will be recorded electronically with the date and time.'**
  String get consentRecordedFooter;

  /// No description provided for @consentDeclinedMessage.
  ///
  /// In en, this message translates to:
  /// **'General consent is required to continue. Please speak with your clinician.'**
  String get consentDeclinedMessage;

  /// No description provided for @registrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get registrationTitle;

  /// No description provided for @registrationName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get registrationName;

  /// No description provided for @registrationAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get registrationAge;

  /// No description provided for @registrationGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get registrationGender;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @genderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderPreferNotToSay;

  /// No description provided for @passwordInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Your MindCheck Login'**
  String get passwordInfoTitle;

  /// No description provided for @passwordInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Use your phone number to sign in to MindCheck. On your first login you must choose a new password.'**
  String get passwordInfoBody;

  /// No description provided for @passwordInfoPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number: {phone}'**
  String passwordInfoPhone(String phone);

  /// No description provided for @passwordInfoReminder.
  ///
  /// In en, this message translates to:
  /// **'Sign in with this phone number. MindCheck will ask you to set a new password the first time.'**
  String get passwordInfoReminder;

  /// No description provided for @sessionNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Session note'**
  String get sessionNoteTitle;

  /// No description provided for @sessionNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional note for this session (visible to clinician only)'**
  String get sessionNoteHint;

  /// No description provided for @sessionNoteSaveAndStart.
  ///
  /// In en, this message translates to:
  /// **'Save note & start assessment'**
  String get sessionNoteSaveAndStart;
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
