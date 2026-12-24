/// Riverpod bridge between the pure-Dart [GameSession] and the widgets.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/achievements.dart';
import '../../game/board.dart';
import '../../game/coach_hints.dart';
import '../../game/coin_rules.dart';
import '../../game/daily.dart';
import '../../game/daily_rewards.dart';
import '../../game/economy.dart';
import '../../game/free_rewards.dart';
import '../../game/game_session.dart';
import '../../game/generator.dart';
import '../../game/leveling.dart';
import '../../game/name_filter.dart';
import '../../game/name_prompt.dart';
import '../../game/piece.dart';
import '../../game/quest_notice.dart';
import '../../game/quests.dart';
import '../../game/review_prompt.dart';
import '../../game/seasonal.dart';
import '../../game/starter_offer.dart';
import '../../game/streak.dart';
import '../../game/tester_reward.dart';
import '../../game/weekend_event.dart';
import '../../game/winter_event.dart';
import '../../monetization/ads.dart';
import '../../monetization/iap.dart';
import '../../services/analytics.dart';
import '../../services/audio.dart';
import '../../services/crash_reporter.dart';
import '../../services/haptics.dart';
import '../../services/leaderboard.dart';
import '../../services/play_games.dart';
import '../../services/review.dart';
import '../../services/storage.dart';
import 'skin_controller.dart';
import 'theme_controller.dart';

/// Provided once at startup (overridden in main after async init).
final storageProvider = Provider<Storage>(
  (ref) => throw UnimplementedError('storageProvider must be overridden'),
);

final hapticsProvider = Provider<Haptics>((ref) => Haptics());
final audioProvider = Provider<AudioService>((ref) => SilentAudio());

/// Background music — silent by default (tests/dev); main overrides it with
/// the audioplayers-backed loop.
final musicProvider = Provider<MusicService>((ref) => SilentMusic());
final analyticsProvider = Provider<Analytics>((ref) => NoopAnalytics());

/// Attaches game state to crash reports. Defaults to the no-op so tests and
/// the web build need no override.
final crashReporterProvider = Provider<CrashReporter>(
  (ref) => const NoopCrashReporter(),
);

/// Ad service — [FakeAdService] by default (tests/dev); main overrides it with
/// the real AdMob-backed one.
final adServiceProvider = Provider<AdService>((ref) => FakeAdService());

/// IAP service — [FakeIap] by default (tests/dev); main overrides with the real
/// store-backed one.
final iapServiceProvider = Provider<IapService>((ref) => FakeIap());

/// Shared leaderboard (Firestore REST; storage persists the silent anonymous
/// identity used for submitting).
final leaderboardServiceProvider = Provider<LeaderboardService>(
  (ref) => LeaderboardService(storage: ref.read(storageProvider)),
);

/// Store rating — [NoopReview] by default (tests/dev/web); main overrides it
/// with the Play/StoreKit-backed one.
final reviewServiceProvider = Provider<ReviewService>(
  (ref) => const NoopReview(),
);

/// Play Games Services; Android overrides it in main.dart.
final playGamesProvider = Provider<PlayGamesService>(
  (ref) => const NoopPlayGames(),
);

final playGamesSyncProvider = Provider<PlayGamesSync>(
  (ref) =>
      PlayGamesSync(ref.read(playGamesProvider), ref.read(storageProvider)),
);

/// Immutable view of the current run for the widget tree.
@immutable
class GameSnapshot {
  const GameSnapshot({
    required this.board,
    required this.tray,
    required this.score,
    required this.combo,
    required this.runBestCombo,
    required this.lastPlacementAt,
    required this.feverLevel,
    required this.gameOver,
    required this.highscore,
    required this.isNewHighscore,
    required this.coins,
    required this.diamonds,
    required this.coinsEarnedThisRun,
    required this.completedQuests,
    required this.questSetsThisRun,
    required this.questDiamondsThisRun,
    required this.isDaily,
    required this.streak,
    required this.onboardingHintStep,
    required this.contextualHint,
    required this.clearEventId,
    required this.clearedCells,
    required this.supporter,
    required this.reviveUsed,
    required this.dailyPlayedToday,
    required this.renameCredits,
    required this.canUndo,
    required this.coinsDoubled,
    required this.dailyRewardThisRun,
    required this.dailyStarsThisRun,
    required this.dailyChestThisRun,
    required this.winterDoorThisRun,
    required this.winterGiftThisRun,
    required this.dailyRewardDoubled,
    required this.luckyBlocksLeft,
    required this.streakRepairAvailable,
    required this.lastGained,
    required this.lastClearedLineCount,
    required this.lastWasAllClear,
    required this.playerLevel,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
    required this.levelsGainedThisRun,
    required this.levelUpCoins,
    required this.weekendActive,
    required this.piggyCoins,
    required this.piggyCapacity,
    required this.piggyFullSeen,
    required this.starterOfferActive,
    required this.starterHoursLeft,
    required this.comboMovesLeft,
    required this.rotationCharges,
    required this.rotationFree,
    required this.runActive,
    required this.parkedEndlessRun,
    required this.finalizing,
    required this.playerName,
    required this.askForName,
    required this.lostName,
    required this.lastSubmittedScore,
    required this.rewardsUnlockedThisRun,
    required this.achievementsUnlockedThisRun,
    required this.lastCoinGain,
  });

  final Board board;
  final List<Piece?> tray;
  final int score;
  final int combo;

  /// When the last piece was placed, so the HUD can show the speed bonus
  /// draining. Null before the first placement of a run.
  final DateTime? lastPlacementAt;

  /// Highest combo reached in THIS run. [combo] is the live one, which at game
  /// over has already fallen back to zero, so it cannot stand in for it.
  final int runBestCombo;
  final double feverLevel;
  final bool gameOver;
  final int highscore;
  final bool isNewHighscore;
  final int coins;

  /// Premium diamond balance (skins).
  final int diamonds;
  final int coinsEarnedThisRun;

  /// Quests this run completed (their coins are in [coinsEarnedThisRun]).
  final List<Quest> completedQuests;

  /// Periods whose every quest this run finished.
  final List<QuestPeriod> questSetsThisRun;

  /// Diamonds those finished sets paid.
  final int questDiamondsThisRun;
  final bool isDaily;
  final int streak;

  /// Short coach hint for the first-run guided moves, or null when inactive.
  /// Index into the first-run onboarding hints, or null when there is
  /// nothing to show. The hint text itself is localized in the UI.
  final int? onboardingHintStep;

  /// One-time hint triggered by the first combo, fever, rotation or booster.
  /// The one-time coaching hint due right now, localized in the UI.
  final CoachHintType? contextualHint;

  /// Increments on every move that clears lines — the UI keys clear-burst
  /// particle animations off this so each clear fires exactly once.
  final int clearEventId;

  /// Cells removed by the most recent clear (empty if the last move cleared
  /// nothing).
  final List<Cell> clearedCells;

  /// True once the player owns the supporter pack (heart badge, exclusives).
  final bool supporter;

  /// Whether this run's one revive (coin-paid) was already used.
  final bool reviveUsed;

  /// Whether today's daily has already been played, so the home screen can
  /// say when the next one unlocks instead of inviting a replay that no
  /// longer counts.
  final bool dailyPlayedToday;

  /// Purchased-but-unused name changes (the name is otherwise fixed).
  final int renameCredits;

  /// Whether the last placement can still be undone (booster availability).
  final bool canUndo;

  /// Whether this run's earned coins were already doubled via rewarded ad.
  final bool coinsDoubled;

  /// Coins the daily challenge and its streak paid out this run, weekend
  /// bonus included. Zero outside the daily, and zero on a repeat play of the
  /// same day, which pays nothing.
  final int dailyRewardThisRun;

  /// Stars of the day's goal this run earned; null unless it was the day's
  /// counted Daily.
  final int? dailyStarsThisRun;

  /// Diamonds from a streak chest this run opened (0 for none).
  final int dailyChestThisRun;

  /// The winter calendar door this run opened (0 for none) and what was
  /// behind it (lib/game/winter_event.dart). Paid with the run, apart from
  /// the run's coins, so "double coins" does not double the gift.
  final int winterDoorThisRun;
  final WinterGift? winterGiftThisRun;

  /// The daily reward has already been doubled by a rewarded video.
  final bool dailyRewardDoubled;

  /// Lucky Blocks still available in this run. Zero hides the offer rather
  /// than letting a player start a video for a reward that will be refused.
  final int luckyBlocksLeft;

  /// Whether a streak repair is currently on offer (one day missed).
  final bool streakRepairAvailable;

  /// Points gained on the most recent clearing move (for the score popup).
  final int lastGained;

  /// Lines cleared on the most recent move (screen-shake at 3+).
  final int lastClearedLineCount;

  /// Whether the most recent move emptied the board (confetti + banner).
  final bool lastWasAllClear;

  /// Player level and progress toward the next level (for the home badge).
  final int playerLevel;
  final int xpIntoLevel;
  final int xpForNextLevel;

  /// Levels gained + coins from level-ups this run (game-over celebration).
  final int levelsGainedThisRun;
  final int levelUpCoins;

  /// Whether the weekend double-coins event is currently active.
  final bool weekendActive;

  /// Piggy bank state (fills while playing; free payout when full, optional
  /// early open via rewarded video).
  final int piggyCoins;
  final int piggyCapacity;

  /// Whether the full piggy bank was tapped since it filled ([PiggyAttention]).
  final bool piggyFullSeen;

  /// One-time starter pack offer (active during its 48h window).
  final bool starterOfferActive;
  final int starterHoursLeft;

  /// When the running combo expires (drives the countdown UI); null while no
  /// combo is active.
  /// Non-clearing moves the running combo still has, or null when none runs.
  /// Used to be a wall-clock deadline; the window is counted in moves now
  /// (see [ScoreKeeper.comboWindowMoves]).
  final int? comboMovesLeft;

