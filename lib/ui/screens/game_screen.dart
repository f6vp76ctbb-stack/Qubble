/// The main play screen: score header, board, tray and game-over overlay.
library;

import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/achievements.dart';
import '../../game/board.dart';
import '../../game/daily.dart';
import '../../game/daily_invite.dart';
import '../../game/daily_rewards.dart';
import '../../game/daily_share.dart';
import '../../game/first_session.dart';
import '../../game/leveling.dart';
import '../../game/piece.dart';
import '../../game/quests.dart';
import '../../game/scoring.dart';
import '../../game/seasonal.dart';
import '../../game/winter_event.dart';
import '../../l10n/app_localizations.dart';
import '../../monetization/ads.dart';
import '../../monetization/iap.dart';
import '../../services/sharing.dart';
import '../daily_link.dart';
import '../effects.dart';
import '../format.dart';
import '../l10n_maps.dart';
import '../rewarded_action.dart';
import '../share_card.dart';
import '../state/cosmetic_controller.dart';
import '../state/daily_invite_provider.dart';
import '../state/game_controller.dart';
import '../state/notifications_controller.dart';
import '../state/pet_controller.dart';
import '../state/settings_controller.dart';
import '../state/skin_controller.dart';
import '../state/stats_consent_controller.dart';
import '../state/theme_controller.dart';
import '../theme.dart';
import '../widgets/achievement_reward.dart';
import '../widgets/app_icons.dart';
import '../widgets/board_view.dart';
import '../widgets/clear_burst.dart';
import '../widgets/clear_sweep.dart';
import '../widgets/coin_popup.dart';
import '../widgets/daily_stars.dart';
import '../widgets/juice_overlay.dart';
import '../widgets/menu_particles.dart';
import '../widgets/name_dialog.dart';
import '../widgets/pet_moments.dart';
import '../widgets/pet_overlay.dart';
import '../widgets/reminder_prompt.dart';
import '../widgets/shake.dart';
import '../widgets/speed_bar.dart';
import '../widgets/stats_consent_dialog.dart';
import '../widgets/tray_view.dart';
import '../widgets/vivid.dart';
import 'leaderboard_screen.dart';

/// True while the player is choosing a target cell for the Board Bomb booster.
final bombModeProvider = StateProvider<bool>((ref) => false);

/// Height the coach hint needs at the current system font size.
///
/// The banner holds up to two lines of 15 px text with padding, so a flat
/// reserve only ever fitted at scale 1.0 — above it the banner pushed the
/// board column past its box. Same treatment as [boosterBarHeight]: measure
/// from the scaler rather than assume.
double coachHintHeight(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  // Two lines, plus 8 px padding top and bottom and an 8 px bottom margin.
  final lines = 2 * scaler.scale(15) * 1.3;
  return (lines + 24).clamp(_kCoachHintHeight, 160.0).toDouble();
}

/// Exact height reserved for the coach hint at the default font size.
/// so the board/tray budget below can subtract a number that is actually true.
/// It used to reserve 52 px for a bubble that wrapped to two lines on a 360 px
/// display and took 68 — which overflowed the play column by 14 px.
const double _kCoachHintHeight = 68;

