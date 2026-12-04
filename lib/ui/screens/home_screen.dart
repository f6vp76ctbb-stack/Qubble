/// Home screen: title, best score, coins, and entry into endless / daily.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/daily.dart';
import '../../game/daily_rewards.dart';
import '../../game/leveling.dart';
import '../../game/pet.dart';
import '../../game/piggy_bank.dart';
import '../../game/seasonal.dart';
import '../../game/streak.dart';
import '../../l10n/app_localizations.dart';
import '../../monetization/ads.dart';
import '../../monetization/iap.dart';
import '../../services/sharing.dart';
import '../format.dart';
import '../l10n_maps.dart';
import '../rewarded_action.dart';
import '../state/game_controller.dart';
import '../state/pet_controller.dart';
import '../state/settings_controller.dart';
import '../state/theme_controller.dart';
import '../theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/daily_stars.dart';
import '../widgets/menu_particles.dart';
import '../widgets/name_dialog.dart';
import '../widgets/notice_badge.dart';
import '../widgets/qubbie_picture.dart';
import '../widgets/vivid.dart';
import 'daily_screen.dart';
import 'designs_screen.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'leaderboard_screen.dart';
import 'puzzle_levels_screen.dart';
import 'qubbies_screen.dart';
import 'quests_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';
import 'stats_screen.dart';
import 'winter_calendar_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Room the best score leaves on either side for the Qubbie on the play
  /// button, which is drawn a little wider and reaches into the margin.
  static const double _homeQubbieWidth = 66;
  static const double _homeQubbieDrawn = 82;

  /// When the last back press happened, for the confirm-to-exit guard.
  DateTime? _lastBackPress;

  /// Android's back button used to close the app straight from the menu, with
  /// no confirmation — easy to hit by accident mid-session.
  bool _allowExit() {
    final now = DateTime.now();
    final last = _lastBackPress;
    if (last != null && now.difference(last) < const Duration(seconds: 2)) {
      return true;
    }
    _lastBackPress = now;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(L10n.of(context).homeBackToExit),
      ),
    );
    return false;
  }

  /// Shares an invitation: a line about the game and the Play link. Only
  /// the clipboard route needs saying, as on the game over: a share sheet
  /// that opened is its own feedback.
  Future<void> _inviteFriends() async {
    final l10n = L10n.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final outcome = await ref.read(sharerProvider)(
      buildInviteShareText(l10n: l10n),
    );
    if (outcome != ShareOutcome.copied) return;
    messenger?.showSnackBar(SnackBar(content: Text(l10n.inviteCopied)));
  }

  void _openGame(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const GameScreen()));
  }

  /// Choosing a first leaderboard name is optional and free. Later changes
  /// consume a purchased rename credit so a public identity stays stable.
  Future<void> _changeName(
    BuildContext context,
    WidgetRef ref,
    String currentName,
    int renameCredits,
  ) async {
    if (currentName.isEmpty) {
      await _renameDialog(context, firstName: true);
      return;
    }
    if (renameCredits > 0) {
      await _renameDialog(context);
      return;
    }
    final buy = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: GridColors.boardBackground,
        title: Text(
          L10n.of(dialogContext).nameChangeTitle,
          style: const TextStyle(color: GridColors.textPrimary),
        ),
        content: Text(
          L10n.of(dialogContext).nameChangeExplainer,
          style: const TextStyle(color: GridColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(L10n.of(dialogContext).commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(L10n.of(dialogContext).commonBuy),
          ),
        ],
      ),
    );
    if (buy ?? false) {
      await ref.read(iapServiceProvider).buy(IapProducts.rename);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context).nameChangeAfterPurchase)),
        );
      }
    }
  }

  Future<void> _renameDialog(
    BuildContext context, {
    bool firstName = false,
  }) async {
    final taken = await showNameDialog(
      context,
      mode: firstName ? NameDialogMode.firstName : NameDialogMode.rename,
    );
    if (taken && firstName && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context).nameJoinedLeaderboard)),
      );
    }
  }

  /// Opens the piggy bank (free when full, or early via a bonus video).
  void _handlePiggy(BuildContext context, WidgetRef ref, PiggyBank piggy) {
    if (piggy.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context).piggyFillingHint)),
      );
      return;
    }
    // Full or not, the piggy bank opens only with a voluntary bonus video
    // (owner, 16.11.2026: "das Sparschwein darf nicht ohne Video ausgezahlt
    // werden"). It is still a reward, never a purchase: no price anywhere.
    final controller = ref.read(gameControllerProvider.notifier);
    controller.noteRewardedOffered(AdPlacement.piggy);
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = L10n.of(dialogContext);
        return AlertDialog(
          backgroundColor: GridColors.boardBackground,
          title: Text(
            piggy.isFull ? l10n.piggyFullTitle : l10n.piggyTitle,
            style: const TextStyle(color: GridColors.textPrimary),
          ),
          content: Text(
            piggy.isFull
                ? l10n.piggyFullVideo(piggy.coins)
                : '${l10n.piggyProgress(piggy.coins, piggy.capacity)}'
                      '\n\n${l10n.piggyVideoHint}',
            style: const TextStyle(color: GridColors.textMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                piggy.isFull ? l10n.commonLater : l10n.piggyKeepSaving,
              ),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                runRewardedAction(
                  context,
                  available: controller.rewardedAvailableFor(AdPlacement.piggy),
                  action: controller.openPiggyWithAd,
                );
              },
              icon: const Icon(Icons.play_circle_fill_rounded, size: 20),
              label: Text(l10n.piggyOpenNow),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final snap = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final petView = ref.watch(petControllerProvider);
    // The one that plays along, or the egg on its way, for the play button.
    final Widget? homeQubbie = switch (petView.active) {
      final Pet pet => QubbiePicture(
        species: pet.species,
        stage: petView.pets.stageOf(pet.id),
        width: _homeQubbieDrawn,
      ),
      null => switch (petView.perchEgg) {
        final PetEgg egg => QubbiePicture.egg(
          width: _homeQubbieDrawn,
          cracks: egg.progress,
        ),
        null => null,
      },
    };

    final theme = ref.watch(activeThemeProvider);
    final winterSnow =
        ref.watch(themeControllerProvider.select((s) => s.activeId)) ==
        kWinterThemeId;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_allowExit()) SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: theme.background,
        body: Stack(
          children: [
            // The theme's background lifted into a gradient with soft glows
            // in its tray colours (owner, 15.11.2026: "farbiger, froh").
            Positioned.fill(
              child: VividBackdrop(
                base: theme.background,
                glows: theme.traySlots,
              ),
            ),
            // Subtle drifting particles behind everything.
            Positioned.fill(
              child: MenuParticles(
                colors: ref.watch(activeThemeProvider).traySlots,
                reduced: ref.watch(reducedEffectsProvider),
                // The winter look brings snow (lib/game/winter_event.dart).
                snow: winterSnow,
                count: winterSnow ? 36 : 16,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                // Scrolls when the content is taller than the screen (small phones,
                // landscape), while the Spacers still center it when there's room.
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            // One bar: the counters at the start, stats and
                            // settings at the end. The counters shrink
                            // together before anything wraps, so the bar
                            // stays one line at any font size.
                            Row(
                              children: [
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Row(
                                      children: [
                                        _PiggyChip(
                                          coins: snap.piggyCoins,
                                          capacity: snap.piggyCapacity,
                                          fullSeen: snap.piggyFullSeen,
                                          reducedEffects: ref.watch(
                                            reducedEffectsProvider,
                                          ),
                                          onTap: () {
                                            ref
                                                .read(
                                                  gameControllerProvider
                                                      .notifier,
                                                )
                                                .notePiggyTapped();
                                            _handlePiggy(
                                              context,
                                              ref,
                                              PiggyBank(
                                                coins: snap.piggyCoins,
                                                capacity: snap.piggyCapacity,
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _CoinPill(coins: snap.coins),
                                        const SizedBox(width: 8),
                                        _DiamondPill(diamonds: snap.diamonds),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                IconButton(
                                  // Icon-only, so the tooltip is also the
                                  // label a screen reader announces.
                                  tooltip: l10n.statsTitle,
                                  icon: const Icon(
                                    Icons.bar_chart_rounded,
                                    color: GridColors.textPrimary,
                                  ),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const StatsScreen(),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  // Icon-only, so the tooltip is also the
                                  // label a screen reader announces.
                                  tooltip: l10n.settingsTitle,
                                  icon: const Icon(
                                    Icons.settings_rounded,
                                    color: GridColors.textPrimary,
                                  ),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const SettingsScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(flex: 2),
                            // Compact brand + profile (deliberately understated).
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // The largest text on the screen, so it is the
                                // first thing to run out of room as the system
                                // font size goes up — and it sits next to a
                                // 48px minimum tap target that will not shrink.
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    // The brand in the theme's own block
                                    // colours.
                                    child: VividGradientText(
                                      l10n.appTitle,
                                      colors: theme.traySlots,
                                      style: const TextStyle(
                                        fontSize: 42,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                IconButton(
                                  tooltip: l10n.homeHowToPlay,
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.help_outline_rounded,
                                    color: GridColors.textMuted,
                                    size: 21,
                                  ),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const HowToPlayScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            // Playing never requires a name. Tapping this compact profile
                            // control opts into the public leaderboard; later renames are paid.
                            GestureDetector(
                              onTap: () => _changeName(
                                context,
                                ref,
                                snap.playerName,
                                snap.renameCredits,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    snap.playerName.isEmpty
                                        ? Icons.person_add_alt_1_outlined
                                        : Icons.person,
                                    size: 13,
                                    color: GridColors.textMuted,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      snap.playerName.isEmpty
                                          ? L10n.of(
                                              context,
                                            ).homeEnableLeaderboard
                                          : snap.supporter
                                          ? '${snap.playerName} ❤️'
                                          : snap.playerName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: GridColors.textMuted,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(
                                    snap.playerName.isEmpty
                                        ? Icons.arrow_forward_ios_rounded
                                        : snap.renameCredits > 0
                                        ? Icons.vpn_key_rounded
                                        : Icons.lock_outline_rounded,
                                    size: 12,
                                    color: GridColors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(flex: 3),
                            // Prominent best score, right above the play
                            // button — and on the button's edge the Qubbie
                            // (or its egg), as it sits on the board's. The
                            // score makes room for it on both sides, so it
                            // stays centred; only a very long one shrinks.
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Column(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          AppIcons.trophy,
                                          size: 15,
                                          color: VividAccents.gold,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            l10n.homeBestScore,
                                            style: TextStyle(
                                              color: GridColors.textPrimary
                                                  .withValues(alpha: 0.75),
                                              fontSize: 13,
                                              letterSpacing: labelTracking(
                                                context,
                                                2,
                                              ),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: homeQubbie == null
                                            ? 0
                                            : _homeQubbieWidth,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          l10n.count(snap.highscore),
                                          style: TextStyle(
                                            color: theme.placed,
                                            fontSize: 56,
                                            fontWeight: FontWeight.w900,
                                            height: 1.0,
                                            shadows: [
                                              Shadow(
                                                color: theme.placed.withValues(
                                                  alpha: 0.45,
                                                ),
                                                blurRadius: 24,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    _PrimaryButton(
                                      // A run in progress resumes instead of
                                      // silently restarting — including an
                                      // Endless run parked while the Daily
                                      // Challenge was played.
                                      label:
                                          snap.runActive ||
                                              snap.parkedEndlessRun
                                          ? l10n.homeContinueRun
                                          : l10n.commonPlay,
                                      onPressed: () {
                                        ref.read(musicProvider).ensureStarted();
                                        if (snap.runActive) {
                                          _openGame(context);
                                          return;
                                        }
                                        if (snap.parkedEndlessRun &&
                                            controller.resumeEndlessRun()) {
                                          _openGame(context);
                                          return;
                                        }
                                        controller.newGame();
                                        _openGame(context);
                                      },
                                    ),
                                  ],
                                ),
                                if (homeQubbie != null)
                                  PositionedDirectional(
                                    end: -12,
                                    // Feet a little into the button.
                                    bottom: 48,
                                    child: ExcludeSemantics(
                                      child: GestureDetector(
                                        key: const ValueKey('home-qubbie'),
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const QubbiesScreen(),
                                          ),
                                        ),
                                        child: homeQubbie,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if (snap.runActive || snap.parkedEndlessRun)
                              TextButton(
                                onPressed: () {
                                  ref.read(musicProvider).ensureStarted();
                                  controller.newGame();
                                  _openGame(context);
                                },
                                child: Text(
                                  l10n.homeNewRun,
                                  style: const TextStyle(
                                    color: GridColors.textMuted,
                                  ),
                                ),
                              ),
                            // Room for the button's edge and glow.
                            const SizedBox(height: 18),
                            _LevelBadge(
                              level: snap.playerLevel,
                              xp: snap.xpIntoLevel,
                              xpForNext: snap.xpForNextLevel,
                            ),
                            if (snap.weekendActive) ...[
                              const SizedBox(height: 12),
                              const _WeekendBanner(),
                            ],
                            if (winterEventActive(
                              ref.watch(gameCalendarProvider)(),
                            )) ...[
                              const SizedBox(height: 12),
                              WinterBanner(
                                calendar: ref
                                    .watch(storageProvider)
                                    .winterCalendar,
                                now: ref.watch(gameCalendarProvider)(),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const WinterCalendarScreen(),
                                  ),
                                ),
                              ),
                            ],
                            if (halloweenActive(
                              ref.watch(gameCalendarProvider)(),
                            )) ...[
                              const SizedBox(height: 12),
                              _HalloweenBanner(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ShopScreen(),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            if (snap.streakRepairAvailable) ...[
                              _StreakRepairBanner(streak: snap.streak),
                              const SizedBox(height: 14),
                            ],
                            _DailyCard(
                              streak: snap.streak,
                              playedToday: snap.dailyPlayedToday,
                              todayStars: _todayStars(ref, snap),
                              onPlay: () {
                                ref.read(musicProvider).ensureStarted();
                                controller.startDaily();
                                _openGame(context);
                              },
                              onOpenCalendar: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const DailyScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: _SecondaryButton(
                                    icon: Icons.emoji_events_rounded,
                                    label: l10n.homeLeaderboard,
                                    accent: VividAccents.gold,
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const LeaderboardScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SecondaryButton(
                                    icon: Icons.extension_rounded,
                                    label: l10n.homePuzzleMode,
                                    accent: VividAccents.violet,
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const PuzzleLevelsScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SecondaryButton(
                                    key: const ValueKey('home-qubbies'),
                                    icon: Icons.pets_rounded,
                                    // The Qubbie itself once there is one.
                                    leading: switch (petView.active) {
                                      final Pet pet => QubbiePicture(
                                        species: pet.species,
                                        stage: petView.pets.stageOf(pet.id),
                                        width: 30,
                                      ),
                                      null =>
                                        petView.perchEgg == null
                                            ? null
                                            : const QubbiePicture.egg(
                                                width: 30,
                                              ),
                                    },
                                    label: l10n.petsTitle,
                                    accent: VividAccents.pink,
                                    // The free first egg is waiting to be
                                    // chosen.
                                    notice: ref
                                        .read(petControllerProvider.notifier)
                                        .offersFirstEgg,
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const QubbiesScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _SecondaryButton(
                                    icon: Icons.flag_rounded,
                                    label: l10n.questsTitle,
                                    accent: VividAccents.mint,
                                    notice: controller.questNotice,
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const QuestsScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SecondaryButton(
                                    icon: Icons.palette_rounded,
                                    label: l10n.designsTitle,
                                    accent: VividAccents.sky,
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const DesignsScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SecondaryButton(
                                    // Down here rather than an icon in the
                                    // top bar, where players missed it
                                    // (owner, 28.09.2026).
                                    icon: Icons.shopping_bag_rounded,
                                    label: l10n.shopTitle,
                                    accent: VividAccents.orange,
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const ShopScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Shares the Play link; no reward for anyone
                            // (owner, 04.12.2026; buildInviteShareText).
                            TextButton.icon(
                              key: const ValueKey('home-invite'),
                              onPressed: _inviteFriends,
                              style: TextButton.styleFrom(
                                foregroundColor: GridColors.textPrimary,
                              ),
                              icon: const Icon(
                                Icons.person_add_alt_1_rounded,
                                size: 20,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.homeInviteFriends,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoinPill extends StatelessWidget {
  const _CoinPill({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return VividPill(
      accent: VividAccents.gold,
      base: GridColors.boardBackground,
      child: CoinAmount(
        amount: coins,
        size: 16,
        color: GridColors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _DiamondPill extends StatelessWidget {
  const _DiamondPill({required this.diamonds});

  final int diamonds;

  @override
  Widget build(BuildContext context) {
    return VividPill(
      accent: VividAccents.sky,
      base: GridColors.boardBackground,
      child: DiamondAmount(
        amount: diamonds,
        size: 16,
        color: GridColors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return VividPlayButton(label: label, onPressed: onPressed);
  }
}

/// The piggy bank on the home screen (owner, 28.09.2026): it glows softly
/// once there are coins in it, brighter the fuller it is, and when it is full
/// it blinks until tapped once ([PiggyAttention]). Under reduced effects the
/// blink becomes a steady full glow — no flashing.
class _PiggyChip extends StatefulWidget {
  const _PiggyChip({
    required this.coins,
    required this.capacity,
    required this.fullSeen,
    required this.reducedEffects,
    required this.onTap,
  });

  final int coins;
  final int capacity;
  final bool fullSeen;
  final bool reducedEffects;
  final VoidCallback onTap;

  @override
  State<_PiggyChip> createState() => _PiggyChipState();
}

class _PiggyChipState extends State<_PiggyChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  PiggyBank get _piggy =>
      PiggyBank(coins: widget.coins, capacity: widget.capacity);

  bool get _blinking =>
      !widget.reducedEffects &&
      _piggy.attention(fullSeen: widget.fullSeen) == PiggyAttention.blink;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_PiggyChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (_blinking && !_blink.isAnimating) {
      _blink.repeat(reverse: true);
    } else if (!_blinking && _blink.isAnimating) {
      _blink.stop();
      _blink.value = 0;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final piggy = _piggy;
    final attention = piggy.attention(fullSeen: widget.fullSeen);
    final lit = attention != PiggyAttention.none;
    return AnimatedBuilder(
      animation: _blink,
      builder: (context, _) {
        // Blinking swings between a soft and a full glow; otherwise the glow
        // follows the fill (a steady full glow when reduced effects stop the
        // blink).
        final strength = attention == PiggyAttention.blink
            ? (widget.reducedEffects ? 1.0 : 0.35 + 0.65 * _blink.value)
            : piggy.glowStrength;
        const accent = GridColors.fever;
        return InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              // Quiet, it is a pill like its neighbours, in pink; wanting
              // attention, it glows gold.
              color: lit
                  ? Color.lerp(
                      GridColors.boardBackground,
                      accent,
                      0.18 * strength,
                    )
                  : Color.alphaBlend(
                      VividAccents.pink.withValues(alpha: 0.16),
                      GridColors.boardBackground,
                    ),
              borderRadius: BorderRadius.circular(20),
              border: lit
                  ? Border.all(
                      color: accent.withValues(alpha: 0.35 + 0.65 * strength),
                      width: attention == PiggyAttention.blink ? 2 : 1.2,
                    )
                  : Border.all(
                      color: VividAccents.pink.withValues(alpha: 0.45),
                      width: 1.2,
                    ),
              boxShadow: lit
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.55 * strength),
                        blurRadius: 6 + 10 * strength,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.savings_rounded,
                  size: 18,
                  color: lit ? accent : VividAccents.pink,
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.coins}',
                  style: TextStyle(
                    color: lit ? accent : GridColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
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

/// October (owner, 30.09.2026): the Halloween designs are in the shop.
class _HalloweenBanner extends StatelessWidget {
  const _HalloweenBanner({required this.onTap});

  final VoidCallback onTap;

  static const _pumpkin = Color(0xFFFF8A1F);

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _pumpkin.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _pumpkin),
        ),
        child: Row(
          children: [
            const Icon(Icons.nightlight_round, size: 18, color: _pumpkin),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.halloweenTitle,
                    style: const TextStyle(
                      color: _pumpkin,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    l10n.halloweenBody,
                    style: const TextStyle(
                      color: GridColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: GridColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekendBanner extends StatelessWidget {
  const _WeekendBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: GridColors.fever.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GridColors.fever),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(AppIcons.celebrate, size: 16, color: GridColors.fever),
          const SizedBox(width: 7),
          // Flexible, and free to wrap: the label must survive narrow phones
          // and a large system font scale without overflowing the pill — but
          // not by ending in "…". At 1.3 "Wochenende: doppelte Mün…" hid the
          // one word that says what the bonus is.
          Flexible(
            child: Text(
              L10n.of(context).homeWeekendBonus,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: GridColors.fever,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({
    required this.level,
    required this.xp,
    required this.xpForNext,
  });

  final int level;
  final int xp;
  final int xpForNext;

  @override
  Widget build(BuildContext context) {
    final progress = xpForNext == 0 ? 0.0 : (xp / xpForNext).clamp(0.0, 1.0);
    // A panel across the full width, like the cards around it.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          // Each half shrinks to fit rather than ending in "…": at a larger
          // system font "120 / 800 XP" was cut in every language, and "Niveau
          // 14" or "المستوى 14" in some. Shrinking, not wrapping: the badge's
          // fixed width is invisible to the IntrinsicHeight around the home
          // column, which then measures a wrapped line as one and overflows.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    L10n.of(context).commonLevelShort(level),
                    style: const TextStyle(
                      color: GridColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    L10n.of(context).homeXpProgress(xp, xpForNext),
                    style: const TextStyle(
                      color: GridColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          // A gradient bar instead of a flat one.
          Container(
            height: 10,
            decoration: BoxDecoration(
              color: GridColors.emptyCell,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    colors: [VividAccents.violet, VividAccents.pink],
                  ),
                ),
              ),
            ),
          ),
          if (LevelSystem.nextReward(level) case final next?) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  next.kind == LevelRewardKind.theme
                      ? AppIcons.themes
                      : AppIcons.skins,
                  size: 13,
                  color: GridColors.textMuted,
                ),
                const SizedBox(width: 5),
                // Shrinks rather than cutting the reward off ("Poziom 16:
                // Motyw Dr…") at a larger system font — see the level row.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      L10n.of(context).homeNextUnlock(
                        next.level,
                        levelRewardName(L10n.of(context), next),
                      ),
                      style: const TextStyle(
                        color: GridColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StreakRepairBanner extends ConsumerWidget {
  const _StreakRepairBanner({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(gameControllerProvider.notifier)
      ..noteRewardedOffered(AdPlacement.streakRepair);

    Future<void> repair(Future<bool> action) async {
      final ok = await action;
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context).streakRepairFailed)),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GridColors.boardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GridColors.fever),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.streak, size: 18, color: GridColors.fever),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  L10n.of(context).streakRepairTitle(streak),
                  style: const TextStyle(
                    color: GridColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            L10n.of(context).streakRepairBody,
            style: const TextStyle(color: GridColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => repair(controller.repairStreakWithAd()),
                  child: Text(L10n.of(context).homeVideo),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => repair(controller.repairStreakWithCoins()),
                  child: const CoinAmount(
                    amount: StreakRepair.coinCost,
                    size: 16,
                    color: GridColors.background,
                    fontWeight: FontWeight.bold,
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

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.accent,
    this.notice = false,
    this.leading,
  });

  final IconData icon;

  /// Drawn in the icon's place when set, at the icon's height.
  final Widget? leading;
  final String label;
  final VoidCallback onPressed;

  /// The tile's own colour, so each mode is recognisable at a glance.
  final Color accent;

  /// Shows the bobbing "!" in the corner ([NoticeBadge]).
  final bool notice;

  @override
  Widget build(BuildContext context) {
    final button = _button();
    if (!notice) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        const PositionedDirectional(top: -6, end: -4, child: NoticeBadge()),
      ],
    );
  }

  Widget _button() {
    // Vertical layout (icon over label) so narrow third-width tiles never
    // wrap the text; the label scales down to fit if needed.
    return OutlinedButton(
      style: vividTileStyle(accent: accent, base: GridColors.boardBackground),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading case final picture?)
            SizedBox(
              height: 34,
              child: FittedBox(child: ExcludeSemantics(child: picture)),
            )
          else
            VividIconBubble(icon: icon, accent: accent),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Formatting for the daily card's countdown, out here so it can be tested
/// without exposing the private widget.
class DailyCardFormat {
  const DailyCardFormat._();

  /// "7h 12m", or "12m" inside the last hour. Deliberately not seconds: the
  /// label is built when the screen builds, so a ticking unit would already be
  /// wrong by the time it was drawn.
  static String remaining(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }
}

/// Stars of today's counted Daily, or null while today is open. A score of
/// 0 is a Daily played before the goal existed (the update day), which has
/// nothing to show.
int? _todayStars(WidgetRef ref, GameSnapshot snap) {
  if (!snap.dailyPlayedToday) return null;
  final score = ref.read(storageProvider).lastDailyScore;
  return score > 0 ? DailyGoal.starsFor(score) : null;
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({
    required this.streak,
    required this.playedToday,
    required this.onPlay,
    required this.onOpenCalendar,
    this.todayStars,
  });

  final int streak;

  /// The stars today's counted round reached; null while today is open.
  final int? todayStars;

  /// Today's daily is done. The card then says when the next one unlocks
  /// rather than "Open today", which read as an invitation to a run that no
  /// longer counts (MASTERPLAN.md D.3).
  final bool playedToday;

  final VoidCallback onPlay;

  /// Opens the calendar. It is also what tapping the card does once today is
  /// played, so the card always leads somewhere useful.
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    // Warm and bright: the one card that changes every day, so it should
    // look like an invitation (owner, 15.11.2026).
    return InkWell(
      onTap: playedToday ? onOpenCalendar : onPlay,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [VividAccents.orange, VividAccents.coral],
          ),
          boxShadow: vividLip(VividAccents.coral, glow: 0.35),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.92),
              ),
              child: const Icon(
                Icons.today_rounded,
                color: VividAccents.coral,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // One line: shrinks a little rather than breaking the
                  // card's title in two ("Tägliche / Challenge").
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      L10n.of(context).homeDailyChallenge,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  // Streak and status are two different facts, and the
                  // status is the one that says whether to tap. It used to
                  // live in the `else` of the streak, so a player on a running
                  // streak — the whole audience for the countdown — never saw
                  // it and read "Daily Challenge · 5 days" as an invitation to
                  // a run that no longer counted.
                  //
                  // A Wrap, not a Row: on a 360 dp phone the two did not fit
                  // on one line even in English, and the status was the half
                  // that got cut ("Open t…", "Next daily in 5…"). Now it moves
                  // to a line of its own instead.
                  Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (todayStars case final stars?)
                        DailyStars(stars: stars, size: 16),
                      if (streak > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              AppIcons.streak,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                L10n.of(context).homeDailyStreakDays(streak),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      Text(
                        playedToday
                            ? L10n.of(context).homeDailyNextIn(
                                DailyCardFormat.remaining(
                                  DailyChallenge.untilNextDaily(),
                                ),
                              )
                            : L10n.of(context).homeDailyOpenToday,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.92),
              ),
              icon: Icon(
                playedToday
                    ? Icons.calendar_month_rounded
                    : Icons.play_arrow_rounded,
                color: VividAccents.coral,
              ),
              tooltip: playedToday
                  ? L10n.of(context).homeDailyCalendar
                  : L10n.of(context).homeDailyOpenToday,
              onPressed: playedToday ? onOpenCalendar : onPlay,
            ),
          ],
        ),
      ),
    );
  }
}