  /// Remaining piece-rotation charges (refilled by clearing lines).
  final int rotationCharges;

  /// True while rotation is free (beginner mode, player level <= 2).
  final bool rotationFree;

  /// True while a run is in progress (pieces placed, not yet game over) — the
  /// home screen shows "Weiterspielen" instead of restarting.
  final bool runActive;

  /// True when an Endless run is saved but something else is being played
  /// (the Daily Challenge). The home screen offers to return to it.
  final bool parkedEndlessRun;

  /// True while the end-of-run rewards are still being tallied. The game-over
  /// overlay holds its result section until this clears, so the layout does
  /// not grow under the player's finger.
  final bool finalizing;

  /// The player's display name (leaderboard identity). Empty until entered.
  final String playerName;

  /// True when the game-over screen that is open should ask for a leaderboard
  /// name ([NamePrompt]). Cleared by [GameController.namePromptShown].
  final bool askForName;

  /// The name the player had until another player turned out to hold it;
  /// null normally. Shown when they are asked for a new one.
  final String? lostName;

  /// Highest score already submitted to the shared leaderboard (so the UI
  /// only offers to submit a genuine new best).
  final int lastSubmittedScore;

  /// Cosmetics (themes/skins) unlocked by level-ups during this run — shown in
  /// the game-over celebration.
  final List<LevelReward> rewardsUnlockedThisRun;

  /// Achievement stages newly reached by this run (game-over celebration);
  /// their rewards wait on the achievements screen.
  final List<ReachedStage> achievementsUnlockedThisRun;

  /// Coins earned by the most recent clearing move (drives the "+N 🪙" popup);
  /// 0 on moves that cleared nothing.
  final int lastCoinGain;
}

/// In-run booster prices (MASTERPLAN.md Anhang C.1 / A.3).
class BoosterCosts {
  const BoosterCosts._();
  static const int undo = 50;
  static const int swap = 75;
  static const int bomb = 150;

  /// Revive after game over (clears the board centre). Coins only — ads are
  /// never required to keep playing.
  static const int revive = 200;
}

/// Wall clock the game reads. Overridden in tests that play a run: the speed
/// bonus depends on real elapsed time, and through score -> XP -> level-up it
/// reaches the coin balance, so an unpinned clock makes a seeded run's payout
/// depend on machine speed.
final gameClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The date the game believes it is: the weekend bonus, the daily streak and
/// its repair, the starter offer and the review prompt read it.
///
/// Kept apart from [gameClockProvider], which run-playing tests step by five
/// seconds per read — a date check through it would shift their speed bonus.
/// Overridden by the screenshot generator, whose store images otherwise
/// carried the weekend banner whenever they were rendered on a Saturday.
final gameCalendarProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final gameControllerProvider =
    StateNotifierProvider<GameController, GameSnapshot>((ref) {
      return GameController(
        ref.read(storageProvider),
        ref.read(hapticsProvider),
        ref.read(audioProvider),
        ref.read(adServiceProvider),
        ref.read(analyticsProvider),
        leaderboard: ref.read(leaderboardServiceProvider),
        crashes: ref.read(crashReporterProvider),
        review: ref.read(reviewServiceProvider),
        playGames: ref.read(playGamesSyncProvider),
        clock: ref.read(gameClockProvider),
        calendar: ref.read(gameCalendarProvider),
        onCosmeticsGranted: () {
          // Level-up unlocks changed the owned themes/skins — rebuild the caches.
          ref.invalidate(themeControllerProvider);
          ref.invalidate(skinControllerProvider);
        },
      );
    });

class GameController extends StateNotifier<GameSnapshot> {
  GameController(
    this._storage,
    this._haptics,
    this._audio,
    this._ads,
    this._analytics, {
    int? seed,
    this.onCosmeticsGranted,
    LeaderboardService? leaderboard,
    ReviewService? review,
    PlayGamesSync? playGames,
    CrashReporter? crashes,
    DateTime Function()? clock,
    DateTime Function()? calendar,
    // ignore: prefer_initializing_formals
  }) : _leaderboard = leaderboard,
       _clock = clock ?? DateTime.now,
       _calendar = calendar ?? DateTime.now,
       _review = review ?? const NoopReview(),
       // ignore: prefer_initializing_formals
       _playGames = playGames,
       _crashes = crashes ?? const NoopCrashReporter(),
       _quests = QuestBook(_storage.questProgress),
       _session =
           _restoreEndlessSession(_storage) ??
           GameSession.newGame(
             clock: clock ?? DateTime.now,
             seed: seed ?? _randomSeed(),
             freeRotation: _storage.playerLevel <= 2,
             earlyPhaseMoves: _storage.lifetimeStats.games == 0
                 ? firstRunEarlyPhaseMoves
                 : PieceGenerator.defaultEarlyPhaseMoves,
             assist: SpawnAssist.forEndlessRun(_storage.lifetimeStats.games),
           ),
       super(_initialSnapshot(_storage, (calendar ?? DateTime.now)())) {
    // The initial snapshot reads the streak from storage, but the first
    // _emit() overwrites it with this field. Without seeding it here the home
    // card showed "0-day streak" — i.e. no streak line at all — for every
    // player who had not started a daily since the app launched, which is the
    // normal state of the screen they see first.
    _streak = _storage.streak;
    _emit();
  }

  /// Invoked after a run unlocks themes/skins via level-up, so the UI caches
  /// (theme/skin controllers) can refresh. Null in tests.
  final void Function()? onCosmeticsGranted;

  /// Rotation is free while the player is still learning (level <= 2) — in
  /// endless mode only; the Daily Challenge is competitive, so everyone plays
  /// with the same charge rules there.
  bool get _freeRotationForEndless => _storage.playerLevel <= 2;

  static const int firstRunEarlyPhaseMoves = 20;

  int get _earlyPhaseMovesForEndless => _storage.lifetimeStats.games == 0
      ? firstRunEarlyPhaseMoves
      : PieceGenerator.defaultEarlyPhaseMoves;

  @visibleForTesting
  SpawnAssist get assistForTest => _session.assist;

  final Storage _storage;
  final Haptics _haptics;
  final AudioService _audio;
  final AdService _ads;
  final Analytics _analytics;
  final CrashReporter _crashes;

  /// Shared leaderboard; null in tests that don't need it. Used to auto-upload
  /// the player's best score in the background.
  /// Wall clock, injectable so a test that plays a run is deterministic.
  ///
  /// The speed bonus reads it, the score carries the bonus, XP is derived from
  /// the score and a level-up pays coins — so without a fixed clock the coins
  /// a simulated run ends with depend on how fast the machine ran the loop.
  final DateTime Function() _clock;

  /// Today's date for date-based rules; see [gameCalendarProvider].
  final DateTime Function() _calendar;

  final LeaderboardService? _leaderboard;

  /// Native store-rating card; [NoopReview] in tests and on the web.
  final ReviewService _review;

  /// Null in tests that don't care; the app always passes one.
  final PlayGamesSync? _playGames;
  final QuestBook _quests;

  GameSession _session;
  Future<void> _runPersistenceQueue = Future.value();
  bool _isNewHighscore = false;

  /// Whether the open game-over screen should ask for a leaderboard name.
  bool _askForName = false;
  bool _isDaily = false;
  bool _finalized = false;

  /// True between game over and the end-of-run bookkeeping finishing.
  ///
  /// The rewards (coins, level-ups, missions, achievements, a new best) are
  /// only known after ~10 awaited storage writes. Showing the overlay before
  /// then rendered it empty and then grew it by up to six blocks ABOVE the
  /// buttons, so a quick tap on "Nochmal spielen" could land on the paid
  /// revive instead. The overlay waits this out.
  bool _finalizing = false;
  int _coinsEarnedThisRun = 0;
  bool _coinsDoubled = false;
  int _dailyRewardThisRun = 0;
  int? _dailyStarsThisRun;
  int _dailyChestThisRun = 0;
  int _winterDoorThisRun = 0;
  WinterGift? _winterGiftThisRun;
  bool _dailyRewardDoubled = false;
  bool _reviveUsed = false;
  int _roundsThisLaunch = 0;
  int _streak = 0;
  int _levelsGainedThisRun = 0;
  int _levelUpCoins = 0;
  int _playCoinsThisRun = 0;
  int _lastCoinGain = 0;
  List<LevelReward> _rewardsThisRun = const [];
  List<ReachedStage> _achievementsThisRun = const [];
  List<Quest> _completedQuests = const [];
  List<QuestPeriod> _questSetsThisRun = const [];
  int _questDiamondsThisRun = 0;
  late bool _onboarding = !_storage.onboardingDone;
  int _onboardingStep = 0;
  int _clearEventId = 0;
  List<Cell> _clearedCells = const [];
  int _lastGained = 0;
  CoachHintType? _contextualHint;

  /// A piece was turned while held; its hint waits for the drop. Showing or
  /// clearing a hint mid-drag resizes the board under the player's finger,
  /// and the piece then lands a row away from its preview.
  bool _rotationHintPending = false;

  /// How many steps the opening lesson has. Each advances only once the player
  /// has actually done the thing it asks for — see [_advanceOnboarding]. The
  /// texts themselves live in the UI layer (`onboardingHints`).
  static const int onboardingHintCount = 3;

  /// How full a row or column has to be before the "fill a line" step counts
  /// as understood, so the third hint lands when a clear is actually near.
  static const int _onboardingNearLineCells = 6;

  int? get _onboardingHintStep {
    if (!_onboarding || _isDaily) return null;
    if (_onboardingStep >= onboardingHintCount) return null;
    return _onboardingStep;
  }

