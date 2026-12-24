// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class L10nHi extends L10n {
  L10nHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Qubble';

  @override
  String get commonPlay => 'खेलें';

  @override
  String get commonLater => 'बाद में';

  @override
  String get commonNotNow => 'अभी नहीं';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonBuy => 'खरीदें';

  @override
  String get commonSave => 'सहेजें';

  @override
  String get commonCollect => 'लें';

  @override
  String get nameNewName => 'नया नाम';

  @override
  String get nameFieldLabel => 'नाम';

  @override
  String get piggyFullTitle => 'गुल्लक भर गई!';

  @override
  String get piggyKeepSaving => 'बचत जारी रखें';

  @override
  String piggyProgress(int coins, int capacity) {
    return '$capacity में से $coins जमा हुए।';
  }

  @override
  String get homeContinueRun => 'जारी रखें';

  @override
  String get homeVideo => 'वीडियो';

  @override
  String get commonGotIt => 'ठीक है';

  @override
  String get commonHome => 'होम';

  @override
  String get commonScore => 'स्कोर';

  @override
  String get commonBest => 'सर्वश्रेष्ठ';

  @override
  String commonLevelShort(int level) {
    return 'लेवल $level';
  }

  @override
  String get homeNewRun => 'नया गेम शुरू करें';

  @override
  String get homeBackToExit => 'बाहर निकलने के लिए फिर से वापस दबाएँ';

  @override
  String get homeEnableLeaderboard => 'लीडरबोर्ड में शामिल हों';

  @override
  String get homeBestScore => 'सर्वश्रेष्ठ स्कोर';

  @override
  String get homeDailyChallenge => 'दैनिक चुनौती';

  @override
  String get homeDailyOpenToday => 'आज खेलना बाकी';

  @override
  String homeDailyNextIn(String time) {
    return 'अगली चुनौती $time में';
  }

  @override
  String homeDailyStreakDays(int streak) {
    return 'लगातार $streak दिन';
  }

  @override
  String get homeLeaderboard => 'लीडरबोर्ड';

  @override
  String get homePuzzleMode => 'पहेली मोड';

  @override
  String get homeHowToPlay => 'Qubble कैसे खेलें';

  @override
  String get homeWeekendBonus => 'वीकेंड: दोगुने सिक्के!';

  @override
  String homeNextUnlock(int level, String name) {
    return 'लेवल $level: $name';
  }

  @override
  String homeXpProgress(int xp, int goal) {
    return '$xp / $goal XP';
  }

  @override
  String get nameChangeTitle => 'नाम बदलें';

  @override
  String get nameChangeExplainer =>
      'आपका नाम लीडरबोर्ड पर आपकी पहचान है, इसलिए यह तय रहता है। आप एक बार नाम बदलने का विकल्प खरीद सकते हैं।';

  @override
  String get nameChangeAfterPurchase =>
      'खरीदने के बाद, नाम बदलने के लिए अपने नाम पर फिर से टैप करें।';

  @override
  String get nameJoinedLeaderboard => 'अब आप लीडरबोर्ड पर हैं।';

  @override
  String nameProblemTooShort(int min) {
    return 'कम से कम $min अक्षर।';
  }

  @override
  String nameProblemTooLong(int max) {
    return 'ज़्यादा से ज़्यादा $max अक्षर।';
  }

  @override
  String get nameProblemInvalidCharacters =>
      'केवल लैटिन अक्षर (जैसे A–Z, é), अंक, स्पेस, _ और - की अनुमति है।';

  @override
  String get nameProblemOffensive => 'कृपया कोई दूसरा नाम चुनें।';

  @override
  String get piggyTitle => 'गुल्लक';

  @override
  String get piggyFillingHint =>
      'पंक्तियाँ साफ़ करने पर आपकी गुल्लक भरती जाती है।';

  @override
  String get piggyOpenNow => 'अभी खोलें';

  @override
  String get piggyVideoHint =>
      'Open it with a bonus video whenever you like and collect what\'s inside.';

  @override
  String piggyFullVideo(int coins) {
    return 'Watch a bonus video and collect $coins coins.';
  }

  @override
  String get gameNewPiecesVideo => 'नए टुकड़े (वीडियो)';

  @override
  String get gameTapBoardCell => 'बोर्ड पर कोई खाना टैप करें';

  @override
  String get gameDailyChallengeLabel => 'दैनिक चुनौती';

  @override
  String get gameOver => 'गेम ओवर';

  @override
  String gameBombNeedsCoins(String missing) {
    return 'बम के लिए और सिक्के चाहिए: $missing';
  }

  @override
  String get gameBombNotHere => 'बम अभी यहाँ काम नहीं करेगा।';

  @override
  String gameNeedsCoins(String missing) {
    return 'और सिक्के चाहिए: $missing';
  }

  @override
  String get gameNotRightNow => 'अभी संभव नहीं।';

  @override
  String get gameRunSaved =>
      'गेम सहेज लिया गया — मेन्यू में \"जारी रखें\" दबाएँ।';

  @override
  String get gameOverNoFit => 'आपका कोई भी टुकड़ा अब बोर्ड पर फ़िट नहीं होता।';

  @override
  String get gameOverNoFitNoRotations =>
      'कोई टुकड़ा फ़िट नहीं होता — और घुमाने के मौके भी खत्म हो गए।';

  @override
  String get gameStarterOfferUnavailable => 'अभी उपलब्ध नहीं';

  @override
  String gameStarterOfferPrice(String price) {
    return '$price — अभी लें';
  }

  @override
  String gameComboMultiplier(int combo) {
    return 'कॉम्बो x$combo';
  }

  @override
  String gameAchievementUnlocked(String title) {
    return 'उपलब्धि: $title';
  }

  @override
  String get gameBestSubmitted => 'नया रिकॉर्ड — भेज दिया गया';

  @override
  String get gameReviveFor => 'खेलते रहें · ';

  @override
  String gameRewardUnlocked(String name) {
    return 'अनलॉक हुआ: $name';
  }

  @override
  String get gameStarterOfferTitle => 'स्टार्टर पैक';

  @override
  String gameOverPoints(int score) {
    return '$score अंक';
  }

  @override
  String get gameNewRecord => 'नया रिकॉर्ड!';

  @override
  String gameStreakDays(int streak) {
    return 'लगातार $streak दिन';
  }

  @override
  String get gameDoubleCoins => 'सिक्के दोगुने करें';

  @override
  String get gameDoubleDaily => 'दैनिक इनाम दोगुना करें';

  @override
  String get gamePlayAgain => 'फिर से खेलें';

  @override
  String gameLevelReached(int level) {
    return 'लेवल $level मिल गया!';
  }

  @override
  String gameLevelsGained(int count, int level) {
    return '$count लेवल ऊपर — अब लेवल $level!';
  }

  @override
  String get gameStarterOfferReward => '1200 सिक्के + लकड़ी थीम';

  @override
  String gameStarterOfferTimeLeft(int hours) {
    return 'सिर्फ़ $hours घंटे बाकी — केवल एक बार!';
  }

  @override
  String get boosterUndo => 'वापस लें';

  @override
  String get boosterSwap => 'बदलें';

  @override
  String get boosterBomb => 'बम';

  @override
  String get boosterNoRotationsLeft =>
      'घुमाने के मौके खत्म — रिचार्ज के लिए पंक्तियाँ साफ़ करें!';

  @override
  String get onboardingDragPiece => 'एक ब्लॉक को बोर्ड पर खींचें';

  @override
  String get onboardingFillLine => 'पूरी पंक्ति या कॉलम भरें';

  @override
  String get onboardingLinesClear => 'भरी हुई लाइनें गायब हो जाती हैं — अंक!';

  @override
  String get coachHintCombo =>
      'कॉम्बो! इसे बनाए रखने के लिए 3 चालों में फिर से साफ़ करें';

  @override
  String get coachHintFever => 'फ़ीवर! चमक रहने तक अंक दोगुने';

  @override
  String get coachHintTurnHow =>
      'टुकड़ा घुमाने के लिए उस पर टैप करें — या उसे पकड़कर दूसरी उंगली से टैप करें';

  @override
  String get coachHintRotation =>
      'हर घुमाया गया टुकड़ा एक मौका लेता है — फिर वह आज़ादी से घूमता है';

  @override
  String get coachHintBooster => 'टिप: नीचे बूस्टर इस्तेमाल कर सकते हैं';

  @override
  String get coachHintStrategy =>
      'टिप: सारी लाइनें एक साथ नहीं — बड़े टुकड़ों के लिए जगह छोड़ें';

  @override
  String get dailyStreakLabel => 'लगातार दिन';

  @override
  String get dailyBestLabel => 'दैनिक सर्वश्रेष्ठ';

  @override
  String dailyHistoryNote(int days) {
    return 'पिछले $days दिनों का रिकॉर्ड रखा जाता है।';
  }

  @override
  String dailyDayPlayed(int day) {
    return '$day तारीख: खेला';
  }

  @override
  String dailyDayMissed(int day) {
    return '$day तारीख: नहीं खेला';
  }

  @override
  String get homeDailyCalendar => 'कैलेंडर';

  @override
  String get dailyShareButton => 'नतीजा शेयर करें';

  @override
  String dailyShareHeadline(String date) {
    return 'Qubble दैनिक चुनौती $date';
  }

  @override
  String dailyShareStats(String score, int combo) {
    return '$score अंक · सर्वश्रेष्ठ कॉम्बो x$combo';
  }

  @override
  String dailySharePlay(String url) {
    return 'खेलें: $url';
  }

  @override
  String gameComboMovesLeft(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: 'कॉम्बो: $moves चालें बाकी',
      one: 'कॉम्बो: $moves चाल बाकी',
    );
    return '$_temp0';
  }

  @override
  String get dailyShareCopied => 'नतीजा क्लिपबोर्ड पर कॉपी हो गया';

  @override
  String get adNotAvailable =>
      'अभी कोई वीडियो उपलब्ध नहीं — थोड़ी देर में फिर कोशिश करें';

  @override
  String get howToPlaySpeedTitle => 'स्पीड बोनस';

  @override
  String get howToPlaySpeedBody =>
      'जल्दी रखने पर हर क्लियर में 30 % तक अतिरिक्त अंक मिलते हैं। बोनस 1.5 से 4 सेकंड के बीच घटता है और उसकी एक सीमा है, इसलिए तेज़ी फ़ायदेमंद है पर खेल तय नहीं करती — सोच-समझकर खेला गया धीमा गेम भी जल्दबाज़ी वाले गेम को हरा सकता है।';

  @override
  String gameSpeedBonus(int percent) {
    return '+$percent%';
  }

  @override
  String gameSpeedBonusSemantics(int percent) {
    return 'स्पीड बोनस $percent प्रतिशत';
  }

  @override
  String get iapDiamondsSmall => '100 हीरे';

  @override
  String get iapDiamondsMedium => '350 हीरे';

  @override
  String get iapDiamondsLarge => '1,000 हीरे';

  @override
  String get howToPlayTitle => 'Qubble कैसे खेलें';

  @override
  String get howToPlayIntroHeadline => 'शुरू करना आसान।\nआगे की सोच का इनाम।';

  @override
  String get howToPlayIntroBody =>
      'बोर्ड को खाली रखें और अपना सर्वश्रेष्ठ स्कोर तोड़ें।';

  @override
  String get howToPlayIntroSemantics =>
      'खेल का लक्ष्य। बोर्ड को खाली रखें और अपना सर्वश्रेष्ठ स्कोर तोड़ें।';

  @override
  String get howToPlayDragTitle => 'खींचें और रखें';

  @override
  String get howToPlayDragBody =>
      'तीन टुकड़ों में से एक को खाली खानों पर खींचें। तीनों इस्तेमाल होते ही आपको अपने-आप तीन नए टुकड़े मिलते हैं।';

  @override
  String get howToPlayClearTitle => 'लाइनें साफ़ करें';

  @override
  String get howToPlayClearBody =>
      'पूरी पंक्ति या कॉलम भरें। भरी हुई लाइनें गायब होकर अगली चाल के लिए जगह बनाती हैं।';

  @override
  String get howToPlayTurnTitle => 'टुकड़े घुमाएँ';

  @override
  String get howToPlayTurnBody =>
      'ट्रे में किसी टुकड़े को घुमाने के लिए उस पर टैप करें। टुकड़ा पकड़े रहते हुए दूसरी उंगली से स्क्रीन पर टैप करें, तो वह हाथ में ही घूम जाएगा। एक टुकड़ा घुमाने में एक मौका लगता है; फिर रखने तक आप उसे जितनी बार चाहें घुमा सकते हैं। पंक्तियाँ साफ़ करने वाली हर चाल एक मौका लौटाती है, तीन तक। पहले दो लेवल में घुमाना मुफ़्त है, दैनिक चुनौती को छोड़कर।';

  @override
  String get howToPlayComboTitle => 'कॉम्बो जोड़ें';

  @override
  String get howToPlayComboBody =>
      'तीन चालों के अंदर एक और लाइन साफ़ करें। हर अगला कॉम्बो आपका स्कोर मल्टीप्लायर बढ़ाता है। कॉम्बो सेकंड नहीं, चालें गिनता है, इसलिए सोचते समय यह खत्म नहीं होता।';

  @override
  String get howToPlayFeverTitle => 'फ़ीवर जगाएँ';

  @override
  String get howToPlayFeverBody =>
      'क्लियर करने से फ़ीवर मीटर भरता है। भर जाने पर अगला क्लियर दोगुना गिना जाता है — बड़े क्लियर की पहले से योजना बनाएँ।';

  @override
  String get howToPlayBoosterTitle => 'बूस्टर समझदारी से इस्तेमाल करें';

  @override
  String get howToPlayBoosterBody =>
      'बूस्टर मुश्किल गेम बचाते हैं। ट्रे में किसी टुकड़े पर टैप करके आप उसे घुमा भी सकते हैं।';

  @override
  String get howToPlayDailyTitle => 'दैनिक चुनौती और लगातार दिन';

  @override
  String get howToPlayDailyBody =>
      'दैनिक चुनौती में सबको एक जैसे टुकड़े मिलते हैं। अपने लगातार दिन और बोनस बढ़ाने के लिए हर दिन खेलें।';

  @override
  String get howToPlayPiggyTitle => 'गुल्लक भरें';

  @override
  String get howToPlayPiggyVideoBody =>
      'Every cleared line fills your piggy bank. Open it with a bonus video to collect the coins.';

  @override
  String get leaderboardTitle => 'लीडरबोर्ड';

  @override
  String get leaderboardUnreachable =>
      'लीडरबोर्ड उपलब्ध नहीं।\nइंटरनेट कनेक्शन के साथ फिर कोशिश करें।';

  @override
  String get leaderboardEmpty => 'अभी कोई एंट्री नहीं।\nपहले बनें!';

  @override
  String leaderboardSubmitting(int score) {
    return 'आपका सर्वश्रेष्ठ स्कोर ($score) भेजा जा रहा है …';
  }

  @override
  String get leaderboardAutoSubmit =>
      'आपका सर्वश्रेष्ठ स्कोर अपने-आप भेजा जाता है।';

  @override
  String get puzzleModeTitle => 'पहेली मोड';

  @override
  String puzzleLevelTitle(int level) {
    return 'पहेली $level';
  }

  @override
  String puzzleMoveCounter(int moves, int target) {
    return 'चालें: $moves   •   लक्ष्य: 3 सितारों के लिए $target';
  }

  @override
  String get puzzleSolved => 'हल हो गई!';

  @override
  String get puzzleLeaveTitle => 'पहेली छोड़ें?';

  @override
  String get puzzleLeaveBody => 'इस पहेली में आपकी प्रगति खो जाएगी।';

  @override
  String get puzzleKeepPlaying => 'खेलते रहें';

  @override
  String get puzzleLeave => 'छोड़ें';

  @override
  String get puzzleStuckTitle => 'रास्ता बंद';

  @override
  String get puzzleRestart => 'फिर से शुरू करें';

  @override
  String get commonActive => 'चालू';

  @override
  String get commonRestore => 'वापस लाएँ';

  @override
  String get skinsExchangeGold => 'सोना बदलें';

  @override
  String statsAchievementsRatio(int unlocked, int total) {
    return '$unlocked / $total';
  }

  @override
  String get trayRotatePiece => 'टुकड़ा घुमाएँ';

  @override
  String get puzzleNextLevel => 'अगला लेवल';

  @override
  String get puzzleBackToOverview => 'सूची पर वापस';

  @override
  String get puzzleUnsolvable =>
      'यहाँ से अब बोर्ड पूरा खाली नहीं किया जा सकता।';

  @override
  String get puzzleExtraMoveVideo => 'एक और चाल (वीडियो)';

  @override
  String get puzzleHintVideo => 'संकेत (वीडियो)';

  @override
  String get puzzleNoHint =>
      'यहाँ से कोई संकेत संभव नहीं है। पहेली फिर से शुरू करें।';

  @override
  String puzzleSolvedCount(int solved) {
    return '$solved हल';
  }

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get storageFailureTitle =>
      'Qubble आपका सहेजा गया गेम लोड नहीं कर पा रहा';

  @override
  String get storageFailureBody =>
      'कृपया ऐप दोबारा शुरू करें। अगर गड़बड़ी बनी रहे, तो केवल दोबारा इंस्टॉल करना ही मदद करेगा। आप इसकी रिपोर्ट सेटिंग्स › फ़ीडबैक भेजें से कर सकते हैं।';

  @override
  String get iapUnavailable => 'यह ऑफ़र अभी उपलब्ध नहीं है।';

  @override
  String get iapFailed => 'खरीदारी पूरी नहीं हुई। कोई शुल्क नहीं लिया गया।';

  @override
  String get settingsResetProgress => 'प्रगति रीसेट करें';

  @override
  String get settingsResetProgressSubtitle =>
      'स्कोर, सिक्के, लेवल और प्रगति शुरुआत पर लौट आते हैं। खरीदारी, नाम और कॉस्मेटिक्स बने रहते हैं।';

  @override
  String get settingsResetConfirmTitle => 'प्रगति रीसेट करें?';

  @override
  String get settingsResetConfirmBody =>
      'सर्वश्रेष्ठ स्कोर, सिक्के, लेवल, लगातार दिन और सारी प्रगति मिट जाएगी। इसे वापस नहीं लाया जा सकता।\n\nआपकी खरीदारी, आपका नाम और अनलॉक की गई थीम व स्किन बनी रहेंगी।';

  @override
  String get settingsResetConfirmAction => 'रीसेट करें';

  @override
  String get settingsResetDone => 'प्रगति रीसेट हो गई।';

  @override
  String get settingsSectionGame => 'गेम';

  @override
  String get settingsSectionSoundHaptics => 'आवाज़ और वाइब्रेशन';

  @override
  String get settingsSectionReminders => 'रिमाइंडर';

  @override
  String get settingsSectionPurchases => 'खरीदारी';

  @override
  String get settingsSectionHelpOut => 'सहयोग करें';

  @override
  String get settingsSectionLegal => 'कानूनी जानकारी';

  @override
  String get settingsSectionLanguage => 'भाषा';

  @override
  String get settingsGuide => 'कैसे खेलें';

  @override
  String get settingsGuideSubtitle => 'नियम, कॉम्बो, फ़ीवर और बूस्टर';

  @override
  String get settingsSound => 'आवाज़';

  @override
  String get settingsMusic => 'संगीत';

  @override
  String get settingsHaptics => 'वाइब्रेशन';

  @override
  String get settingsHapticsOff => 'बंद';

  @override
  String get settingsHapticsLight => 'हल्का';

  @override
  String get settingsHapticsStrong => 'तेज़';

  @override
  String get settingsSectionAccessibility => 'आराम';

  @override
  String get settingsReducedEffects => 'कम इफ़ेक्ट';

  @override
  String get settingsReducedEffectsHint =>
      'कम कण, स्क्रीन का हिलना नहीं, चमक नहीं';

  @override
  String get settingsNotifications => 'सूचनाएँ';

  @override
  String get settingsNotificationsSubtitle =>
      'दैनिक रिमाइंडर और लगातार दिनों की सुरक्षा';

  @override
  String get settingsNotificationsSystemHint =>
      'इसे अपनी सिस्टम सेटिंग्स में अनुमति दें।';

  @override
  String get settingsLanguageSystem => 'सिस्टम की भाषा';

  @override
  String get settingsSupporterThanks => 'सपोर्टर — धन्यवाद!';

  @override
  String get settingsSupporterPack => 'सपोर्टर पैक';

  @override
  String get settingsSupporterPackSubtitle => 'खास थीम और स्किन + 1,500 सिक्के';

  @override
  String get settingsRestorePurchases => 'खरीदारी वापस लाएँ';

  @override
  String get settingsRestoring => 'खरीदारी वापस लाई जा रही है…';

  @override
  String get settingsRateApp => 'ऐप को रेट करें';

  @override
  String get settingsRateAppSubtitle => 'स्टोर में रेटिंग दें';

  @override
  String get settingsStoreUnavailable => 'इस डिवाइस पर स्टोर उपलब्ध नहीं है।';

  @override
  String get settingsFeedback => 'फ़ीडबैक भेजें';

  @override
  String get settingsFeedbackSubtitle => 'सुझाव और बग बताएँ (GitHub से)';

  @override
  String get settingsAdPrivacy => 'विज्ञापन गोपनीयता सेटिंग्स';

  @override
  String get settingsAdPrivacySubtitle => 'अपनी विज्ञापन सहमति देखें या बदलें';

  @override
  String get settingsAdPrivacyUnavailable =>
      'इस डिवाइस पर विज्ञापन विकल्पों की ज़रूरत नहीं है।';

  @override
  String get settingsPrivacy => 'गोपनीयता नीति';

  @override
  String get settingsImprint => 'प्रकाशक जानकारी';

  @override
  String get settingsPageOpenFailed => 'पेज नहीं खुल सका।';

  @override
  String get settingsFooter => 'Qubble • ऑफ़लाइन ब्लॉक पहेली';

  @override
  String get settingsAdminSection => 'एडमिन (टेस्ट)';

  @override
  String get settingsAdminEnabled => 'एडमिन मोड चालू';

  @override
  String settingsAdminTapsLeft(int count) {
    return 'एडमिन मोड के लिए $count बार और टैप करें';
  }

  @override
  String settingsAdminCoins(int coins) {
    String _temp0 = intl.Intl.pluralLogic(
      coins,
      locale: localeName,
      other: '$coins सिक्के',
      one: '$coins सिक्का',
    );
    return '$_temp0';
  }

  @override
  String get settingsAdminCoinsSubtitle =>
      'केवल टेस्ट के लिए — रिलीज़ स्क्रीनशॉट में कभी न दिखाएँ';

  @override
  String settingsAdminAddCoins(int amount) {
    return '+$amount सिक्के';
  }

  @override
  String get settingsAdminResetCoins => 'सिक्के 0 करें';

  @override
  String get feedbackTitle => 'फ़ीडबैक';

  @override
  String get feedbackIntroShort =>
      'आपको क्या पसंद है, क्या खटकता है, क्या कमी है? छोटी बातें भी मदद करती हैं — जितना सटीक, उतना बेहतर।';

  @override
  String feedbackAttachmentNote(String build) {
    return 'सिर्फ़ $build और आपके डिवाइस का प्रकार जोड़ा जाता है — ताकि पता चले कि बात किस बिल्ड की है।';
  }

  @override
  String get feedbackSendByMail => 'ईमेल से भेजें';

  @override
  String get feedbackPreferGithub => 'GitHub issue से भेजें';

  @override
  String get feedbackThanksMail => 'धन्यवाद! बस संदेश भेज दें।';

  @override
  String get feedbackNoMailApp =>
      'कोई मेल ऐप नहीं मिला। नीचे GitHub वाला तरीका आज़माएँ।';

  @override
  String get feedbackEmptyHint => 'कृपया पहले कुछ लिखें।';

  @override
  String get leaderboardRefresh => 'रीफ़्रेश करें';

  @override
  String get leaderboardRetry => 'फिर कोशिश करें';

  @override
  String get feedbackHint => 'आपका फ़ीडबैक…';

  @override
  String get feedbackSubmit => 'फ़ीडबैक भेजें';

  @override
  String get feedbackOpenFailed =>
      'GitHub नहीं खुल सका। बाद में फिर कोशिश करें।';

  @override
  String get feedbackGithubNote =>
      'GitHub खुलेगा — वहाँ \"Submit new issue\" पर टैप करें। (एक बार GitHub लॉगिन ज़रूरी है।) यह issue सार्वजनिक होगा।';

  @override
  String get shopTitle => 'दुकान';

  @override
  String get shopWebDemoNote =>
      'खरीदारी सिर्फ़ Play Store वाले ऐप में उपलब्ध है। यह वेब वर्ज़न मुफ़्त डेमो है — फिर भी आप यहाँ पूरा गेम खेल सकते हैं।';

  @override
  String get shopSupporterExplainer =>
      'Qubble में कोई ज़बरदस्ती वाला विज्ञापन नहीं है — आपको कभी कुछ खरीदना ज़रूरी नहीं। सपोर्टर पैक (ऑरोरा थीम, क्रिस्टल स्किन, 1,500 सिक्के, सपोर्टर बैज) गेम का साथ देने के लिए धन्यवाद है। स्टोर अकाउंट से सिर्फ़ सपोर्टर पैक और नियॉन थीम वापस लाई जा सकती है; बाकी जो कुछ आप खरीदते हैं, वह आपकी प्रगति के साथ इसी डिवाइस पर सेव रहता है।';

  @override
  String get shopSupporterContents =>
      'ऑरोरा थीम + क्रिस्टल स्किन + 1,500 सिक्के';

  @override
  String get themesTitle => 'थीम';

  @override
  String get themesSupporterOnly => 'सिर्फ़ सपोर्टर पैक में (दुकान देखें)';

  @override
  String get skinsTitle => 'ब्लॉक स्किन';

  @override
  String get skinsNotEnoughCoins => 'सिक्के कम हैं';

  @override
  String get skinsNotEnoughGold => 'सोना कम है।';

  @override
  String skinsExchangeHint(int gold) {
    return '$gold सोना = 1 हीरा। हीरों से सबसे शानदार स्किन खुलती हैं — आराम से इकट्ठा करें।';
  }

  @override
  String get statsTitle => 'आँकड़े';

  @override
  String get statsAverageScore => 'औसत स्कोर';

  @override
  String get statsBestCombo => 'सर्वश्रेष्ठ कॉम्बो';

  @override
  String get statsGames => 'गेम';

  @override
  String get statsLinesCleared => 'साफ़ की गई पंक्तियाँ';

  @override
  String get statsPiecesPlaced => 'रखे गए टुकड़े';

  @override
  String get statsCoins => 'सिक्के';

  @override
  String questCombo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'x$countString कॉम्बो बनाएँ';
  }

  @override
  String questScore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'एक गेम में $countString अंक पार करें';
  }

  @override
  String get achievementsTitle => 'उपलब्धियाँ';

  @override
  String get achievementFirstGameTitle => 'पहला गेम';

  @override
  String get achievementFirstGameBody => 'अपना पहला गेम खेलें';

  @override
  String get achievementGames25Title => 'नियमित खिलाड़ी';

  @override
  String get achievementGames25Body => '25 गेम खेलें';

  @override
  String get achievementGames100Title => 'दीवाना';

  @override
  String get achievementGames100Body => '100 गेम खेलें';

  @override
  String get achievementScore1kTitle => 'पर्वतारोही';

  @override
  String get achievementScore1kBody => '1,000 अंक पाएँ';

  @override
  String get achievementScore5kTitle => 'प्रो';

  @override
  String get achievementScore5kBody => '5,000 अंक पाएँ';

  @override
  String get achievementScore10kTitle => 'उस्ताद';

  @override
  String get achievementScore10kBody => '10,000 अंक पाएँ';

  @override
  String get achievementScore25kTitle => 'दिग्गज';

  @override
  String get achievementScore25kBody => '25,000 अंक पाएँ';

  @override
  String get achievementLines100Title => 'साफ़-सुथरा';

  @override
  String get achievementLines100Body => 'कुल 100 पंक्तियाँ साफ़ करें';

  @override
  String get achievementLines1000Title => 'महासफ़ाई';

  @override
  String get achievementLines1000Body => 'कुल 1,000 पंक्तियाँ साफ़ करें';

  @override
  String get achievementCombo5Title => 'कॉम्बो की शुरुआत';

  @override
  String get achievementCombo5Body => 'x5 कॉम्बो बनाएँ';

  @override
  String get achievementCombo10Title => 'कॉम्बो किंग';

  @override
  String get achievementCombo10Body => 'x10 कॉम्बो बनाएँ';

  @override
  String get achievementLevel10Title => 'अनुभवी';

  @override
  String get achievementLevel10Body => 'लेवल 10 तक पहुँचें';

  @override
  String get achievementLevel20Title => 'पुराना खिलाड़ी';

  @override
  String get achievementLevel20Body => 'लेवल 20 तक पहुँचें';

  @override
  String get achievementStreak7Title => 'पूरा हफ़्ता';

  @override
  String get achievementStreak7Body => 'दैनिक चुनौती लगातार 7 दिन';

  @override
  String get achievementStreak30Title => 'पूरा महीना';

  @override
  String get achievementStreak30Body => 'दैनिक चुनौती लगातार 30 दिन';

  @override
  String get achievementPuzzles10Title => 'पहेली मास्टर';

  @override
  String get achievementPuzzles10Body => '10 पहेलियाँ हल करें';

  @override
  String get achievementPieces5000Title => 'निर्माता';

  @override
  String get achievementPieces5000Body => '5,000 टुकड़े रखें';

  @override
  String streakRepairTitle(int streak) {
    return 'लगातार $streak दिनों का सिलसिला खतरे में!';
  }

  @override
  String get streakRepairBody => 'आपने कल नहीं खेला — अपना सिलसिला बचाएँ:';

  @override
  String get streakRepairFailed => 'ठीक नहीं किया जा सकता।';

  @override
  String comebackGift(int coins) {
    String _temp0 = intl.Intl.pluralLogic(
      coins,
      locale: localeName,
      other: '$coins सिक्के',
      one: '$coins सिक्का',
    );
    return 'वापसी पर स्वागत है! +$_temp0';
  }

  @override
  String get notificationsOptInTitle => 'रिमाइंडर?';

  @override
  String get notificationsOptInBody =>
      'क्या हम आपको आपकी दैनिक पहेली याद दिलाएँ और आपका सिलसिला बचाएँ? आप इसे कभी भी सेटिंग्स में बदल सकते हैं।';

  @override
  String get notificationsOptInAccept => 'हाँ, ज़रूर';

  @override
  String get notificationChannelDescription =>
      'दैनिक रिमाइंडर, सिलसिले की चेतावनी, वापसी का न्योता';

  @override
  String get notificationDailyTitle => 'आपकी दैनिक पहेली इंतज़ार कर रही है 🧩';

  @override
  String get notificationDailyBody => 'आज की चुनौती खेलें!';

  @override
  String notificationStreakTitle(int streak) {
    return '🔥 आपका $streak दिनों का सिलसिला खतरे में है!';
  }

  @override
  String get notificationStreakBody => 'इसे बचाने के लिए आज खेलें।';

  @override
  String get notificationComebackTitle => 'आपकी पहेली आपको याद कर रही है 🧩';

  @override
  String get notificationComebackBody => 'वापस आएँ और अपना तोहफ़ा लें!';

  @override
  String get iapSupporterPack => 'सपोर्टर पैक';

  @override
  String get iapCoinsSmall => '500 सिक्के';

  @override
  String get iapCoinsMedium => '2,000 सिक्के';

  @override
  String get iapCoinsLarge => '6,000 सिक्के';

  @override
  String get iapStarterPack => 'स्टार्टर पैक';

  @override
  String get iapRename => 'नाम बदलना';

  @override
  String get iapNeonTheme => 'नियॉन थीम';

  @override
  String get settingsLeaderboardDelete => 'लीडरबोर्ड एंट्री हटाएँ';

  @override
  String get settingsLeaderboardDeleteSubtitle =>
      'सार्वजनिक सूची से आपका नाम और स्कोर हटाता है';

  @override
  String get settingsLeaderboardDeleteConfirmTitle => 'अपनी एंट्री हटाएँ?';

  @override
  String get settingsLeaderboardDeleteConfirmBody =>
      'आपका नाम और स्कोर लीडरबोर्ड से हटा दिया जाएगा। आपकी गेम प्रगति पर कोई असर नहीं पड़ेगा। आप कभी भी फिर से लीडरबोर्ड में शामिल हो सकते हैं।';

  @override
  String get settingsLeaderboardDeleteDone =>
      'आपकी लीडरबोर्ड एंट्री हटा दी गई।';

  @override
  String get settingsLeaderboardDeleteFailed =>
      'एंट्री हटाई नहीं जा सकी। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get leaderboardReport => 'इस नाम की रिपोर्ट करें';

  @override
  String get leaderboardBlock => 'छिपाएँ';

  @override
  String leaderboardBlocked(String name) {
    return '$name आपके लिए छिपा दिया गया';
  }

  @override
  String get leaderboardUndo => 'पूर्ववत करें';

  @override
  String leaderboardBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपने $count एंट्री छिपाई हैं',
      one: 'आपने $count एंट्री छिपाई है',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardUnblockAll => 'फिर से दिखाएँ';

  @override
  String get leaderboardReportUnavailable => 'अभी रिपोर्ट नहीं की जा सकती।';

  @override
  String get leaderboardReportSent => 'धन्यवाद — आपकी रिपोर्ट भेज दी गई है।';

  @override
  String get leaderboardRules =>
      'नाम सार्वजनिक होते हैं। कोई अपमान नहीं, कोई गाली नहीं, और ऐसा कुछ नहीं जिससे किसी असली व्यक्ति की पहचान हो। नियम तोड़ने वाले नाम हटा दिए जाते हैं।';

  @override
  String get leaderboardRulesAccept => 'ठीक है, समझ में आया';

  @override
  String achievementsUnlockedCount(int unlocked, int total) {
    return '$total में से $unlocked अनलॉक';
  }

  @override
  String get settingsSectionData => 'सहेजा गया डेटा';

  @override
  String get themeClassic => 'क्लासिक';

  @override
  String get themeFade => 'पेस्टल';

  @override
  String get themeNeon => 'नियॉन';

  @override
  String get themeOcean => 'समुद्र';

  @override
  String get themeWood => 'लकड़ी';

  @override
  String get themeSunset => 'सूर्यास्त';

  @override
  String get themeForest => 'जंगल';

  @override
  String get themeAurora => 'ऑरोरा';

  @override
  String get skinClassic => 'क्लासिक';

  @override
  String get skinGradient => 'ग्रेडिएंट';

  @override
  String get skinOutline => 'आउटलाइन';

  @override
  String get skinGlossy => 'चमकदार';

  @override
  String get skinStripe => 'धारियाँ';

  @override
  String get skinBevel => 'बेवल';

  @override
  String get skinGlow => 'ग्लो';

  @override
  String get skinCrystal => 'क्रिस्टल';

  @override
  String rewardThemeName(String name) {
    return '$name थीम';
  }

  @override
  String rewardSkinName(String name) {
    return '$name स्किन';
  }

  @override
  String get skinPulse => 'धड़कन';

  @override
  String get skinShimmer => 'झिलमिल';

  @override
  String get skinWave => 'लहर';

  @override
  String get skinEmber => 'अंगारा';

  @override
  String get skinPrism => 'प्रिज़्म';

  @override
  String get skinStardust => 'तारों की धूल';

  @override
  String get skinCircuit => 'सर्किट';

  @override
  String get skinRipple => 'तरंग';

  @override
  String achievementRewardSkin(String name) {
    return 'एनिमेटेड स्किन: $name';
  }

  @override
  String skinsAchievementReward(String achievement) {
    return 'उपलब्धि का इनाम: $achievement';
  }

  @override
  String get namePromptBody =>
      'कोई नाम चुनें, फिर आपका सबसे अच्छा स्कोर लीडरबोर्ड पर आएगा। बिना नाम के आप गुमनाम रूप से खेलते रहेंगे।';

  @override
  String get nameTaken => 'यह नाम पहले से लिया जा चुका है। कोई दूसरा आज़माएँ।';

  @override
  String get nameCheckFailed =>
      'नाम की जाँच नहीं हो सकी। क्या आप ऑनलाइन हैं? थोड़ी देर में फिर कोशिश करें।';

  @override
  String nameLost(String name) {
    return '$name अब किसी दूसरे खिलाड़ी का है। मुफ़्त में नया नाम चुनें।';
  }

  @override
  String get themeCandy => 'कैंडी';

  @override
  String get themeVolcano => 'ज्वालामुखी';

  @override
  String get themeGlacier => 'ग्लेशियर';

  @override
  String get skinPixel => 'पिक्सेल';

  @override
  String get skinMarble => 'संगमरमर';

  @override
  String get skinJelly => 'जेली';

  @override
  String get skinLiquid => 'तरल';

  @override
  String get skinFizz => 'बुलबुले';

  @override
  String get skinPlasma => 'प्लाज़्मा';

  @override
  String get designsTitle => 'डिज़ाइन';

  @override
  String get designsNotEnoughDiamonds => 'हीरे कम हैं।';

  @override
  String get designsOwned => 'आपका';

  @override
  String get designsAchievementOnly => 'उपलब्धि';

  @override
  String get designsSupporterOnly => 'सपोर्टर';

  @override
  String get designsPreview => 'प्रीव्यू';

  @override
  String get designsGetDiamonds => 'हीरे पाएँ';

  @override
  String get shopDealTitle => 'आज का ऑफ़र';

  @override
  String get shopAnimatedSkins => 'एनिमेटेड स्किन';

  @override
  String get shopNewDesigns => 'नए डिज़ाइन';

  @override
  String get shopDiamonds => 'हीरे';

  @override
  String get shopPacks => 'पैक';

  @override
  String get shopBestValue => 'सबसे किफ़ायती';

  @override
  String get shopDiamondsBlurb => 'एनिमेटेड स्किन और नए डिज़ाइन के लिए।';

  @override
  String get shopCoinsBlurb => 'थीम, स्किन और बूस्टर के लिए।';

  @override
  String get shopNeonBlurb => 'नियॉन थीम तुरंत अनलॉक करता है।';

  @override
  String get shopRenameBlurb => 'लीडरबोर्ड पर अपना नाम बदलें।';

  @override
  String shopHoursLeft(int hours) {
    return '$hours घंटे बाकी';
  }

  @override
  String shopNewDealIn(String time) {
    return 'नया ऑफ़र $time में';
  }

  @override
  String shopDesignUnlocked(String name) {
    return '$name अनलॉक हो गया!';
  }

  @override
  String get questsTitle => 'क्वेस्ट';

  @override
  String get questsDaily => 'दैनिक';

  @override
  String get questsWeekly => 'साप्ताहिक';

  @override
  String get questsMonthly => 'मासिक';

  @override
  String questsNewIn(String time) {
    return 'नए क्वेस्ट $time में';
  }

  @override
  String get questsBonus => 'सभी पर बोनस';

  @override
  String get questsBonusEarned => 'बोनस मिल गया';

  @override
  String get questRounds => 'राउंड खेलें';

  @override
  String get questLines => 'पंक्तियाँ साफ़ करें';

  @override
  String get questPieces => 'टुकड़े रखें';

  @override
  String get questDailyChallenge => 'दैनिक चुनौती खेलें';

  @override
  String get questPuzzles => 'नई पहेलियाँ हल करें';

  @override
  String get questDays => 'अलग-अलग दिन खेलें';

  @override
  String get questDailySets => 'सभी दैनिक क्वेस्ट पूरे करें';

  @override
  String get questsSetDaily => 'सभी दैनिक क्वेस्ट पूरे!';

  @override
  String get questsSetWeekly => 'सभी साप्ताहिक क्वेस्ट पूरे!';

  @override
  String get questsSetMonthly => 'सभी मासिक क्वेस्ट पूरे!';

  @override
  String get leaderboardTabScore => 'सर्वश्रेष्ठ स्कोर';

  @override
  String get leaderboardTabPuzzle => 'पहेली सितारे';

  @override
  String get leaderboardPuzzleAutoSubmit =>
      'आपके पहेली सितारे अपने-आप भेजे जाते हैं।';

  @override
  String leaderboardPuzzleSubmitting(int stars) {
    return 'आपके पहेली सितारे ($stars) भेजे जा रहे हैं …';
  }

  @override
  String get dailyGoalTitle => 'आज का लक्ष्य';

  @override
  String dailyGoalPoints(String points) {
    return '$points अंक';
  }

  @override
  String get dailyChestOpened => 'लगातार दिनों का संदूक खुल गया!';

  @override
  String dailyNextChest(int day) {
    return 'अगला संदूक: लगातार दिन $day';
  }

  @override
  String get dailyExplainer =>
      'आज सभी एक ही बोर्ड पर खेलते हैं, और आपका पहला राउंड गिना जाता है। अतिरिक्त सिक्कों के लिए तारों के निशान तक पहुंचें, हीरों के संदूक के लिए अपना सिलसिला जारी रखें, और देखें कि आज आप किस स्थान पर हैं।';

  @override
  String dailyRank(int rank, int total) {
    return 'आज $total में से स्थान $rank';
  }

  @override
  String get dailyRankNeedsName => 'रैंकिंग में दिखने के लिए नाम चुनें।';

  @override
  String get dailyRankingButton => 'आज की रैंकिंग';

  @override
  String get leaderboardTabDaily => 'आज की चुनौती';

  @override
  String get leaderboardDailyFooter =>
      'सभी के लिए एक ही बोर्ड, पहला राउंड गिना जाता है। हर दिन नई रैंकिंग।';

  @override
  String notificationChestBody(int diamonds) {
    return 'आज की चुनौती खेलें और लगातार दिनों का संदूक खोलें: $diamonds 💎';
  }

  @override
  String get themePumpkin => 'कद्दू';

  @override
  String get themeXmas => 'Christmas Night';

  @override
  String get winterTitle => 'Winter with the Qubbies';

  @override
  String winterBannerNext(int door) {
    return 'Finish a run today to open door $door of 12.';
  }

  @override
  String get winterBannerTomorrow =>
      'Today\'s door is open. The next one opens tomorrow.';

  @override
  String get winterBannerDone =>
      'All 12 doors are open: the look and the hat are yours.';

  @override
  String get winterCalendarTitle => 'Gift calendar';

  @override
  String get winterCalendarIntro =>
      'Every day you finish a run opens the next door, and none is lost on a day you don\'t play. Open all 12 and the look and the winter hat are yours for good. Until January 14, all free, no video.';

  @override
  String get winterDoorToday => 'Today';

  @override
  String get winterDoorTomorrow => 'Tomorrow';

  @override
  String get winterGiftKeep => 'Look + hat';

  @override
  String get winterWearLook => 'Wear the winter look';

  @override
  String get winterLookOn => 'Winter look on';

  @override
  String get winterHat => 'Winter hat';

  @override
  String winterDoorOpened(int door) {
    return 'Door $door opened!';
  }

  @override
  String get winterKeptForGood => 'The look and the hat are yours for good!';

  @override
  String get skinGhost => 'भूत';

  @override
  String get halloweenTitle => 'हैलोवीन';

  @override
  String get halloweenBody => 'कद्दू थीम और भूत स्किन — सिर्फ़ अक्टूबर में।';

  @override
  String get designsBackInOctober => 'अक्टूबर में फिर';

  @override
  String get shopFreeTitle => 'मुफ़्त बोनस';

  @override
  String get shopFreeWatch => 'वीडियो देखें';

  @override
  String shopFreeToday(int left, int total) {
    return 'आज: $left/$total';
  }

  @override
  String get shopFreeTomorrow => 'कल फिर';

  @override
  String get designsAccessories => 'एक्सेसरी';

  @override
  String get designsBursts => 'विस्फोट';

  @override
  String get accessoryNone => 'कोई नहीं';

  @override
  String get accessoryCobweb => 'मकड़ी का जाला';

  @override
  String get accessorySnowCap => 'बर्फ़ की टोपी';

  @override
  String get accessoryCrown => 'मुकुट';

  @override
  String get accessoryFlower => 'फूल';

  @override
  String get accessorySparkle => 'चमक';

  @override
  String get accessoryDewdrop => 'ओस की बूँद';

  @override
  String get burstClassic => 'क्लासिक';

  @override
  String get burstConfetti => 'कॉन्फ़ेटी';

  @override
  String get burstFire => 'आग';

  @override
  String get burstPixels => 'पिक्सेल';

  @override
  String get burstStars => 'तारे';

  @override
  String get burstBubbles => 'बुलबुले';

  @override
  String bestShareText(String score) {
    return 'Qubble में मेरा नया रिकॉर्ड: $score अंक! क्या तुम इसे तोड़ सकते हो?';
  }

  @override
  String get statsConsentTitle => 'आँकड़े और क्रैश रिपोर्ट';

  @override
  String get statsConsentBody =>
      'क्या Qubble इस्तेमाल के आँकड़े (जैसे खेले गए राउंड और डिवाइस मॉडल) और क्रैश रिपोर्ट Google Firebase को भेज सकता है? इनसे पता चलता है कि गेम कहाँ क्रैश होता है और क्या सुधारना है। लीडरबोर्ड पर आपका नाम कभी नहीं भेजा जाता। आप इसे कभी भी सेटिंग्स में बदल सकते हैं।';

  @override
  String get statsConsentAccept => 'अनुमति दें';

  @override
  String get statsConsentDecline => 'अनुमति न दें';

  @override
  String get settingsStats => 'आँकड़े और क्रैश रिपोर्ट';

  @override
  String get settingsStatsSubtitle =>
      'सिर्फ़ आपकी अनुमति से Google Firebase को भेजे जाते हैं';

  @override
  String get settingsLicenses => 'लाइसेंस';

  @override
  String get leaderboardYou => 'आप';

  @override
  String get achievementMetricLevel => 'खिलाड़ी लेवल';

  @override
  String get achievementMetricPuzzles => 'हल की गई पहेलियाँ';

  @override
  String get designsClearEffects => 'पंक्ति इफ़ेक्ट';

  @override
  String get clearEffectClassic => 'क्लासिक';

  @override
  String get clearEffectLaser => 'लेज़र';

  @override
  String get clearEffectBlaze => 'लपटें';

  @override
  String get clearEffectFrost => 'पाला';

  @override
  String get clearEffectLightning => 'बिजली';

  @override
  String get petsTitle => 'Qubbies';

  @override
  String get petNameKiki => 'Kiki';

  @override
  String get petNameBit => 'Bit';

  @override
  String get petNameGlim => 'Glim';

  @override
  String get petNameFrosti => 'Frosti';

  @override
  String get petNameOptik => 'Optik';

  @override
  String get petNameZapp => 'Zapp';

  @override
  String get petNameFunki => 'Funki';

  @override
  String get petNamePrisma => 'Prisma';

  @override
  String get petNamePyra => 'Pyra';

  @override
  String get petsIntro =>
      'Qubbie आपके बोर्ड पर बैठता है और आपकी साफ़ की हुई हर पंक्ति के ऊपर से उड़ता है।';

  @override
  String petsFirstEggAfter(int run) {
    return 'आपका पहला अंडा गेम $run के बाद मिलेगा — मुफ़्त।';
  }

  @override
  String get petChooseTitle => 'अपना पहला Qubbie चुनें';

  @override
  String get petChooseBody =>
      'मुफ़्त। आपके खेलते-खेलते यह अंडे से निकलता है, फिर साथ खेलता है।';

  @override
  String get petEggHint => 'अंडा फूटने के लिए पंक्तियाँ साफ़ करें।';

  @override
  String petHatchedTitle(String name) {
    return '$name अंडे से बाहर है!';
  }

  @override
  String get petHatchedBody => 'अब से यह आपके साथ खेलेगा।';

  @override
  String get petInEgg => 'अंडे में';

  @override
  String get petEffectOwn => 'अपना पंक्ति इफ़ेक्ट साथ लाता है';

  @override
  String get petEffectYours => 'आपके पंक्ति इफ़ेक्ट के साथ उड़ता है';

  @override
  String get petGrows => 'साथ में साफ़ की गई हर पंक्ति से यह बड़ा होता है।';

  @override
  String get allClearBanner => 'All clear!';

  @override
  String get gameBeatLabel => 'TO BEAT';

  @override
  String dailyBeatWon(String score) {
    return 'You beat $score points!';
  }

  @override
  String dailyBeatMissed(String score) {
    return 'The score to beat was $score points.';
  }

  @override
  String get homeInviteFriends => 'Invite friends';

  @override
  String get inviteShareText =>
      'Play Qubble with me! A block puzzle with a new challenge every day.';

  @override
  String get inviteCopied => 'Invitation copied to the clipboard';

  @override
  String feedbackRewardNote(String coins) {
    return 'Thank-you for your first feedback: $coins coins, once. You get them as soon as your mail app (or GitHub) opens with your message — the game can\'t see whether you send it.';
  }

  @override
  String feedbackThanksReward(String coins) {
    return 'Thanks! $coins coins for you. Just send the message.';
  }
}
