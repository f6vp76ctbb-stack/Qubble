/// Runs one-time monetization init (ads consent + SDK, IAP purchase stream)
/// and wires IAP delivery to entitlements. Wraps the home screen.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/daily_invite.dart';
import '../game/first_session.dart';
import '../l10n/app_localizations.dart';
import '../monetization/iap.dart';
import '../monetization/purchase_delivery.dart';
import '../services/analytics.dart';
import '../services/install_referrer.dart';
import '../services/notification_planner.dart';
import 'daily_link.dart';
import 'l10n_maps.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/how_to_play_screen.dart';
import 'state/daily_invite_provider.dart';
import 'state/game_controller.dart';
import 'state/notifications_controller.dart';
import 'state/settings_controller.dart';
import 'state/skin_controller.dart';
import 'state/stats_consent_controller.dart';
import 'state/theme_controller.dart';
import 'widgets/reminder_prompt.dart';
import 'widgets/stats_consent_dialog.dart';

class AppBootstrap extends ConsumerStatefulWidget {
  const AppBootstrap({super.key});

  @override
  ConsumerState<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends ConsumerState<AppBootstrap>
    with WidgetsBindingObserver {
  /// First launch on which the rules may be offered unprompted. Launch 2 is
  /// taken by the notification opt-in.
  static const int _rulesFromLaunch = 3;

  PurchaseDelivery? _purchaseDelivery;

  /// Set when this launch opened a shared Daily: through the web link, or
  /// for a new player who installed from a shared result.
  bool _openedSharedDaily = false;

  /// Set when this launch put a new player straight onto the board.
  bool _openedFirstBoard = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Fire-and-forget: the UI is usable while ads/IAP warm up.
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Nothing observed the app lifecycle at all, so the music kept playing
  /// after the player switched away, and the run checkpoint was only ever
  /// written on a placement.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        unawaited(ref.read(musicProvider).pauseForBackground());
        unawaited(ref.read(storageProvider).setLastActive(DateTime.now()));
      case AppLifecycleState.resumed:
        final music = ref.read(musicProvider);
        unawaited(music.resumeIfEnabled().then((_) => music.recover()));
      case AppLifecycleState.inactive:
        break;
    }
  }

  /// Surfaces a failed or unavailable purchase. Without this a rejected
  /// purchase and a dead button looked exactly the same.
  void _onPurchaseFailure(IapFailure reason) {
    if (!mounted || reason == IapFailure.canceled) return;
    final message = switch (reason) {
      IapFailure.unavailable => L10n.of(context).iapUnavailable,
      IapFailure.error => L10n.of(context).iapFailed,
      IapFailure.canceled => '',
    };
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _init() async {
    // Force settings creation so sound/haptics flags apply from launch. Each
    // external subsystem is isolated: a store, notification or consent outage
    // must never prevent the remaining startup work.
    ref.read(settingsControllerProvider);
    // The music belongs to the whole app, not to a run (owner, 12.10.2026:
    // it only started with the game). Apps may play at once; a browser
    // waits for the first touch, which build() below forwards.
    if (!kIsWeb) unawaited(ref.read(musicProvider).ensureStarted());
    // What a new player meets first is the board, not a question
    // (lib/game/first_session.dart). Read before housekeeping counts this
    // launch.
    final storage = ref.read(storageProvider);
    final finishedRuns = storage.lifetimeStats.games;
    final earlierLaunches = storage.appOpenCount;
    // A new player may have installed from a friend's shared Daily
    // (lib/game/daily_invite.dart). Play is asked now, so that its answer
    // arrives alongside the rest of start-up rather than before the board.
    final referrer =
        FirstSession.opensBoard(finishedRuns: finishedRuns) &&
            !storage.installReferrerRead
        ? ref.read(installReferrerProvider)().catchError((Object _) => null)
        : null;
    if (FirstSession.asksStatsAtLaunch(
      finishedRuns: finishedRuns,
      earlierLaunches: earlierLaunches,
    )) {
      await _runSafely('statistics consent', _askStatsConsent);
    }
    await _runSafely(
      'in-app purchases',
      () => ref
          .read(iapServiceProvider)
          .initialize(_deliver, onFailure: _onPurchaseFailure),
    );
    await _runSafely('session housekeeping', _sessionStartHousekeeping);
    await _runSafely('shared daily link', _openSharedDaily);
    if (referrer != null) {
      await _runSafely('daily invite', () => _openInvitedDaily(referrer));
    }
    if (FirstSession.opensBoard(finishedRuns: finishedRuns)) {
      await _runSafely('first board', _openFirstBoard);
    }
    await _runSafely('returning-player rules', _showRulesOnReturn);
    await _runSafely(
      'ads/consent',
      () => ref.read(adServiceProvider).initialize(),
    );
  }

  Future<void> _runSafely(
    String subsystem,
    Future<void> Function() task,
  ) async {
    try {
      await task();
    } catch (error) {
      debugPrint('$subsystem initialization failed: $error');
    }
  }

  /// Asks once whether statistics and crash reports may be sent.
  ///
  /// First, before anything else asks for the player's attention: until there
  /// is an answer nothing is collected, so asking late would only lose the
  /// first session of everyone who says yes. Players updating from a version
  /// that never asked meet it on their next launch. Builds without statistics
  /// (web, tests) never ask.
  Future<void> _askStatsConsent() async {
    final controller = ref.read(statsConsentControllerProvider.notifier);
    if (!controller.available) return;
    if (ref.read(statsConsentControllerProvider) != null || !mounted) return;
    final allowed = await showStatsConsentDialog(context);
    if (allowed != null) await controller.set(allowed);
  }

  /// Shows the rules once, to a player who has come back.
  ///
  /// This used to fire on the very first launch, which put a wall of text
  /// between the icon tap and the first block — the single most expensive
  /// moment in the game, and the one where a casual player is most likely to
  /// leave. The genre explains itself: an 8x8 grid with three shapes under it
  /// needs no preamble, and the three-step coach in GameController already
  /// ties each explanation to the effect the player just saw.
  ///
  /// Waiting keeps what the screen was added for — a player who never finds
  /// the help icon still meets the rules — and spends it on someone who has
  /// played, so the words mean something. Players who opened it themselves are
  /// skipped, and it never shows twice.
  ///
  /// From the *third* launch, not the second: the notification opt-in prompt
  /// fires on the second, and it runs earlier in [_init], so the two would
  /// stack into a modal on a modal.
  Future<void> _showRulesOnReturn() async {
    // Not over a board someone came to play; it keeps for the next launch.
    if (_openedSharedDaily || _openedFirstBoard) return;
    final storage = ref.read(storageProvider);
    if (storage.howToPlaySeen || storage.onboardingDone) return;
    // appOpenCount was incremented by the housekeeping step just before this.
    if (storage.appOpenCount < _rulesFromLaunch) return;
    await storage.setHowToPlaySeen(true);
    if (!mounted) return;

    // Reported from here rather than from the screen: this is the unprompted
    // showing, and it is the one whose worth is in question. Opens from the
    // help icon are a different thing and are deliberately not counted.
    final analytics = ref.read(analyticsProvider);
    analytics.logEvent(AnalyticsEvent.rulesShown, {
      'launch': storage.appOpenCount,
    });
    final openedAt = DateTime.now();

    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HowToPlayScreen()),
    );

    analytics.logEvent(AnalyticsEvent.rulesDismissed, {
      'seconds': DateTime.now().difference(openedAt).inSeconds,
    });
  }

  /// Puts a player who has never finished a run straight onto the board.
  ///
  /// The menu has nothing to tell them yet: a best score of zero, empty
  /// balances, six doors. A run already under way (the app was closed in the
  /// middle of the first one) is resumed, not restarted.
  Future<void> _openFirstBoard() async {
    if (!mounted || _openedSharedDaily) return;
    final controller = ref.read(gameControllerProvider.notifier);
    final snap = ref.read(gameControllerProvider);
    if (!snap.runActive) {
      if (!(snap.parkedEndlessRun && controller.resumeEndlessRun())) {
        controller.newGame();
      }
    }
    _openedFirstBoard = true;
    // Not awaited: the rest of start-up must not wait for the run to end.
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const GameScreen()),
      ),
    );
  }

  /// Opens today's Daily for someone who followed a shared result
  /// (lib/ui/daily_link.dart).
  ///
  /// Already played today: nothing to open, and the home screen's Daily card
  /// says when the next one starts. A Daily already under way is resumed
  /// rather than restarted, so reloading the page cannot throw away a run.
  Future<void> _openSharedDaily() async {
    if (!mounted || !isDailyLink(ref.read(launchUriProvider))) return;
    final snap = ref.read(gameControllerProvider);
    if (snap.dailyPlayedToday) return;
    if (!(snap.runActive && snap.isDaily)) {
      ref.read(gameControllerProvider.notifier).startDaily();
    }
    _openedSharedDaily = true;
    // Not awaited: the rest of start-up must not wait for the run to end.
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const GameScreen()),
      ),
    );
  }

  /// Opens a friend's Daily for a new player who installed from their shared
  /// result (lib/game/daily_invite.dart): the same board, with the friend's
  /// score to beat beside the run.
  ///
  /// Owner, 04.12.2026: new players only (Play is asked only for them), and
  /// a day that is over by this phone's calendar starts the game as usual.
  Future<void> _openInvitedDaily(Future<String?> referrer) async {
    final answer = await referrer;
    // No answer from Play: asked again on the next launch, while still new.
    if (answer == null || !mounted) return;
    final storage = ref.read(storageProvider);
    await storage.setInstallReferrerRead(true);
    final invite = DailyInvite.parse(answer);
    if (invite == null || !invite.isFor(DateTime.now()) || !mounted) return;
    if (_openedSharedDaily ||
        ref.read(gameControllerProvider).dailyPlayedToday) {
      return;
    }
    await storage.setDailyInvite(invite.encode());
    if (!mounted) return;
    ref.invalidate(dailyInviteProvider);
    final snap = ref.read(gameControllerProvider);
    if (!(snap.runActive && snap.isDaily)) {
      ref.read(gameControllerProvider.notifier).startDaily();
    }
    _openedSharedDaily = true;
    // Not awaited: the rest of start-up must not wait for the run to end.
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const GameScreen()),
      ),
    );
  }

  /// Comeback gift, app-open counting, opt-in prompt, and re-scheduling.
  Future<void> _sessionStartHousekeeping() async {
    final storage = ref.read(storageProvider);
    final now = DateTime.now();

    // Comeback gift for returning after a long absence (before updating time).
    final gift = NotificationPlanner.comebackGift(
      lastActive: storage.lastActive,
      now: now,
    );
    if (gift > 0) {
      await ref.read(gameControllerProvider.notifier).grantCoins(gift);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context).comebackGift(gift))),
        );
      }
    }
    await storage.setLastActive(now);

    // Achievement stages (12.10.2026): what is reached already waits to be
    // collected rather than announced.
    await ref.read(gameControllerProvider.notifier).startAchievementStages();

    final opens = storage.appOpenCount + 1;
    await storage.setAppOpenCount(opens);

    // Retry a best-score upload that may have failed offline last time.
    ref.read(gameControllerProvider.notifier).autoUploadBestScore();

    // Play Games catches up with what was earned before it existed or while
    // offline. Not awaited: it first waits for the start-up sign-in.
    unawaited(ref.read(playGamesSyncProvider).sync());

    // Publish the cohort properties once per launch, after the launch counter
    // and any comeback gift have settled.
    ref.read(gameControllerProvider.notifier).refreshCohortProperties();

    // Keep any already-scheduled notifications fresh, in the current language.
    if (mounted) {
      final l10n = L10n.of(context);
      await ref
          .read(notificationsControllerProvider.notifier)
          .refresh(
            texts: notificationTexts(l10n),
            channelDescription: l10n.notificationChannelDescription,
          );
    }

    // The reminder question: never on the very first launch, only where a
    // reminder can arrive (the web build asked too, and its "yes" did
    // nothing), once — and not over the board a new player is sent to. Its
    // better moment is the end of the first Daily (GameScreen); this is for
    // players who never play one.
    //
    // An install from before the key existed was asked at its second launch,
    // by the rule of that time.
    if (storage.reminderPromptAsked == null) {
      await storage.setReminderPromptAsked(opens > 2);
    }
    if (mounted &&
        FirstSession.asksForRemindersAtLaunch(
          launchNumber: opens,
          finishedRuns: storage.lifetimeStats.games,
          supported: ref.read(notificationServiceProvider).supported,
          enabled: storage.notificationsEnabled,
          askedBefore: storage.reminderPromptAsked ?? false,
        )) {
      await askForReminders(context, ref);
    }
  }

  PurchaseDelivery _createPurchaseDelivery() {
    final controller = ref.read(gameControllerProvider.notifier);
    return PurchaseDelivery(
      storage: ref.read(storageProvider),
      grantCoins: controller.grantCoins,
      grantDiamonds: controller.grantDiamonds,
      grantTheme: ref.read(themeControllerProvider.notifier).grantTheme,
      grantSkin: ref.read(skinControllerProvider.notifier).grantSkin,
      markSupporter: controller.applySupporter,
      markStarterPurchased: controller.markStarterPurchased,
      grantRenameCredit: controller.grantRenameCredit,
      analytics: ref.read(analyticsProvider),
    );
  }

  /// Applies a purchased/restored product through one serialized delivery
  /// queue for the lifetime of this app instance.
  Future<void> _deliver(String productId) {
    final delivery = _purchaseDelivery ??= _createPurchaseDelivery();
    return delivery.deliver(productId);
  }

  @override
  Widget build(BuildContext context) {
    // Any first touch starts the music — the only start a browser allows.
    // Safe to repeat: ensureStarted returns at once while it plays.
    return Listener(
      onPointerDown: (_) => unawaited(ref.read(musicProvider).ensureStarted()),
      child: const HomeScreen(),
    );
  }
}