  static int _randomSeed() => Random().nextInt(1 << 31);

  static GameSession? _restoreEndlessSession(Storage storage) {
    final checkpoint = storage.activeRunCheckpoint;
    if (checkpoint == null) return null;
    try {
      final session = GameSession.fromCheckpoint(checkpoint);
      if (session.placements == 0 || session.isGameOver) {
        unawaited(storage.clearActiveRunCheckpoint());
        return null;
      }
      return session;
    } catch (_) {
      unawaited(storage.clearActiveRunCheckpoint());
      return null;
    }
  }

  @visibleForTesting
  int get earlyPhaseMovesForTest => _session.earlyPhaseMoves;

  static GameSnapshot _initialSnapshot(Storage storage, DateTime today) {
    final s = GameSession.newGame(seed: 0);
    return GameSnapshot(
      board: s.board,
      tray: s.tray,
      score: 0,
      combo: 0,
      runBestCombo: 0,
      lastPlacementAt: null,
      feverLevel: 0,
      gameOver: false,
      highscore: storage.highscore,
      isNewHighscore: false,
      coins: storage.coins,
      diamonds: storage.diamonds,
      coinsEarnedThisRun: 0,
      completedQuests: const [],
      questSetsThisRun: const [],
      questDiamondsThisRun: 0,
      isDaily: false,
      streak: storage.streak,
      onboardingHintStep: storage.onboardingDone ? null : 0,
      contextualHint: null,
      clearEventId: 0,
      clearedCells: const [],
      supporter: storage.supporter,
      reviveUsed: false,
      dailyPlayedToday: DailyChallenge.playedToday(
        lastKey: storage.lastDailyDate,
      ),
      renameCredits: storage.renameCredits,
      canUndo: false,
      coinsDoubled: false,
      dailyRewardThisRun: 0,
      dailyStarsThisRun: null,
      dailyChestThisRun: 0,
      winterDoorThisRun: 0,
      winterGiftThisRun: null,
      dailyRewardDoubled: false,
      luckyBlocksLeft: GameController.luckyBlocksPerRun,
      streakRepairAvailable: StreakRepair.isRepairable(
        lastDateKey: storage.lastDailyDate,
        currentStreak: storage.streak,
        today: today,
        lastRepairDateKey: storage.lastStreakRepairDate,
      ),
      lastGained: 0,
      lastClearedLineCount: 0,
      lastWasAllClear: false,
      playerLevel: storage.playerLevel,
      xpIntoLevel: storage.xp,
      xpForNextLevel: LevelSystem.xpForNext(storage.playerLevel),
      levelsGainedThisRun: 0,
      levelUpCoins: 0,
      weekendActive: WeekendEvent.isActive(today),
      piggyCoins: storage.piggyBank.coins,
      piggyCapacity: storage.piggyBank.capacity,
      piggyFullSeen: storage.piggyFullSeen,
      starterOfferActive: StarterOffer.isActive(
        startMillis: storage.starterOfferStart,
        purchased: storage.starterPurchased,
        now: today,
      ),
      starterHoursLeft: 0,
      comboMovesLeft: null,
      rotationCharges: GameSession.startRotationCharges,
      rotationFree: storage.playerLevel <= 2,
      runActive: false,
      parkedEndlessRun: false,
      finalizing: false,
      playerName: storage.playerName,
      askForName: false,
      lostName: storage.lostName,
      lastSubmittedScore: storage.lastSubmittedScore,
      rewardsUnlockedThisRun: const [],
      achievementsUnlockedThisRun: const [],
      lastCoinGain: 0,
    );
  }

  /// Starts a fresh endless run.
  void newGame({int? seed}) {
    _session = GameSession.newGame(
      clock: _clock,
      seed: seed ?? _randomSeed(),
      freeRotation: _freeRotationForEndless,
      earlyPhaseMoves: _earlyPhaseMovesForEndless,
      assist: SpawnAssist.forEndlessRun(_storage.lifetimeStats.games),
    );
    _resetRunState(daily: false);
    // The run ends with the coins-doubled offer. Its own video loads now:
    // started only when the game-over card appeared, it was rarely ready for
    // the tap, and the shared unit served instead (AdMob report 02.10.2026).
    // A loaded ad stays in its slot, so a run quit early costs no request.
    _ads.prepare(AdPlacement.doubleCoins);
    _queueActiveRunCheckpoint();
    _analytics.logEvent(AnalyticsEvent.gameStart, {
      'mode': 'endless',
      'is_first_game': _storage.lifetimeStats.games == 0,
    });
    _refreshCrashContext();
    _queueContextualHint();
    _emit();
  }

  /// Starts today's Daily Challenge (same seed for everyone).
  void startDaily({DateTime? now}) {
    _session = GameSession.newGame(
      clock: _clock,
      seed: DailyChallenge.seedForToday(now: now),
    );
    _resetRunState(daily: true);
    // Same as in [newGame], for the daily's own end-of-run offer.
    _ads.prepare(AdPlacement.dailyDouble);
    _queueActiveRunCheckpoint();
    _analytics.logEvent(AnalyticsEvent.gameStart, {'mode': 'daily'});
    _refreshCrashContext();
    _queueContextualHint();
    _emit();
  }

  /// Revive after game over: pays [BoosterCosts.revive] coins to clear the
  /// board centre and keep the run going. Once per run; ads are never part of
  /// this — playing must never require watching a video.
  Future<bool> reviveWithCoins() async {
    if (_isDaily || _reviveUsed || _storage.coins < BoosterCosts.revive) {
      return false;
    }
    await _storage.addCoins(-BoosterCosts.revive);
    _reviveUsed = true;
    _session.reviveClearCenter();
    _queueActiveRunCheckpoint();
    _emit();
    return true;
  }

  /// How many Lucky Blocks one run may grant.
  ///
  /// It used to be unlimited: the only brake was the length of a video. Since
  /// a reroll hands the player a fresh tray whenever the board gets tight, an
  /// unbounded supply turns a leaderboard score into a function of patience
  /// rather than play — and BALANCE.md already puts luck ahead of skill by
  /// five to one there. Three is generous enough never to be felt in an
  /// ordinary run.
  static const int luckyBlocksPerRun = 3;

  int _luckyBlocksThisRun = 0;

  /// Placements already reported as offered in this run, so a rebuild cannot
  /// inflate the denominator.
  final Set<AdPlacement> _offeredThisRun = <AdPlacement>{};

  /// Reports that [placement] is being shown to the player, and starts
  /// loading its video so the tap can use the offer's own ad unit.
  /// Idempotent per run.
  void noteRewardedOffered(AdPlacement placement) {
    _ads.prepare(placement);
    if (!_offeredThisRun.add(placement)) return;
    _analytics.logEvent(AnalyticsEvent.rewardedOffered, {
      'placement': placement.analyticsName,
    });
  }

  /// Runs one rewarded placement and reports the whole funnel for it.
  ///
  /// Every placement goes through here so accepted and watched can never drift
  /// apart, and so a placement added later cannot quietly skip the reporting —
  /// which is exactly how the puzzle extra move ended up invisible.
  /// Whether a rewarded video could be shown right now. The UI checks this
  /// before offering, so a tap with no fill says so instead of doing nothing.
  bool rewardedAvailableFor(AdPlacement placement) =>
      _ads.rewardedReadyFor(placement);

  Future<bool> _runRewarded(AdPlacement placement) async {
    // Logged before the availability check, not after. A tap with no ad to
    // show is still an acceptance — the player wanted the reward — and
    // dropping it would understate the opt-in rate the funnel exists to
    // measure, making "nobody wants these offers" indistinguishable from
    // "there was nothing to show them".
    final available = _ads.rewardedReadyFor(placement);
    _analytics.logEvent(AnalyticsEvent.rewardedAccepted, {
      'placement': placement.analyticsName,
      'ad_available': available,
    });
    if (!available) return false;
    final earned = await _ads.showRewarded(placement);
    _analytics.logEvent(AnalyticsEvent.rewardedWatched, {
      'placement': placement.analyticsName,
      'earned': earned,
    });
    return earned;
  }

  /// Doubles this run's earned coins by watching a rewarded ad. Once only.
  Future<bool> doubleCoinsWithAd() async {
    if (_coinsDoubled || _coinsEarnedThisRun <= 0) return false;
    final earned = await _runRewarded(AdPlacement.doubleCoins);
    if (earned) {
      final bonus = _coinsEarnedThisRun;
      await _storage.addCoins(bonus);
      _coinsEarnedThisRun += bonus;
      _coinsDoubled = true;
      _emit();
    }
    return earned;
  }

  /// Doubles the daily challenge reward by watching a rewarded ad. Once only.
  ///
  /// The daily reward is the strongest reason to come back (Phase 3), which
  /// makes it the moment where a voluntary offer is worth most. It stays
  /// voluntary in the sense CLAUDE.md requires: declining costs nothing, the
  /// reward already sits in the player's balance before this is offered.
  Future<bool> doubleDailyRewardWithAd() async {
    if (_dailyRewardDoubled || _dailyRewardThisRun <= 0) return false;
    final earned = await _runRewarded(AdPlacement.dailyDouble);
    if (earned) {
      await _storage.addCoins(_dailyRewardThisRun);
      _dailyRewardDoubled = true;
      _emit();
    }
    return earned;
  }

  /// The shop's reward videos of [reward]'s kind still open today.
  int freeRewardsLeft(FreeReward reward) {
    final record = _storage.freeRewardRecord(reward.name);
    return FreeRewards.left(
      day: record.day,
      used: record.used,
      now: _calendar(),
    );
  }

  static AdPlacement _freePlacement(FreeReward reward) => switch (reward) {
    FreeReward.coins => AdPlacement.freeCoins,
    FreeReward.diamonds => AdPlacement.freeDiamonds,
  };

