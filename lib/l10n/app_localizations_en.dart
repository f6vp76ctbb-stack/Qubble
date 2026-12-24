// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Qubble';

  @override
  String get commonPlay => 'Play';

  @override
  String get commonLater => 'Later';

  @override
  String get commonNotNow => 'Not now';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonBuy => 'Buy';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCollect => 'Collect';

  @override
  String get nameNewName => 'New name';

  @override
  String get nameFieldLabel => 'Name';

  @override
  String get piggyFullTitle => 'Piggy bank is full!';

  @override
  String get piggyKeepSaving => 'Keep saving';

  @override
  String piggyProgress(int coins, int capacity) {
    return '$coins of $capacity collected.';
  }

  @override
  String get homeContinueRun => 'Continue';

  @override
  String get homeVideo => 'Video';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonHome => 'Home';

  @override
  String get commonScore => 'SCORE';

  @override
  String get commonBest => 'BEST';

  @override
  String commonLevelShort(int level) {
    return 'Level $level';
  }

  @override
  String get homeNewRun => 'Start a new run';

  @override
  String get homeBackToExit => 'Press back again to exit';

  @override
  String get homeEnableLeaderboard => 'Join the leaderboard';

  @override
  String get homeBestScore => 'BEST SCORE';

  @override
  String get homeDailyChallenge => 'Daily Challenge';

  @override
  String get homeDailyOpenToday => 'Open today';

  @override
  String homeDailyNextIn(String time) {
    return 'Next daily in $time';
  }

  @override
  String homeDailyStreakDays(int streak) {
    return '$streak-day streak';
  }

  @override
  String get homeLeaderboard => 'Leaderboard';

  @override
  String get homePuzzleMode => 'Puzzle Mode';

  @override
  String get homeHowToPlay => 'How to play Qubble';

  @override
  String get homeWeekendBonus => 'Weekend: double coins!';

  @override
  String homeNextUnlock(int level, String name) {
    return 'Level $level: $name';
  }

  @override
  String homeXpProgress(int xp, int goal) {
    return '$xp / $goal XP';
  }

  @override
  String get nameChangeTitle => 'Change name';

  @override
  String get nameChangeExplainer =>
      'Your name is your leaderboard identity, so it is fixed. You can buy a one-time name change.';

  @override
  String get nameChangeAfterPurchase =>
      'After the purchase, tap your name again to change it.';

  @override
  String get nameJoinedLeaderboard => 'You\'re on the leaderboard now.';

  @override
  String nameProblemTooShort(int min) {
    return 'At least $min characters.';
  }

  @override
  String nameProblemTooLong(int max) {
    return 'At most $max characters.';
  }

  @override
  String get nameProblemInvalidCharacters =>
      'Latin letters (A–Z, accents allowed), numbers, spaces, _ and - only.';

  @override
  String get nameProblemOffensive => 'Please pick a different name.';

  @override
  String get piggyTitle => 'Piggy bank';

  @override
  String get piggyFillingHint =>
      'Your piggy bank fills up while you clear rows.';

  @override
  String get piggyOpenNow => 'Open now';

  @override
  String get piggyVideoHint =>
      'Open it with a bonus video whenever you like and collect what\'s inside.';

  @override
  String piggyFullVideo(int coins) {
    return 'Watch a bonus video and collect $coins coins.';
  }

  @override
  String get gameNewPiecesVideo => 'New pieces (video)';

  @override
  String get gameTapBoardCell => 'Tap a cell on the board';

  @override
  String get gameDailyChallengeLabel => 'DAILY CHALLENGE';

  @override
  String get gameOver => 'Game Over';

  @override
  String gameBombNeedsCoins(String missing) {
    return 'You need $missing more coins for the bomb.';
  }

  @override
  String get gameBombNotHere => 'The bomb doesn\'t work here right now.';

  @override
  String gameNeedsCoins(String missing) {
    return 'You need $missing more coins for that.';
  }

  @override
  String get gameNotRightNow => 'Not possible right now.';

  @override
  String get gameRunSaved => 'Run saved — \"Continue\" in the menu.';

  @override
  String get gameOverNoFit => 'None of your pieces fit on the board any more.';

  @override
  String get gameOverNoFitNoRotations =>
      'None of your pieces fit — and the rotations are used up.';

  @override
  String get gameStarterOfferUnavailable => 'Not available right now';

  @override
  String gameStarterOfferPrice(String price) {
    return '$price — get it';
  }

  @override
  String gameComboMultiplier(int combo) {
    return 'COMBO x$combo';
  }

  @override
  String gameAchievementUnlocked(String title) {
    return 'Achievement: $title';
  }

  @override
  String get gameBestSubmitted => 'New best — submitted';

  @override
  String get gameReviveFor => 'Keep playing · ';

  @override
  String gameRewardUnlocked(String name) {
    return 'Unlocked: $name';
  }

  @override
  String get gameStarterOfferTitle => 'Starter pack';

  @override
  String gameOverPoints(int score) {
    return '$score points';
  }

  @override
  String get gameNewRecord => 'New record!';

  @override
  String gameStreakDays(int streak) {
    return '$streak-day streak';
  }

  @override
  String get gameDoubleCoins => 'Double coins';

  @override
  String get gameDoubleDaily => 'Double daily reward';

  @override
  String get gamePlayAgain => 'Play again';

  @override
  String gameLevelReached(int level) {
    return 'Reached level $level!';
  }

  @override
  String gameLevelsGained(int count, int level) {
    return 'Gained $count levels — level $level!';
  }

  @override
  String get gameStarterOfferReward => '1200 coins + Wood theme';

  @override
  String gameStarterOfferTimeLeft(int hours) {
    return 'Only $hours h left — one time!';
  }

  @override
  String get boosterUndo => 'Undo';

  @override
  String get boosterSwap => 'Swap';

  @override
  String get boosterBomb => 'Bomb';

  @override
  String get boosterNoRotationsLeft =>
      'No rotations left — clear rows to recharge!';

  @override
  String get onboardingDragPiece => 'Drag a block onto the grid';

  @override
  String get onboardingFillLine => 'Fill a whole row or column';

  @override
  String get onboardingLinesClear => 'Full lines dissolve — points!';

  @override
  String get coachHintCombo => 'Combo! Clear again within 3 moves to keep it';

  @override
  String get coachHintFever => 'FEVER! Double points while it glows';

  @override
  String get coachHintTurnHow =>
      'Tap a piece to turn it — or hold it and tap with a second finger';

  @override
  String get coachHintRotation =>
      'Each piece you turn uses one rotation — then it turns freely';

  @override
  String get coachHintBooster => 'Tip: you can use boosters down below';

  @override
  String get coachHintStrategy =>
      'Tip: not every line at once — keep room for big pieces';

  @override
  String get dailyStreakLabel => 'Streak';

  @override
  String get dailyBestLabel => 'Daily best';

  @override
  String dailyHistoryNote(int days) {
    return 'The last $days days are kept.';
  }

  @override
  String dailyDayPlayed(int day) {
    return '$day. played';
  }

  @override
  String dailyDayMissed(int day) {
    return '$day. not played';
  }

  @override
  String get homeDailyCalendar => 'Calendar';

  @override
  String get dailyShareButton => 'Share result';

  @override
  String dailyShareHeadline(String date) {
    return 'Qubble Daily $date';
  }

  @override
  String dailyShareStats(String score, int combo) {
    return '$score points · best combo x$combo';
  }

  @override
  String dailySharePlay(String url) {
    return 'Play: $url';
  }

  @override
  String gameComboMovesLeft(int moves) {
    return 'Combo: $moves moves left';
  }

  @override
  String get dailyShareCopied => 'Result copied to the clipboard';

  @override
  String get adNotAvailable =>
      'No video available right now — try again in a moment';

  @override
  String get howToPlaySpeedTitle => 'Speed bonus';

  @override
  String get howToPlaySpeedBody =>
      'Placing quickly adds up to 30 % to a clear. The bonus fades between 1.5 and 4 seconds and is capped, so being fast pays off without deciding the game — a careful slow run can still beat a hasty quick one.';

  @override
  String gameSpeedBonus(int percent) {
    return '+$percent%';
  }

  @override
  String gameSpeedBonusSemantics(int percent) {
    return 'Speed bonus $percent percent';
  }

  @override
  String get iapDiamondsSmall => '100 diamonds';

  @override
  String get iapDiamondsMedium => '350 diamonds';

  @override
  String get iapDiamondsLarge => '1,000 diamonds';

  @override
  String get howToPlayTitle => 'How to play Qubble';

  @override
  String get howToPlayIntroHeadline =>
      'Easy to start.\nRewards planning ahead.';

  @override
  String get howToPlayIntroBody =>
      'Keep the board clear and beat your best score.';

  @override
  String get howToPlayIntroSemantics =>
      'Goal of the game. Keep the board clear and beat your best score.';

  @override
  String get howToPlayDragTitle => 'Drag & place';

  @override
  String get howToPlayDragBody =>
      'Drag one of the three pieces onto free cells. Once all three are used, you get three new ones automatically.';

  @override
  String get howToPlayClearTitle => 'Clear lines';

  @override
  String get howToPlayClearBody =>
      'Fill a complete row or column. Full lines dissolve and make room for your next move.';

  @override
  String get howToPlayTurnTitle => 'Turn pieces';

  @override
  String get howToPlayTurnBody =>
      'Tap a piece in the tray to turn it. While you hold a piece, tap the screen with a second finger to turn it in your hand. Turning a piece uses one rotation; after that it turns as often as you like until you place it. Every move that clears lines gives one rotation back, up to three. In your first two levels turning is free, except in the Daily Challenge.';

  @override
  String get howToPlayComboTitle => 'Chain combos';

  @override
  String get howToPlayComboBody =>
      'Clear another line within three moves. Every further combo raises your score multiplier. The combo counts moves, not seconds, so it never runs out while you think.';

  @override
  String get howToPlayFeverTitle => 'Trigger fever';

  @override
  String get howToPlayFeverBody =>
      'Clears fill the fever meter. Once it\'s full, the next burst counts double — plan big clears ahead.';

  @override
  String get howToPlayBoosterTitle => 'Use boosters wisely';

  @override
  String get howToPlayBoosterBody =>
      'Boosters rescue tight runs. You can also tap a piece in the tray to rotate it.';

  @override
  String get howToPlayDailyTitle => 'Daily & streak';

  @override
  String get howToPlayDailyBody =>
      'The daily challenge uses the same pieces for everyone. Play every day to grow your streak and bonus.';

  @override
  String get howToPlayPiggyTitle => 'Fill the piggy bank';

  @override
  String get howToPlayPiggyVideoBody =>
      'Every cleared line fills your piggy bank. Open it with a bonus video to collect the coins.';

  @override
  String get leaderboardTitle => 'Leaderboard';

  @override
  String get leaderboardUnreachable =>
      'Leaderboard unavailable.\nTry again with an internet connection.';

  @override
  String get leaderboardEmpty => 'No entries yet.\nBe the first!';

  @override
  String leaderboardSubmitting(int score) {
    return 'Your best score ($score) is being submitted …';
  }

  @override
  String get leaderboardAutoSubmit =>
      'Your best score is submitted automatically.';

  @override
  String get puzzleModeTitle => 'Puzzle Mode';

  @override
  String puzzleLevelTitle(int level) {
    return 'Puzzle $level';
  }

  @override
  String puzzleMoveCounter(int moves, int target) {
    return 'Moves: $moves   •   Target: $target for 3 stars';
  }

  @override
  String get puzzleSolved => 'Solved!';

  @override
  String get puzzleLeaveTitle => 'Leave the puzzle?';

  @override
  String get puzzleLeaveBody => 'Your progress in this puzzle will be lost.';

  @override
  String get puzzleKeepPlaying => 'Keep playing';

  @override
  String get puzzleLeave => 'Leave';

  @override
  String get puzzleStuckTitle => 'Stuck';

  @override
  String get puzzleRestart => 'Restart';

  @override
  String get commonActive => 'Active';

  @override
  String get commonRestore => 'Restore';

  @override
  String get skinsExchangeGold => 'Exchange gold';

  @override
  String statsAchievementsRatio(int unlocked, int total) {
    return '$unlocked / $total';
  }

  @override
  String get trayRotatePiece => 'Rotate piece';

  @override
  String get puzzleNextLevel => 'Next level';

  @override
  String get puzzleBackToOverview => 'Back to overview';

  @override
  String get puzzleUnsolvable =>
      'The board can\'t be emptied from here any more.';

  @override
  String get puzzleExtraMoveVideo => 'Extra move (video)';

  @override
  String get puzzleHintVideo => 'Hint (video)';

  @override
  String get puzzleNoHint =>
      'No hint possible from here. Start this puzzle again.';

  @override
  String puzzleSolvedCount(int solved) {
    return '$solved solved';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get storageFailureTitle => 'Qubble cannot load your saved game';

  @override
  String get storageFailureBody =>
      'Please restart the app. If the error persists, only a reinstall helps. You can report it from Settings › Feedback.';

  @override
  String get iapUnavailable => 'This offer isn\'t available right now.';

  @override
  String get iapFailed =>
      'The purchase didn\'t go through. Nothing was charged.';

  @override
  String get settingsResetProgress => 'Reset progress';

  @override
  String get settingsResetProgressSubtitle =>
      'Score, coins, level and progress back to the start. Purchases, name and cosmetics are kept.';

  @override
  String get settingsResetConfirmTitle => 'Reset progress?';

  @override
  String get settingsResetConfirmBody =>
      'Best score, coins, level, streak and all progress will be deleted. This cannot be undone.\n\nYour purchases, your name and unlocked themes and skins are kept.';

  @override
  String get settingsResetConfirmAction => 'Reset';

  @override
  String get settingsResetDone => 'Progress reset.';

  @override
  String get settingsSectionGame => 'Game';

  @override
  String get settingsSectionSoundHaptics => 'Sound & haptics';

  @override
  String get settingsSectionReminders => 'Reminders';

  @override
  String get settingsSectionPurchases => 'Purchases';

  @override
  String get settingsSectionHelpOut => 'Help out';

  @override
  String get settingsSectionLegal => 'Legal';

  @override
  String get settingsSectionLanguage => 'Language';

  @override
  String get settingsGuide => 'How to play';

  @override
  String get settingsGuideSubtitle => 'Rules, combos, fever & boosters';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsMusic => 'Music';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsHapticsOff => 'Off';

  @override
  String get settingsHapticsLight => 'Light';

  @override
  String get settingsHapticsStrong => 'Strong';

  @override
  String get settingsSectionAccessibility => 'Comfort';

  @override
  String get settingsReducedEffects => 'Reduced effects';

  @override
  String get settingsReducedEffectsHint =>
      'Fewer particles, no screen shake, no glow';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsSubtitle =>
      'Daily reminder & streak protection';

  @override
  String get settingsNotificationsSystemHint =>
      'Allow it in your system settings.';

  @override
  String get settingsLanguageSystem => 'System language';

  @override
  String get settingsSupporterThanks => 'Supporter — thank you!';

  @override
  String get settingsSupporterPack => 'Supporter pack';

  @override
  String get settingsSupporterPackSubtitle =>
      'Exclusive theme & skin + 1,500 coins';

  @override
  String get settingsRestorePurchases => 'Restore purchases';

  @override
  String get settingsRestoring => 'Restoring purchases…';

  @override
  String get settingsRateApp => 'Rate the app';

  @override
  String get settingsRateAppSubtitle => 'Leave a rating in the store';

  @override
  String get settingsStoreUnavailable =>
      'The store isn\'t available on this device.';

  @override
  String get settingsFeedback => 'Send feedback';

  @override
  String get settingsFeedbackSubtitle => 'Report ideas & bugs (via GitHub)';

  @override
  String get settingsAdPrivacy => 'Ad privacy settings';

  @override
  String get settingsAdPrivacySubtitle => 'View or change your ad consent';

  @override
  String get settingsAdPrivacyUnavailable =>
      'No ad options are required on this device.';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsImprint => 'Imprint';

  @override
  String get settingsPageOpenFailed => 'The page could not be opened.';

  @override
  String get settingsFooter => 'Qubble • Offline Block Puzzle';

  @override
  String get settingsAdminSection => 'Admin (test)';

  @override
  String get settingsAdminEnabled => 'Admin mode enabled';

  @override
  String settingsAdminTapsLeft(int count) {
    return 'Tap $count more times for admin mode';
  }

  @override
  String settingsAdminCoins(int coins) {
    return '$coins coins';
  }

  @override
  String get settingsAdminCoinsSubtitle =>
      'For testing only — never show in release screenshots';

  @override
  String settingsAdminAddCoins(int amount) {
    return '+$amount coins';
  }

  @override
  String get settingsAdminResetCoins => 'Set coins to 0';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackIntroShort =>
      'What do you like, what annoys you, what\'s missing? Small things help too — the more concrete, the better.';

  @override
  String feedbackAttachmentNote(String build) {
    return 'Only $build and your device type are attached — so I know which build you mean.';
  }

  @override
  String get feedbackSendByMail => 'Send by email';

  @override
  String get feedbackPreferGithub => 'Prefer a GitHub issue';

  @override
  String get feedbackThanksMail => 'Thanks! Just send the message.';

  @override
  String get feedbackNoMailApp =>
      'No mail app found. Try the GitHub route below.';

  @override
  String get feedbackEmptyHint => 'Please type something first.';

  @override
  String get leaderboardRefresh => 'Refresh';

  @override
  String get leaderboardRetry => 'Try again';

  @override
  String get feedbackHint => 'Your feedback…';

  @override
  String get feedbackSubmit => 'Send feedback';

  @override
  String get feedbackOpenFailed =>
      'GitHub couldn\'t be opened. Try again later.';

  @override
  String get feedbackGithubNote =>
      'GitHub opens — tap \"Submit new issue\" there. (A one-time GitHub login is required.) The issue will be public.';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopWebDemoNote =>
      'Purchases are only available in the app from the Play Store. This web version is a free demo — you can still play all of it here.';

  @override
  String get shopSupporterExplainer =>
      'Qubble shows no forced ads — you never have to buy anything. The supporter pack (Aurora theme, crystal skin, 1,500 coins, supporter badge) is a thank-you for supporting the game. Only the supporter pack and the Neon theme can be restored from your store account; everything else you buy is saved with your progress on this device.';

  @override
  String get shopSupporterContents =>
      'Aurora theme + crystal skin + 1,500 coins';

  @override
  String get themesTitle => 'Themes';

  @override
  String get themesSupporterOnly =>
      'Exclusive to the supporter pack (see shop)';

  @override
  String get skinsTitle => 'Block skins';

  @override
  String get skinsNotEnoughCoins => 'Not enough coins';

  @override
  String get skinsNotEnoughGold => 'Not enough gold.';

  @override
  String skinsExchangeHint(int gold) {
    return '$gold gold = 1 diamond. Diamonds unlock the finest skins — take your time collecting.';
  }

  @override
  String get statsTitle => 'Stats';

  @override
  String get statsAverageScore => 'Avg. score';

  @override
  String get statsBestCombo => 'Best combo';

  @override
  String get statsGames => 'Games';

  @override
  String get statsLinesCleared => 'Rows cleared';

  @override
  String get statsPiecesPlaced => 'Pieces placed';

  @override
  String get statsCoins => 'Coins';

  @override
  String questCombo(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Reach a ${countString}x combo';
  }

  @override
  String questScore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Break $countString points in one run';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get achievementFirstGameTitle => 'First run';

  @override
  String get achievementFirstGameBody => 'Play your first run';

  @override
  String get achievementGames25Title => 'Regular';

  @override
  String get achievementGames25Body => 'Play 25 runs';

  @override
  String get achievementGames100Title => 'Hooked';

  @override
  String get achievementGames100Body => 'Play 100 runs';

  @override
  String get achievementScore1kTitle => 'Climber';

  @override
  String get achievementScore1kBody => 'Reach 1,000 points';

  @override
  String get achievementScore5kTitle => 'Pro';

  @override
  String get achievementScore5kBody => 'Reach 5,000 points';

  @override
  String get achievementScore10kTitle => 'Master';

  @override
  String get achievementScore10kBody => 'Reach 10,000 points';

  @override
  String get achievementScore25kTitle => 'Legend';

  @override
  String get achievementScore25kBody => 'Reach 25,000 points';

  @override
  String get achievementLines100Title => 'Tidy';

  @override
  String get achievementLines100Body => 'Clear 100 rows in total';

  @override
  String get achievementLines1000Title => 'Spring cleaner';

  @override
  String get achievementLines1000Body => 'Clear 1,000 rows in total';

  @override
  String get achievementCombo5Title => 'Combo starter';

  @override
  String get achievementCombo5Body => 'Reach a 5x combo';

  @override
  String get achievementCombo10Title => 'Combo king';

  @override
  String get achievementCombo10Body => 'Reach a 10x combo';

  @override
  String get achievementLevel10Title => 'Experienced';

  @override
  String get achievementLevel10Body => 'Reach level 10';

  @override
  String get achievementLevel20Title => 'Veteran';

  @override
  String get achievementLevel20Body => 'Reach level 20';

  @override
  String get achievementStreak7Title => 'Week streak';

  @override
  String get achievementStreak7Body => 'A 7-day daily streak';

  @override
  String get achievementStreak30Title => 'Month streak';

  @override
  String get achievementStreak30Body => 'A 30-day daily streak';

  @override
  String get achievementPuzzles10Title => 'Puzzler';

  @override
  String get achievementPuzzles10Body => 'Solve 10 puzzles';

  @override
  String get achievementPieces5000Title => 'Builder';

  @override
  String get achievementPieces5000Body => 'Place 5,000 pieces';

  @override
  String streakRepairTitle(int streak) {
    return '$streak-day streak at risk!';
  }

  @override
  String get streakRepairBody => 'You skipped yesterday — rescue your streak:';

  @override
  String get streakRepairFailed => 'Repair isn\'t possible.';

  @override
  String comebackGift(int coins) {
    return 'Welcome back! +$coins coins';
  }

  @override
  String get notificationsOptInTitle => 'Reminders?';

  @override
  String get notificationsOptInBody =>
      'Should we remind you about your daily puzzle and protect your streak? You can change this any time in the settings.';

  @override
  String get notificationsOptInAccept => 'Yes, please';

  @override
  String get notificationChannelDescription =>
      'Daily reminder, streak warning, comeback';

  @override
  String get notificationDailyTitle => 'Your daily puzzle is waiting 🧩';

  @override
  String get notificationDailyBody => 'Play today\'s challenge!';

  @override
  String notificationStreakTitle(int streak) {
    return '🔥 Your $streak-day streak is at risk!';
  }

  @override
  String get notificationStreakBody => 'Play today to keep it alive.';

  @override
  String get notificationComebackTitle => 'Your puzzle misses you 🧩';

  @override
  String get notificationComebackBody => 'Come back and pick up a gift!';

  @override
  String get iapSupporterPack => 'Supporter pack';

  @override
  String get iapCoinsSmall => '500 coins';

  @override
  String get iapCoinsMedium => '2,000 coins';

  @override
  String get iapCoinsLarge => '6,000 coins';

  @override
  String get iapStarterPack => 'Starter pack';

  @override
  String get iapRename => 'Name change';

  @override
  String get iapNeonTheme => 'Neon theme';

  @override
  String get settingsLeaderboardDelete => 'Delete leaderboard entry';

  @override
  String get settingsLeaderboardDeleteSubtitle =>
      'Removes your name and score from the public list';

  @override
  String get settingsLeaderboardDeleteConfirmTitle => 'Delete your entry?';

  @override
  String get settingsLeaderboardDeleteConfirmBody =>
      'Your name and score will be removed from the leaderboard. Your game progress stays untouched. You can enter the leaderboard again at any time.';

  @override
  String get settingsLeaderboardDeleteDone =>
      'Your leaderboard entry was deleted.';

  @override
  String get settingsLeaderboardDeleteFailed =>
      'The entry could not be deleted. Check your connection and try again.';

  @override
  String get leaderboardReport => 'Report this name';

  @override
  String get leaderboardBlock => 'Block';

  @override
  String leaderboardBlocked(String name) {
    return '$name is hidden for you';
  }

  @override
  String get leaderboardUndo => 'Undo';

  @override
  String leaderboardBlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries hidden by you',
      one: '$count entry hidden by you',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardUnblockAll => 'Show again';

  @override
  String get leaderboardReportUnavailable =>
      'Reporting is unavailable right now.';

  @override
  String get leaderboardReportSent => 'Thanks — your report is on its way.';

  @override
  String get leaderboardRules =>
      'Names are public. No insults, no slurs, and nothing that identifies a real person. Names that break this are removed.';

  @override
  String get leaderboardRulesAccept => 'I understand';

  @override
  String achievementsUnlockedCount(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String get settingsSectionData => 'Saved data';

  @override
  String get themeClassic => 'Classic';

  @override
  String get themeFade => 'Fade';

  @override
  String get themeNeon => 'Neon';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get themeWood => 'Wood';

  @override
  String get themeSunset => 'Sunset';

  @override
  String get themeForest => 'Forest';

  @override
  String get themeAurora => 'Aurora';

  @override
  String get skinClassic => 'Classic';

  @override
  String get skinGradient => 'Gradient';

  @override
  String get skinOutline => 'Outline';

  @override
  String get skinGlossy => 'Glossy';

  @override
  String get skinStripe => 'Stripes';

  @override
  String get skinBevel => 'Bevel';

  @override
  String get skinGlow => 'Glow';

  @override
  String get skinCrystal => 'Crystal';

  @override
  String rewardThemeName(String name) {
    return '$name theme';
  }

  @override
  String rewardSkinName(String name) {
    return '$name skin';
  }

  @override
  String get skinPulse => 'Pulse';

  @override
  String get skinShimmer => 'Shimmer';

  @override
  String get skinWave => 'Wave';

  @override
  String get skinEmber => 'Ember';

  @override
  String get skinPrism => 'Prism';

  @override
  String get skinStardust => 'Stardust';

  @override
  String get skinCircuit => 'Circuit';

  @override
  String get skinRipple => 'Ripple';

  @override
  String achievementRewardSkin(String name) {
    return 'Animated skin: $name';
  }

  @override
  String skinsAchievementReward(String achievement) {
    return 'Achievement reward: $achievement';
  }

  @override
  String get namePromptBody =>
      'Pick a name and your best score goes on the leaderboard. Without a name you keep playing anonymously.';

  @override
  String get nameTaken => 'This name is already taken. Try another one.';

  @override
  String get nameCheckFailed =>
      'The name couldn\'t be checked. Are you online? Try again in a moment.';

  @override
  String nameLost(String name) {
    return '$name now belongs to another player. Pick a new name, free of charge.';
  }

  @override
  String get themeCandy => 'Candy';

  @override
  String get themeVolcano => 'Volcano';

  @override
  String get themeGlacier => 'Glacier';

  @override
  String get skinPixel => 'Pixel';

  @override
  String get skinMarble => 'Marble';

  @override
  String get skinJelly => 'Jelly';

  @override
  String get skinLiquid => 'Liquid';

  @override
  String get skinFizz => 'Fizz';

  @override
  String get skinPlasma => 'Plasma';

  @override
  String get designsTitle => 'Designs';

  @override
  String get designsNotEnoughDiamonds => 'Not enough diamonds.';

  @override
  String get designsOwned => 'Owned';

  @override
  String get designsAchievementOnly => 'Achievement';

  @override
  String get designsSupporterOnly => 'Supporter';

  @override
  String get designsPreview => 'Preview';

  @override
  String get designsGetDiamonds => 'Get diamonds';

  @override
  String get shopDealTitle => 'Deal of the day';

  @override
  String get shopAnimatedSkins => 'Animated skins';

  @override
  String get shopNewDesigns => 'New designs';

  @override
  String get shopDiamonds => 'Diamonds';

  @override
  String get shopPacks => 'Packs';

  @override
  String get shopBestValue => 'Best value';

  @override
  String get shopDiamondsBlurb => 'For animated skins and the new designs.';

  @override
  String get shopCoinsBlurb => 'For themes, skins and boosters.';

  @override
  String get shopNeonBlurb => 'Unlocks the Neon theme right away.';

  @override
  String get shopRenameBlurb => 'Change your leaderboard name.';

  @override
  String shopHoursLeft(int hours) {
    return '$hours h left';
  }

  @override
  String shopNewDealIn(String time) {
    return 'New deal in $time';
  }

  @override
  String shopDesignUnlocked(String name) {
    return '$name unlocked!';
  }

  @override
  String get questsTitle => 'Quests';

  @override
  String get questsDaily => 'Daily';

  @override
  String get questsWeekly => 'Weekly';

  @override
  String get questsMonthly => 'Monthly';

  @override
  String questsNewIn(String time) {
    return 'New quests in $time';
  }

  @override
  String get questsBonus => 'Bonus for all';

  @override
  String get questsBonusEarned => 'Bonus earned';

  @override
  String get questRounds => 'Play rounds';

  @override
  String get questLines => 'Clear lines';

  @override
  String get questPieces => 'Place pieces';

  @override
  String get questDailyChallenge => 'Play the daily challenge';

  @override
  String get questPuzzles => 'Solve new puzzle levels';

  @override
  String get questDays => 'Play on different days';

  @override
  String get questDailySets => 'Finish all daily quests';

  @override
  String get questsSetDaily => 'All daily quests done!';

  @override
  String get questsSetWeekly => 'All weekly quests done!';

  @override
  String get questsSetMonthly => 'All monthly quests done!';

  @override
  String get leaderboardTabScore => 'High score';

  @override
  String get leaderboardTabPuzzle => 'Puzzle stars';

  @override
  String get leaderboardPuzzleAutoSubmit =>
      'Your puzzle stars are submitted automatically.';

  @override
  String leaderboardPuzzleSubmitting(int stars) {
    return 'Your puzzle stars ($stars) are being submitted …';
  }

  @override
  String get dailyGoalTitle => 'Today\'s goal';

  @override
  String dailyGoalPoints(String points) {
    return '$points points';
  }

  @override
  String get dailyChestOpened => 'Streak chest opened!';

  @override
  String dailyNextChest(int day) {
    return 'Next chest: streak day $day';
  }

  @override
  String get dailyExplainer =>
      'Everyone plays the same board today, and your first round counts. Reach the star marks for extra coins, keep your streak for diamond chests, and see where you rank today.';

  @override
  String dailyRank(int rank, int total) {
    return 'Place $rank of $total today';
  }

  @override
  String get dailyRankNeedsName => 'Choose a name to appear in the ranking.';

  @override
  String get dailyRankingButton => 'Today\'s ranking';

  @override
  String get leaderboardTabDaily => 'Today\'s Daily';

  @override
  String get leaderboardDailyFooter =>
      'Same board for everyone, first round counts. A new ranking every day.';

  @override
  String notificationChestBody(int diamonds) {
    return 'Play today\'s Daily to open your streak chest: $diamonds 💎';
  }

  @override
  String get themePumpkin => 'Pumpkin';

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
  String get skinGhost => 'Ghost';

  @override
  String get halloweenTitle => 'Halloween';

  @override
  String get halloweenBody => 'Pumpkin theme and ghost skin — only in October.';

  @override
  String get designsBackInOctober => 'Back in October';

  @override
  String get shopFreeTitle => 'Free bonus';

  @override
  String get shopFreeWatch => 'Watch video';

  @override
  String shopFreeToday(int left, int total) {
    return 'Today: $left/$total';
  }

  @override
  String get shopFreeTomorrow => 'Back tomorrow';

  @override
  String get designsAccessories => 'Accessories';

  @override
  String get designsBursts => 'Explosions';

  @override
  String get accessoryNone => 'None';

  @override
  String get accessoryCobweb => 'Cobweb';

  @override
  String get accessorySnowCap => 'Snow cap';

  @override
  String get accessoryCrown => 'Crown';

  @override
  String get accessoryFlower => 'Flower';

  @override
  String get accessorySparkle => 'Sparkle';

  @override
  String get accessoryDewdrop => 'Dewdrop';

  @override
  String get burstClassic => 'Classic';

  @override
  String get burstConfetti => 'Confetti';

  @override
  String get burstFire => 'Fire';

  @override
  String get burstPixels => 'Pixels';

  @override
  String get burstStars => 'Stars';

  @override
  String get burstBubbles => 'Bubbles';

  @override
  String bestShareText(String score) {
    return 'My new Qubble record: $score points! Can you beat it?';
  }

  @override
  String get statsConsentTitle => 'Statistics and crash reports';

  @override
  String get statsConsentBody =>
      'May Qubble send usage statistics (such as rounds played and device model) and crash reports to Google Firebase? They show where the game crashes and what needs improving. Your leaderboard name is never included. You can change this at any time in the settings.';

  @override
  String get statsConsentAccept => 'Allow';

  @override
  String get statsConsentDecline => 'Don\'t allow';

  @override
  String get settingsStats => 'Statistics & crash reports';

  @override
  String get settingsStatsSubtitle =>
      'Sent to Google Firebase only if you allow it';

  @override
  String get settingsLicenses => 'Licenses';

  @override
  String get leaderboardYou => 'You';

  @override
  String get achievementMetricLevel => 'Player level';

  @override
  String get achievementMetricPuzzles => 'Puzzles solved';

  @override
  String get designsClearEffects => 'Row effects';

  @override
  String get clearEffectClassic => 'Classic';

  @override
  String get clearEffectLaser => 'Laser';

  @override
  String get clearEffectBlaze => 'Blaze';

  @override
  String get clearEffectFrost => 'Frost';

  @override
  String get clearEffectLightning => 'Lightning';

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
      'A Qubbie sits on your board and flies along every line you clear.';

  @override
  String petsFirstEggAfter(int run) {
    return 'Your first egg comes after run $run — free.';
  }

  @override
  String get petChooseTitle => 'Choose your first Qubbie';

  @override
  String get petChooseBody =>
      'Free. It hatches while you play, then it plays along.';

  @override
  String get petEggHint => 'Clear lines to hatch the egg.';

  @override
  String petHatchedTitle(String name) {
    return '$name has hatched!';
  }

  @override
  String get petHatchedBody => 'It plays along from now on.';

  @override
  String get petInEgg => 'In the egg';

  @override
  String get petEffectOwn => 'Brings its own row effect';

  @override
  String get petEffectYours => 'Flies with your row effect';

  @override
  String get petGrows => 'Grows with every line you clear together.';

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
