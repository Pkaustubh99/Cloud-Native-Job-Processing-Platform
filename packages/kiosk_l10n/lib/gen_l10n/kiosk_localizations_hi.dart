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
      'पिछले 2 सप्ताह में, आपको निम्नलिखित बातों से कितनी बार परेशानी हुई?';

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
  String get runningTests => 'परीक्षण चल रहे हैं…';

  @override
  String get next => 'आगे';

  @override
  String get finish => 'समाप्त';

  @override
  String get phq9Item1 => 'काम करने या चीज़ों से आनंद लेने में कम रुचि';

  @override
  String get phq9Item2 => 'उदास, निराश या निराशाजनक महसूस करना';

  @override
  String get phq9Item3 =>
      'नींद आने या नींद बनाए रखने में परेशानी, या बहुत अधिक नींद आना';

  @override
  String get phq9Item4 => 'थका हुआ महसूस करना या ऊर्जा की कमी';

  @override
  String get phq9Item5 => 'भूख कम लगना या अधिक खाना';

  @override
  String get phq9Item6 =>
      'अपने बारे में बुरा महसूस करना — या यह महसूस करना कि आप असफल हैं या आपने अपने या परिवार को निराश किया है';

  @override
  String get phq9Item7 =>
      'चीज़ों पर ध्यान केंद्रित करने में परेशानी, जैसे अख़बार पढ़ना या टेलीविज़न देखना';

  @override
  String get phq9Item8 =>
      'इतनी धीमी गति से चलना या बोलना कि दूसरों ने ध्यान दिया हो — या इसके विपरीत, इतनी बेचैनी कि आप सामान्य से कहीं अधिक हिलते-डुलते रहे हों';

  @override
  String get phq9Item9 =>
      'ऐसे विचार कि आपके लिए मर जाना या किसी तरह से खुद को नुकसान पहुँचाना बेहतर होगा';

  @override
  String get gad7Item1 => 'घबराहट, चिंता या बेचैनी महसूस करना';

  @override
  String get gad7Item2 => 'चिंता को रोकने या नियंत्रित करने में असमर्थता';

  @override
  String get gad7Item3 => 'अलग-अलग बातों के बारे में बहुत अधिक चिंता करना';

  @override
  String get gad7Item4 => 'आराम करने में परेशानी';

  @override
  String get gad7Item5 => 'इतनी बेचैनी कि शांत बैठना मुश्किल हो';

  @override
  String get gad7Item6 => 'आसानी से चिड़चिड़ा या खीझा हुआ महसूस करना';

  @override
  String get gad7Item7 => 'डर महसूस करना जैसे कुछ बुरा हो सकता है';

  @override
  String get pssTitle => 'PSS';

  @override
  String get pssPrompt => 'पिछले महीने में, आपने कितनी बार…';

  @override
  String get pssNever => 'कभी नहीं';

  @override
  String get pssAlmostNever => 'लगभग कभी नहीं';

  @override
  String get pssSometimes => 'कभी-कभी';

  @override
  String get pssFairlyOften => 'काफी बार';

  @override
  String get pssVeryOften => 'बहुत बार';

  @override
  String get pssItem1 => 'किसी अप्रत्याशित घटना से परेशान हुए';

  @override
  String get pssItem2 => 'जीवन की महत्वपूर्ण चीज़ों पर नियंत्रण न रख पाए';

  @override
  String get pssItem3 => 'घबराहट और तनाव महसूस किया';

  @override
  String get pssItem4 =>
      'व्यक्तिगत समस्याओं से निपटने की क्षमता पर विश्वास महसूस किया';

  @override
  String get pssItem5 => 'लगा कि चीज़ें आपके अनुकूल चल रही हैं';

  @override
  String get pssItem6 => 'पाया कि आप सभी ज़िम्मेदारियों से निपट नहीं पाए';

  @override
  String get pssItem7 => 'जीवन की परेशानियों पर नियंत्रण रख पाए';

  @override
  String get pssItem8 => 'महसूस किया कि आप चीज़ों पर काबू पाए हुए हैं';

  @override
  String get pssItem9 => 'अपने नियंत्रण से बाहर की बातों से क्रोधित हुए';

  @override
  String get pssItem10 =>
      'महसूस किया कि कठिनाइयाँ इतनी बढ़ गईं कि उन पर काबू नहीं पा सके';

  @override
  String get rsesTitle => 'RSES';

  @override
  String get rsesPrompt => 'निम्नलिखित कथनों से आप कितना सहमत हैं?';

  @override
  String get rsesStronglyDisagree => 'पूरी तरह असहमत';

  @override
  String get rsesDisagree => 'असहमत';

  @override
  String get rsesAgree => 'सहमत';

  @override
  String get rsesStronglyAgree => 'पूरी तरह सहमत';

  @override
  String get rsesItem1 =>
      'मुझे लगता है कि मैं एक मूल्यवान व्यक्ति हूँ, कम से कम दूसरों के बराबर';

  @override
  String get rsesItem2 => 'मुझे लगता है कि मेरे कई अच्छे गुण हैं';

  @override
  String get rsesItem3 => 'कुल मिलाकर, मुझे लगता है कि मैं असफल हूँ';

  @override
  String get rsesItem4 => 'मैं अधिकांश लोगों की तरह काम कर सकता हूँ';

  @override
  String get rsesItem5 =>
      'मुझे लगता है कि मुझे गर्व करने के लिए ज़्यादा कुछ नहीं है';

  @override
  String get rsesItem6 => 'मैं अपने प्रति सकारात्मक दृष्टिकोण रखता/रखती हूँ';

  @override
  String get rsesItem7 => 'कुल मिलाकर, मैं अपने से संतुष्ट हूँ';

  @override
  String get rsesItem8 => 'काश मैं अपने प्रति और सम्मान महसूस कर पाता/पाती';

  @override
  String get rsesItem9 => 'मुझे कभी-कभी निश्चित रूप से बेकार महसूस होता है';

  @override
  String get rsesItem10 => 'कभी-कभी मुझे लगता है कि मैं बिल्कुल अच्छा नहीं हूँ';

  @override
  String get gameStartChallenge => 'चुनौती शुरू करें';

  @override
  String gameTrial(int current) {
    return 'प्रयास $current';
  }

  @override
  String gameProgressFraction(int current, int total) {
    return '$current / $total';
  }

  @override
  String get gameClear => 'साफ़ करें';

  @override
  String get gameDeleteLast => 'आखिरी हटाएँ';

  @override
  String get gameEdit => 'संपादित करें';

  @override
  String get gameSubmitAnswer => 'उत्तर जमा करें';

  @override
  String get goNoGoBadge => 'प्रतिक्रिया नियंत्रण';

  @override
  String get goNoGoTitle => 'गो / नो-गो';

  @override
  String get goNoGoInstructions =>
      'जब पीला गोला दिखे, जितनी जल्दी हो सके टैप करें!\n\nजब काला वर्ग दिखे, टैप न करें!';

  @override
  String get goNoGoTapDemo => 'टैप करें!';

  @override
  String get goNoGoWaitDemo => 'रुकें!';

  @override
  String get goNoGoGameTitle => 'ध्यान खेल';

  @override
  String get goNoGoHint => 'पीले गोले पर टैप करें · काले वर्ग पर टैप न करें';

  @override
  String get memoryBadge => 'अंक श्रृंखला';

  @override
  String get memoryTitle => 'संख्या स्मृति';

  @override
  String get memoryInstructions =>
      'संख्याएँ एक-एक करके दिखेंगी। फिर उन्हें उसी क्रम में दर्ज करें!';

  @override
  String get memorySubtitle => 'सफल होने पर श्रृंखला लंबी होती जाएगी।';

  @override
  String get memoryGameTitle => 'अंक श्रृंखला खेल';

  @override
  String memoryWatchDigits(int count) {
    return '$count अंक — ध्यान से देखें!';
  }

  @override
  String memoryEnterNumbers(int entered, int total) {
    return 'संख्याएँ दर्ज करें ($entered/$total)';
  }

  @override
  String get memoryPerfectRecall => 'बिल्कुल सही याद!';

  @override
  String get memoryNotQuiteRight => 'पूरी तरह सही नहीं';

  @override
  String get attentionBadge => 'स्थानिक श्रृंखला';

  @override
  String get attentionTitle => 'स्मृति ग्रिड';

  @override
  String get attentionInstructions =>
      'नारंगी वर्ग क्रम से चमकेंगे, फिर उन्हें उसी क्रम में टैप करें!';

  @override
  String get attentionSubtitle => 'अपनी स्थानिक कार्य स्मृति और ध्यान जाँचें।';

  @override
  String get attentionGameTitle => 'स्थानिक श्रृंखला खेल';

  @override
  String get attentionWatchSequence => 'ध्यान से देखें! क्रम याद रखें…';

  @override
  String attentionYourTurn(int entered, int total) {
    return 'आपकी बारी! क्रम में वर्ग टैप करें ($entered/$total)';
  }

  @override
  String attentionPerfect(int length) {
    return 'बिल्कुल सही! श्रृंखला लंबाई: $length';
  }

  @override
  String get attentionNotQuite => 'पूरी तरह नहीं! अगला प्रयास…';

  @override
  String get countingBadge => 'ध्यान और गणना';

  @override
  String get countingTitle => 'पीछे गिनती';

  @override
  String get countingInstructions =>
      'आप एक संख्या से शुरू करेंगे और हर बार 7 घटाएँगे।\n\nअपना समय लें। कोई जल्दी नहीं है।';

  @override
  String get countingSubtractFrom => '7 घटाएँ इससे';
}