  bool freeRewardAvailable(FreeReward reward) =>
      rewardedAvailableFor(_freePlacement(reward));

  /// Watches one of today's reward videos for [reward] (owner, 30.09.2026):
  /// [FreeRewards.coins] gold or [FreeRewards.diamonds] diamonds, up to
  /// [FreeRewards.perDay] of each a day. Pays only for a video watched to the
  /// end, and never counts one that did not pay.
  Future<bool> watchFreeReward(FreeReward reward) async {
    // The web build has no real videos: its ad service grants every reward
    // unwatched, which here would hand out gold and diamonds for a tap.
    if (kIsWeb || freeRewardsLeft(reward) <= 0) return false;
    final earned = await _runRewarded(_freePlacement(reward));
    if (!earned) return false;
    // Counted against the day the video ended on, so one watched across
    // midnight opens the new day's allowance rather than the old one.
    final today = DailyChallenge.dateKey(_calendar());
    final record = _storage.freeRewardRecord(reward.name);
    final used = record.day == today ? record.used : 0;
    await _storage.setFreeRewardRecord(reward.name, today, used + 1);
    switch (reward) {
      case FreeReward.coins:
        await _storage.addCoins(FreeRewards.coins);
      case FreeReward.diamonds:
        await _storage.addDiamonds(FreeRewards.diamonds);
    }
    _emit();
    return true;
  }

  /// "Lucky Block" reward: watch a rewarded ad for a fresh set of pieces.
  Future<bool> luckyBlock() async {
    if (_isDaily || _luckyBlocksThisRun >= luckyBlocksPerRun) return false;
    final earned = await _runRewarded(AdPlacement.luckyBlock);
    if (earned) {
      _luckyBlocksThisRun += 1;
      _session.rerollTray();
      _queueActiveRunCheckpoint();
      _emit();
    }
    return earned;
  }

  /// Sets the player's display name (leaderboard identity) and refreshes.
  /// A rename should follow through to the shared leaderboard, so we clear the
  /// "already uploaded" marker and re-upload the best score under the new name.
  ///
  /// Does not check that the name is free — [claimPlayerName] does, and is
  /// what the name dialogs call.
  Future<void> setPlayerName(String name) async {
    await _storage.setPlayerName(name);
    await _storage.setLastSubmittedScore(0);
    await _storage.setLastSubmittedPuzzleStars(0);
    await _storage.setLostName(null);
    _emit();
    autoUploadBestScore();
  }

  /// Takes [name] on the server and, if it is this player's now, makes it
  /// their display name. This is the free first choice (and the free new
  /// choice after [GameSnapshot.lostName]); a later change goes through
  /// [renameWithCredit].
  ///
  /// Returns [NameClaim.taken] when another player holds the name and
  /// [NameClaim.failed] when it could not be checked; the name is set only on
  /// [NameClaim.claimed]. Without a leaderboard service (tests, previews) the
  /// name is set directly.
  Future<NameClaim> claimPlayerName(String name) async {
    final canonical = NameFilter.canonical(name);
    final leaderboard = _leaderboard;
    final claim = leaderboard == null
        ? NameClaim.claimed
        : await leaderboard.claimName(canonical);
    if (claim != NameClaim.claimed) return claim;
    await _giveUpName(_storage.playerName, keep: canonical);
    await setPlayerName(canonical);
    return NameClaim.claimed;
  }

  /// Releases [old] on the server unless it is [keep]; a failed release is
  /// remembered and retried on the next upload, so the name does not stay
  /// blocked for everyone else.
  Future<void> _giveUpName(String old, {required String keep}) async {
    if (old.isEmpty || old == keep) return;
    final leaderboard = _leaderboard;
    if (leaderboard == null) return;
    final released = await leaderboard.releaseName(old);
    await _storage.setNameToRelease(released ? null : old);
  }

  /// Grants one paid name change (from the `qubble_rename` IAP delivery).
  Future<void> grantRenameCredit() async {
    await _storage.setRenameCredits(_storage.renameCredits + 1);
    _emit();
  }

  /// Spends one purchased name change to set a new [name]. The credit is spent
  /// only once the name is this player's: a taken name or a failed check
  /// costs nothing. Returns [NameClaim.failed] without a credit or with a name
  /// that is too short (the name is otherwise fixed).
  Future<NameClaim> renameWithCredit(String name) async {
    final canonical = NameFilter.canonical(name);
    if (_storage.renameCredits <= 0 || canonical.length < 2) {
      return NameClaim.failed;
    }
    final leaderboard = _leaderboard;
    final claim = leaderboard == null
        ? NameClaim.claimed
        : await leaderboard.claimName(canonical);
    if (claim != NameClaim.claimed) return claim;
    await _storage.setRenameCredits(_storage.renameCredits - 1);
    await _giveUpName(_storage.playerName, keep: canonical);
    await setPlayerName(canonical);
    return NameClaim.claimed;
  }

  /// Records that [score] was submitted to the shared leaderboard, so the UI
  /// stops offering to submit it again.
  Future<void> markScoreSubmitted(int score) async {
    if (score > _storage.lastSubmittedScore) {
      await _storage.setLastSubmittedScore(score);
      _emit();
    }
  }

  /// Uploads the player's best score, and their puzzle stars to the puzzle
  /// ranking, whenever either beats what was last uploaded. Fire-and-forget and silent: if there's no
  /// network the score simply stays queued (lastSubmittedScore only advances
  /// on success), so the next call — next game over or next app start —
  /// retries it. Call from anywhere; it self-guards.
  ///
  /// The name is claimed first: the rules accept an entry only under a name
  /// its writer holds. For a name chosen in this version that is a read that
  /// finds it already held; a name chosen before names were unique (1.4.0)
  /// gets reserved here. If another player got to it first, the name is
  /// dropped and the player is asked for a new one ([GameSnapshot.lostName]),
  /// free of charge — they did nothing wrong.
  void autoUploadBestScore() {
    final leaderboard = _leaderboard;
    if (leaderboard == null) return;
    final name = _storage.playerName;
    final best = _storage.highscore;
    final pendingRelease = _storage.nameToRelease;
    if (pendingRelease != null) {
      unawaited(() async {
        if (await leaderboard.releaseName(pendingRelease)) {
          await _storage.setNameToRelease(null);
        }
      }());
    }
    final stars = _storage.puzzleStarTotal;
    final scoreDue = best > 0 && best > _storage.lastSubmittedScore;
    final starsDue = stars > 0 && stars > _storage.lastSubmittedPuzzleStars;
    final daily = _storage.pendingDaily;
    if (name.isEmpty || (!scoreDue && !starsDue && daily == null)) return;
    final upload = () async {
      final claim = await leaderboard.claimName(name);
      if (claim == NameClaim.taken) {
        await _loseName(name);
        return;
      }
      if (claim != NameClaim.claimed) return;
      if (daily != null) {
        final result = await leaderboard.submitDaily(
          name: name,
          score: daily.score,
          day: daily.day,
        );
        if (result == DailySubmit.stored ||
            result == DailySubmit.alreadyStored) {
          await _storage.addDailySubmittedDay(daily.day);
        }
        // Only a failed request is worth another try; a refusal (a day too
        // far back) would be refused again.
        if (result != DailySubmit.failed) await _storage.setPendingDaily(null);
      }
      if (scoreDue) {
        final ok = await leaderboard.submit(name: name, score: best);
        if (ok && mounted) await markScoreSubmitted(best);
      }
      if (starsDue) {
        final ok = await leaderboard.submitPuzzle(name: name, stars: stars);
        if (ok && stars > _storage.lastSubmittedPuzzleStars) {
          await _storage.setLastSubmittedPuzzleStars(stars);
        }
      }
    }();
    _upload = upload;
    unawaited(upload);
  }

  /// The upload [autoUploadBestScore] started last, so the Daily's rank can
  /// wait for the player's own entry.
  Future<void>? _upload;

  /// Where today's counted Daily stands in the day's ranking; null when
  /// today's Daily has not been played or the server cannot be asked.
  Future<({int rank, int total})?> todaysDailyRank() async {
    final leaderboard = _leaderboard;
    if (leaderboard == null) return null;
    final today = DailyChallenge.dateKey(_calendar());
    if (_storage.lastDailyDate != today) return null;
    try {
      await _upload;
    } catch (_) {
      // The rank is asked for anyway; the entry just may not be in yet.
    }
    final rank = await leaderboard.dailyRank(
      day: today,
      score: _storage.lastDailyScore,
      entered: _storage.dailySubmittedDays.contains(today),
    );
    if (rank != null) {
      _dailyRank = (day: today, rank: rank.rank, total: rank.total);
    }
    return rank;
  }

  ({String day, int rank, int total})? _dailyRank;

  /// Today's place as [todaysDailyRank] last found it, for the share text;
  /// null before that or once the day is over.
  ({int rank, int total})? get knownDailyRank {
    final known = _dailyRank;
    if (known == null || known.day != DailyChallenge.dateKey(_calendar())) {
      return null;
    }
    return (rank: known.rank, total: known.total);
  }

  /// Another player holds [name]: forget it, and ask again at the next game
  /// over as if the player had never chosen one.
  Future<void> _loseName(String name) async {
    await _storage.clearPlayerName();
    await _storage.setLostName(name);
    await _storage.setNamePromptStage(NamePromptStage.notAsked);
    if (mounted) _emit();
  }

