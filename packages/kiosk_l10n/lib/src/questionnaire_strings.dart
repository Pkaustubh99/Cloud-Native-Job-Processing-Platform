import '../gen_l10n/kiosk_localizations.dart';

extension QuestionnaireStrings on KioskLocalizations {
  List<String> get phq9Items => [
        phq9Item1,
        phq9Item2,
        phq9Item3,
        phq9Item4,
        phq9Item5,
        phq9Item6,
        phq9Item7,
        phq9Item8,
        phq9Item9,
      ];

  List<String> get gad7Items => [
        gad7Item1,
        gad7Item2,
        gad7Item3,
        gad7Item4,
        gad7Item5,
        gad7Item6,
        gad7Item7,
      ];

  List<String> get pssItems => [
        pssItem1,
        pssItem2,
        pssItem3,
        pssItem4,
        pssItem5,
        pssItem6,
        pssItem7,
        pssItem8,
        pssItem9,
        pssItem10,
      ];

  List<String> get pssOptions => [
        pssNever,
        pssAlmostNever,
        pssSometimes,
        pssFairlyOften,
        pssVeryOften,
      ];

  List<String> get rsesItems => [
        rsesItem1,
        rsesItem2,
        rsesItem3,
        rsesItem4,
        rsesItem5,
        rsesItem6,
        rsesItem7,
        rsesItem8,
        rsesItem9,
        rsesItem10,
      ];

  List<String> get rsesOptions => [
        rsesStronglyDisagree,
        rsesDisagree,
        rsesAgree,
        rsesStronglyAgree,
      ];

  List<String> get likert4Options => [
        likertNotAtAll,
        likertSeveralDays,
        likertMoreThanHalf,
        likertNearlyEveryDay,
      ];
}