/// Height the booster bar needs at the current system font size.
///
/// It used to be a flat 64 in two places that had to agree, measured at scale
/// 1.0. At 1.3 — the first step up in Android's accessibility settings — the
/// price line clipped by 3 px, which is most of the coin digits: the player
/// could no longer read what a booster costs. Growing the bar rather than
/// shrinking the text is the same choice the stats grid made (BACKLOG #22);
/// the cap stops an extreme setting from eating the board.
double boosterBarHeight(BuildContext context, {bool compact = false}) {
  final scaler = MediaQuery.textScalerOf(context);
  if (compact) {
    // Icon and price side by side: one line box, not two, and no label.
    return (scaler.scale(12) * 1.35 + 16).clamp(34.0, 64.0).toDouble();
  }
  // Icon (22) plus its 2 px gap, then two text lines of nominally 12 px. A
  // line box runs about 1.35x the font size.
  const iconBlock = 24.0;
  final lines = 2 * scaler.scale(12) * 1.35;
  return (iconBlock + lines + 6).clamp(64.0, 128.0).toDouble();
}

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  /// Attached to the board container; maps global drag positions to cells.
  final GlobalKey _boardKey = GlobalKey();

  /// Where the held piece's feedback was last reported, so a turn while it
  /// is held can refresh the board preview without waiting for a move.
  Offset? _lastFeedbackTopLeft;

  /// Where [slot]'s piece is actually drawn: the feedback's top-left plus the
  /// shift that keeps a piece turned while held centred under the finger.
  Offset _pieceTopLeft(int slot, Piece piece, Offset feedbackTopLeft) {
    final drag = ref.read(activeDragProvider);
    final box = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (drag == null || drag.slot != slot || box == null || !box.hasSize) {
      return feedbackTopLeft;
    }
    return feedbackTopLeft + drag.shift(piece, box.size.width / Board.size);
  }

  /// A second finger touching the screen while a piece is held turns that
  /// piece (owner, 15.11.2026). The first finger's own touch comes before
  /// the drag starts, so it never counts.
  void _onPointerDown(PointerDownEvent event) {
    final drag = ref.read(activeDragProvider);
    if (drag == null) return;
    rotateTrayPiece(context, ref, drag.slot, held: true);
    final last = _lastFeedbackTopLeft;
    if (last != null) _updateDragPreview(drag.slot, last);
  }

  @override
  void initState() {
    super.initState();
    // Entering the game is always a user gesture, so the music may start here
    // (satisfies web/PWA autoplay policies).
    ref.read(musicProvider).ensureStarted();
  }

  void _updateDragPreview(int slot, Offset feedbackTopLeft) {
    _lastFeedbackTopLeft = feedbackTopLeft;
    final piece = ref.read(gameControllerProvider).tray[slot];
    final notifier = ref.read(dragPreviewProvider.notifier);
    if (piece == null) {
      notifier.state = null;
      return;
    }
    final origin = boardOriginForDrag(
      boardKey: _boardKey,
      piece: piece,
      feedbackTopLeft: _pieceTopLeft(slot, piece, feedbackTopLeft),
    );
    if (origin == null) {
      notifier.state = null;
      return;
    }
    final valid = ref
        .read(gameControllerProvider.notifier)
        .canPlace(slot, origin);
    notifier.state = DragPreview(piece: piece, origin: origin, valid: valid);
  }

  void _handleDrop(int slot, Offset feedbackTopLeft) {
    _lastFeedbackTopLeft = null;
    final piece = ref.read(gameControllerProvider).tray[slot];
    if (piece != null) {
      final origin = boardOriginForDrag(
        boardKey: _boardKey,
        piece: piece,
        feedbackTopLeft: _pieceTopLeft(slot, piece, feedbackTopLeft),
      );
      if (origin != null) {
        ref.read(gameControllerProvider.notifier).place(slot, origin);
      }
    }
    ref.read(dragPreviewProvider.notifier).state = null;
  }

  Future<void> _handleBombTap(Cell cell) async {
    final ok = await ref.read(gameControllerProvider.notifier).tryBomb(cell);
    ref.read(bombModeProvider.notifier).state = false;
    if (!ok && mounted) {
      final coins = ref.read(gameControllerProvider).coins;
      final missing = BoosterCosts.bomb - coins;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            missing > 0
                ? L10n.of(
                    context,
                  ).gameBombNeedsCoins(L10n.of(context).count(missing))
                : L10n.of(context).gameBombNotHere,
          ),
        ),
      );
    }
  }

  /// How long a finished run's result stands alone before a question that
  /// has nothing to do with it may open over it.
  static const Duration _resultFirst = Duration(milliseconds: 900);

  /// What a finished run may be followed by: at most one question, in the
  /// order of lib/game/first_session.dart — statistics, the leaderboard
  /// name, reminders.
  Future<void> _afterRun() async {
    final storage = ref.read(storageProvider);
    final stats = ref.read(statsConsentControllerProvider.notifier);
    if (stats.available &&
        ref.read(statsConsentControllerProvider) == null &&
        FirstSession.asksStatsAfterRun(
          finishedRuns: storage.lifetimeStats.games,
        )) {
      if (!await _resultStoodAlone() || !mounted) return;
      final allowed = await showStatsConsentDialog(context);
      if (allowed != null) await stats.set(allowed);
      return;
    }
    // A Qubbie moment on this result — the free first egg appearing, an egg
    // opening — is the one thing this game over shows; the name and the
    // reminders keep for the next. (The ready egg is read as well as the
    // list of newcomers: this may run before the pet controller opens it.)
    final pets = ref.read(petControllerProvider);
    if (FirstSession.petMomentComesFirst(
      finishedRuns: storage.lifetimeStats.games,
      starterChosen: pets.pets.starterChosen,
      eggOpens: pets.justHatched.isNotEmpty || pets.pets.hasReadyEgg,
    )) {
      return;
    }
    final snap = ref.read(gameControllerProvider);
    if (snap.askForName) {
      await _askForName();
      return;
    }
    if (FirstSession.asksForRemindersAfterRun(
      wasDaily: snap.isDaily,
      supported: ref.read(notificationServiceProvider).supported,
      enabled: storage.notificationsEnabled,
      askedBefore: storage.reminderPromptAsked ?? false,
    )) {
      if (!await _resultStoodAlone() || !mounted) return;
      await askForReminders(context, ref);
    }
  }

  /// Waits [_resultFirst]; false when the player has moved on meanwhile (a
  /// quick "Play again"), in which case the question keeps for another run.
  Future<bool> _resultStoodAlone() async {
    await Future<void>.delayed(_resultFirst);
    if (!mounted) return false;
    final snap = ref.read(gameControllerProvider);
    return snap.gameOver && !snap.finalizing;
  }

  /// The end-of-round question for a leaderboard name ([NamePrompt]).
  Future<void> _askForName() async {
    // Counted the moment it is shown: a dialog closed by leaving the app is
    // an answer too, and must not bring the question back every round.
    await ref.read(gameControllerProvider.notifier).namePromptShown();
    if (!mounted) return;
    final taken = await showNameDialog(context, mode: NameDialogMode.prompt);
    if (taken && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context).nameJoinedLeaderboard)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final snap = ref.watch(gameControllerProvider);
    final theme = ref.watch(activeThemeProvider);
    // Asked once the results are in, not while they are still being tallied,
    // so a question opens over a settled game-over screen.
    ref.listen<bool>(
      gameControllerProvider.select((s) => s.gameOver && !s.finalizing),
      (previous, settled) {
        if (settled && !(previous ?? false)) _afterRun();
      },
    );
    final bombMode = ref.watch(bombModeProvider);
    final effectiveBombMode = bombMode && !snap.isDaily;
    // While a piece is held, a second finger turns it — and must not press
    // a booster (they cost coins) or the home button on its way down.
    final holding = ref.watch(activeDragProvider) != null;
    // Compact means "not enough vertical room for the full chrome". A short
    // screen is one way to get there; a large system font is the other, and
    // it was not covered. At scale 2.0 on a 360x640 phone the board column had
    // 175 px to work with while the booster bar and the coach hint alone
    // wanted 213 — so the board and tray were squeezed to nothing and the
    // column overflowed. Measuring the height in text-scaled units catches
    // both causes with one rule, and the compact path already knows how to
    // shed the chrome.
    final media = MediaQuery.of(context);
    final effectiveHeight =
        media.size.height / (media.textScaler.scale(15) / 15);
    final compactLayout = effectiveHeight < 560;

    // Resolved once for both presentations: inline on a roomy screen, floating
    // over the board on a compact one. Two copies of this chain would drift.
    final compactHint = effectiveBombMode
        ? l10n.gameTapBoardCell
        : snap.onboardingHintStep != null
        ? onboardingHints(l10n)[snap.onboardingHintStep!]
        : snap.contextualHint != null
        ? coachHintText(l10n, snap.contextualHint!)
        : null;

    // Android's back button had no handling anywhere in the app. In the game
    // that meant: leaving mid-run with no word that the run is saved (so
    // players started a new one), and leaving with bomb-targeting still armed
    // globally, so it was still active on the next visit.
    return PopScope(
      canPop: !effectiveBombMode,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          if (snap.runActive) _confirmRunIsSaved();
          return;
        }
        ref.read(bombModeProvider.notifier).state = false;
      },
      child: Scaffold(
        backgroundColor: theme.background,
        body: SafeArea(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onPointerDown,
            child: Stack(
              children: [
                // The winter look brings snow, behind everything
                // (lib/game/winter_event.dart).
                if (ref.watch(
                      themeControllerProvider.select((s) => s.activeId),
                    ) ==
                    kWinterThemeId)
                  Positioned.fill(
                    child: MenuParticles(
                      colors: const [Colors.white],
                      snow: true,
                      count: 28,
                      reduced: ref.watch(reducedEffectsProvider),
                    ),
                  ),
                Column(
                  children: [
                    IgnorePointer(
                      ignoring: holding,
                      child: _Header(
                        score: snap.score,
                        highscore: snap.highscore,
                        coins: snap.coins,
                        combo: snap.combo,
                        comboMovesLeft: snap.comboMovesLeft,
                        lastPlacementAt: snap.lastPlacementAt,
                        fever: snap.feverLevel,
                        isDaily: snap.isDaily,
                        // A friend's Daily: their score in place of the
                        // best (lib/game/daily_invite.dart).
                        toBeat: snap.isDaily
                            ? scoreToBeatToday(ref.watch(dailyInviteProvider))
                            : null,
                        feverColor: theme.fever,
                        reducedEffects: ref.watch(reducedEffectsProvider),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const gap = 16.0;
                          // The bar is kept in compact mode, just laid out
                          // flatter. It used to disappear entirely, which took
                          // away boosters the player had paid coins for.
                          final boosterHeight = snap.isDaily
                              ? 0.0
                              : boosterBarHeight(
                                  context,
                                  compact: compactLayout,
                                );
                          final hintReserve =
                              !compactLayout &&
                                  (snap.onboardingHintStep != null ||
                                      snap.contextualHint != null ||
                                      effectiveBombMode)
                              ? coachHintHeight(context)
                              : 0.0;
                          // The board is capped rather than filling the width
                          // (MASTERPLAN.md D.6). Measured before capping: a
                          // 1200 dp tablet drew it 1176 px wide, 98 % of the
                          // screen, which turns every placement into a drag
                          // across the whole display and puts the far corners
                          // out of thumb reach.
                          //
                          // 560 leaves phones untouched: the widest common
                          // phone is around 480 dp, so maxWidth - 24 stays
                          // below the cap and nothing changes there. Only
                          // tablets and unfolded foldables see it, and there
                          // the surrounding Column centres what is left over.
                          final maxBoard = (constraints.maxWidth - 24)
                              .clamp(0.0, kMaxBoardWidth)
                              .toDouble();
                          // The tray takes whatever the board leaves over, within
                          // bounds, instead of a fixed height. A fixed tall tray
                          // overflowed on a 360x640 phone; a fixed short one drew
                          // the pieces far below board scale, which is what made
                          // them hard to judge.
                          final forBoardAndTray =
                              (constraints.maxHeight -
                                      boosterHeight -
                                      gap -
                                      hintReserve -
                                      2)
                                  .clamp(0.0, double.infinity)
                                  .toDouble();
                          final minTray = (compactLayout ? 96.0 : 104.0)
                              .clamp(0.0, forBoardAndTray)
                              .toDouble();
                          final maxTray = compactLayout ? 112.0 : 148.0;
                          // The tray is sized first and the board takes what is
                          // left. The other order looks equivalent and is not:
                          // sizing the board first and then clamping the tray UP
                          // to its minimum lets the two add up to more than the
                          // space there is. That is what overflowed by 3.8 px at
                          // font scale 2.0, where the booster bar is taller and
                          // the slack that used to hide it is gone.
                          final trayHeight = (forBoardAndTray - maxBoard)
                              .clamp(minTray, maxTray)
                              .clamp(0.0, forBoardAndTray)
                              .toDouble();
                          final boardSize = (forBoardAndTray - trayHeight)
                              .clamp(0.0, maxBoard)
                              .toDouble();
                          // The DragTarget spans board AND tray: with the
                          // finger-lift the finger sits below the hovering piece,
                          // so drops targeting the bottom rows happen while the
                          // finger is over the booster/tray area.
                          return DragTarget<int>(
                            onMove: (d) => _updateDragPreview(d.data, d.offset),
                            onLeave: (_) =>
                                ref.read(dragPreviewProvider.notifier).state =
                                    null,
                            onAcceptWithDetails: (d) =>
                                _handleDrop(d.data, d.offset),
                            builder: (context, _, _) => Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Shake(
                                  trigger: snap.clearEventId,
                                  enabled:
                                      snap.lastClearedLineCount >= 3 &&
                                      !ref.watch(reducedEffectsProvider),
                                  child: _FeverGlow(
                                    fever: snap.feverLevel,
                                    color: theme.fever,
                                    reduced: ref.watch(reducedEffectsProvider),
                                    child: SizedBox(
                                      width: boardSize,
                                      height: boardSize,
                                      // RepaintBoundaries isolate the animated
                                      // effect layers from the board — without
                                      // them every particle frame repaints the
                                      // whole surface, which flashes white on
                                      // iOS-Safari/PWA (canvas reallocation).
                                      child: Stack(
                                        children: [
                                          RepaintBoundary(
                                            child: BoardView(
                                              size: boardSize,
                                              board: snap.board,
                                              boardKey: _boardKey,
                                              onCellTap: effectiveBombMode
                                                  ? _handleBombTap
                                                  : null,
                                            ),
                                          ),
                                          // The row dissolves on the blocks
                                          // first, the explosion flies over it.
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: RepaintBoundary(
                                                child: ClearSweep(
                                                  size: boardSize,
                                                  cellSize: boardSize / 8,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: RepaintBoundary(
                                                child: ClearBurst(
                                                  size: boardSize,
                                                  cellSize: boardSize / 8,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: RepaintBoundary(
                                                child: JuiceOverlay(
                                                  size: boardSize,
                                                  cellSize: boardSize / 8,
                                                ),
                                              ),
                                            ),
                                          ),
                                          CoinPopup(size: boardSize),
                                          // The Qubbie (or its egg) on the top
                                          // edge. A filling layer that paints
                                          // past its bounds, not a child that
                                          // sticks out: the Stack clips every
                                          // effect at the board's edge as soon
                                          // as one positioned child overflows.
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: RepaintBoundary(
                                                child: PetOverlay(
                                                  size: boardSize,
                                                  cellSize: boardSize / 8,
                                                  // The compact hint lies on
                                                  // the top rows, where the
                                                  // Qubbie sits.
                                                  hidden:
                                                      compactLayout &&
                                                      compactHint != null,
                                                ),
                                              ),
                                            ),
                                          ),
                                          // On a compact layout the hint has no
                                          // row of its own, so it floats over
                                          // the board's top edge. Not over the
                                          // tray, which is what it first did:
                                          // "drag a block onto the grid" covered
                                          // the blocks it was pointing at. The
                                          // board's top rows are the emptiest
                                          // part of the screen while a hint is
                                          // showing, and nothing there is being
                                          // dragged.
                                          if (compactLayout &&
                                              compactHint != null)
                                            Positioned(
                                              top: 4,
                                              left: 4,
                                              right: 4,
                                              child: IgnorePointer(
                                                child: _CoachHint(
                                                  text: compactHint,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: gap),
                                if (!snap.isDaily)
                                  IgnorePointer(
                                    ignoring: holding,
                                    child: _BoosterBar(
                                      snap: snap,
                                      bombMode: effectiveBombMode,
                                      compact: compactLayout,
                                    ),
                                  ),
                                if (!compactLayout && effectiveBombMode)
                                  _CoachHint(text: l10n.gameTapBoardCell)
                                else if (!compactLayout &&
                                    snap.onboardingHintStep != null)
                                  _CoachHint(
                                    text: onboardingHints(
                                      l10n,
                                    )[snap.onboardingHintStep!],
                                  )
                                else if (!compactLayout &&
                                    snap.contextualHint != null)
                                  _CoachHint(
                                    text: coachHintText(
                                      l10n,
                                      snap.contextualHint!,
                                    ),
                                  ),
                                TrayView(
                                  boardCell: boardSize / 8,
                                  height: trayHeight,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                if (snap.gameOver) _GameOverOverlay(snap: snap),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Leaving mid-run keeps the run: say so, or the player assumes it is gone
  /// and starts a new one from the home screen.
  void _confirmRunIsSaved() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(L10n.of(context).gameRunSaved),
      ),
    );
  }
}

/// Compact live coin balance shown in the game header; pulses when it grows.
class _CoinChip extends StatelessWidget {
  const _CoinChip({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(coins),
      tween: Tween(begin: 1.18, end: 1.0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: GridColors.boardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: GridColors.gridLine),
        ),
        child: CoinAmount(
          amount: coins,
          size: 15,
          color: GridColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// A soft glow around the board that intensifies with the fever meter.
/// Widest the 8x8 board is ever drawn, in logical pixels.
///
/// Not a style choice: without it the board grew with the screen, and a drag
/// from the tray to a far corner became the length of the display. See the
/// comment at its use site for the measurements.
const double kMaxBoardWidth = 560;

class _FeverGlow extends StatelessWidget {
  const _FeverGlow({
    required this.fever,
    required this.color,
    required this.reduced,
    required this.child,
  });

  final double fever;
  final Color color;

  /// Reduced effects keep the layer but drop the blur, so the fever still
  /// marks the board without the bloom (MASTERPLAN.md D.5.1).
  final bool reduced;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = fever.clamp(0.0, 1.0);
    // The shadow layer is ALWAYS present (invisible at fever 0). Adding a
    // large-blur shadow on the fly forces the compositor to allocate a new
    // blur surface mid-clear, which flashes white on iOS-Safari/PWA.
    // Reduced effects therefore zero the radius rather than dropping the
    // BoxShadow -- removing it would reintroduce exactly that bug.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.004 + f * 0.6),
            blurRadius: Effects.blur(1 + f * 34, reduced: reduced),
            spreadRadius: Effects.spread(f * 4, reduced: reduced),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The in-run booster bar: undo, swap pieces, board bomb.
class _BoosterBar extends ConsumerWidget {
  const _BoosterBar({
    required this.snap,
    required this.bombMode,
    this.compact = false,
  });

  final GameSnapshot snap;
  final bool bombMode;

  /// Lays each button out as icon-beside-price instead of stacked, roughly a
  /// third of the height. Used where the full bar does not fit — a short
  /// screen, or a large system font. The alternative was dropping the bar
  /// altogether, which takes away boosters the player spent coins on, and
  /// takes them away from whoever most needs the larger text.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(gameControllerProvider.notifier);

    // One message used to cover three different causes — too few coins,
    // nothing to undo, and the Daily disallowing boosters — with a question
    // mark, which reads as if the app itself did not know.
    Future<void> run(Future<bool> action, {required int cost}) async {
      final ok = await action;
      if (ok || !context.mounted) return;
      final message = snap.coins < cost
          ? L10n.of(
              context,
            ).gameNeedsCoins(L10n.of(context).count(cost - snap.coins))
          : L10n.of(context).gameNotRightNow;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(duration: const Duration(seconds: 2), content: Text(message)),
      );
    }

    // "New pieces" for a video sits here, next to the swap it is the free
    // version of. It used to be a line of its own above the board: the first
    // sentence the game said to a new player was an offer to watch an ad, in
    // a game whose promise is that it never asks for one.
    final videoPieces =
        !snap.isDaily && !snap.gameOver && snap.luckyBlocksLeft > 0;
    if (videoPieces) {
      // Reported once per run (the controller dedupes), and starts loading
      // this offer's own video.
      controller.noteRewardedOffered(AdPlacement.luckyBlock);
    }

    // During the guided first moves the bar is there but not shown: three
    // priced buttons under an empty board explain nothing to someone placing
    // their first block. It keeps its place, so nothing shifts when it
    // appears with the first cleared line.
    final quiet = snap.onboardingHintStep != null;

    return IgnorePointer(
      ignoring: quiet,
      child: AnimatedOpacity(
        opacity: quiet ? 0 : 1,
        duration: const Duration(milliseconds: 350),
        child: SizedBox(
          height: boosterBarHeight(context, compact: compact),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!snap.isDaily) ...[
                _BoosterButton(
                  icon: AppIcons.undo,
                  label: L10n.of(context).boosterUndo,
                  cost: BoosterCosts.undo,
                  compact: compact,
                  enabled:
                      snap.canUndo &&
                      !snap.gameOver &&
                      snap.coins >= BoosterCosts.undo,
                  active: false,
                  onTap: () =>
                      run(controller.tryUndo(), cost: BoosterCosts.undo),
                ),
                _BoosterButton(
                  icon: AppIcons.swap,
                  label: L10n.of(context).boosterSwap,
                  cost: BoosterCosts.swap,
                  compact: compact,
                  enabled: !snap.gameOver && snap.coins >= BoosterCosts.swap,
                  active: false,
                  onTap: () =>
                      run(controller.trySwapPieces(), cost: BoosterCosts.swap),
                ),
                _BoosterButton(
                  icon: AppIcons.bomb,
                  label: L10n.of(context).boosterBomb,
                  cost: BoosterCosts.bomb,
                  compact: compact,
                  enabled: !snap.gameOver && snap.coins >= BoosterCosts.bomb,
                  active: bombMode,
                  onTap: () {
                    final notifier = ref.read(bombModeProvider.notifier);
                    notifier.state = !notifier.state;
                  },
                ),
                if (videoPieces)
                  _BoosterButton(
                    icon: Icons.card_giftcard_rounded,
                    label: L10n.of(context).boosterSwap,
                    semanticsLabel: L10n.of(context).gameNewPiecesVideo,
                    videosLeft: snap.luckyBlocksLeft,
                    compact: compact,
                    enabled: true,
                    active: false,
                    onTap: () => runRewardedAction(
                      context,
                      available: controller.rewardedAvailableFor(
                        AdPlacement.luckyBlock,
                      ),
                      action: controller.luckyBlock,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.active,
    required this.onTap,
    this.cost,
    this.videosLeft,
    this.semanticsLabel,
    this.compact = false,
  }) : assert((cost == null) != (videosLeft == null));

  /// Icon beside price on one line, label dropped. The icon carries the
  /// meaning — the label is the part that can go.
  final bool compact;

  final IconData icon;
  final String label;

  /// Coin cost rendered with the coin icon; null for a booster that costs a
  /// voluntary video instead.
  final int? cost;

  /// How many times this booster can still be had for a video in this run,
  /// shown next to a play symbol where the price would be.
  final int? videosLeft;

  /// What a screen reader says instead of [label] and the price.
  final String? semanticsLabel;

  Widget _price() {
    final cost = this.cost;
    if (cost != null) {
      return CoinAmount(
        amount: cost,
        size: 12,
        color: GridColors.textMuted,
        fontWeight: FontWeight.w600,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.play_circle_fill_rounded,
          size: 13,
          color: GridColors.fever,
        ),
        const SizedBox(width: 3),
        Text(
          '$videosLeft',
          style: const TextStyle(
            color: GridColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  final bool enabled;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? GridColors.fever
        : enabled
        ? GridColors.textPrimary
        : GridColors.textMuted;
    return Expanded(
      child: Semantics(
        // The compact form drops the visible label to save height. Without
        // this the button would read as an unnamed icon to a screen reader —
        // and the whole reason the compact form exists is a player using
        // larger text, who is more likely to be using one.
        label: semanticsLabel ?? (compact ? '$label, $cost' : null),
        excludeSemantics: semanticsLabel != null,
        button: true,
        enabled: enabled,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.4,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(12),
            child: compact
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: color, size: 20),
                      const SizedBox(width: 4),
                      Flexible(child: _price()),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: color, size: 22),
                      const SizedBox(height: 2),
                      // One line, shrunk if need be: the row has no height to
                      // spare, so a label that wraps ("Razveljavi" in
                      // Slovenian) overflows the button instead.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(color: color, fontSize: 12),
                        ),
                      ),
                      _price(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// A small pulsing coach banner used during the first-run guided moves.
class _CoachHint extends StatelessWidget {
  const _CoachHint({required this.text});

  final String text;

  static const _style = TextStyle(
    color: GridColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  /// The system's text scale if the hint fits [box] at it, else the largest
  /// 0.05 step below it that does — never below 1×. A hint that does not fit
  /// even then is left to the FittedBox around it.
  TextScaler _fittingScaler(BuildContext context, BoxConstraints box) {
    final system = MediaQuery.textScalerOf(context);
    final full = system.scale(_style.fontSize!) / _style.fontSize!;
    if (full <= 1 || !box.hasBoundedHeight) return system;
    final defaults = DefaultTextStyle.of(context);
    final painter = TextPainter(
      text: TextSpan(text: text, style: defaults.style.merge(_style)),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      locale: Localizations.maybeLocaleOf(context),
      textHeightBehavior:
          defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
    );
    try {
      for (var factor = full; factor > 1; factor -= 0.05) {
        final scaler = factor == full ? system : TextScaler.linear(factor);
        painter
          ..textScaler = scaler
          ..layout(maxWidth: box.maxWidth);
        if (painter.height <= box.maxHeight) return scaler;
      }
      return TextScaler.noScaling;
    } finally {
      painter.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: text,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(text),
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 300),
          builder: (context, t, child) => Opacity(opacity: t, child: child),
          child: SizedBox(
            height: coachHintHeight(context),
            child: Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: GridColors.boardBackground,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: GridColors.gridLine),
                ),
                // Re-wraps at the largest size that fits the two lines
                // coachHintHeight reserves, rather than ending in "…": at
                // twice the system font the combo hint ("Combo! Clear again
                // within 3 moves to keep it") needs more than two lines in
                // English and 37 other languages, and lost its end. A
                // FittedBox alone would shrink the block with the line breaks
                // of the full size: German at twice the font became a narrow
                // column of four lines, smaller than the default font. It is
                // only the last resort here, for a hint that fits at no size
                // above 1×.
                child: LayoutBuilder(
                  builder: (context, constraints) => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth,
                      ),
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        textScaler: _fittingScaler(context, constraints),
                        style: _style,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.score,
    required this.highscore,
    required this.coins,
    required this.combo,
    required this.comboMovesLeft,
    required this.lastPlacementAt,
    required this.fever,
    required this.isDaily,
    this.toBeat,
    required this.feverColor,
    required this.reducedEffects,
  });

  final int score;
  final int highscore;
  final int coins;
  final int combo;
  final int? comboMovesLeft;
  final DateTime? lastPlacementAt;
  final double fever;
  final bool isDaily;

  /// The score of the friend whose shared Daily this is, shown where the
  /// best score is otherwise; null on any other run.
  final int? toBeat;
  final Color feverColor;
  final bool reducedEffects;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 4),
      child: Column(
        children: [
          Row(
            children: [
              // The label takes all the width the coin chip leaves, and shrinks
              // if even that is too little (Turkish, or a larger font). Beside
              // a Spacer it got only half the free width, and "TÄGLICHE
              // CHALLENGE" ended in "…" at the default size in eight languages.
              if (isDaily)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      L10n.of(context).gameDailyChallengeLabel,
                      style: TextStyle(
                        color: GridColors.textMuted,
                        fontSize: 12,
                        letterSpacing: labelTracking(context, 1.2),
                      ),
                    ),
                  ),
                )
              else
                const Spacer(),
              // Live coin balance — updates as you clear lines.
              _CoinChip(coins: coins),
            ],
          ),
          const SizedBox(height: 4),
          // Four readouts on a 360 px phone. Score and best are the ones a
          // player looks for, so each gets a fixed share of the width and
          // never wraps; the combo badge and the speed bonus are transient
          // and share what is left in the middle.
          //
          // All four used to be equal Flexibles, which capped the score at a
          // quarter of the row: once the combo badge appeared the score broke
          // mid-number, "4,1/74" over three lines, and the label went
          // "SCOR/E". The overflow test could not see it — wrapping is not an
          // overflow. At large font sizes the numbers now scale down inside
          // their share instead (the reason the row was flexible at all: it
          // overflowed by 126 px at font scale 2.0).
          LayoutBuilder(
            builder: (context, constraints) {
              final side = constraints.maxWidth * 0.36;
              return Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: side),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.home_outlined,
                            color: GridColors.textMuted,
                          ),
                          tooltip: L10n.of(context).commonHome,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        Flexible(
                          child: _stat(
                            L10n.of(context).commonScore,
                            L10n.of(context).count(score),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (combo > 1)
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _ComboBadge(
                                combo: combo,
                                color: feverColor,
                                movesLeft: comboMovesLeft,
                              ),
                            ),
                          ),
                        if (combo > 1) const SizedBox(width: 6),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _SpeedBonus(
                              lastPlacementAt: lastPlacementAt,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: side),
                    child: switch (toBeat) {
                      final toBeat? => _stat(
                        L10n.of(context).gameBeatLabel,
                        L10n.of(context).count(toBeat),
                        alignEnd: true,
                      ),
                      null => _stat(
                        L10n.of(context).commonBest,
                        L10n.of(context).count(highscore),
                        alignEnd: true,
                      ),
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          _FeverBar(level: fever, color: feverColor),
          const SizedBox(height: 6),
          SpeedBar(
            lastPlacementAt: lastPlacementAt,
            color: GridColors.traySlots[0],
            reducedEffects: reducedEffects,
          ),
        ],
      ),
    );
  }

  /// A label over a number, each kept on one line: when the space is too
  /// narrow they scale down together rather than wrap.
  Widget _stat(String label, String value, {bool alignEnd = false}) {
    final alignment = alignEnd
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignment,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(color: GridColors.textMuted, fontSize: 11),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignment,
          child: Text(
            value,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(
              color: GridColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// Live readout of the speed bonus the next clear would earn.
///
/// The bonus is deliberately visible. The rule it replaces — a ten-second
/// combo clock — was invisible, which is why nobody read a draining bar as a
/// score deduction and why it could quietly decide a leaderboard. An incentive
/// the player cannot see is not an incentive.
class _SpeedBonus extends StatelessWidget {
  const _SpeedBonus({required this.lastPlacementAt});

  final DateTime? lastPlacementAt;

  @override
  Widget build(BuildContext context) {
    final last = lastPlacementAt;
    if (last == null) return const SizedBox.shrink();

    final elapsed = DateTime.now().difference(last);
    final remaining = ScoreKeeper.defaultSpeedZeroAbove - elapsed;
    if (remaining.isNegative) return const SizedBox.shrink();

    return TweenAnimationBuilder<double>(
      // Restarts on every placement, so the readout follows the real value
      // rather than drifting after a rebuild.
      key: ValueKey(last),
      tween: Tween(begin: remaining.inMilliseconds.toDouble(), end: 0),
      duration: remaining,
      builder: (context, msLeft, child) {
        final full =
            ScoreKeeper.defaultSpeedZeroAbove -
            ScoreKeeper.defaultSpeedFullBelow;
        final ratio = (msLeft / full.inMilliseconds).clamp(0.0, 1.0).toDouble();
        final percent = (ScoreKeeper.defaultSpeedBonusMax * ratio * 100)
            .round();
        if (percent <= 0) return const SizedBox.shrink();
        return Semantics(
          container: true,
          label: L10n.of(context).gameSpeedBonusSemantics(percent),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bolt_rounded,
                size: 15,
                color: GridColors.traySlots[0],
              ),
              Text(
                L10n.of(context).gameSpeedBonus(percent),
                // "+30%" stays "+30%" in an Arabic layout, not "30%+".
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: GridColors.traySlots[0],
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Combo indicator that pulses on each combo step and shows how many
/// non-clearing moves the streak still survives.
///
/// It used to be a draining time bar. That bar was honest about the old rule
/// and would be a lie about this one: nothing expires with the clock any more,
/// so pips that go out as moves are spent are what the player can actually act
/// on.
class _ComboBadge extends StatelessWidget {
  const _ComboBadge({
    required this.combo,
    required this.color,
    required this.movesLeft,
  });

  final int combo;
  final Color color;
  final int? movesLeft;

  @override
  Widget build(BuildContext context) {
    final label = TweenAnimationBuilder<double>(
      key: ValueKey(combo),
      tween: Tween(begin: 1.35, end: 1.0),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Text(
        L10n.of(context).gameComboMultiplier(combo),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );

    final left = movesLeft;
    if (left == null) return label;

    return Semantics(
      container: true,
      label: L10n.of(context).gameComboMovesLeft(left),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          label,
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < ScoreKeeper.defaultComboWindowMoves; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    width: 10,
                    height: 5,
                    decoration: BoxDecoration(
                      // Spent pips keep their outline, so the total stays
                      // readable instead of the row simply getting shorter.
                      color: i < left ? color : Colors.transparent,
                      border: Border.all(color: GridColors.emptyCell),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeverBar extends StatelessWidget {
  const _FeverBar({required this.level, required this.color});

  final double level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: level.clamp(0.0, 1.0),
        minHeight: 8,
        backgroundColor: GridColors.emptyCell,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

class _GameOverOverlay extends ConsumerWidget {
  const _GameOverOverlay({required this.snap});

  final GameSnapshot snap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final controller = ref.read(gameControllerProvider.notifier);
    final theme = ref.watch(activeThemeProvider);
    // The result gets a card of its own. It used to be loose text over the
    // dimmed board: the title sat on the score header, six kinds of lines ran
    // into the blocks behind them, and the one button that matters reached
    // from edge to edge of the screen. This is the screen a player sees more
    // often than any menu.
    //
    // Since 15.11.2026 (owner: the menu button was "soo klein, man siehts
    // nicht, da geht so viel ab") the actions sit at the foot of the card,
    // outside the scrolling part: whatever the run paid, "Play again" and
    // "Main menu" are always in view, full width, and never pushed off screen.
    final hasRewardList =
        snap.completedQuests.isNotEmpty ||
        snap.questSetsThisRun.isNotEmpty ||
        snap.achievementsUnlockedThisRun.isNotEmpty;
    return Container(
      color: Colors.black.withValues(alpha: 0.78),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            // The card catches a little of the theme's accent at the top.
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(theme.boardBackground, theme.placed, 0.16)!,
                theme.boardBackground,
              ],
              stops: const [0, 0.55],
            ),
            border: Border.all(
              color: theme.placed.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              const BoxShadow(
                color: Color(0x99000000),
                blurRadius: 32,
                offset: Offset(0, 14),
              ),
              BoxShadow(
                color: theme.placed.withValues(alpha: 0.18),
                blurRadius: 40,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                // When the rewards run longer than the card, they fade out
                // above the buttons instead of ending on a cut-off line. The
                // fade lies in the bottom padding, so a list that fits, or one
                // scrolled to its end, is never faded.
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [
                      0,
                      rect.height <= 0
                          ? 0
                          : ((rect.height - 28) / rect.height).clamp(0.0, 1.0),
                      1,
                    ],
                  ).createShader(rect),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: VividGradientText(
                            l10n.gameOver,
                            colors: theme.traySlots,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // A run ends for exactly one reason, and the overlay never said
                        // it. In a genre where the end always feels sudden, this is the
                        // whole lesson of the round.
                        Text(
                          snap.rotationCharges > 0 || snap.rotationFree
                              ? l10n.gameOverNoFit
                              : l10n.gameOverNoFitNoRotations,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: GridColors.textMuted,
                            fontSize: 14,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ResultScore(
                          score: snap.score,
                          best: snap.highscore,
                          // Only once the run is booked: before that the best score may
                          // still be the old one.
                          newRecord: !snap.finalizing && snap.isNewHighscore,
                          color: theme.placed,
                        ),
                        // Everything below is only known once the end-of-run bookkeeping
                        // has finished (~10 storage writes). Rendering it as it trickles
                        // in inserted up to six blocks ABOVE the buttons, so a quick tap
                        // on "Nochmal spielen" could land on the paid revive instead.
                        if (snap.finalizing) ...[
                          const SizedBox(height: 40),
                          const SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                          const SizedBox(height: 40),
                        ] else ...[
                          if (snap.levelsGainedThisRun > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: _LevelUpCard(
                                level: snap.playerLevel,
                                levelsGained: snap.levelsGainedThisRun,
                                rewards: snap.rewardsUnlockedThisRun,
                                reduced: ref.watch(reducedEffectsProvider),
                              ),
                            ),
                          // A newcomer, the free first egg, or the egg on its way.
                          const PetResultSection(),
                          if (snap.dailyStarsThisRun case final stars?)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                children: [
                                  Text(
                                    l10n.dailyGoalTitle,
                                    style: const TextStyle(
                                      color: GridColors.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  DailyStars(stars: stars, size: 30),
                                  if (ref.watch(dailyInviteProvider)
                                      case final invite?
                                      when invite.isFor(DateTime.now()))
                                    DailyInviteResult(
                                      invite: invite,
                                      score: snap.score,
                                    ),
                                  // Asked again once a name is chosen: that sends the
                                  // entry. Hidden while the Daily ranking is.
                                  if (kShownLeaderboards.contains(
                                    LeaderboardTab.daily,
                                  ))
                                    _DailyRank(key: ValueKey(snap.playerName)),
                                ],
                              ),
                            ),
                          if (snap.dailyChestThisRun > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.inventory_2_rounded,
                                    size: 17,
                                    color: GridColors.fever,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      l10n.dailyChestOpened,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: GridColors.fever,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  DiamondAmount(
                                    amount: snap.dailyChestThisRun,
                                    size: 15,
                                    color: GridColors.textPrimary,
                                  ),
                                ],
                              ),
                            ),
                          if (snap.winterGiftThisRun case final gift?)
                            _WinterDoorLine(
                              door: snap.winterDoorThisRun,
                              gift: gift,
                            ),
                          if (snap.isDaily && snap.streak > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    AppIcons.streak,
                                    size: 17,
                                    color: GridColors.fever,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      l10n.gameStreakDays(snap.streak),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: GridColors.fever,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (snap.coinsEarnedThisRun > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CoinAmount(
                                    amount: snap.coinsEarnedThisRun,
                                    prefix: '+',
                                    size: 17,
                                    color: GridColors.textPrimary,
                                  ),
                                  if (snap.coinsDoubled)
                                    const Text(
                                      '  ×2',
                                      style: TextStyle(
                                        color: GridColors.fever,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          if (snap.coinsEarnedThisRun > 0 &&
                              !snap.coinsDoubled) ...[
                            Builder(
                              builder: (context) {
                                controller.noteRewardedOffered(
                                  AdPlacement.doubleCoins,
                                );
                                return const SizedBox.shrink();
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: FilledButton.tonalIcon(
                                // A gold pill on its edge, like the big
                                // buttons, but as wide as its label: it is a
                                // bonus, not the way on.
                                style: vividFilledStyle(
                                  context,
                                  color: GridColors.fever,
                                  height: 48,
                                  fullWidth: false,
                                  textStyle: appTextStyle(
                                    context,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                onPressed: () => runRewardedAction(
                                  context,
                                  available: controller.rewardedAvailableFor(
                                    AdPlacement.doubleCoins,
                                  ),
                                  action: controller.doubleCoinsWithAd,
                                ),
                                icon: const Icon(
                                  Icons.play_circle_fill_rounded,
                                  size: 20,
                                ),
                                label: Text(l10n.gameDoubleCoins),
                              ),
                            ),
                          ],
                          // The daily reward is a separate pot from the coins earned by
                          // playing, so it gets its own optional double rather than being
                          // folded into the one above. Both stay voluntary: the reward is
                          // already credited before either is offered.
                          if (snap.dailyRewardThisRun > 0 &&
                              !snap.dailyRewardDoubled) ...[
                            Builder(
                              builder: (context) {
                                controller.noteRewardedOffered(
                                  AdPlacement.dailyDouble,
                                );
                                return const SizedBox.shrink();
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: FilledButton.tonalIcon(
                                // A gold pill on its edge, like the big
                                // buttons, but as wide as its label: it is a
                                // bonus, not the way on.
                                style: vividFilledStyle(
                                  context,
                                  color: GridColors.fever,
                                  height: 48,
                                  fullWidth: false,
                                  textStyle: appTextStyle(
                                    context,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                onPressed: () => runRewardedAction(
                                  context,
                                  available: controller.rewardedAvailableFor(
                                    AdPlacement.dailyDouble,
                                  ),
                                  action: controller.doubleDailyRewardWithAd,
                                ),
                                icon: const Icon(
                                  Icons.play_circle_fill_rounded,
                                  size: 20,
                                ),
                                label: Text(l10n.gameDoubleDaily),
                              ),
                            ),
                          ],
                          // The daily: everyone played the same pieces that day, so the
                          // board someone died in is worth comparing. An endless run is
                          // shared only when it set a new best (owner, 02.10.2026), as a
                          // score to beat; its board is no one else's.
                          if (snap.isDaily || snap.isNewHighscore)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: TextButton.icon(
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.maybeOf(
                                    context,
                                  );
                                  final outcome = snap.isDaily
                                      ? await shareDailyResult(
                                          context: context,
                                          ref: ref,
                                          l10n: l10n,
                                          board: snap.board,
                                          score: snap.score,
                                          bestCombo: snap.runBestCombo,
                                          date: DateTime.now(),
                                          rank: controller.knownDailyRank,
                                        )
                                      : await ref.read(sharerProvider)(
                                          buildBestShareText(
                                            l10n: l10n,
                                            score: snap.score,
                                          ),
                                        );
                                  // Only the clipboard route needs saying: a share sheet
                                  // that opened is its own feedback, and a cancel was the
                                  // player's own decision.
                                  if (outcome != ShareOutcome.copied) return;
                                  messenger?.showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.dailyShareCopied),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.ios_share_rounded,
                                  size: 18,
                                ),
                                label: Text(l10n.dailyShareButton),
                                style: vividTonalStyle(
                                  accent: VividAccents.sky,
                                  base: theme.boardBackground,
                                  height: 40,
                                  fullWidth: false,
                                ),
                              ),
                            ),
                          // What the run completed, in one tidy panel: one line per
                          // item, reading from the start edge like a list.
                          if (hasRewardList)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(top: 12),
                              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // One shape for every line: icon, what was
                                  // done, and what it paid at the end edge.
                                  for (final quest in snap.completedQuests)
                                    _RewardRow(
                                      icon: Icons.check_circle_rounded,
                                      iconColor: GridColors.placed,
                                      text:
                                          '${questPeriodName(l10n, quest.period)}: '
                                          '${quest.description(l10n)}',
                                      trailing: CoinAmount(
                                        amount: quest.coins,
                                        prefix: '+',
                                        size: 14,
                                        color: GridColors.fever,
                                      ),
                                    ),
                                  for (final period in snap.questSetsThisRun)
                                    _RewardRow(
                                      icon: Icons.stars_rounded,
                                      iconColor: GridColors.fever,
                                      text: questSetDoneText(l10n, period),
                                      trailing: DiamondAmount(
                                        amount: kQuestBonusDiamonds[period]!,
                                        prefix: '+',
                                        size: 14,
                                        color: GridColors.textPrimary,
                                      ),
                                    ),
                                  for (final reached
                                      in snap.achievementsUnlockedThisRun)
                                    _achievementRow(context, ref, reached),
                                ],
                              ),
                            ),
                          if (snap.starterOfferActive) ...[
                            const SizedBox(height: 20),
                            _StarterCard(hoursLeft: snap.starterHoursLeft),
                          ],
                          // The best score uploads to the leaderboard automatically in the
                          // background (see GameController.autoUploadBestScore) — a new best
                          // just gets a quiet confirmation, no button to tap.
                          if (snap.isNewHighscore &&
                              snap.playerName.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  AppIcons.trophy,
                                  size: 16,
                                  color: GridColors.placed,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l10n.gameBestSubmitted,
                                    style: const TextStyle(
                                      color: GridColors.placed,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 4),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Shown once the run is booked, like everything that pays.
              if (!snap.finalizing) _GameOverActions(snap: snap),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of the reward panel on the game-over card: an icon, what was
/// done, and — at the end edge — what it paid. Lines wrap rather than run off
/// the card: "Achievement: Spring cleaner" already overflowed a 360 px phone
/// in English, and most translations are longer.
class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.icon,
    required this.iconColor,
    required this.text,
    this.suffix,
    this.trailing,
    this.below,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  /// Right after the text, e.g. the stage of an achievement.
  final Widget? suffix;

  /// At the end edge: the reward.
  final Widget? trailing;

  /// Under the text, for a reward too wide for the end edge.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: GridColors.textPrimary,
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (suffix case final suffix?) ...[
                      const SizedBox(width: 6),
                      suffix,
                    ],
                  ],
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: 10),
                trailing,
              ],
            ],
          ),
          if (below case final below?)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 25, top: 2),
              child: below,
            ),
        ],
      ),
    );
  }
}

/// An achievement stage reached in this run, as a line of the reward panel.
/// What the stage pays is collected on the achievements screen, where the
/// Quests button's "!" points.
Widget _achievementRow(
  BuildContext context,
  WidgetRef ref,
  ReachedStage reached,
) {
  final l10n = L10n.of(context);
  final payout = ref
      .read(gameControllerProvider.notifier)
      .achievementStatuses
      .firstWhere((s) => s.track == reached.track)
      .rewardFor(reached.stage - 1);
  final label = AchievementRewardLabel(payout: payout, color: GridColors.fever);
  // Coins fit at the end edge; the animated skin of a last stage, with its
  // preview and name, gets a line of its own.
  final coinsOnly = payout.skinId == null;
  return _RewardRow(
    icon: AppIcons.trophy,
    iconColor: GridColors.fever,
    text: l10n.gameAchievementUnlocked(
      achievementTrackTitle(l10n, reached.track),
    ),
    // Stage reached, of five.
    suffix: Text(
      '${reached.stage}/${reached.track.stages}',
      textDirection: TextDirection.ltr,
      style: const TextStyle(
        color: GridColors.fever,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    ),
    trailing: coinsOnly ? label : null,
    below: coinsOnly ? null : label,
  );
}

/// The foot of the game-over card: "Play again" (primary, always free —
/// Qubble shows no forced ads), the coin revive when it is on offer, and the
/// way back to the main menu, all full width and finger-sized.
class _GameOverActions extends ConsumerWidget {
  const _GameOverActions({required this.snap});

  final GameSnapshot snap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final controller = ref.read(gameControllerProvider.notifier);
    final base = ref.watch(activeThemeProvider).boardBackground;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VividPlayButton(
            label: l10n.gamePlayAgain,
            icon: Icons.replay_rounded,
            height: 60,
            fontSize: 21,
            onPressed: () => controller.newGame(),
          ),
          // The revive costs coins; ads are never required to keep playing.
          if (!snap.isDaily && !snap.reviveUsed) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: snap.coins >= BoosterCosts.revive
                  ? () => controller.reviveWithCoins()
                  : null,
              icon: const Icon(Icons.favorite_rounded, size: 20),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: Text(l10n.gameReviveFor)),
                  const CoinAmount(
                    amount: BoosterCosts.revive,
                    size: 15,
                    color: GridColors.fever,
                  ),
                ],
              ),
              style: vividTonalStyle(
                accent: GridColors.fever,
                base: base,
                height: 50,
              ),
            ),
          ],
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.home_rounded, size: 24),
            label: Text(
              l10n.commonHome,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            style: vividTonalStyle(
              accent: Colors.white,
              base: base,
              height: 54,
              foreground: GridColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// The score of the run that just ended, large, with what it means: a new
/// record, or the best it is up against.
class _ResultScore extends StatelessWidget {
  const _ResultScore({
    required this.score,
    required this.best,
    required this.newRecord,
    required this.color,
  });

  final int score;
  final int best;
  final bool newRecord;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: l10n.gameOverPoints(score),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.count(score),
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 54,
                height: 1.05,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (newRecord)
          DecoratedBox(
            decoration: BoxDecoration(
              color: GridColors.fever.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: GridColors.fever, width: 1.2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    AppIcons.trophy,
                    size: 16,
                    color: GridColors.fever,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.gameNewRecord,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: GridColors.fever,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Text(
            '${l10n.commonBest} ${l10n.count(best)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GridColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// Animated level-up celebration on the game-over screen: a badge that pops
/// and glows, plus any cosmetics the new level(s) unlocked.
class _LevelUpCard extends StatefulWidget {
  const _LevelUpCard({
    required this.level,
    required this.levelsGained,
    required this.rewards,
    required this.reduced,
  });

  final int level;
  final int levelsGained;
  final List<LevelReward> rewards;

  /// Drop the pulsing halo, keep the card (MASTERPLAN.md D.5.1).
  final bool reduced;

  @override
  State<_LevelUpCard> createState() => _LevelUpCardState();
}

class _LevelUpCardState extends State<_LevelUpCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final title = widget.levelsGained == 1
        ? l10n.gameLevelReached(widget.level)
        : l10n.gameLevelsGained(widget.levelsGained, widget.level);

    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        // Pop in with an overshoot, then settle; the glow pulses once.
        final pop = Curves.elasticOut.transform(_c.value.clamp(0.0, 1.0));
        final glow = (1.0 - (_c.value - 0.5).abs() * 2).clamp(0.0, 1.0);
        return Transform.scale(
          scale: 0.6 + 0.4 * pop,
          child: Container(
            width: 300,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB03A), Color(0xFFFF7A59)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFB03A).withValues(alpha: glow * 0.7),
                  blurRadius: Effects.blur(26 * glow, reduced: widget.reduced),
                  spreadRadius: Effects.spread(
                    2 * glow,
                    reduced: widget.reduced,
                  ),
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(AppIcons.level, size: 22, color: Colors.white),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (widget.rewards.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final r in widget.rewards)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      r.kind == LevelRewardKind.theme
                          ? AppIcons.themes
                          : AppIcons.skins,
                      size: 15,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        l10n.gameRewardUnlocked(levelRewardName(l10n, r)),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// One-time starter pack card on the game-over screen (C.6).
class _StarterCard extends ConsumerWidget {
  const _StarterCard({required this.hoursLeft});

  final int hoursLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    return Container(
      width: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C6BFF), Color(0xFF4ECDC4)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            l10n.gameStarterOfferTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.gameStarterOfferReward,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.gameStarterOfferTimeLeft(hoursLeft),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              // The price used to be hardcoded as "1,99 €". Store prices vary
              // by country and can be changed in the console, so claiming one
              // in the app is both wrong for most players and a store-policy
              // problem. Read what the store actually reports.
              final iap = ref.read(iapServiceProvider);
              final product = iap.products
                  .where((p) => p.id == IapProducts.starter)
                  .firstOrNull;
              return FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: GridColors.background,
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: product == null
                    ? null
                    : () => iap.buy(IapProducts.starter),
                child: Text(
                  product == null
                      ? l10n.gameStarterOfferUnavailable
                      : l10n.gameStarterOfferPrice(product.price),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The shareable daily result: headline, stats, the day's stars (and the
/// place, once known), the board as emoji, and where to play it. Built here
/// rather than in an ARB string so the URL lives in one place instead of once
/// per language.
///
/// Without [withGrid] it is the caption under the result card
/// (lib/ui/share_card.dart): the picture already shows the board, so the
/// eight rows of emoji would only repeat it.
String buildDailyShareText({
  required L10n l10n,
  required Board board,
  required int score,
  required int bestCombo,
  required DateTime date,
  required int stars,
  ({int rank, int total})? rank,
  bool withGrid = true,
}) {
  return [
    l10n.dailyShareHeadline(DailyChallenge.dateKey(date)),
    l10n.dailyShareStats(l10n.count(score), bestCombo),
    [
      DailyShare.stars(stars),
      if (rank != null) l10n.dailyRank(rank.rank, rank.total),
    ].join(' · '),
    '',
    if (withGrid) ...[DailyShare.grid(board), ''],
    l10n.dailySharePlay(dailyShareUrl(date: date, score: score)),
  ].join('\n');
}

/// Shares a finished Daily: the result card as a picture, with the text
/// (without its emoji grid) as the caption. If the card cannot be drawn, the
/// text goes alone, grid and all, and nothing is lost but the picture.
///
/// Everything taken from [context] and [ref] is taken before the first
/// await: the game-over panel may be gone by the time the card is ready.
Future<ShareOutcome> shareDailyResult({
  required BuildContext context,
  required WidgetRef ref,
  required L10n l10n,
  required Board board,
  required int score,
  required int bestCombo,
  required DateTime date,
  ({int rank, int total})? rank,
}) async {
  final stars = DailyGoal.starsFor(score);
  final direction = Directionality.of(context);
  final theme = ref.read(activeThemeProvider);
  final skin = ref.read(activeSkinProvider);
  final accessory = ref.read(activeAccessoryProvider);
  final shareText = ref.read(sharerProvider);
  final shareImage = ref.read(imageSharerProvider);
  String text({required bool withGrid}) => buildDailyShareText(
    l10n: l10n,
    board: board,
    score: score,
    bestCombo: bestCombo,
    date: date,
    stars: stars,
    rank: rank,
    withGrid: withGrid,
  );

  final Uint8List png;
  try {
    png = await DailyShareCard.render(
      text: DailyCardText.of(
        l10n,
        score: score,
        bestCombo: bestCombo,
        date: date,
        rank: rank,
      ),
      board: board,
      stars: stars,
      theme: theme,
      skin: skin,
      accessory: accessory,
      direction: direction,
    );
  } catch (e) {
    debugPrint('result card failed, sharing the text alone: $e');
    return shareText(text(withGrid: true));
  }
  return shareImage(
    png: png,
    fileName: 'qubble-daily-${DailyChallenge.dateKey(date)}.png',
    caption: text(withGrid: false),
    fallbackText: text(withGrid: true),
  );
}

/// An invitation from the menu: a line about the game, and where to get it.
///
/// It brings no reward, to the one inviting or the one invited (owner,
/// 04.12.2026). Google: "We prohibit any manipulation of ratings, reviews,
/// or install counts" (support.google.com/googleplay/android-developer/
/// answer/9898684). The page names incentivized reviews and ratings and
/// says nothing about rewards for an invitation; none is given.
String buildInviteShareText({required L10n l10n}) {
  return [
    l10n.inviteShareText,
    '',
    l10n.dailySharePlay(kQubbleInviteUrl),
  ].join('\n');
}

/// A new endless best, as a score for a friend to beat, and where to play.
String buildBestShareText({required L10n l10n, required int score}) {
  return [
    l10n.bestShareText(l10n.count(score)),
    '',
    l10n.dailySharePlay(kQubbleBestShareUrl),
  ].join('\n');
}

/// Game over of a friend's shared Daily (lib/game/daily_invite.dart): did
/// this run beat their score? Under the day's stars.
class DailyInviteResult extends StatelessWidget {
  const DailyInviteResult({
    super.key,
    required this.invite,
    required this.score,
  });

  final DailyInvite invite;
  final int score;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final won = invite.beatenBy(score);
    final toBeat = l10n.count(invite.score);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        won ? l10n.dailyBeatWon(toBeat) : l10n.dailyBeatMissed(toBeat),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: won ? GridColors.fever : GridColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Where today's Daily stands in the day's ranking, under the stars. Taps
/// through to the ranking. Shows nothing offline.
class _DailyRank extends ConsumerStatefulWidget {
  const _DailyRank({super.key});

  @override
  ConsumerState<_DailyRank> createState() => _DailyRankState();
}

class _DailyRankState extends ConsumerState<_DailyRank> {
  late final Future<({int rank, int total})?> _rank = ref
      .read(gameControllerProvider.notifier)
      .todaysDailyRank();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final hasName = ref.watch(
      gameControllerProvider.select((s) => s.playerName.isNotEmpty),
    );
    return FutureBuilder<({int rank, int total})?>(
      future: _rank,
      builder: (context, snapshot) {
        final rank = snapshot.data;
        if (rank == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const LeaderboardScreen(initialTab: LeaderboardTab.daily),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.leaderboard_rounded,
                      size: 18,
                      color: GridColors.placed,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.dailyRank(rank.rank, rank.total),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: GridColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!hasName)
                  Text(
                    l10n.dailyRankNeedsName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: GridColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The web build. Still online, and a `?daily` link into it still opens the
/// Daily (lib/ui/daily_link.dart), but the share text no longer points here:
/// the web version has no priority (owner, 29.09.2026).
const String kQubbleWebUrl = 'https://f6vp76ctbb-stack.github.io/Qubble/';

/// Today's Daily in the web build — what shared results linked to until
/// 1.5.0. Older shared links keep working.
const String kQubbleDailyUrl = '$kQubbleWebUrl?$kDailyLinkFlag';

/// What shared results link to (owner, 30.09.2026): the Play listing, so a
/// shared result can turn into an install.
const String kQubblePlayListingUrl =
    'https://play.google.com/store/apps/details?id=com.thinkube.qubble';

/// The link under a shared Daily: the Play listing with a `referrer`, which
/// Play hands to the app after the install. It carries UTM tags, so shares
/// can be told apart from other installs where the reports show campaign
/// sources, and since 1.9.0 the day and the score (lib/game/daily_invite.dart):
/// a new player who installs from it starts on the same board, with the
/// score to beat.
String dailyShareUrl({required DateTime date, required int score}) =>
    '$kQubblePlayListingUrl&referrer='
    '${Uri.encodeComponent(DailyInvite.referrer(date: date, score: score))}';

/// The same listing for a shared new best, told apart by its medium.
const String kQubbleBestShareUrl =
    '$kQubblePlayListingUrl'
    '&referrer=utm_source%3Dqubble%26utm_medium%3Dbest_share';

/// The same listing for an invitation from the menu (owner, 04.12.2026).
const String kQubbleInviteUrl =
    '$kQubblePlayListingUrl'
    '&referrer=utm_source%3Dqubble%26utm_medium%3Dinvite';

/// Game over: the winter calendar door this run opened, and what was in it
/// (lib/game/winter_event.dart). Paid already; nothing to tap.
class _WinterDoorLine extends StatelessWidget {
  const _WinterDoorLine({required this.door, required this.gift});

  final int door;
  final WinterGift gift;

  static const _ice = Color(0xFF8FD3FF);

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 2,
            children: [
              const Icon(Icons.card_giftcard_rounded, size: 17, color: _ice),
              Text(
                l10n.winterDoorOpened(door),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _ice,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (gift.coins > 0)
                CoinAmount(
                  amount: gift.coins,
                  size: 15,
                  prefix: '+',
                  color: GridColors.textPrimary,
                ),
              if (gift.diamonds > 0)
                DiamondAmount(
                  amount: gift.diamonds,
                  size: 15,
                  prefix: '+',
                  color: GridColors.textPrimary,
                ),
            ],
          ),
          if (gift.keepsLook)
            Text(
              l10n.winterKeptForGood,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _ice,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}