  /// Publishes the cohort properties.
  ///
  /// Called wherever one of them can change rather than on a timer, so the
  /// value Firebase holds is the one that was true when the player acted.
  /// None of these is an identifier — see [Analytics.setUserProperty].
  /// Attaches the state a crash report needs to be reproducible.
  ///
  /// A release stack trace names the method; it does not say whether the
  /// player was in the Daily or three runs into their first session.
  void _refreshCrashContext() {
    _crashes
      ..setKey(CrashKey.mode, _isDaily ? 'daily' : 'endless')
      ..setKey(CrashKey.placements, _session.placements)
      ..setKey(
        CrashKey.playerTier,
        AnalyticsProperty.tierForGames(_storage.lifetimeStats.games),
      );
  }

  void refreshCohortProperties() {
    _analytics
      ..setUserProperty(
        AnalyticsProperty.playerTier,
        AnalyticsProperty.tierForGames(_storage.lifetimeStats.games),
      )
      ..setUserProperty(
        AnalyticsProperty.hasPurchased,
        (_storage.supporter || _storage.starterPurchased).toString(),
      )
      ..setUserProperty(
        AnalyticsProperty.notificationsOn,
        _storage.notificationsEnabled.toString(),
      )
      ..setUserProperty(
        AnalyticsProperty.leaderboardOptIn,
        _storage.hasPlayerName.toString(),
      );
  }

  /// Removes the player's entry from the shared leaderboard and forgets the
  /// anonymous identity it was filed under.
  ///
  /// This is the in-app half of the data-deletion path: "reset progress" keeps
  /// identity on purpose (so a player clearing a broken save keeps their
  /// entry), which left the publicly visible display name with no way out from
  /// inside the app. Returns false when the entry could not be removed, so the
  /// UI does not claim a deletion that did not happen.
  Future<bool> deleteLeaderboardEntry() async {
    final leaderboard = _leaderboard;
    if (leaderboard == null) return false;
    final removed = await leaderboard.deleteEntry(
      dailyDays: _storage.dailySubmittedDays,
    );
    if (!removed) return false;
    // The name goes with the entry, so someone else may use it. Needs the
    // identity, so it happens before that is forgotten.
    final name = _storage.playerName;
    if (name.isNotEmpty && !await leaderboard.releaseName(name)) return false;
    await _storage.clearFirebaseIdentity();
    if (mounted) _emit();
    return true;
  }

  /// Offers the native store-rating card after a positive moment, if
  /// [ReviewPrompt] allows it right now. Never shows a dialog of its own — the
  /// platform card is the only prompt, and it is dismissible.
  ///
  /// Returns true if the request actually reached the platform.
  Future<bool> maybeAskForReview(ReviewTrigger trigger, {DateTime? now}) async {
    final at = now ?? _calendar();
    final state = ReviewPromptState(
      gamesPlayed: _storage.lifetimeStats.games,
      appOpens: _storage.appOpenCount,
      promptCount: _storage.reviewPromptCount,
      lastPromptAt: _storage.reviewLastPromptAt,
      rated: _storage.reviewRated,
    );
    if (!ReviewPrompt.shouldAsk(state, trigger: trigger, now: at)) return false;

    final shown = await _review.requestReview();
    // Only a request the platform accepted counts — otherwise a device without
    // a Play Store would silently burn the budget.
    if (shown) {
      await _storage.recordReviewPrompt(at);
      _analytics.logEvent('review_prompt', {'trigger': trigger.name});
    }
    return shown;
  }

  /// Opens the store listing from the explicit settings entry and remembers
  /// that the player went there, so the automatic card stops.
  Future<bool> openStoreListingForRating() async {
    final opened = await _review.openStoreListing();
    if (opened) {
      await _storage.setReviewRated(true);
      _analytics.logEvent('review_open_listing');
    }
    return opened;
  }

  /// Wipes local progress and starts over from a clean first-run state.
  ///
  /// Purchases, player name and owned cosmetics survive (see
  /// [Storage.resetProgress]). Exposed in the settings so a tester whose save
  /// the app cannot read has a way out that isn't reinstalling.
  Future<void> resetProgress() async {
    await _storage.resetProgress();
    _quests.reset();
    _onboarding = true;
    _onboardingStep = 0;
    _session = GameSession.newGame(
      clock: _clock,
      seed: _randomSeed(),
      freeRotation: _freeRotationForEndless,
      earlyPhaseMoves: _earlyPhaseMovesForEndless,
      assist: SpawnAssist.forEndlessRun(_storage.lifetimeStats.games),
    );
    _resetRunState(daily: false);
    _roundsThisLaunch = 0;
    _clearEventId += 1;
    _clearedCells = const [];
    _lastGained = 0;
    _queueActiveRunCheckpoint();
    _emit();
  }

  /// Whether the feedback screen still offers [TesterReward]. Never in the
  /// web build: there, clearing site data would pay it again and again, and
  /// coins buy revives, which reach the leaderboard.
  bool get testerRewardAvailable => !kIsWeb && !_storage.testerRewardClaimed;

  /// Pays [TesterReward] once, when the feedback screen has handed a
  /// non-empty [text] on to the mail app or GitHub. Returns the coins paid
  /// (0 when already paid, on the web, or for a blank text). The flag is set
  /// before the coins land, so a second call can never pay again.
  Future<int> claimTesterReward(String text) async {
    if (!testerRewardAvailable) return 0;
    final coins = TesterReward.payout(
      claimed: _storage.testerRewardClaimed,
      text: text,
    );
    if (coins <= 0) return 0;
    await _storage.setTesterRewardClaimed();
    await _storage.addCoins(coins);
    _emit();
    return coins;
  }

  /// Adds coins (e.g. from a consumable IAP) and refreshes the display.
  Future<void> grantCoins(int amount) async {
    if (amount <= 0) return;
    await _storage.addCoins(amount);
    _emit();
  }

  /// Awards live coins during a run (fire-and-forget persist). The shared_prefs
  /// in-memory cache updates synchronously, so [_emit] shows the new balance
  /// right away; the disk write completes in the background.
  void _grantPlayCoins(int amount) {
    if (amount <= 0) return;
    _playCoinsThisRun += amount;
    _lastCoinGain = amount;
    unawaited(_storage.addCoins(amount));
  }

  /// Sets the coin balance directly — only reachable from the hidden admin
  /// (test) section in the settings. Hard no-op in release builds: players
  /// must never get coin cheats, even if a UI guard ever slips.
  Future<void> setCoinsForTest(int value) async {
    if (kReleaseMode) return;
    await _storage.setCoins(value.clamp(0, 1 << 31));
    _emit();
  }

  /// Grants coins from the hidden admin section.
  ///
  /// Separate from [grantCoins], which is a legitimate path used by purchase
  /// delivery and the comeback gift and therefore cannot carry a release
  /// guard. Those admin entries called it directly, so the "UI guard plus
  /// controller guard" rule in CLAUDE.md was only half met — safe in practice
  /// because kDebugMode is a compile-time false, but only by accident.
  Future<void> grantDebugCoins(int amount) async {
    if (kReleaseMode) return;
    await grantCoins(amount);
  }

  bool get _starterActive => StarterOffer.isActive(
    startMillis: _storage.starterOfferStart,
    purchased: _storage.starterPurchased,
    now: _calendar(),
  );

  int get _starterHoursLeft {
    final start = _storage.starterOfferStart;
    if (start == null || !_starterActive) return 0;
    return StarterOffer.remaining(startMillis: start, now: _calendar()).inHours;
  }

  /// Marks the starter pack as purchased (coins + theme are delivered
  /// separately by the purchase handler) and refreshes.
  Future<void> markStarterPurchased() async {
    await _storage.setStarterPurchased(true);
    _emit();
  }

  /// The player tapped the piggy bank: a full one stops blinking.
  Future<void> notePiggyTapped() async {
    if (!_storage.piggyBank.isFull || _storage.piggyFullSeen) return;
    await _storage.setPiggyFullSeen();
    _emit();
  }

  /// Empties the piggy bank into the coin balance and raises its capacity.
  /// Returns the payout. Private: the only way in is [openPiggyWithAd] —
  /// the piggy bank never pays out without a video, full or not (owner,
  /// 16.11.2026: "das Sparschwein darf nicht ohne Video ausgezahlt werden").
  Future<int> _emptyPiggy() async {
    final piggy = _storage.piggyBank;
    final payout = piggy.coins;
    if (payout > 0) await _storage.addCoins(payout);
    await _storage.setPiggyBank(piggy.opened());
    _emit();
    return payout;
  }

  /// Opens the piggy bank — full or not — by watching a rewarded video.
  /// Returns the payout, or null if the reward was not earned.
  Future<int?> openPiggyWithAd() async {
    final earned = await _runRewarded(AdPlacement.piggy);
    if (!earned) return null;
    return _emptyPiggy();
  }

  /// Marks the supporter pack owned (heart badge; the coins/theme/skin are
  /// delivered separately by the purchase handler) and refreshes.
  Future<void> applySupporter() async {
    await _storage.setSupporter(true);
    _emit();
  }

  void _resetRunState({required bool daily}) {
    _isNewHighscore = false;
    _askForName = false;
    _isDaily = daily;
    _finalized = false;
    _coinsEarnedThisRun = 0;
    _coinsDoubled = false;
    _dailyRewardThisRun = 0;
    _dailyStarsThisRun = null;
    _dailyChestThisRun = 0;
    _winterDoorThisRun = 0;
    _winterGiftThisRun = null;
    _dailyRewardDoubled = false;
    _luckyBlocksThisRun = 0;
    _offeredThisRun.clear();
    _reviveUsed = false;
    _levelsGainedThisRun = 0;
    _levelUpCoins = 0;
    _playCoinsThisRun = 0;
    _lastCoinGain = 0;
    _rewardsThisRun = const [];
    _achievementsThisRun = const [];
    _completedQuests = const [];
    _questSetsThisRun = const [];
    _questDiamondsThisRun = 0;
    _contextualHint = null;
    _streak = _storage.streak;
  }

