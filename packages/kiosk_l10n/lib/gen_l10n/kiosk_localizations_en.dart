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
  String get runningTests => 'Running tests…';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get phq9Item1 => 'Little interest or pleasure in doing things';

  @override
  String get phq9Item2 => 'Feeling down, depressed, or hopeless';

  @override
  String get phq9Item3 =>
      'Trouble falling or staying asleep, or sleeping too much';

  @override
  String get phq9Item4 => 'Feeling tired or having little energy';

  @override
  String get phq9Item5 => 'Poor appetite or overeating';

  @override
  String get phq9Item6 =>
      'Feeling bad about yourself — or that you are a failure or have let yourself or your family down';

  @override
  String get phq9Item7 =>
      'Trouble concentrating on things, such as reading the newspaper or watching television';

  @override
  String get phq9Item8 =>
      'Moving or speaking so slowly that other people could have noticed — or the opposite, being so fidgety or restless that you have been moving around a lot more than usual';

  @override
  String get phq9Item9 =>
      'Thoughts that you would be better off dead or of hurting yourself in some way';

  @override
  String get gad7Item1 => 'Feeling nervous, anxious, or on edge';

  @override
  String get gad7Item2 => 'Not being able to stop or control worrying';

  @override
  String get gad7Item3 => 'Worrying too much about different things';

  @override
  String get gad7Item4 => 'Trouble relaxing';

  @override
  String get gad7Item5 => 'Being so restless that it is hard to sit still';

  @override
  String get gad7Item6 => 'Becoming easily annoyed or irritable';

  @override
  String get gad7Item7 => 'Feeling afraid, as if something awful might happen';

  @override
  String get pssTitle => 'PSS';

  @override
  String get pssPrompt => 'In the last month, how often have you…';

  @override
  String get pssNever => 'Never';

  @override
  String get pssAlmostNever => 'Almost never';

  @override
  String get pssSometimes => 'Sometimes';

  @override
  String get pssFairlyOften => 'Fairly often';

  @override
  String get pssVeryOften => 'Very often';

  @override
  String get pssItem1 =>
      'Been upset because of something that happened unexpectedly';

  @override
  String get pssItem2 => 'Felt unable to control important things in your life';

  @override
  String get pssItem3 => 'Felt nervous and stressed';

  @override
  String get pssItem4 =>
      'Felt confident about your ability to handle personal problems';

  @override
  String get pssItem5 => 'Felt that things were going your way';

  @override
  String get pssItem6 =>
      'Found that you could not cope with all the things you had to do';

  @override
  String get pssItem7 => 'Been able to control irritations in your life';

  @override
  String get pssItem8 => 'Felt that you were on top of things';

  @override
  String get pssItem9 => 'Been angered by things outside of your control';

  @override
  String get pssItem10 =>
      'Felt difficulties were piling up so high you could not overcome them';

  @override
  String get rsesTitle => 'RSES';

  @override
  String get rsesPrompt => 'How much do you agree with the following?';

  @override
  String get rsesStronglyDisagree => 'Strongly disagree';

  @override
  String get rsesDisagree => 'Disagree';

  @override
  String get rsesAgree => 'Agree';

  @override
  String get rsesStronglyAgree => 'Strongly agree';

  @override
  String get rsesItem1 =>
      'I feel that I am a person of worth, at least on an equal plane with others';

  @override
  String get rsesItem2 => 'I feel that I have a number of good qualities';

  @override
  String get rsesItem3 =>
      'All in all, I am inclined to feel that I am a failure';

  @override
  String get rsesItem4 => 'I am able to do things as well as most other people';

  @override
  String get rsesItem5 => 'I feel I do not have much to be proud of';

  @override
  String get rsesItem6 => 'I take a positive attitude toward myself';

  @override
  String get rsesItem7 => 'On the whole, I am satisfied with myself';

  @override
  String get rsesItem8 => 'I wish I could have more respect for myself';

  @override
  String get rsesItem9 => 'I certainly feel useless at times';

  @override
  String get rsesItem10 => 'At times I think I am no good at all';

  @override
  String get gameStartChallenge => 'Start Challenge';

  @override
  String gameTrial(int current) {
    return 'Trial $current';
  }

  @override
  String gameProgressFraction(int current, int total) {
    return '$current / $total';
  }

  @override
  String get gameClear => 'Clear';

  @override
  String get gameDeleteLast => 'Delete Last';

  @override
  String get gameEdit => 'Edit';

  @override
  String get gameSubmitAnswer => 'Submit Answer';

  @override
  String get goNoGoBadge => 'Response Control';

  @override
  String get goNoGoTitle => 'Go / No-Go';

  @override
  String get goNoGoInstructions =>
      'When you see a yellow circle, tap as fast as you can!\n\nWhen you see a black square, do not tap!';

  @override
  String get goNoGoTapDemo => 'TAP!';

  @override
  String get goNoGoWaitDemo => 'WAIT!';

  @override
  String get goNoGoGameTitle => 'Focus Game';

  @override
  String get goNoGoHint =>
      'Tap for yellow circle · Do not tap for black square';

  @override
  String get memoryBadge => 'Digit Span';

  @override
  String get memoryTitle => 'Number Memory';

  @override
  String get memoryInstructions =>
      'Watch the numbers appear one by one. Then enter them back in the same order!';

  @override
  String get memorySubtitle => 'The sequence gets longer as you succeed.';

  @override
  String get memoryGameTitle => 'Digit Span Game';

  @override
  String memoryWatchDigits(int count) {
    return '$count digits — watch carefully!';
  }

  @override
  String memoryEnterNumbers(int entered, int total) {
    return 'Enter the numbers ($entered/$total)';
  }

  @override
  String get memoryPerfectRecall => 'Perfect recall!';

  @override
  String get memoryNotQuiteRight => 'Not quite right';

  @override
  String get attentionBadge => 'Spatial Span';

  @override
  String get attentionTitle => 'Memory Grid';

  @override
  String get attentionInstructions =>
      'Watch the orange squares flash in sequence, then tap them back in the same order!';

  @override
  String get attentionSubtitle =>
      'Test your spatial working memory and attention.';

  @override
  String get attentionGameTitle => 'Spatial Span Game';

  @override
  String get attentionWatchSequence =>
      'Watch carefully! Remember the sequence…';

  @override
  String attentionYourTurn(int entered, int total) {
    return 'Your turn! Tap squares in order ($entered/$total)';
  }

  @override
  String attentionPerfect(int length) {
    return 'Perfect! Sequence length: $length';
  }

  @override
  String get attentionNotQuite => 'Not quite! Next trial…';

  @override
  String get countingBadge => 'Focus & Calculation';

  @override
  String get countingTitle => 'Count Backward';

  @override
  String get countingInstructions =>
      'You\'ll start from a number and subtract 7 each time.\n\nTake your time. There is no rush.';

  @override
  String get countingSubtractFrom => 'Subtract 7 from';
}
