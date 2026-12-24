import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_af.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_az.dart';
import 'app_localizations_bg.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_bs.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_et.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fil.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_mk.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_ne.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sq.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_sw.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_uz.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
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
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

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
    Locale('af'),
    Locale('ar'),
    Locale('az'),
    Locale('bg'),
    Locale('bn'),
    Locale('bs'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('et'),
    Locale('fi'),
    Locale('fil'),
    Locale('fr'),
    Locale('gu'),
    Locale('he'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('kk'),
    Locale('kn'),
    Locale('ko'),
    Locale('lt'),
    Locale('lv'),
    Locale('mk'),
    Locale('ml'),
    Locale('mr'),
    Locale('ms'),
    Locale('nb'),
    Locale('ne'),
    Locale('nl'),
    Locale('pa'),
    Locale('pl'),
    Locale('pt'),
    Locale('ro'),
    Locale('sk'),
    Locale('sl'),
    Locale('sq'),
    Locale('sr'),
    Locale('sv'),
    Locale('sw'),
    Locale('ta'),
    Locale('te'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('ur'),
    Locale('uz'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// App name shown in the task switcher
  ///
  /// In en, this message translates to:
  /// **'Qubble'**
  String get appTitle;

  /// No description provided for @commonPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get commonPlay;

  /// No description provided for @commonLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get commonLater;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get commonBuy;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get commonCollect;

  /// No description provided for @nameNewName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get nameNewName;

  /// No description provided for @nameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameFieldLabel;

  /// No description provided for @piggyFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank is full!'**
  String get piggyFullTitle;

  /// No description provided for @piggyKeepSaving.
  ///
  /// In en, this message translates to:
  /// **'Keep saving'**
  String get piggyKeepSaving;

  /// No description provided for @piggyProgress.
  ///
  /// In en, this message translates to:
  /// **'{coins} of {capacity} collected.'**
  String piggyProgress(int coins, int capacity);

  /// No description provided for @homeContinueRun.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get homeContinueRun;

  /// No description provided for @homeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get homeVideo;

  /// No description provided for @commonGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonGotIt;

  /// No description provided for @commonHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get commonHome;

  /// No description provided for @commonScore.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get commonScore;

  /// No description provided for @commonBest.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get commonBest;

  /// No description provided for @commonLevelShort.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String commonLevelShort(int level);

  /// No description provided for @homeNewRun.
  ///
  /// In en, this message translates to:
  /// **'Start a new run'**
  String get homeNewRun;

  /// No description provided for @homeBackToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get homeBackToExit;

  /// No description provided for @homeEnableLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Join the leaderboard'**
  String get homeEnableLeaderboard;

  /// No description provided for @homeBestScore.
  ///
  /// In en, this message translates to:
  /// **'BEST SCORE'**
  String get homeBestScore;

  /// No description provided for @homeDailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily Challenge'**
  String get homeDailyChallenge;

  /// No description provided for @homeDailyOpenToday.
  ///
  /// In en, this message translates to:
  /// **'Open today'**
  String get homeDailyOpenToday;

  /// Shown on the daily card once today's daily is played
  ///
  /// In en, this message translates to:
  /// **'Next daily in {time}'**
  String homeDailyNextIn(String time);

  /// No description provided for @homeDailyStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{streak}-day streak'**
  String homeDailyStreakDays(int streak);

  /// No description provided for @homeLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get homeLeaderboard;

  /// No description provided for @homePuzzleMode.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Mode'**
  String get homePuzzleMode;

  /// No description provided for @homeHowToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play Qubble'**
  String get homeHowToPlay;

  /// No description provided for @homeWeekendBonus.
  ///
  /// In en, this message translates to:
  /// **'Weekend: double coins!'**
  String get homeWeekendBonus;

  /// No description provided for @homeNextUnlock.
  ///
  /// In en, this message translates to:
  /// **'Level {level}: {name}'**
  String homeNextUnlock(int level, String name);

  /// No description provided for @homeXpProgress.
  ///
  /// In en, this message translates to:
  /// **'{xp} / {goal} XP'**
  String homeXpProgress(int xp, int goal);

  /// No description provided for @nameChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get nameChangeTitle;

  /// No description provided for @nameChangeExplainer.
  ///
  /// In en, this message translates to:
  /// **'Your name is your leaderboard identity, so it is fixed. You can buy a one-time name change.'**
  String get nameChangeExplainer;

  /// No description provided for @nameChangeAfterPurchase.
  ///
  /// In en, this message translates to:
  /// **'After the purchase, tap your name again to change it.'**
  String get nameChangeAfterPurchase;

  /// No description provided for @nameJoinedLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the leaderboard now.'**
  String get nameJoinedLeaderboard;

  /// No description provided for @nameProblemTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least {min} characters.'**
  String nameProblemTooShort(int min);

  /// No description provided for @nameProblemTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters.'**
  String nameProblemTooLong(int max);

  /// No description provided for @nameProblemInvalidCharacters.
  ///
  /// In en, this message translates to:
  /// **'Latin letters (A–Z, accents allowed), numbers, spaces, _ and - only.'**
  String get nameProblemInvalidCharacters;

  /// No description provided for @nameProblemOffensive.
  ///
  /// In en, this message translates to:
  /// **'Please pick a different name.'**
  String get nameProblemOffensive;

  /// No description provided for @piggyTitle.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank'**
  String get piggyTitle;

  /// No description provided for @piggyFillingHint.
  ///
  /// In en, this message translates to:
  /// **'Your piggy bank fills up while you clear rows.'**
  String get piggyFillingHint;

  /// No description provided for @piggyOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get piggyOpenNow;

  /// No description provided for @piggyVideoHint.
  ///
  /// In en, this message translates to:
  /// **'Open it with a bonus video whenever you like and collect what\'s inside.'**
  String get piggyVideoHint;

  /// No description provided for @piggyFullVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch a bonus video and collect {coins} coins.'**
  String piggyFullVideo(int coins);

  /// No description provided for @gameNewPiecesVideo.
  ///
  /// In en, this message translates to:
  /// **'New pieces (video)'**
  String get gameNewPiecesVideo;

  /// No description provided for @gameTapBoardCell.
  ///
  /// In en, this message translates to:
  /// **'Tap a cell on the board'**
  String get gameTapBoardCell;

  /// No description provided for @gameDailyChallengeLabel.
  ///
  /// In en, this message translates to:
  /// **'DAILY CHALLENGE'**
  String get gameDailyChallengeLabel;

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get gameOver;

  /// No description provided for @gameBombNeedsCoins.
  ///
  /// In en, this message translates to:
  /// **'You need {missing} more coins for the bomb.'**
  String gameBombNeedsCoins(String missing);

  /// No description provided for @gameBombNotHere.
  ///
  /// In en, this message translates to:
  /// **'The bomb doesn\'t work here right now.'**
  String get gameBombNotHere;

  /// No description provided for @gameNeedsCoins.
  ///
  /// In en, this message translates to:
  /// **'You need {missing} more coins for that.'**
  String gameNeedsCoins(String missing);

  /// No description provided for @gameNotRightNow.
  ///
  /// In en, this message translates to:
  /// **'Not possible right now.'**
  String get gameNotRightNow;

  /// No description provided for @gameRunSaved.
  ///
  /// In en, this message translates to:
  /// **'Run saved — \"Continue\" in the menu.'**
  String get gameRunSaved;

  /// No description provided for @gameOverNoFit.
  ///
  /// In en, this message translates to:
  /// **'None of your pieces fit on the board any more.'**
  String get gameOverNoFit;

  /// No description provided for @gameOverNoFitNoRotations.
  ///
  /// In en, this message translates to:
  /// **'None of your pieces fit — and the rotations are used up.'**
  String get gameOverNoFitNoRotations;

  /// No description provided for @gameStarterOfferUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get gameStarterOfferUnavailable;

  /// No description provided for @gameStarterOfferPrice.
  ///
  /// In en, this message translates to:
  /// **'{price} — get it'**
  String gameStarterOfferPrice(String price);

  /// No description provided for @gameComboMultiplier.
  ///
  /// In en, this message translates to:
  /// **'COMBO x{combo}'**
  String gameComboMultiplier(int combo);

  /// No description provided for @gameAchievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement: {title}'**
  String gameAchievementUnlocked(String title);

  /// No description provided for @gameBestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'New best — submitted'**
  String get gameBestSubmitted;

  /// No description provided for @gameReviveFor.
  ///
  /// In en, this message translates to:
  /// **'Keep playing · '**
  String get gameReviveFor;

  /// No description provided for @gameRewardUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked: {name}'**
  String gameRewardUnlocked(String name);

  /// No description provided for @gameStarterOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter pack'**
  String get gameStarterOfferTitle;

  /// No description provided for @gameOverPoints.
  ///
  /// In en, this message translates to:
  /// **'{score} points'**
  String gameOverPoints(int score);

  /// No description provided for @gameNewRecord.
  ///
  /// In en, this message translates to:
  /// **'New record!'**
  String get gameNewRecord;

  /// No description provided for @gameStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{streak}-day streak'**
  String gameStreakDays(int streak);

  /// No description provided for @gameDoubleCoins.
  ///
  /// In en, this message translates to:
  /// **'Double coins'**
  String get gameDoubleCoins;

  /// Optional rewarded video that doubles the daily challenge reward
  ///
  /// In en, this message translates to:
  /// **'Double daily reward'**
  String get gameDoubleDaily;

  /// No description provided for @gamePlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get gamePlayAgain;

  /// No description provided for @gameLevelReached.
  ///
  /// In en, this message translates to:
  /// **'Reached level {level}!'**
  String gameLevelReached(int level);

  /// No description provided for @gameLevelsGained.
  ///
  /// In en, this message translates to:
  /// **'Gained {count} levels — level {level}!'**
  String gameLevelsGained(int count, int level);

  /// No description provided for @gameStarterOfferReward.
  ///
  /// In en, this message translates to:
  /// **'1200 coins + Wood theme'**
  String get gameStarterOfferReward;

  /// No description provided for @gameStarterOfferTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {hours} h left — one time!'**
  String gameStarterOfferTimeLeft(int hours);

  /// No description provided for @boosterUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get boosterUndo;

  /// No description provided for @boosterSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get boosterSwap;

  /// No description provided for @boosterBomb.
  ///
  /// In en, this message translates to:
  /// **'Bomb'**
  String get boosterBomb;

  /// No description provided for @boosterNoRotationsLeft.
  ///
  /// In en, this message translates to:
  /// **'No rotations left — clear rows to recharge!'**
  String get boosterNoRotationsLeft;

  /// No description provided for @onboardingDragPiece.
  ///
  /// In en, this message translates to:
  /// **'Drag a block onto the grid'**
  String get onboardingDragPiece;

  /// No description provided for @onboardingFillLine.
  ///
  /// In en, this message translates to:
  /// **'Fill a whole row or column'**
  String get onboardingFillLine;

  /// No description provided for @onboardingLinesClear.
  ///
  /// In en, this message translates to:
  /// **'Full lines dissolve — points!'**
  String get onboardingLinesClear;

  /// No description provided for @coachHintCombo.
  ///
  /// In en, this message translates to:
  /// **'Combo! Clear again within 3 moves to keep it'**
  String get coachHintCombo;

  /// No description provided for @coachHintFever.
  ///
  /// In en, this message translates to:
  /// **'FEVER! Double points while it glows'**
  String get coachHintFever;

  /// One-time hint: how to turn a piece (tap it, or a second finger while holding it). There is no rotate button.
  ///
  /// In en, this message translates to:
  /// **'Tap a piece to turn it — or hold it and tap with a second finger'**
  String get coachHintTurnHow;

  /// No description provided for @coachHintRotation.
  ///
  /// In en, this message translates to:
  /// **'Each piece you turn uses one rotation — then it turns freely'**
  String get coachHintRotation;

  /// No description provided for @coachHintBooster.
  ///
  /// In en, this message translates to:
  /// **'Tip: you can use boosters down below'**
  String get coachHintBooster;

  /// No description provided for @coachHintStrategy.
  ///
  /// In en, this message translates to:
  /// **'Tip: not every line at once — keep room for big pieces'**
  String get coachHintStrategy;

  /// No description provided for @dailyStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get dailyStreakLabel;

  /// No description provided for @dailyBestLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily best'**
  String get dailyBestLabel;

  /// No description provided for @dailyHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'The last {days} days are kept.'**
  String dailyHistoryNote(int days);

  /// No description provided for @dailyDayPlayed.
  ///
  /// In en, this message translates to:
  /// **'{day}. played'**
  String dailyDayPlayed(int day);

  /// No description provided for @dailyDayMissed.
  ///
  /// In en, this message translates to:
  /// **'{day}. not played'**
  String dailyDayMissed(int day);

  /// No description provided for @homeDailyCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get homeDailyCalendar;

  /// No description provided for @dailyShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share result'**
  String get dailyShareButton;

  /// No description provided for @dailyShareHeadline.
  ///
  /// In en, this message translates to:
  /// **'Qubble Daily {date}'**
  String dailyShareHeadline(String date);

  /// No description provided for @dailyShareStats.
  ///
  /// In en, this message translates to:
  /// **'{score} points · best combo x{combo}'**
  String dailyShareStats(String score, int combo);

  /// No description provided for @dailySharePlay.
  ///
  /// In en, this message translates to:
  /// **'Play: {url}'**
  String dailySharePlay(String url);

  /// No description provided for @gameComboMovesLeft.
  ///
  /// In en, this message translates to:
  /// **'Combo: {moves} moves left'**
  String gameComboMovesLeft(int moves);

  /// No description provided for @dailyShareCopied.
  ///
  /// In en, this message translates to:
  /// **'Result copied to the clipboard'**
  String get dailyShareCopied;

  /// No description provided for @adNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'No video available right now — try again in a moment'**
  String get adNotAvailable;

  /// No description provided for @howToPlaySpeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Speed bonus'**
  String get howToPlaySpeedTitle;

  /// No description provided for @howToPlaySpeedBody.
  ///
  /// In en, this message translates to:
  /// **'Placing quickly adds up to 30 % to a clear. The bonus fades between 1.5 and 4 seconds and is capped, so being fast pays off without deciding the game — a careful slow run can still beat a hasty quick one.'**
  String get howToPlaySpeedBody;

  /// No description provided for @gameSpeedBonus.
  ///
  /// In en, this message translates to:
  /// **'+{percent}%'**
  String gameSpeedBonus(int percent);

  /// No description provided for @gameSpeedBonusSemantics.
  ///
  /// In en, this message translates to:
  /// **'Speed bonus {percent} percent'**
  String gameSpeedBonusSemantics(int percent);

  /// No description provided for @iapDiamondsSmall.
  ///
  /// In en, this message translates to:
  /// **'100 diamonds'**
  String get iapDiamondsSmall;

  /// No description provided for @iapDiamondsMedium.
  ///
  /// In en, this message translates to:
  /// **'350 diamonds'**
  String get iapDiamondsMedium;

  /// No description provided for @iapDiamondsLarge.
  ///
  /// In en, this message translates to:
  /// **'1,000 diamonds'**
  String get iapDiamondsLarge;

  /// No description provided for @howToPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play Qubble'**
  String get howToPlayTitle;

  /// No description provided for @howToPlayIntroHeadline.
  ///
  /// In en, this message translates to:
  /// **'Easy to start.\nRewards planning ahead.'**
  String get howToPlayIntroHeadline;

  /// No description provided for @howToPlayIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the board clear and beat your best score.'**
  String get howToPlayIntroBody;

  /// No description provided for @howToPlayIntroSemantics.
  ///
  /// In en, this message translates to:
  /// **'Goal of the game. Keep the board clear and beat your best score.'**
  String get howToPlayIntroSemantics;

  /// No description provided for @howToPlayDragTitle.
  ///
  /// In en, this message translates to:
  /// **'Drag & place'**
  String get howToPlayDragTitle;

  /// No description provided for @howToPlayDragBody.
  ///
  /// In en, this message translates to:
  /// **'Drag one of the three pieces onto free cells. Once all three are used, you get three new ones automatically.'**
  String get howToPlayDragBody;

  /// No description provided for @howToPlayClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear lines'**
  String get howToPlayClearTitle;

  /// No description provided for @howToPlayClearBody.
  ///
  /// In en, this message translates to:
  /// **'Fill a complete row or column. Full lines dissolve and make room for your next move.'**
  String get howToPlayClearBody;

  /// No description provided for @howToPlayTurnTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn pieces'**
  String get howToPlayTurnTitle;

  /// No description provided for @howToPlayTurnBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a piece in the tray to turn it. While you hold a piece, tap the screen with a second finger to turn it in your hand. Turning a piece uses one rotation; after that it turns as often as you like until you place it. Every move that clears lines gives one rotation back, up to three. In your first two levels turning is free, except in the Daily Challenge.'**
  String get howToPlayTurnBody;

  /// No description provided for @howToPlayComboTitle.
  ///
  /// In en, this message translates to:
  /// **'Chain combos'**
  String get howToPlayComboTitle;

  /// No description provided for @howToPlayComboBody.
  ///
  /// In en, this message translates to:
  /// **'Clear another line within three moves. Every further combo raises your score multiplier. The combo counts moves, not seconds, so it never runs out while you think.'**
  String get howToPlayComboBody;

  /// No description provided for @howToPlayFeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Trigger fever'**
  String get howToPlayFeverTitle;

  /// No description provided for @howToPlayFeverBody.
  ///
  /// In en, this message translates to:
  /// **'Clears fill the fever meter. Once it\'s full, the next burst counts double — plan big clears ahead.'**
  String get howToPlayFeverBody;

  /// No description provided for @howToPlayBoosterTitle.
  ///
  /// In en, this message translates to:
  /// **'Use boosters wisely'**
  String get howToPlayBoosterTitle;

  /// No description provided for @howToPlayBoosterBody.
  ///
  /// In en, this message translates to:
  /// **'Boosters rescue tight runs. You can also tap a piece in the tray to rotate it.'**
  String get howToPlayBoosterBody;

  /// No description provided for @howToPlayDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily & streak'**
  String get howToPlayDailyTitle;

  /// No description provided for @howToPlayDailyBody.
  ///
  /// In en, this message translates to:
  /// **'The daily challenge uses the same pieces for everyone. Play every day to grow your streak and bonus.'**
  String get howToPlayDailyBody;

  /// No description provided for @howToPlayPiggyTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill the piggy bank'**
  String get howToPlayPiggyTitle;

  /// No description provided for @howToPlayPiggyVideoBody.
  ///
  /// In en, this message translates to:
  /// **'Every cleared line fills your piggy bank. Open it with a bonus video to collect the coins.'**
  String get howToPlayPiggyVideoBody;

  /// No description provided for @leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboardTitle;

  /// No description provided for @leaderboardUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard unavailable.\nTry again with an internet connection.'**
  String get leaderboardUnreachable;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.\nBe the first!'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Your best score ({score}) is being submitted …'**
  String leaderboardSubmitting(int score);

  /// No description provided for @leaderboardAutoSubmit.
  ///
  /// In en, this message translates to:
  /// **'Your best score is submitted automatically.'**
  String get leaderboardAutoSubmit;

  /// No description provided for @puzzleModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Mode'**
  String get puzzleModeTitle;

  /// No description provided for @puzzleLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'Puzzle {level}'**
  String puzzleLevelTitle(int level);

  /// No description provided for @puzzleMoveCounter.
  ///
  /// In en, this message translates to:
  /// **'Moves: {moves}   •   Target: {target} for 3 stars'**
  String puzzleMoveCounter(int moves, int target);

  /// No description provided for @puzzleSolved.
  ///
  /// In en, this message translates to:
  /// **'Solved!'**
  String get puzzleSolved;

  /// No description provided for @puzzleLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the puzzle?'**
  String get puzzleLeaveTitle;

  /// No description provided for @puzzleLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this puzzle will be lost.'**
  String get puzzleLeaveBody;

  /// No description provided for @puzzleKeepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get puzzleKeepPlaying;

  /// No description provided for @puzzleLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get puzzleLeave;

  /// No description provided for @puzzleStuckTitle.
  ///
  /// In en, this message translates to:
  /// **'Stuck'**
  String get puzzleStuckTitle;

  /// No description provided for @puzzleRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get puzzleRestart;

  /// No description provided for @commonActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get commonActive;

  /// No description provided for @commonRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get commonRestore;

  /// No description provided for @skinsExchangeGold.
  ///
  /// In en, this message translates to:
  /// **'Exchange gold'**
  String get skinsExchangeGold;

  /// No description provided for @statsAchievementsRatio.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} / {total}'**
  String statsAchievementsRatio(int unlocked, int total);

  /// No description provided for @trayRotatePiece.
  ///
  /// In en, this message translates to:
  /// **'Rotate piece'**
  String get trayRotatePiece;

  /// No description provided for @puzzleNextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get puzzleNextLevel;

  /// No description provided for @puzzleBackToOverview.
  ///
  /// In en, this message translates to:
  /// **'Back to overview'**
  String get puzzleBackToOverview;

  /// No description provided for @puzzleUnsolvable.
  ///
  /// In en, this message translates to:
  /// **'The board can\'t be emptied from here any more.'**
  String get puzzleUnsolvable;

  /// No description provided for @puzzleExtraMoveVideo.
  ///
  /// In en, this message translates to:
  /// **'Extra move (video)'**
  String get puzzleExtraMoveVideo;

  /// Puzzle screen button: watch a voluntary video to see where the current piece goes; costs nothing else
  ///
  /// In en, this message translates to:
  /// **'Hint (video)'**
  String get puzzleHintVideo;

  /// Message when no hint can be given because the board can no longer be emptied; no video is shown
  ///
  /// In en, this message translates to:
  /// **'No hint possible from here. Start this puzzle again.'**
  String get puzzleNoHint;

  /// No description provided for @puzzleSolvedCount.
  ///
  /// In en, this message translates to:
  /// **'{solved} solved'**
  String puzzleSolvedCount(int solved);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @storageFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'Qubble cannot load your saved game'**
  String get storageFailureTitle;

  /// No description provided for @storageFailureBody.
  ///
  /// In en, this message translates to:
  /// **'Please restart the app. If the error persists, only a reinstall helps. You can report it from Settings › Feedback.'**
  String get storageFailureBody;

  /// No description provided for @iapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This offer isn\'t available right now.'**
  String get iapUnavailable;

  /// No description provided for @iapFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. Nothing was charged.'**
  String get iapFailed;

  /// No description provided for @settingsResetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get settingsResetProgress;

  /// No description provided for @settingsResetProgressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Score, coins, level and progress back to the start. Purchases, name and cosmetics are kept.'**
  String get settingsResetProgressSubtitle;

  /// No description provided for @settingsResetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset progress?'**
  String get settingsResetConfirmTitle;

  /// No description provided for @settingsResetConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Best score, coins, level, streak and all progress will be deleted. This cannot be undone.\n\nYour purchases, your name and unlocked themes and skins are kept.'**
  String get settingsResetConfirmBody;

  /// No description provided for @settingsResetConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsResetConfirmAction;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Progress reset.'**
  String get settingsResetDone;

  /// No description provided for @settingsSectionGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get settingsSectionGame;

  /// No description provided for @settingsSectionSoundHaptics.
  ///
  /// In en, this message translates to:
  /// **'Sound & haptics'**
  String get settingsSectionSoundHaptics;

  /// No description provided for @settingsSectionReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsSectionReminders;

  /// No description provided for @settingsSectionPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get settingsSectionPurchases;

  /// No description provided for @settingsSectionHelpOut.
  ///
  /// In en, this message translates to:
  /// **'Help out'**
  String get settingsSectionHelpOut;

  /// No description provided for @settingsSectionLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsSectionLegal;

  /// No description provided for @settingsSectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsSectionLanguage;

  /// No description provided for @settingsGuide.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get settingsGuide;

  /// No description provided for @settingsGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rules, combos, fever & boosters'**
  String get settingsGuideSubtitle;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsHaptics;

  /// Haptic strength option: no vibration
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsHapticsOff;

  /// Haptic strength option: gentle vibration
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsHapticsLight;

  /// Haptic strength option: full vibration
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get settingsHapticsStrong;

  /// Settings section heading for comfort options
  ///
  /// In en, this message translates to:
  /// **'Comfort'**
  String get settingsSectionAccessibility;

  /// Toggle for fewer particles, no screen shake and no glow
  ///
  /// In en, this message translates to:
  /// **'Reduced effects'**
  String get settingsReducedEffects;

  /// Explains what the reduced effects toggle does
  ///
  /// In en, this message translates to:
  /// **'Fewer particles, no screen shake, no glow'**
  String get settingsReducedEffectsHint;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder & streak protection'**
  String get settingsNotificationsSubtitle;

  /// No description provided for @settingsNotificationsSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Allow it in your system settings.'**
  String get settingsNotificationsSystemHint;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsSupporterThanks.
  ///
  /// In en, this message translates to:
  /// **'Supporter — thank you!'**
  String get settingsSupporterThanks;

  /// No description provided for @settingsSupporterPack.
  ///
  /// In en, this message translates to:
  /// **'Supporter pack'**
  String get settingsSupporterPack;

  /// No description provided for @settingsSupporterPackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exclusive theme & skin + 1,500 coins'**
  String get settingsSupporterPackSubtitle;

  /// No description provided for @settingsRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get settingsRestorePurchases;

  /// No description provided for @settingsRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring purchases…'**
  String get settingsRestoring;

  /// No description provided for @settingsRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get settingsRateApp;

  /// No description provided for @settingsRateAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Leave a rating in the store'**
  String get settingsRateAppSubtitle;

  /// No description provided for @settingsStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store isn\'t available on this device.'**
  String get settingsStoreUnavailable;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report ideas & bugs (via GitHub)'**
  String get settingsFeedbackSubtitle;

  /// No description provided for @settingsAdPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy settings'**
  String get settingsAdPrivacy;

  /// No description provided for @settingsAdPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'View or change your ad consent'**
  String get settingsAdPrivacySubtitle;

  /// No description provided for @settingsAdPrivacyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No ad options are required on this device.'**
  String get settingsAdPrivacyUnavailable;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsImprint.
  ///
  /// In en, this message translates to:
  /// **'Imprint'**
  String get settingsImprint;

  /// No description provided for @settingsPageOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened.'**
  String get settingsPageOpenFailed;

  /// No description provided for @settingsFooter.
  ///
  /// In en, this message translates to:
  /// **'Qubble • Offline Block Puzzle'**
  String get settingsFooter;

  /// No description provided for @settingsAdminSection.
  ///
  /// In en, this message translates to:
  /// **'Admin (test)'**
  String get settingsAdminSection;

  /// No description provided for @settingsAdminEnabled.
  ///
  /// In en, this message translates to:
  /// **'Admin mode enabled'**
  String get settingsAdminEnabled;

  /// No description provided for @settingsAdminTapsLeft.
  ///
  /// In en, this message translates to:
  /// **'Tap {count} more times for admin mode'**
  String settingsAdminTapsLeft(int count);

  /// No description provided for @settingsAdminCoins.
  ///
  /// In en, this message translates to:
  /// **'{coins} coins'**
  String settingsAdminCoins(int coins);

  /// No description provided for @settingsAdminCoinsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For testing only — never show in release screenshots'**
  String get settingsAdminCoinsSubtitle;

  /// No description provided for @settingsAdminAddCoins.
  ///
  /// In en, this message translates to:
  /// **'+{amount} coins'**
  String settingsAdminAddCoins(int amount);

  /// No description provided for @settingsAdminResetCoins.
  ///
  /// In en, this message translates to:
  /// **'Set coins to 0'**
  String get settingsAdminResetCoins;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackIntroShort.
  ///
  /// In en, this message translates to:
  /// **'What do you like, what annoys you, what\'s missing? Small things help too — the more concrete, the better.'**
  String get feedbackIntroShort;

  /// No description provided for @feedbackAttachmentNote.
  ///
  /// In en, this message translates to:
  /// **'Only {build} and your device type are attached — so I know which build you mean.'**
  String feedbackAttachmentNote(String build);

  /// No description provided for @feedbackSendByMail.
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get feedbackSendByMail;

  /// No description provided for @feedbackPreferGithub.
  ///
  /// In en, this message translates to:
  /// **'Prefer a GitHub issue'**
  String get feedbackPreferGithub;

  /// No description provided for @feedbackThanksMail.
  ///
  /// In en, this message translates to:
  /// **'Thanks! Just send the message.'**
  String get feedbackThanksMail;

  /// No description provided for @feedbackNoMailApp.
  ///
  /// In en, this message translates to:
  /// **'No mail app found. Try the GitHub route below.'**
  String get feedbackNoMailApp;

  /// No description provided for @feedbackEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Please type something first.'**
  String get feedbackEmptyHint;

  /// No description provided for @leaderboardRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get leaderboardRefresh;

  /// No description provided for @leaderboardRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get leaderboardRetry;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Your feedback…'**
  String get feedbackHint;

  /// No description provided for @feedbackSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackSubmit;

  /// No description provided for @feedbackOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'GitHub couldn\'t be opened. Try again later.'**
  String get feedbackOpenFailed;

  /// No description provided for @feedbackGithubNote.
  ///
  /// In en, this message translates to:
  /// **'GitHub opens — tap \"Submit new issue\" there. (A one-time GitHub login is required.) The issue will be public.'**
  String get feedbackGithubNote;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// No description provided for @shopWebDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Purchases are only available in the app from the Play Store. This web version is a free demo — you can still play all of it here.'**
  String get shopWebDemoNote;

  /// No description provided for @shopSupporterExplainer.
  ///
  /// In en, this message translates to:
  /// **'Qubble shows no forced ads — you never have to buy anything. The supporter pack (Aurora theme, crystal skin, 1,500 coins, supporter badge) is a thank-you for supporting the game. Only the supporter pack and the Neon theme can be restored from your store account; everything else you buy is saved with your progress on this device.'**
  String get shopSupporterExplainer;

  /// No description provided for @shopSupporterContents.
  ///
  /// In en, this message translates to:
  /// **'Aurora theme + crystal skin + 1,500 coins'**
  String get shopSupporterContents;

  /// No description provided for @themesTitle.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themesTitle;

  /// No description provided for @themesSupporterOnly.
  ///
  /// In en, this message translates to:
  /// **'Exclusive to the supporter pack (see shop)'**
  String get themesSupporterOnly;

  /// No description provided for @skinsTitle.
  ///
  /// In en, this message translates to:
  /// **'Block skins'**
  String get skinsTitle;

  /// No description provided for @skinsNotEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get skinsNotEnoughCoins;

  /// No description provided for @skinsNotEnoughGold.
  ///
  /// In en, this message translates to:
  /// **'Not enough gold.'**
  String get skinsNotEnoughGold;

  /// No description provided for @skinsExchangeHint.
  ///
  /// In en, this message translates to:
  /// **'{gold} gold = 1 diamond. Diamonds unlock the finest skins — take your time collecting.'**
  String skinsExchangeHint(int gold);

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @statsAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Avg. score'**
  String get statsAverageScore;

  /// No description provided for @statsBestCombo.
  ///
  /// In en, this message translates to:
  /// **'Best combo'**
  String get statsBestCombo;

  /// No description provided for @statsGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get statsGames;

  /// No description provided for @statsLinesCleared.
  ///
  /// In en, this message translates to:
  /// **'Rows cleared'**
  String get statsLinesCleared;

  /// No description provided for @statsPiecesPlaced.
  ///
  /// In en, this message translates to:
  /// **'Pieces placed'**
  String get statsPiecesPlaced;

  /// No description provided for @statsCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get statsCoins;

  /// Quest: best combo in a single round; count is the combo (4, 8, 12)
  ///
  /// In en, this message translates to:
  /// **'Reach a {count}x combo'**
  String questCombo(int count);

  /// Quest: best score in a single round
  ///
  /// In en, this message translates to:
  /// **'Break {count} points in one run'**
  String questScore(int count);

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementFirstGameTitle.
  ///
  /// In en, this message translates to:
  /// **'First run'**
  String get achievementFirstGameTitle;

  /// No description provided for @achievementFirstGameBody.
  ///
  /// In en, this message translates to:
  /// **'Play your first run'**
  String get achievementFirstGameBody;

  /// No description provided for @achievementGames25Title.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get achievementGames25Title;

  /// No description provided for @achievementGames25Body.
  ///
  /// In en, this message translates to:
  /// **'Play 25 runs'**
  String get achievementGames25Body;

  /// No description provided for @achievementGames100Title.
  ///
  /// In en, this message translates to:
  /// **'Hooked'**
  String get achievementGames100Title;

  /// No description provided for @achievementGames100Body.
  ///
  /// In en, this message translates to:
  /// **'Play 100 runs'**
  String get achievementGames100Body;

  /// No description provided for @achievementScore1kTitle.
  ///
  /// In en, this message translates to:
  /// **'Climber'**
  String get achievementScore1kTitle;

  /// No description provided for @achievementScore1kBody.
  ///
  /// In en, this message translates to:
  /// **'Reach 1,000 points'**
  String get achievementScore1kBody;

  /// No description provided for @achievementScore5kTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get achievementScore5kTitle;

  /// No description provided for @achievementScore5kBody.
  ///
  /// In en, this message translates to:
  /// **'Reach 5,000 points'**
  String get achievementScore5kBody;

  /// No description provided for @achievementScore10kTitle.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get achievementScore10kTitle;

  /// No description provided for @achievementScore10kBody.
  ///
  /// In en, this message translates to:
  /// **'Reach 10,000 points'**
  String get achievementScore10kBody;

  /// No description provided for @achievementScore25kTitle.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get achievementScore25kTitle;

  /// No description provided for @achievementScore25kBody.
  ///
  /// In en, this message translates to:
  /// **'Reach 25,000 points'**
  String get achievementScore25kBody;

  /// No description provided for @achievementLines100Title.
  ///
  /// In en, this message translates to:
  /// **'Tidy'**
  String get achievementLines100Title;

  /// No description provided for @achievementLines100Body.
  ///
  /// In en, this message translates to:
  /// **'Clear 100 rows in total'**
  String get achievementLines100Body;

  /// No description provided for @achievementLines1000Title.
  ///
  /// In en, this message translates to:
  /// **'Spring cleaner'**
  String get achievementLines1000Title;

  /// No description provided for @achievementLines1000Body.
  ///
  /// In en, this message translates to:
  /// **'Clear 1,000 rows in total'**
  String get achievementLines1000Body;

  /// No description provided for @achievementCombo5Title.
  ///
  /// In en, this message translates to:
  /// **'Combo starter'**
  String get achievementCombo5Title;

  /// No description provided for @achievementCombo5Body.
  ///
  /// In en, this message translates to:
  /// **'Reach a 5x combo'**
  String get achievementCombo5Body;

  /// No description provided for @achievementCombo10Title.
  ///
  /// In en, this message translates to:
  /// **'Combo king'**
  String get achievementCombo10Title;

  /// No description provided for @achievementCombo10Body.
  ///
  /// In en, this message translates to:
  /// **'Reach a 10x combo'**
  String get achievementCombo10Body;

  /// No description provided for @achievementLevel10Title.
  ///
  /// In en, this message translates to:
  /// **'Experienced'**
  String get achievementLevel10Title;

  /// No description provided for @achievementLevel10Body.
  ///
  /// In en, this message translates to:
  /// **'Reach level 10'**
  String get achievementLevel10Body;

  /// No description provided for @achievementLevel20Title.
  ///
  /// In en, this message translates to:
  /// **'Veteran'**
  String get achievementLevel20Title;

  /// No description provided for @achievementLevel20Body.
  ///
  /// In en, this message translates to:
  /// **'Reach level 20'**
  String get achievementLevel20Body;

  /// No description provided for @achievementStreak7Title.
  ///
  /// In en, this message translates to:
  /// **'Week streak'**
  String get achievementStreak7Title;

  /// No description provided for @achievementStreak7Body.
  ///
  /// In en, this message translates to:
  /// **'A 7-day daily streak'**
  String get achievementStreak7Body;

  /// No description provided for @achievementStreak30Title.
  ///
  /// In en, this message translates to:
  /// **'Month streak'**
  String get achievementStreak30Title;

  /// No description provided for @achievementStreak30Body.
  ///
  /// In en, this message translates to:
  /// **'A 30-day daily streak'**
  String get achievementStreak30Body;

  /// No description provided for @achievementPuzzles10Title.
  ///
  /// In en, this message translates to:
  /// **'Puzzler'**
  String get achievementPuzzles10Title;

  /// No description provided for @achievementPuzzles10Body.
  ///
  /// In en, this message translates to:
  /// **'Solve 10 puzzles'**
  String get achievementPuzzles10Body;

  /// No description provided for @achievementPieces5000Title.
  ///
  /// In en, this message translates to:
  /// **'Builder'**
  String get achievementPieces5000Title;

  /// No description provided for @achievementPieces5000Body.
  ///
  /// In en, this message translates to:
  /// **'Place 5,000 pieces'**
  String get achievementPieces5000Body;

  /// No description provided for @streakRepairTitle.
  ///
  /// In en, this message translates to:
  /// **'{streak}-day streak at risk!'**
  String streakRepairTitle(int streak);

  /// No description provided for @streakRepairBody.
  ///
  /// In en, this message translates to:
  /// **'You skipped yesterday — rescue your streak:'**
  String get streakRepairBody;

  /// No description provided for @streakRepairFailed.
  ///
  /// In en, this message translates to:
  /// **'Repair isn\'t possible.'**
  String get streakRepairFailed;

  /// No description provided for @comebackGift.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! +{coins} coins'**
  String comebackGift(int coins);

  /// No description provided for @notificationsOptInTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders?'**
  String get notificationsOptInTitle;

  /// No description provided for @notificationsOptInBody.
  ///
  /// In en, this message translates to:
  /// **'Should we remind you about your daily puzzle and protect your streak? You can change this any time in the settings.'**
  String get notificationsOptInBody;

  /// No description provided for @notificationsOptInAccept.
  ///
  /// In en, this message translates to:
  /// **'Yes, please'**
  String get notificationsOptInAccept;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder, streak warning, comeback'**
  String get notificationChannelDescription;

  /// No description provided for @notificationDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily puzzle is waiting 🧩'**
  String get notificationDailyTitle;

  /// No description provided for @notificationDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Play today\'s challenge!'**
  String get notificationDailyBody;

  /// No description provided for @notificationStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'🔥 Your {streak}-day streak is at risk!'**
  String notificationStreakTitle(int streak);

  /// No description provided for @notificationStreakBody.
  ///
  /// In en, this message translates to:
  /// **'Play today to keep it alive.'**
  String get notificationStreakBody;

  /// No description provided for @notificationComebackTitle.
  ///
  /// In en, this message translates to:
  /// **'Your puzzle misses you 🧩'**
  String get notificationComebackTitle;

  /// No description provided for @notificationComebackBody.
  ///
  /// In en, this message translates to:
  /// **'Come back and pick up a gift!'**
  String get notificationComebackBody;

  /// No description provided for @iapSupporterPack.
  ///
  /// In en, this message translates to:
  /// **'Supporter pack'**
  String get iapSupporterPack;

  /// No description provided for @iapCoinsSmall.
  ///
  /// In en, this message translates to:
  /// **'500 coins'**
  String get iapCoinsSmall;

  /// No description provided for @iapCoinsMedium.
  ///
  /// In en, this message translates to:
  /// **'2,000 coins'**
  String get iapCoinsMedium;

  /// No description provided for @iapCoinsLarge.
  ///
  /// In en, this message translates to:
  /// **'6,000 coins'**
  String get iapCoinsLarge;

  /// No description provided for @iapStarterPack.
  ///
  /// In en, this message translates to:
  /// **'Starter pack'**
  String get iapStarterPack;

  /// No description provided for @iapRename.
  ///
  /// In en, this message translates to:
  /// **'Name change'**
  String get iapRename;

  /// No description provided for @iapNeonTheme.
  ///
  /// In en, this message translates to:
  /// **'Neon theme'**
  String get iapNeonTheme;

  /// Settings action that removes the player's public leaderboard entry
  ///
  /// In en, this message translates to:
  /// **'Delete leaderboard entry'**
  String get settingsLeaderboardDelete;

  /// Subtitle explaining what the delete action removes
  ///
  /// In en, this message translates to:
  /// **'Removes your name and score from the public list'**
  String get settingsLeaderboardDeleteSubtitle;

  /// Title of the confirmation dialog before deleting the leaderboard entry
  ///
  /// In en, this message translates to:
  /// **'Delete your entry?'**
  String get settingsLeaderboardDeleteConfirmTitle;

  /// Body of the confirmation dialog before deleting the leaderboard entry
  ///
  /// In en, this message translates to:
  /// **'Your name and score will be removed from the leaderboard. Your game progress stays untouched. You can enter the leaderboard again at any time.'**
  String get settingsLeaderboardDeleteConfirmBody;

  /// Confirmation that the leaderboard entry was deleted
  ///
  /// In en, this message translates to:
  /// **'Your leaderboard entry was deleted.'**
  String get settingsLeaderboardDeleteDone;

  /// Shown when deleting the leaderboard entry failed
  ///
  /// In en, this message translates to:
  /// **'The entry could not be deleted. Check your connection and try again.'**
  String get settingsLeaderboardDeleteFailed;

  /// Action to report an offensive leaderboard name
  ///
  /// In en, this message translates to:
  /// **'Report this name'**
  String get leaderboardReport;

  /// Button that hides a leaderboard entry for this player
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get leaderboardBlock;

  /// Confirmation after blocking a name
  ///
  /// In en, this message translates to:
  /// **'{name} is hidden for you'**
  String leaderboardBlocked(String name);

  /// Undoes the block
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get leaderboardUndo;

  /// Footer telling the player how many entries are hidden
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} entry hidden by you} other{{count} entries hidden by you}}'**
  String leaderboardBlockedCount(int count);

  /// Restores all blocked entries
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get leaderboardUnblockAll;

  /// Shown when the report mail could not be opened
  ///
  /// In en, this message translates to:
  /// **'Reporting is unavailable right now.'**
  String get leaderboardReportUnavailable;

  /// Shown after the report mail was opened
  ///
  /// In en, this message translates to:
  /// **'Thanks — your report is on its way.'**
  String get leaderboardReportSent;

  /// The rule a player accepts before choosing a public leaderboard name
  ///
  /// In en, this message translates to:
  /// **'Names are public. No insults, no slurs, and nothing that identifies a real person. Names that break this are removed.'**
  String get leaderboardRules;

  /// Button confirming the player accepts the naming rule
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get leaderboardRulesAccept;

  /// Progress line on the achievements screen
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String achievementsUnlockedCount(int unlocked, int total);

  /// Settings section holding the save-data actions
  ///
  /// In en, this message translates to:
  /// **'Saved data'**
  String get settingsSectionData;

  /// Name of a board color theme; the other theme* keys are the same kind
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get themeClassic;

  /// No description provided for @themeFade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get themeFade;

  /// No description provided for @themeNeon.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get themeNeon;

  /// No description provided for @themeOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get themeOcean;

  /// No description provided for @themeWood.
  ///
  /// In en, this message translates to:
  /// **'Wood'**
  String get themeWood;

  /// No description provided for @themeSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get themeSunset;

  /// No description provided for @themeForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get themeForest;

  /// No description provided for @themeAurora.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get themeAurora;

  /// Name of a block skin (how filled cells are drawn); the other skin* keys are the same kind
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get skinClassic;

  /// No description provided for @skinGradient.
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get skinGradient;

  /// No description provided for @skinOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get skinOutline;

  /// No description provided for @skinGlossy.
  ///
  /// In en, this message translates to:
  /// **'Glossy'**
  String get skinGlossy;

  /// No description provided for @skinStripe.
  ///
  /// In en, this message translates to:
  /// **'Stripes'**
  String get skinStripe;

  /// No description provided for @skinBevel.
  ///
  /// In en, this message translates to:
  /// **'Bevel'**
  String get skinBevel;

  /// No description provided for @skinGlow.
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get skinGlow;

  /// No description provided for @skinCrystal.
  ///
  /// In en, this message translates to:
  /// **'Crystal'**
  String get skinCrystal;

  /// Level-track reward label, e.g. 'Ocean theme'
  ///
  /// In en, this message translates to:
  /// **'{name} theme'**
  String rewardThemeName(String name);

  /// Level-track reward label, e.g. 'Gradient skin'
  ///
  /// In en, this message translates to:
  /// **'{name} skin'**
  String rewardSkinName(String name);

  /// Animated block skin: blocks brighten and dim like a heartbeat. Reward for the top 'games played' achievement.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get skinPulse;

  /// Animated block skin: a bright band sweeps over metallic blocks. Reward for the top score achievement.
  ///
  /// In en, this message translates to:
  /// **'Shimmer'**
  String get skinShimmer;

  /// Animated block skin: a swell of light rolls across the board. Reward for the top 'lines cleared' achievement.
  ///
  /// In en, this message translates to:
  /// **'Wave'**
  String get skinWave;

  /// Animated block skin: a warm glow flickers up from the bottom of each block, like embers. Reward for the top combo achievement.
  ///
  /// In en, this message translates to:
  /// **'Ember'**
  String get skinEmber;

  /// Animated block skin: colours cycle through the rainbow. Reward for the top level achievement.
  ///
  /// In en, this message translates to:
  /// **'Prism'**
  String get skinPrism;

  /// Animated block skin: tiny stars twinkle on the blocks. Reward for the top daily-streak achievement.
  ///
  /// In en, this message translates to:
  /// **'Stardust'**
  String get skinStardust;

  /// Animated block skin: a light runs round the edge of each dark block, like a circuit. Reward for the puzzle achievement.
  ///
  /// In en, this message translates to:
  /// **'Circuit'**
  String get skinCircuit;

  /// Animated block skin: rings spread from the middle of each block, like drops on water. Reward for the pieces-placed achievement.
  ///
  /// In en, this message translates to:
  /// **'Ripple'**
  String get skinRipple;

  /// Under an achievement, and in the game-over list: the animated block skin it unlocks.
  ///
  /// In en, this message translates to:
  /// **'Animated skin: {name}'**
  String achievementRewardSkin(String name);

  /// On a locked skin in the skins screen: the achievement that unlocks it (it cannot be bought).
  ///
  /// In en, this message translates to:
  /// **'Achievement reward: {achievement}'**
  String skinsAchievementReward(String achievement);

  /// In the dialog that asks for a leaderboard name after a round. The name is optional.
  ///
  /// In en, this message translates to:
  /// **'Pick a name and your best score goes on the leaderboard. Without a name you keep playing anonymously.'**
  String get namePromptBody;

  /// Under the name field: another player already holds this name. Names are unique.
  ///
  /// In en, this message translates to:
  /// **'This name is already taken. Try another one.'**
  String get nameTaken;

  /// Under the name field: the server could not be asked whether the name is free.
  ///
  /// In en, this message translates to:
  /// **'The name couldn\'t be checked. Are you online? Try again in a moment.'**
  String get nameCheckFailed;

  /// Top of the name dialog: the name the player had was taken by another player first (names chosen before names became unique). Choosing a new one is free.
  ///
  /// In en, this message translates to:
  /// **'{name} now belongs to another player. Pick a new name, free of charge.'**
  String nameLost(String name);

  /// Name of a board theme (pastel pinks and mint); same kind as themeAurora
  ///
  /// In en, this message translates to:
  /// **'Candy'**
  String get themeCandy;

  /// Name of a board theme (lava orange on dark rock)
  ///
  /// In en, this message translates to:
  /// **'Volcano'**
  String get themeVolcano;

  /// Name of a board theme (icy blues)
  ///
  /// In en, this message translates to:
  /// **'Glacier'**
  String get themeGlacier;

  /// Name of a block skin: each block drawn as a grid of little pixels
  ///
  /// In en, this message translates to:
  /// **'Pixel'**
  String get skinPixel;

  /// Name of a block skin: polished stone with veins
  ///
  /// In en, this message translates to:
  /// **'Marble'**
  String get skinMarble;

  /// Name of a block skin: soft and glossy, like a gummy sweet
  ///
  /// In en, this message translates to:
  /// **'Jelly'**
  String get skinJelly;

  /// Name of an animated block skin: liquid sloshing inside each block
  ///
  /// In en, this message translates to:
  /// **'Liquid'**
  String get skinLiquid;

  /// Name of an animated block skin: bubbles rising like in a soda
  ///
  /// In en, this message translates to:
  /// **'Fizz'**
  String get skinFizz;

  /// Name of an animated block skin: swirling, glowing energy
  ///
  /// In en, this message translates to:
  /// **'Plasma'**
  String get skinPlasma;

  /// Title of the screen (and home menu button) where the player picks a board theme and a block skin; both together are the designs
  ///
  /// In en, this message translates to:
  /// **'Designs'**
  String get designsTitle;

  /// Snackbar: the player tried to buy a design but has too few diamonds
  ///
  /// In en, this message translates to:
  /// **'Not enough diamonds.'**
  String get designsNotEnoughDiamonds;

  /// Short label on a design the player already has
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get designsOwned;

  /// Short label (one word if possible) on a skin that only an achievement unlocks
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get designsAchievementOnly;

  /// Short label (one word if possible) on a design that only comes with the supporter pack
  ///
  /// In en, this message translates to:
  /// **'Supporter'**
  String get designsSupporterOnly;

  /// Badge over the big board preview while the player looks at a design they don't own yet
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get designsPreview;

  /// Button: opens the diamond section of the shop
  ///
  /// In en, this message translates to:
  /// **'Get diamonds'**
  String get designsGetDiamonds;

  /// Shop section heading: one design a day is cheaper
  ///
  /// In en, this message translates to:
  /// **'Deal of the day'**
  String get shopDealTitle;

  /// Shop section heading
  ///
  /// In en, this message translates to:
  /// **'Animated skins'**
  String get shopAnimatedSkins;

  /// Shop section heading: three new themes and three new skins
  ///
  /// In en, this message translates to:
  /// **'New designs'**
  String get shopNewDesigns;

  /// Shop section heading (the premium currency)
  ///
  /// In en, this message translates to:
  /// **'Diamonds'**
  String get shopDiamonds;

  /// Shop section heading: supporter pack, starter pack and single items
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get shopPacks;

  /// Small badge on the biggest (cheapest per unit) shop product
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get shopBestValue;

  /// Under a diamond pack in the shop: what diamonds are for
  ///
  /// In en, this message translates to:
  /// **'For animated skins and the new designs.'**
  String get shopDiamondsBlurb;

  /// Under a coin pack in the shop: what coins are for
  ///
  /// In en, this message translates to:
  /// **'For themes, skins and boosters.'**
  String get shopCoinsBlurb;

  /// Under the Neon theme product in the shop
  ///
  /// In en, this message translates to:
  /// **'Unlocks the Neon theme right away.'**
  String get shopNeonBlurb;

  /// Under the name-change product in the shop
  ///
  /// In en, this message translates to:
  /// **'Change your leaderboard name.'**
  String get shopRenameBlurb;

  /// Small badge on the time-limited starter pack; h = hours
  ///
  /// In en, this message translates to:
  /// **'{hours} h left'**
  String shopHoursLeft(int hours);

  /// Under the deal of the day: countdown to the next one; time looks like 7h 12m
  ///
  /// In en, this message translates to:
  /// **'New deal in {time}'**
  String shopNewDealIn(String time);

  /// Snackbar after buying a design; name is e.g. Candy theme
  ///
  /// In en, this message translates to:
  /// **'{name} unlocked!'**
  String shopDesignUnlocked(String name);

  /// Title of the quests-and-achievements screen and its home menu button; quests are daily, weekly and monthly goals
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get questsTitle;

  /// Section heading: the daily quests
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get questsDaily;

  /// Section heading: the weekly quests
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get questsWeekly;

  /// Section heading: the monthly quests
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get questsMonthly;

  /// Countdown until a new set of quests; time looks like 7h 12m or 3d 5h
  ///
  /// In en, this message translates to:
  /// **'New quests in {time}'**
  String questsNewIn(String time);

  /// Short label before a diamond amount: finishing every quest of the section pays these diamonds
  ///
  /// In en, this message translates to:
  /// **'Bonus for all'**
  String get questsBonus;

  /// Short label: every quest of the section is done and its diamond bonus was paid
  ///
  /// In en, this message translates to:
  /// **'Bonus earned'**
  String get questsBonusEarned;

  /// Quest (the number needed is shown in a progress bar, e.g. 1 / 3)
  ///
  /// In en, this message translates to:
  /// **'Play rounds'**
  String get questRounds;

  /// Quest (the number needed is shown in a progress bar)
  ///
  /// In en, this message translates to:
  /// **'Clear lines'**
  String get questLines;

  /// Quest (the number needed is shown in a progress bar)
  ///
  /// In en, this message translates to:
  /// **'Place pieces'**
  String get questPieces;

  /// Quest: complete the daily challenge (on one or several days; shown in a progress bar)
  ///
  /// In en, this message translates to:
  /// **'Play the daily challenge'**
  String get questDailyChallenge;

  /// Quest: puzzle levels solved for the first time
  ///
  /// In en, this message translates to:
  /// **'Solve new puzzle levels'**
  String get questPuzzles;

  /// Quest: play on several different days of the week or month
  ///
  /// In en, this message translates to:
  /// **'Play on different days'**
  String get questDays;

  /// Quest: days on which every daily quest was done
  ///
  /// In en, this message translates to:
  /// **'Finish all daily quests'**
  String get questDailySets;

  /// Game over / reward line: every daily quest is done, the diamond bonus follows
  ///
  /// In en, this message translates to:
  /// **'All daily quests done!'**
  String get questsSetDaily;

  /// Same for the weekly quests
  ///
  /// In en, this message translates to:
  /// **'All weekly quests done!'**
  String get questsSetWeekly;

  /// Same for the monthly quests
  ///
  /// In en, this message translates to:
  /// **'All monthly quests done!'**
  String get questsSetMonthly;

  /// Leaderboard tab: the ranking by best score in the endless mode
  ///
  /// In en, this message translates to:
  /// **'High score'**
  String get leaderboardTabScore;

  /// Leaderboard tab: the ranking by total stars earned in the puzzle mode
  ///
  /// In en, this message translates to:
  /// **'Puzzle stars'**
  String get leaderboardTabPuzzle;

  /// Footer under the puzzle ranking
  ///
  /// In en, this message translates to:
  /// **'Your puzzle stars are submitted automatically.'**
  String get leaderboardPuzzleAutoSubmit;

  /// Footer under the puzzle ranking while the player's stars are not uploaded yet
  ///
  /// In en, this message translates to:
  /// **'Your puzzle stars ({stars}) are being submitted …'**
  String leaderboardPuzzleSubmitting(int stars);

  /// Heading over the three stars of the Daily Challenge: score marks that earn one, two or three stars today
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get dailyGoalTitle;

  /// One star mark of today's goal; points is a formatted number, always in the thousands (1,500 / 3,000 / 5,000)
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String dailyGoalPoints(String points);

  /// Game over after the Daily: the streak reached a milestone and a chest of diamonds was opened; the diamond amount follows
  ///
  /// In en, this message translates to:
  /// **'Streak chest opened!'**
  String get dailyChestOpened;

  /// Daily screen: the next chest of diamonds comes when the Daily streak reaches this many days; the diamond amount follows
  ///
  /// In en, this message translates to:
  /// **'Next chest: streak day {day}'**
  String dailyNextChest(int day);

  /// Daily screen, top: what the Daily Challenge is and what it brings
  ///
  /// In en, this message translates to:
  /// **'Everyone plays the same board today, and your first round counts. Reach the star marks for extra coins, keep your streak for diamond chests, and see where you rank today.'**
  String get dailyExplainer;

  /// Game over after the Daily: the player's place in today's Daily ranking, out of all players today
  ///
  /// In en, this message translates to:
  /// **'Place {rank} of {total} today'**
  String dailyRank(int rank, int total);

  /// Under the Daily place when the player has no leaderboard name yet
  ///
  /// In en, this message translates to:
  /// **'Choose a name to appear in the ranking.'**
  String get dailyRankNeedsName;

  /// Button on the Daily screen: opens today's Daily ranking
  ///
  /// In en, this message translates to:
  /// **'Today\'s ranking'**
  String get dailyRankingButton;

  /// Leaderboard tab: the ranking of today's Daily Challenge; keep it short
  ///
  /// In en, this message translates to:
  /// **'Today\'s Daily'**
  String get leaderboardTabDaily;

  /// Footer under today's Daily ranking
  ///
  /// In en, this message translates to:
  /// **'Same board for everyone, first round counts. A new ranking every day.'**
  String get leaderboardDailyFooter;

  /// Notification text on a day whose Daily opens a streak chest of diamonds; drawn by the phone, so the emoji stays
  ///
  /// In en, this message translates to:
  /// **'Play today\'s Daily to open your streak chest: {diamonds} 💎'**
  String notificationChestBody(int diamonds);

  /// Name of a Halloween board theme (pumpkin orange, purple, slime green on black); same kind as themeCandy
  ///
  /// In en, this message translates to:
  /// **'Pumpkin'**
  String get themePumpkin;

  /// Name of the winter event board theme (snow white, holly red, fir green, candle gold on a winter night); same kind as themePumpkin
  ///
  /// In en, this message translates to:
  /// **'Christmas Night'**
  String get themeXmas;

  /// Banner on the home screen during the winter event (1 Dec to 14 Jan): its name, as in the Play Store event card
  ///
  /// In en, this message translates to:
  /// **'Winter with the Qubbies'**
  String get winterTitle;

  /// Home banner, winter event: finishing a run today opens the gift calendar's next door; door is its number (1 to 12)
  ///
  /// In en, this message translates to:
  /// **'Finish a run today to open door {door} of 12.'**
  String winterBannerNext(int door);

  /// Home banner, winter event: today's calendar door is already open; the next opens after the next run on another day
  ///
  /// In en, this message translates to:
  /// **'Today\'s door is open. The next one opens tomorrow.'**
  String get winterBannerTomorrow;

  /// Home banner, winter event: all twelve calendar doors are open, so the winter look and the Qubbies' winter hat stay for good
  ///
  /// In en, this message translates to:
  /// **'All 12 doors are open: the look and the hat are yours.'**
  String get winterBannerDone;

  /// Title of the winter event's gift calendar screen (12 doors, like an advent calendar)
  ///
  /// In en, this message translates to:
  /// **'Gift calendar'**
  String get winterCalendarTitle;

  /// Gift calendar screen, top: how it works. The date is the event's last day (kWinterEventLastDay); no video is ever needed
  ///
  /// In en, this message translates to:
  /// **'Every day you finish a run opens the next door, and none is lost on a day you don\'t play. Open all 12 and the look and the winter hat are yours for good. Until January 14, all free, no video.'**
  String get winterCalendarIntro;

  /// Gift calendar: label on the door the next finished run opens today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get winterDoorToday;

  /// Gift calendar: label on the next door when today's is already open
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get winterDoorTomorrow;

  /// Gift calendar, last door: besides diamonds it keeps the winter look and the Qubbies' winter hat for good
  ///
  /// In en, this message translates to:
  /// **'Look + hat'**
  String get winterGiftKeep;

  /// Gift calendar: button that puts the winter board look on
  ///
  /// In en, this message translates to:
  /// **'Wear the winter look'**
  String get winterWearLook;

  /// Gift calendar: in place of the button while the winter look is on
  ///
  /// In en, this message translates to:
  /// **'Winter look on'**
  String get winterLookOn;

  /// Qubbies screen: switch for the winter hat every Qubbie wears during the winter event (and after it, for whoever opened all 12 doors)
  ///
  /// In en, this message translates to:
  /// **'Winter hat'**
  String get winterHat;

  /// Game over: this run opened a door of the winter gift calendar; the coins or diamonds inside follow
  ///
  /// In en, this message translates to:
  /// **'Door {door} opened!'**
  String winterDoorOpened(int door);

  /// Game over: the run opened the twelfth and last door, so the winter look and the winter hat stay for good
  ///
  /// In en, this message translates to:
  /// **'The look and the hat are yours for good!'**
  String get winterKeptForGood;

  /// Name of an animated Halloween block skin: each block is a little floating ghost with blinking eyes
  ///
  /// In en, this message translates to:
  /// **'Ghost'**
  String get skinGhost;

  /// Heading of the Halloween event in the shop and on the home banner
  ///
  /// In en, this message translates to:
  /// **'Halloween'**
  String get halloweenTitle;

  /// Home banner and shop section during the Halloween event; the theme and skin names match themePumpkin and skinGhost
  ///
  /// In en, this message translates to:
  /// **'Pumpkin theme and ghost skin — only in October.'**
  String get halloweenBody;

  /// Short label on a Halloween design outside October, when it cannot be bought
  ///
  /// In en, this message translates to:
  /// **'Back in October'**
  String get designsBackInOctober;

  /// Shop section heading: voluntary reward videos that pay gold or diamonds, three a day each
  ///
  /// In en, this message translates to:
  /// **'Free bonus'**
  String get shopFreeTitle;

  /// Button: play a voluntary reward video for the gold or diamonds shown above it
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get shopFreeWatch;

  /// Under a reward video: how many of today's videos are still open, e.g. Today: 2/3
  ///
  /// In en, this message translates to:
  /// **'Today: {left}/{total}'**
  String shopFreeToday(int left, int total);

  /// Under a reward video once today's three are used up
  ///
  /// In en, this message translates to:
  /// **'Back tomorrow'**
  String get shopFreeTomorrow;

  /// Tab on the designs screen: small extras drawn on top of the blocks (cobweb, crown…), for any skin
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get designsAccessories;

  /// Tab on the designs screen: how cleared blocks burst
  ///
  /// In en, this message translates to:
  /// **'Explosions'**
  String get designsBursts;

  /// Accessory option: no accessory on the blocks
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get accessoryNone;

  /// Accessory: a spider web in the corner of a block
  ///
  /// In en, this message translates to:
  /// **'Cobweb'**
  String get accessoryCobweb;

  /// Accessory: snow lying on top of a block
  ///
  /// In en, this message translates to:
  /// **'Snow cap'**
  String get accessorySnowCap;

  /// Accessory: a small gold crown on a block
  ///
  /// In en, this message translates to:
  /// **'Crown'**
  String get accessoryCrown;

  /// Accessory: a small flower on a block
  ///
  /// In en, this message translates to:
  /// **'Flower'**
  String get accessoryFlower;

  /// Accessory: shiny glints on a block
  ///
  /// In en, this message translates to:
  /// **'Sparkle'**
  String get accessorySparkle;

  /// Accessory: a drop of water running down a block
  ///
  /// In en, this message translates to:
  /// **'Dewdrop'**
  String get accessoryDewdrop;

  /// Explosion style: the original burst of dots, the free default
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get burstClassic;

  /// Explosion style: colourful paper confetti
  ///
  /// In en, this message translates to:
  /// **'Confetti'**
  String get burstConfetti;

  /// Explosion style: rising embers
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get burstFire;

  /// Explosion style: square pixel shards
  ///
  /// In en, this message translates to:
  /// **'Pixels'**
  String get burstPixels;

  /// Explosion style: spinning stars
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get burstStars;

  /// Explosion style: soap bubbles drifting up
  ///
  /// In en, this message translates to:
  /// **'Bubbles'**
  String get burstBubbles;

  /// Share text after a new endless best score; {score} is the formatted score
  ///
  /// In en, this message translates to:
  /// **'My new Qubble record: {score} points! Can you beat it?'**
  String bestShareText(String score);

  /// First-launch question whether usage statistics and crash reports may be sent (consent under GDPR / TDDDG)
  ///
  /// In en, this message translates to:
  /// **'Statistics and crash reports'**
  String get statsConsentTitle;

  /// Body of the statistics consent question: what is sent, to whom, why, and that it can be changed in the settings
  ///
  /// In en, this message translates to:
  /// **'May Qubble send usage statistics (such as rounds played and device model) and crash reports to Google Firebase? They show where the game crashes and what needs improving. Your leaderboard name is never included. You can change this at any time in the settings.'**
  String get statsConsentBody;

  /// Consent button: allow statistics and crash reports
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get statsConsentAccept;

  /// Consent button: refuse statistics and crash reports; must read as plainly as the accept button
  ///
  /// In en, this message translates to:
  /// **'Don\'t allow'**
  String get statsConsentDecline;

  /// Settings switch for usage statistics and crash reports
  ///
  /// In en, this message translates to:
  /// **'Statistics & crash reports'**
  String get settingsStats;

  /// Subtitle of the statistics switch
  ///
  /// In en, this message translates to:
  /// **'Sent to Google Firebase only if you allow it'**
  String get settingsStatsSubtitle;

  /// Settings entry that opens the open-source licenses page
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get settingsLicenses;

  /// Leaderboard: name on the player's own pinned row (with place and score) when they have not chosen a name
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get leaderboardYou;

  /// Achievements: what the level category counts, shown above its progress bar (e.g. 'Player level 12 / 16')
  ///
  /// In en, this message translates to:
  /// **'Player level'**
  String get achievementMetricLevel;

  /// Achievements: what the puzzle category counts, shown above its progress bar (e.g. 'Puzzles solved 12 / 15')
  ///
  /// In en, this message translates to:
  /// **'Puzzles solved'**
  String get achievementMetricPuzzles;

  /// Tab on the designs screen: how a cleared row dissolves on the blocks themselves (cut by a laser, burnt, frozen, struck by lightning) — separate from the explosions
  ///
  /// In en, this message translates to:
  /// **'Row effects'**
  String get designsClearEffects;

  /// Row effect: the free default, a quick flash and the blocks shrink away
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get clearEffectClassic;

  /// Row effect: a laser beam cuts the row and the blocks fall apart in halves
  ///
  /// In en, this message translates to:
  /// **'Laser'**
  String get clearEffectLaser;

  /// Row effect: the row catches fire and burns down to embers (different from the 'Fire' explosion)
  ///
  /// In en, this message translates to:
  /// **'Blaze'**
  String get clearEffectBlaze;

  /// Row effect: the blocks freeze and shatter into ice shards
  ///
  /// In en, this message translates to:
  /// **'Frost'**
  String get clearEffectFrost;

  /// Row effect: a lightning bolt runs through the row and the blocks crumble
  ///
  /// In en, this message translates to:
  /// **'Lightning'**
  String get clearEffectLightning;

  /// Name of the pets, a made-up word: small block creatures that sit on the board. Button on the home screen and title of their screen. Keep it as it is.
  ///
  /// In en, this message translates to:
  /// **'Qubbies'**
  String get petsTitle;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Kiki'**
  String get petNameKiki;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Bit'**
  String get petNameBit;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Glim'**
  String get petNameGlim;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Frosti'**
  String get petNameFrosti;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Optik'**
  String get petNameOptik;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Zapp'**
  String get petNameZapp;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Funki'**
  String get petNameFunki;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Prisma'**
  String get petNamePrisma;

  /// A pet's name. The same in every language unless it reads badly
  ///
  /// In en, this message translates to:
  /// **'Pyra'**
  String get petNamePyra;

  /// One sentence that says what a Qubbie (a pet) does in the game
  ///
  /// In en, this message translates to:
  /// **'A Qubbie sits on your board and flies along every line you clear.'**
  String get petsIntro;

  /// Shown before the player has a pet: the free first egg is offered once run number {run} is finished (always 3)
  ///
  /// In en, this message translates to:
  /// **'Your first egg comes after run {run} — free.'**
  String petsFirstEggAfter(int run);

  /// Heading over three eggs after a run: the player picks one of three free pets
  ///
  /// In en, this message translates to:
  /// **'Choose your first Qubbie'**
  String get petChooseTitle;

  /// Under the three eggs: the pet costs nothing, comes out of its egg while the player keeps playing and then sits on the board in every run
  ///
  /// In en, this message translates to:
  /// **'Free. It hatches while you play, then it plays along.'**
  String get petChooseBody;

  /// Next to an egg and its progress (for example 4 / 10): every cleared line brings it closer to hatching
  ///
  /// In en, this message translates to:
  /// **'Clear lines to hatch the egg.'**
  String get petEggHint;

  /// After a run: the egg has opened. {name} is the pet's name (Kiki, Funki, ...)
  ///
  /// In en, this message translates to:
  /// **'{name} has hatched!'**
  String petHatchedTitle(String name);

  /// Under the hatched pet: from the next run on it sits on the board and flies along cleared lines
  ///
  /// In en, this message translates to:
  /// **'It plays along from now on.'**
  String get petHatchedBody;

  /// Short status on a pet's card: bought, but its egg has not opened yet
  ///
  /// In en, this message translates to:
  /// **'In the egg'**
  String get petInEgg;

  /// What a premium pet does: when it flies along a cleared row, the row dissolves with an effect only this pet has (fire, frost, lightning ...). 'Row effect' as on the designs screen
  ///
  /// In en, this message translates to:
  /// **'Brings its own row effect'**
  String get petEffectOwn;

  /// What a starter pet does: it flies along a cleared row with the row effect the player has chosen on the designs screen
  ///
  /// In en, this message translates to:
  /// **'Flies with your row effect'**
  String get petEffectYours;

  /// Under a pet's level bar: it gains experience with every line cleared while it is the active pet
  ///
  /// In en, this message translates to:
  /// **'Grows with every line you clear together.'**
  String get petGrows;

  /// Banner over the board when a move empties the whole board. Shown in capitals, with the bonus points on a line below it
  ///
  /// In en, this message translates to:
  /// **'All clear!'**
  String get allClearBanner;

  /// Game header label, in place of the best score, on a Daily a friend shared: their score, which this run tries to beat. In capitals like the other header labels
  ///
  /// In en, this message translates to:
  /// **'TO BEAT'**
  String get gameBeatLabel;

  /// Game over of a Daily a friend shared: this run scored more than they did; {score} is their score, formatted
  ///
  /// In en, this message translates to:
  /// **'You beat {score} points!'**
  String dailyBeatWon(String score);

  /// Game over of a Daily a friend shared: this run did not score more than they did; {score} is their score, formatted
  ///
  /// In en, this message translates to:
  /// **'The score to beat was {score} points.'**
  String dailyBeatMissed(String score);

  /// Main menu: a text button under the tiles that shares an invitation (a line about the game and the Play link). Nobody gets a reward for it
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get homeInviteFriends;

  /// First line of the invitation shared from the main menu; the Play link follows on its own line
  ///
  /// In en, this message translates to:
  /// **'Play Qubble with me! A block puzzle with a new challenge every day.'**
  String get inviteShareText;

  /// Snackbar when the device has no share menu (a browser) and the invitation went to the clipboard instead
  ///
  /// In en, this message translates to:
  /// **'Invitation copied to the clipboard'**
  String get inviteCopied;

  /// Feedback screen, until the one-time feedback reward is paid. The app only sees the mail app open, not the send
  ///
  /// In en, this message translates to:
  /// **'Thank-you for your first feedback: {coins} coins, once. You get them as soon as your mail app (or GitHub) opens with your message — the game can\'t see whether you send it.'**
  String feedbackRewardNote(String coins);

  /// Snackbar when the mail app opened and the one-time feedback reward was paid
  ///
  /// In en, this message translates to:
  /// **'Thanks! {coins} coins for you. Just send the message.'**
  String feedbackThanksReward(String coins);
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'af',
    'ar',
    'az',
    'bg',
    'bn',
    'bs',
    'ca',
    'cs',
    'da',
    'de',
    'el',
    'en',
    'es',
    'et',
    'fi',
    'fil',
    'fr',
    'gu',
    'he',
    'hi',
    'hr',
    'hu',
    'id',
    'it',
    'ja',
    'kk',
    'kn',
    'ko',
    'lt',
    'lv',
    'mk',
    'ml',
    'mr',
    'ms',
    'nb',
    'ne',
    'nl',
    'pa',
    'pl',
    'pt',
    'ro',
    'sk',
    'sl',
    'sq',
    'sr',
    'sv',
    'sw',
    'ta',
    'te',
    'th',
    'tr',
    'uk',
    'ur',
    'uz',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return L10nZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'af':
      return L10nAf();
    case 'ar':
      return L10nAr();
    case 'az':
      return L10nAz();
    case 'bg':
      return L10nBg();
    case 'bn':
      return L10nBn();
    case 'bs':
      return L10nBs();
    case 'ca':
      return L10nCa();
    case 'cs':
      return L10nCs();
    case 'da':
      return L10nDa();
    case 'de':
      return L10nDe();
    case 'el':
      return L10nEl();
    case 'en':
      return L10nEn();
    case 'es':
      return L10nEs();
    case 'et':
      return L10nEt();
    case 'fi':
      return L10nFi();
    case 'fil':
      return L10nFil();
    case 'fr':
      return L10nFr();
    case 'gu':
      return L10nGu();
    case 'he':
      return L10nHe();
    case 'hi':
      return L10nHi();
    case 'hr':
      return L10nHr();
    case 'hu':
      return L10nHu();
    case 'id':
      return L10nId();
    case 'it':
      return L10nIt();
    case 'ja':
      return L10nJa();
    case 'kk':
      return L10nKk();
    case 'kn':
      return L10nKn();
    case 'ko':
      return L10nKo();
    case 'lt':
      return L10nLt();
    case 'lv':
      return L10nLv();
    case 'mk':
      return L10nMk();
    case 'ml':
      return L10nMl();
    case 'mr':
      return L10nMr();
    case 'ms':
      return L10nMs();
    case 'nb':
      return L10nNb();
    case 'ne':
      return L10nNe();
    case 'nl':
      return L10nNl();
    case 'pa':
      return L10nPa();
    case 'pl':
      return L10nPl();
    case 'pt':
      return L10nPt();
    case 'ro':
      return L10nRo();
    case 'sk':
      return L10nSk();
    case 'sl':
      return L10nSl();
    case 'sq':
      return L10nSq();
    case 'sr':
      return L10nSr();
    case 'sv':
      return L10nSv();
    case 'sw':
      return L10nSw();
    case 'ta':
      return L10nTa();
    case 'te':
      return L10nTe();
    case 'th':
      return L10nTh();
    case 'tr':
      return L10nTr();
    case 'uk':
      return L10nUk();
    case 'ur':
      return L10nUr();
    case 'uz':
      return L10nUz();
    case 'vi':
      return L10nVi();
    case 'zh':
      return L10nZh();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