  /// Persists the Endless run in progress, or clears the slot once there is
  /// none.
  ///
  /// The Daily Challenge is a separate, fixed-seed competition and is never
  /// checkpointed — but it must not *delete* the parked Endless run either.
  /// It used to: the slot is written on every move, and a Daily move wrote
  /// null, so tapping the Daily card mid-run threw the Endless run away.
  void _queueActiveRunCheckpoint() {
    if (_isDaily) return; // leave the parked Endless run untouched
    final checkpoint = !_session.isGameOver && _session.placements > 0
        ? _session.toCheckpoint()
        : null;
    _runPersistenceQueue = _runPersistenceQueue.catchError((_) {}).then((
      _,
    ) async {
      if (checkpoint == null) {
        await _storage.clearActiveRunCheckpoint();
      } else {
        await _storage.setActiveRunCheckpoint(checkpoint);
      }
    });
  }

  /// An Endless run is saved but is not the session currently being played
  /// (the player switched to the Daily Challenge). The home screen offers to
  /// come back to it.
  bool get _hasParkedEndlessRun =>
      _isDaily && _storage.activeRunCheckpoint != null;

  /// Returns to the parked Endless run. No-op when there is none, or when the
  /// stored checkpoint turns out to be unusable (it is then discarded).
  bool resumeEndlessRun() {
    if (!_hasParkedEndlessRun) return false;
    final restored = _restoreEndlessSession(_storage);
    if (restored == null) {
      _emit(); // the checkpoint was dropped; refresh so the UI stops offering it
      return false;
    }
    _session = restored;
    _resetRunState(daily: false);
    _emit();
    return true;
  }

  /// The quests of [period] today, with progress, for the quests screen.
  List<QuestView> questViews(QuestPeriod period) =>
      _quests.views(period, _calendar());

  /// Time until [period] draws new quests.
  Duration questsRenewIn(QuestPeriod period) =>
      questsResetIn(period, _calendar());

  /// Whether every quest of [period] is done (its diamond bonus paid).
  bool questSetDone(QuestPeriod period) => _quests.setDone(period, _calendar());

  /// Quests done right now, over all periods.
  int get _questsDoneNow => [
    for (final period in QuestPeriod.values)
      ...questViews(period).where((q) => q.done),
  ].length;

  /// Whether the Quests button shows its notice: new quests today, quests
  /// finished since the last look, or achievement rewards to collect.
  bool get questNotice => QuestNotice.show(
    seenDay: _storage.questsSeenDay,
    seenDone: _storage.questsSeenDone,
    today: DailyChallenge.dateKey(_calendar()),
    doneNow: _questsDoneNow,
    claimable: claimableAchievementTiers,
  );

  /// The quests screen was opened: what is there now has been seen.
  Future<void> markQuestsSeen() async {
    await _storage.setQuestsSeen(
      DailyChallenge.dateKey(_calendar()),
      _questsDoneNow,
    );
    _emit();
  }

  /// Counts a puzzle level solved for the first time towards the quests and
  /// pays what that completes. Returns it so the puzzle screen can say so.
  Future<QuestOutcome> recordPuzzleForQuests() async {
    final now = _calendar();
    final outcome = _quests.record(const QuestActivity.puzzle(), now);
    await _payQuests(outcome, now);
    _emit();
    return outcome;
  }

  /// Persists quest progress and pays [outcome]: coins (doubled on event
  /// weekends, like the missions they replaced) and diamonds.
  Future<int> _payQuests(QuestOutcome outcome, DateTime now) async {
    await _storage.setQuestProgress(_quests.state);
    final coins = WeekendEvent.apply(outcome.coins, now);
    if (coins > 0) await _storage.addCoins(coins);
    if (outcome.diamonds > 0) await _storage.addDiamonds(outcome.diamonds);
    return coins;
  }

  bool canPlace(int slot, Cell origin) => _session.canPlace(slot, origin);

  /// Rotates the tray piece in [slot] 90° clockwise — a tap on the piece, or
  /// a second finger while it is [held]. Free in beginner mode; otherwise the
  /// first turn of a piece spends a charge and further turns of it are free.
  /// Returns whether it ran (false = no charge left to pay for the piece).
  bool rotateTray(int slot, {bool held = false}) {
    final ok = _session.rotate(slot);
    if (ok) {
      _haptics.place();
      _audio.play(Sfx.place, pitch: 1.3);
      // The hint says what a charge buys, so it waits for a turn that paid
      // one: in the free beginner levels it would describe a cost the player
      // never sees.
      final paid = !_session.freeRotation;
      if (held) {
        _rotationHintPending = _rotationHintPending || paid;
      } else {
        _contextualHint = null;
        _queueContextualHint(rotationUsed: paid);
      }
      // Spending the last rotation charge on a piece that still fits nowhere
      // ends the run. Only place() used to finalize, so such a run paid
      // nothing: no daily streak, no coins, no quests.
      if (_session.isGameOver) _finalizeRun();
      _queueActiveRunCheckpoint();
      _emit();
    }
    return ok;
  }

  /// Attempts to place tray[slot] at [origin]. No-op if illegal.
  void place(int slot, Cell origin) {
    final event = _session.place(slot, origin);
    if (event == null) return;
    _contextualHint = null;

    _haptics.place();
    _audio.play(Sfx.place);
    _lastGained = event.gained;
    _lastCoinGain = 0;
    if (_session.lastClearedCells.isNotEmpty) {
      _clearEventId += 1;
      _clearedCells = _session.lastClearedCells;
      // Live coin reward for clears — instant, visible feedback while playing.
      // The rule itself lives in lib/game/ so the economy corridor test
      // (MASTERPLAN.md D.4.1) can measure it directly.
      _grantPlayCoins(
        CoinRules.forClear(
          lines: _session.lastClearedLineCount,
          combo: event.combo,
          allClear: _session.lastWasAllClear,
        ),
      );
    }
    // The combo now survives non-clearing moves (time-based), so gate the
    // clear feedback on this move actually having cleared lines.
    if (_session.lastClearedLineCount > 0) {
      if (event.feverBurst) {
        _haptics.feverBurst();
        _audio.play(Sfx.feverBurst);
      } else {
        _haptics.clear();
        // Combo sound escalates in pitch with the combo count (C.8).
        final pitch = (1.0 + (event.combo - 1) * 0.06).clamp(1.0, 1.6);
        _audio.play(event.combo > 1 ? Sfx.combo : Sfx.clear, pitch: pitch);
      }
    }

    _advanceOnboarding();

    _queueContextualHint(
      comboActive: event.combo > 1,
      feverActive: event.feverBurst,
      rotationUsed: _rotationHintPending,
    );
    _rotationHintPending = false;
    if (_session.isGameOver) {
      _finalizeRun();
    }
    _queueActiveRunCheckpoint();
    _emit();
  }

  /// Advances the opening lesson, but only when the player has done what the
  /// current step asked.
  ///
  /// This used to count placements: three pieces put down anywhere and the
  /// whole onboarding was over. A player could therefore read "fill a whole
  /// row or column" without ever having cleared one, and then be told lines
  /// dissolve — while nothing had dissolved.
  void _advanceOnboarding() {
    if (!_onboarding || _isDaily) return;

    final done = switch (_onboardingStep) {
      // 0: any placement proves the drag was understood.
      0 => true,
      // 1: a row or column is nearly complete, so the payoff is in sight.
      1 => _session.lastClearedLineCount > 0 || _hasNearlyFullLine(),
      // 2: a line has actually cleared.
      _ => _session.lastClearedLineCount > 0,
    };
    if (!done) return;

    // Reported before the increment, so the number names the step that was
    // just completed. Step 0 is the first placement of a player's first run.
    _analytics.logEvent(AnalyticsEvent.onboardingStep, {
      'step': _onboardingStep,
    });

    _onboardingStep += 1;
    if (_onboardingStep >= onboardingHintCount) {
      _onboarding = false;
      _storage.setOnboardingDone(true);
    }
  }

  /// Whether any row or column is within reach of a clear.
  bool _hasNearlyFullLine() {
    final board = _session.board;
    for (var i = 0; i < Board.size; i++) {
      var row = 0;
      var col = 0;
      for (var j = 0; j < Board.size; j++) {
        if (board.filledAt(i, j)) row++;
        if (board.filledAt(j, i)) col++;
      }
      if (row >= _onboardingNearLineCells || col >= _onboardingNearLineCells) {
        return true;
      }
    }
    return false;
  }

  void _queueContextualHint({
    bool comboActive = false,
    bool feverActive = false,
    bool rotationUsed = false,
  }) {
    if (_onboarding || _session.isGameOver || _contextualHint != null) return;
    final hint = CoachHints.next(
      signals: CoachHintSignals(
        comboActive: comboActive,
        feverActive: feverActive,
        // _onboarding returned above: the tutorial is done.
        turnTipReady: true,
        rotationUsed: rotationUsed,
        boosterAffordable: !_isDaily && _storage.coins >= BoosterCosts.undo,
        strategyReady:
            _storage.lifetimeStats.games >= CoachHints.strategyAfterGames,
      ),
      seen: _storage.seenCoachHints,
    );
    if (hint == null) return;
    _contextualHint = hint;
    unawaited(_storage.markCoachHintSeen(hint));
  }

  /// Spends [cost] coins if affordable (e.g. unlocking a theme). Returns
  /// whether the purchase went through, and refreshes the coin display.
  Future<bool> trySpendCoins(int cost) async {
    if (_storage.coins < cost) return false;
    await _storage.addCoins(-cost);
    _emit();
    return true;
  }

  /// Spends [cost] diamonds if affordable (premium skins). Returns whether it
  /// went through, and refreshes the display.
  Future<bool> trySpendDiamonds(int cost) async {
    if (_storage.diamonds < cost) return false;
    await _storage.addDiamonds(-cost);
    _emit();
    return true;
  }

