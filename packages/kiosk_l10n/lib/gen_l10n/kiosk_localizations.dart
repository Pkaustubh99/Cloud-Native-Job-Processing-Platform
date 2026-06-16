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