  /// Grants [amount] diamonds (from a diamond purchase). Refreshes the display.
  Future<void> grantDiamonds(int amount) async {
    if (amount <= 0) return;
    await _storage.addDiamonds(amount);
    _emit();
  }

  /// Buys [diamonds] diamonds with gold at [Economy.goldPerDiamond] each.
  /// Returns whether the player could afford it.
  Future<bool> exchangeGoldForDiamonds(int diamonds) async {
    if (diamonds <= 0) return false;
    final cost = Economy.goldCostForDiamonds(diamonds);
    if (_storage.coins < cost) return false;
    await _storage.addCoins(-cost);
    await _storage.addDiamonds(diamonds);
    _emit();
    return true;
  }

  /// Undo booster: reverts the last placement for [BoosterCosts.undo] coins.
  Future<bool> tryUndo() async {
    if (_isDaily || !_session.canUndo || _storage.coins < BoosterCosts.undo) {
      return false;
    }
    await _storage.addCoins(-BoosterCosts.undo);
    _session.undo();
    _queueActiveRunCheckpoint();
    _emit();
    return true;
  }

  /// Swap booster: redraws the tray for [BoosterCosts.swap] coins.
  Future<bool> trySwapPieces() async {
    if (_isDaily || _session.isGameOver || _storage.coins < BoosterCosts.swap) {
      return false;
    }
    await _storage.addCoins(-BoosterCosts.swap);
    _session.rerollTray();
    // A fresh tray can fit nowhere; that ends the run like a placement would.
    if (_session.isGameOver) _finalizeRun();
    _queueActiveRunCheckpoint();
    _emit();
    return true;
  }

  /// Bomb booster: clears the 3x3 block around [origin] for
  /// [BoosterCosts.bomb] coins.
  Future<bool> tryBomb(Cell origin) async {
    if (_isDaily || _session.isGameOver || _storage.coins < BoosterCosts.bomb) {
      return false;
    }
    await _storage.addCoins(-BoosterCosts.bomb);
    final hit = _session.bombAt(origin);
    // Feed the hit cells into the clear-burst pipeline so the bomb visibly
    // detonates (particles + sound) even when it only cleared a few blocks.
    // The score and coin popups key off the same event, so both have to be
    // cleared first — otherwise the bomb replayed the previous placement's
    // "+N" and looked like it had scored points. It scores none by design.
    _lastGained = 0;
    _lastCoinGain = 0;
    _clearEventId += 1;
    _clearedCells = hit;
    _haptics.clear();
    _audio.play(Sfx.clear, pitch: 0.8);
    _queueActiveRunCheckpoint();
    _emit();
    return true;
  }

  /// Grants earned coins/missions/streak once, at the end of a run.
  void _finalizeRun() {
    // The guard came after these two, so a second call would replay the
    // sound and the buzz. place() happens to prevent that today; keeping the
    // order honest means the next change to this flow cannot reintroduce it.
    if (_finalized) return;
    _finalized = true;
    _finalizing = true;
    _haptics.gameOver();
    _audio.play(Sfx.gameOver);
    _queueActiveRunCheckpoint();

    _roundsThisLaunch += 1;
    _analytics.logEvent(AnalyticsEvent.roundComplete, {
      'score': _session.score,
      'mode': _isDaily ? 'daily' : 'endless',
    });
    if (_roundsThisLaunch == 3) {
      _analytics.logEvent(AnalyticsEvent.reachRound3);
    }
    if (_isDaily) _analytics.logEvent(AnalyticsEvent.dailyPlayed);

    unawaited(_finalizeAsync());
  }

  Future<void> _finalizeAsync() async {
    // The overlay hides its buttons while this runs, so a failure part-way
    // through must still release them — otherwise a storage error would leave
    // the player on a game-over screen with no way forward.
    try {
      await _finalizeRewards();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'qubble',
          context: ErrorDescription('finishing a run'),
        ),
      );
    } finally {
      // Decided before the overlay is released, so the question and the
      // results arrive together instead of the dialog jumping in later.
      _askForName = NamePrompt.shouldAsk(
        hasName: _storage.hasPlayerName,
        stage: _storage.namePromptStage,
        newPersonalBest: _isNewHighscore,
        finishedRuns: _storage.lifetimeStats.games,
      );
      _finalizing = false;
      if (mounted) _emit();
    }
    // A new personal best is one of the two positive moments the store-rating
    // card may follow (MASTERPLAN.md Phase 7b, and what
    // docs/archiv/PRODUCTION-ACCESS.md told Google). The trigger existed but
    // nothing fired it, so the card only ever followed a three-star puzzle —
    // a mode a minority of players open.
    // ReviewPrompt still decides whether asking is appropriate at all. Not
    // while the name question is up: two prompts at once, and the rating card
    // would cover the one the player can act on.
    if (mounted && _isNewHighscore && !_askForName) {
      await maybeAskForReview(ReviewTrigger.newHighscore);
    }
  }

  /// The game-over screen showed the name question (whatever the answer).
  /// Moves the question on a stage, so a "later" is respected ([NamePrompt]).
  Future<void> namePromptShown() async {
    if (!_askForName) return;
    _askForName = false;
    await _storage.setNamePromptStage(
      NamePrompt.afterAsking(_storage.namePromptStage),
    );
    if (mounted) _emit();
  }

  Future<void> _finalizeRewards() async {
    final now = _calendar();

    await _storage.setLifetimeStats(
      _storage.lifetimeStats.merge(_session.stats),
    );

    // Piggy bank fills with the run's cleared lines (C.5).
    await _storage.setPiggyBank(
      _storage.piggyBank.addLines(_session.linesCleared),
    );

    // Start the one-time starter offer after the 5th run (C.6).
    if (StarterOffer.shouldStart(
      gamesPlayed: _storage.lifetimeStats.games,
      startMillis: _storage.starterOfferStart,
      purchased: _storage.starterPurchased,
    )) {
      await _storage.setStarterOfferStart(now.millisecondsSinceEpoch);
    }

    // Mission + daily rewards are doubled during the weekend event (C.7);
    // level-up coins are not.
    var rewardCoins = 0;

    var dailyCompleted = false;
    if (_isDaily) {
      final result = DailyStreak.onDailyCompleted(
        lastDateKey: _storage.lastDailyDate,
        currentStreak: _storage.streak,
        today: now,
      );
      if (!result.alreadyPlayedToday) {
        dailyCompleted = true;
        // The day's goal pays with the daily reward, so the optional double
        // below doubles the stars too (owner, 29.09.2026).
        final stars = DailyGoal.starsFor(_session.score);
        final dailyCoins = result.coinsAwarded + DailyGoal.coinsFor(stars);
        rewardCoins += dailyCoins;
        _dailyStarsThisRun = stars;
        await _storage.setLastDailyScore(_session.score);
        // Only the counted run enters the day's ranking: the same board for
        // everyone, one attempt each.
        if (_session.score > 0) {
          await _storage.setPendingDaily((
            day: DailyChallenge.dateKey(now),
            score: _session.score,
          ));
        }
        // A streak milestone opens a chest of diamonds.
        final chest = StreakChest.diamondsFor(result.streak);
        if (chest > 0) {
          await _storage.addDiamonds(chest);
          _dailyChestThisRun = chest;
        }
        _analytics.logEvent(AnalyticsEvent.dailyCompleted, {
          'stars': stars,
          'streak': result.streak,
          'chest': chest,
        });
        // Tracked apart from the rest so the optional double below pays for
        // the daily only, not for level-ups that happened to land in the same
        // run. Weekend bonus included, because that is what was credited.
        _dailyRewardThisRun = WeekendEvent.apply(dailyCoins, now);
        await _storage.setStreak(result.streak);
        await _storage.setLastDailyDate(DailyChallenge.dateKey(now));
        await _storage.markDailyPlayed(DailyChallenge.dateKey(now));
        // Only the counted attempt feeds the daily best. A replayed day earns
        // nothing, and letting it raise the record would turn a number that is
        // comparable between players — same board, one try — into "best of
        // however many retries you had patience for".
        if (_session.score > _storage.dailyBest) {
          await _storage.setDailyBest(_session.score);
        }
      }
      _streak = result.streak;
    }

    var earned = WeekendEvent.apply(rewardCoins, now);

    // Quests count the run once the daily is settled: the counted daily
    // attempt is itself a quest step. Paid right here, weekend bonus
    // included, and shown with the run's coins.
    final stats = _session.stats;
    final quests = _quests.record(
      QuestActivity.round(
        score: stats.score,
        lines: stats.linesCleared,
        pieces: stats.piecesPlaced,
        combo: stats.maxCombo,
        dailyChallenge: dailyCompleted,
      ),
      now,
    );
    final questCoins = await _payQuests(quests, now);
    _completedQuests = quests.completed;
    _questSetsThisRun = quests.setsCompleted;
    _questDiamondsThisRun = quests.diamonds;

    // The winter calendar (owner, 02.12.2026): the first finished run of an
    // event day opens the next door. Paid here, apart from the run's coins.
    final door = _storage.winterCalendar.open(now);
    if (door != null) {
      await _storage.setWinterCalendar(door.calendar);
      await _storage.addCoins(door.gift.coins);
      await _storage.addDiamonds(door.gift.diamonds);
      if (door.gift.keepsLook) {
        await _storage.addUnlockedTheme(kWinterThemeId);
        onCosmeticsGranted?.call();
      }
      _winterDoorThisRun = door.door;
      _winterGiftThisRun = door.gift;
      _analytics.logEvent(AnalyticsEvent.winterDoorOpened, {'door': door.door});
    }

    // Player XP + level-ups (C.3).
    final gainedXp = LevelSystem.xpForRun(
      score: _session.score,
      dailyCompleted: dailyCompleted,
    );
    final outcome = LevelSystem.applyXp(
      level: _storage.playerLevel,
      xpIntoLevel: _storage.xp,
      gainedXp: gainedXp,
    );
    await _storage.setPlayerLevel(outcome.level);
    await _storage.setXp(outcome.xpIntoLevel);
    earned += outcome.coinsAwarded;
    _levelsGainedThisRun = outcome.levelsGained.length;
    _levelUpCoins = outcome.coinsAwarded;

    // Level-up chime + haptic pulse to reinforce the celebration.
    if (outcome.leveledUp) {
      _audio.play(Sfx.levelUp);
      _haptics.feverBurst();
    }

    // Grant the cosmetics the level-ups unlocked (only those not yet owned).
    final unlocked = <LevelReward>[];
    for (final reward in outcome.rewards) {
      final isNew = reward.kind == LevelRewardKind.theme
          ? await _storage.addUnlockedTheme(reward.id)
          : await _storage.addUnlockedSkin(reward.id);
      if (isNew) unlocked.add(reward);
    }
    _rewardsThisRun = unlocked;
    if (unlocked.isNotEmpty) onCosmeticsGranted?.call();

    if (earned > 0) await _storage.addCoins(earned);
    // Total for the run = end-of-run bonuses + coins earned live during play
    // (the play coins were already added to the balance as they were earned).
    _coinsEarnedThisRun = earned + questCoins + _playCoinsThisRun;
    // The Daily Challenge is a separate, fixed-seed competition. Its result
    // must never alter the regular Endless best score.
    if (_isDaily) {
      _isNewHighscore = false;
    } else {
      _isNewHighscore = await _storage.submitScore(_session.score);
    }

    // Always keep the shared leaderboards in sync, automatically and in the
    // background — no button to tap. After a Daily this sends its entry.
    autoUploadBestScore();

    // Achievements: evaluate against the now-updated aggregates.
    final progress = _storage.achievementProgress;
    // The Play Games milestones: recorded for the sync, they pay nothing.
    final already = _storage.unlockedAchievements;
    final fresh = Achievements.newlyUnlocked(progress, already);
    if (fresh.isNotEmpty) {
      await _storage.setUnlockedAchievements({
        ...already,
        for (final a in fresh) a.id,
      });
    }
    // The stages: announced here, collected on the achievements screen.
    final shown = _storage.achievementTiersShown ?? const <String, int>{};
    final reached = AchievementTracks.newlyReached(progress, shown);
    if (reached.isNotEmpty) {
      await _storage.setAchievementTiersShown({
        ...shown,
        for (final e in reached.entries) e.key.id: e.value,
      });
      _achievementsThisRun = [
        for (final e in reached.entries) ReachedStage(e.key, e.value),
      ];
      _audio.play(Sfx.levelUp, pitch: 1.25);
    }

    // Play Games gets the run and anything newly earned, in the background.
    unawaited(_playGames?.sync(runScore: _isDaily ? null : _session.score));
  }

  /// Every achievement category with the player's standing in it.
  List<AchievementStatus> get achievementStatuses {
    final progress = _storage.achievementProgress;
    final claimed = _storage.achievementTiersClaimed;
    final skins = _storage.unlockedSkins;
    return [
      for (final t in AchievementTracks.catalog)
        AchievementStatus(
          track: t,
          value: progress.value(t.metric),
          claimed: claimed[t.id] ?? 0,
          skinOwned: skins.contains(t.skinId),
        ),
    ];
  }

  /// Achievement rewards reached but not collected yet.
  int get claimableAchievementTiers =>
      achievementStatuses.fold(0, (sum, s) => sum + s.claimable);

  /// Collects every stage of category [trackId] reached so far: coins to the
  /// balance, the skin unlocked. Returns what was paid (empty if nothing was
  /// waiting).
  ///
  /// Like before the stages, the coins stay out of any run's total, so
  /// "double coins" never doubles them.
  Future<AchievementPayout> collectAchievement(String trackId) async {
    final status = achievementStatuses.firstWhere((s) => s.track.id == trackId);
    if (status.claimable == 0) return const AchievementPayout();
    final payout = status.collectable;
    await _storage.setAchievementTiersClaimed({
      ..._storage.achievementTiersClaimed,
      trackId: status.claimed + status.claimable,
    });
    if (payout.coins > 0) await _storage.addCoins(payout.coins);
    final skin = payout.skinId;
    if (skin != null && await _storage.addUnlockedSkin(skin)) {
      onCosmeticsGranted?.call();
    }
    _audio.play(Sfx.levelUp, pitch: 1.25);
    _haptics.feverBurst();
    _emit();
    return payout;
  }

  /// Starts counting achievement stages on this device: what is reached
  /// already is not announced at the next game over — a player updating with
  /// many stages behind them would get a wall of them — but waits to be
  /// collected, which the home screen's notice points to. Once per device.
  Future<void> startAchievementStages() async {
    if (_storage.achievementTiersShown != null) return;
    final progress = _storage.achievementProgress;
    await _storage.setAchievementTiersShown({
      for (final t in AchievementTracks.catalog)
        t.id: t.reachedBy(progress.value(t.metric)),
    });
    _emit();
  }

  void _emit() {
    state = GameSnapshot(
      board: _session.board,
      tray: _session.tray,
      score: _session.score,
      combo: _session.combo,
      runBestCombo: _session.maxCombo,
      lastPlacementAt: _session.lastPlacementAt,
      feverLevel: _session.feverLevel,
      gameOver: _session.isGameOver,
      highscore: max(_storage.highscore, _session.score),
      isNewHighscore: _isNewHighscore,
      coins: _storage.coins,
      diamonds: _storage.diamonds,
      coinsEarnedThisRun: _coinsEarnedThisRun,
      completedQuests: _completedQuests,
      questSetsThisRun: _questSetsThisRun,
      questDiamondsThisRun: _questDiamondsThisRun,
      isDaily: _isDaily,
      streak: _streak,
      onboardingHintStep: _onboardingHintStep,
      contextualHint: _contextualHint,
      clearEventId: _clearEventId,
      clearedCells: _clearedCells,
      supporter: _storage.supporter,
      reviveUsed: _reviveUsed,
      dailyPlayedToday: DailyChallenge.playedToday(
        lastKey: _storage.lastDailyDate,
      ),
      renameCredits: _storage.renameCredits,
      canUndo: _session.canUndo,
      coinsDoubled: _coinsDoubled,
      dailyRewardThisRun: _dailyRewardThisRun,
      dailyStarsThisRun: _dailyStarsThisRun,
      dailyChestThisRun: _dailyChestThisRun,
      winterDoorThisRun: _winterDoorThisRun,
      winterGiftThisRun: _winterGiftThisRun,
      dailyRewardDoubled: _dailyRewardDoubled,
      luckyBlocksLeft: luckyBlocksPerRun - _luckyBlocksThisRun,
      streakRepairAvailable: _streakRepairAvailable(),
      lastGained: _lastGained,
      lastClearedLineCount: _session.lastClearedLineCount,
      lastWasAllClear: _session.lastWasAllClear,
      playerLevel: _storage.playerLevel,
      xpIntoLevel: _storage.xp,
      xpForNextLevel: LevelSystem.xpForNext(_storage.playerLevel),
      levelsGainedThisRun: _levelsGainedThisRun,
      levelUpCoins: _levelUpCoins,
      weekendActive: WeekendEvent.isActive(_calendar()),
      piggyCoins: _storage.piggyBank.coins,
      piggyCapacity: _storage.piggyBank.capacity,
      piggyFullSeen: _storage.piggyFullSeen,
      starterOfferActive: _starterActive,
      starterHoursLeft: _starterHoursLeft,
      comboMovesLeft: _session.comboMovesLeft,
      rotationCharges: _session.rotationCharges,
      rotationFree: _session.freeRotation,
      runActive: _session.placements > 0 && !_session.isGameOver,
      parkedEndlessRun: _hasParkedEndlessRun,
      finalizing: _finalizing,
      playerName: _storage.playerName,
      askForName: _askForName,
      lostName: _storage.lostName,
      lastSubmittedScore: _storage.lastSubmittedScore,
      rewardsUnlockedThisRun: _rewardsThisRun,
      achievementsUnlockedThisRun: _achievementsThisRun,
      lastCoinGain: _lastCoinGain,
    );
  }

  bool _streakRepairAvailable() => StreakRepair.isRepairable(
    lastDateKey: _storage.lastDailyDate,
    currentStreak: _storage.streak,
    today: _calendar(),
    lastRepairDateKey: _storage.lastStreakRepairDate,
  );

  Future<void> _applyStreakRepair() async {
    final now = _calendar();
    await _storage.setLastDailyDate(StreakRepair.repairedLastDateKey(now));
    await _storage.setLastStreakRepairDate(DailyChallenge.dateKey(now));
    _streak = _storage.streak;
    _analytics.logEvent(AnalyticsEvent.dailyPlayed, {
      'action': 'streak_repair',
    });
    _emit();
  }

  /// Repairs a broken streak for [StreakRepair.coinCost] coins.
  Future<bool> repairStreakWithCoins() async {
    if (!_streakRepairAvailable()) return false;
    if (_storage.coins < StreakRepair.coinCost) return false;
    await _storage.addCoins(-StreakRepair.coinCost);
    await _applyStreakRepair();
    return true;
  }

  /// Repairs a broken streak by watching a rewarded ad.
  Future<bool> repairStreakWithAd() async {
    if (!_streakRepairAvailable()) return false;
    final earned = await _runRewarded(AdPlacement.streakRepair);
    if (earned) {
      await _applyStreakRepair();
    }
    return earned;
  }
}
