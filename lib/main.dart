import 'dart:async';

import 'package:flutter/foundation.dart'
    show
        LicenseEntryWithLineBreaks,
        LicenseRegistry,
        TargetPlatform,
        defaultTargetPlatform,
        kDebugMode,
        kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/app_localizations.dart';

import 'monetization/ads.dart';
import 'monetization/iap.dart';
import 'monetization/music_aware_ads.dart';
import 'services/analytics.dart';
import 'services/audio.dart';
import 'services/crash_reporter.dart';
import 'services/firebase_boot.dart';
import 'services/install_referrer.dart';
import 'services/notifications.dart';
import 'services/play_games.dart';
import 'services/review.dart';
import 'services/stats_consent.dart';
import 'services/storage.dart';
import 'ui/app_bootstrap.dart';
import 'ui/format.dart';
import 'ui/locale.dart';
import 'ui/state/game_controller.dart';
import 'ui/state/notifications_controller.dart';
import 'ui/state/settings_controller.dart';
import 'ui/state/stats_consent_controller.dart';
import 'ui/state/theme_controller.dart';
import 'ui/state/winter_controller.dart';
import 'ui/theme.dart';
import 'ui/widgets/error_screen.dart';
import 'ui/widgets/qubbie_wardrobe.dart';

Future<void> main() async {
  // A build failure would otherwise render Flutter's release-mode default: a
  // grey rectangle with no text. Installed before anything else so even a
  // failure during startup lands on a screen that says something.
  installErrorScreen();

  // Before any number is formatted: one digit system on every screen.
  useLatinDigits();

  WidgetsFlutterBinding.ensureInitialized();

  // Nunito ships inside the app, and its licence (SIL OFL 1.1) has to ship
  // with it. Package licences are collected by Flutter; asset fonts are not.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Nunito',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });

  // Portrait only. The play screen is a portrait design: in landscape the
  // compact fallback drops the whole booster bar, the "Neue Teile" button and
  // every coach hint, so an accidental rotation silently removed features.
  // A real landscape layout is its own piece of work, after the playtest.
  //
  // Not awaited: the platform applies the lock while the first frame is being
  // built, and the earliest a device could be rotated is long after that.
  unawaited(
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  );

  // Firebase is started here but collected further down. It does not depend on
  // the save file and the save file does not depend on it, so running them one
  // after the other simply added their two waits together in front of the
  // first frame. Starting it first also installs the crash handlers earlier,
  // which is the window a startup crash actually falls in.
  //
  // Nothing is sent before the player has said yes to statistics: the gate is
  // closed until the save file says otherwise (lib/services/stats_consent.dart).
  final statsGate = StatsConsentGate();
  final firebaseFuture = initFirebase(statsGate);

  // Storage is the one thing the app genuinely cannot run without. If it
  // fails, say so instead of dying before the first frame.
  final Storage storage;
  try {
    storage = await Storage.create();
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'qubble',
        context: ErrorDescription('loading the local save'),
      ),
    );
    // main returns here, so the Firebase future would otherwise go unobserved.
    // It is documented never to throw, but saying so explicitly costs nothing
    // and survives that guarantee being broken later.
    firebaseFuture.ignore();
    runApp(const StorageFailureApp());
    return;
  }

  // Now that a save exists, the error screen can offer to reset it — a broken
  // save is the failure cause the player can actually clear from in here.
  installErrorScreen(onReset: storage.resetProgress);

  statsGate.allowed = storage.statsConsent ?? false;

  // The winter event (01.12.–14.01.): its look goes on at the first start
  // in the event and comes off after it. Before the first frame, so no
  // screen shows the switch.
  try {
    await applyWinterLookOnStart(storage, DateTime.now());
  } catch (error) {
    debugPrint('winter look failed: $error');
  }

  // Configure audio as a GAME (ambient) before any player is created, so the
  // music never shows up in the system media controls like a Spotify track.
  //
  // Not awaited either: the first AudioPlayer is built when the first sound
  // plays, and the first sound needs a placement — a human tap, which is
  // several orders of magnitude further away than this channel call.
  unawaited(configureGameAudioSession());

  // Firebase (Analytics + Crashlytics) on native builds; null on web (the
  // stub) or when init fails — the game never depends on it. Started above;
  // by the time we get here it has usually already finished.
  final firebase = await firebaseFuture;
  // The SDKs remember their own switch across launches; the save file is
  // what decides, so it is applied on every start.
  if (firebase != null) {
    unawaited(firebase.collection.setEnabled(statsGate.allowed));
  }
  final analytics = firebase?.analytics ?? DebugAnalytics();
  final crashes = firebase?.crashes ?? DebugCrashReporter();

  // AdMob, in_app_purchase and flutter_local_notifications have no web
  // implementation — on the web/PWA build they throw when invoked (which was
  // breaking "Nochmal spielen"). Use stand-ins there; native builds use the
  // real services. The stand-ins for ads and purchases never pay out in the
  // public web build (NoAdService, LockedIap): it has no video to watch and
  // nothing to buy, so nothing may be had for free.
  final music = AudioplayersMusic();
  runApp(
    ProviderScope(
      overrides: [
        storageProvider.overrideWithValue(storage),
        audioProvider.overrideWithValue(AudioplayersAudio()),
        musicProvider.overrideWithValue(music),
        adServiceProvider.overrideWithValue(
          kIsWeb
              // Never the always-paying fake in the public web build.
              ? webAdService(debug: kDebugMode)
              // Hand it the analytics backend so paid-event revenue is
              // reported; DebugAnalytics prints it when Firebase is absent.
              // The music pauses for a video and comes back after it.
              : MusicAwareAds(GoogleAdService(analytics), music),
        ),
        // Web: the released PWA must never deliver purchases for free
        // (leaderboard fairness) — LockedIap has no products and never
        // delivers. FakeIap only in local debug web builds for development.
        iapServiceProvider.overrideWithValue(
          kIsWeb ? (kDebugMode ? FakeIap() : LockedIap()) : StoreIap(),
        ),
        analyticsProvider.overrideWithValue(analytics),
        crashReporterProvider.overrideWithValue(crashes),
        statsConsentGateProvider.overrideWithValue(statsGate),
        if (firebase != null)
          statsCollectionProvider.overrideWithValue(firebase.collection),
        // in_app_review has no web implementation either.
        reviewServiceProvider.overrideWithValue(
          kIsWeb ? const NoopReview() : StoreReview(),
        ),
        if (!kIsWeb)
          notificationServiceProvider.overrideWithValue(LocalNotifications()),
        // Play Games Services exist on Android only; Game Center (iOS) comes
        // with the App Store.
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
          playGamesProvider.overrideWithValue(const GooglePlayGames()),
        // A shared Daily's day and score, carried through the Play install
        // (lib/game/daily_invite.dart).
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
          installReferrerProvider.overrideWithValue(readInstallReferrer),
      ],
      child: const QubbleApp(),
    ),
  );
}

class QubbleApp extends ConsumerWidget {
  const QubbleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // English is the source language; every other language is a translation
    // of it. Any device language without a translation falls back to English.
    final locale = ref.watch(settingsControllerProvider).locale;
    final winterHat = ref.watch(winterHatProvider.select((s) => s.worn));

    return MaterialApp(
      onGenerateTitle: (context) => L10n.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildGridTheme(),
      locale: locale,
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: appSupportedLocales(web: kIsWeb),
      localeResolutionCallback: resolveAppLocale,
      home: const AppBootstrap(),
      // Above every route, so each Qubbie drawn anywhere wears the hat.
      builder: (context, child) => QubbieWardrobe(
        winterHat: winterHat,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// Shown when the local save cannot be opened at all — without this the app
/// would exit before the first frame with nothing on screen.
class StorageFailureApp extends StatelessWidget {
  const StorageFailureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qubble',
      debugShowCheckedModeBanner: false,
      theme: buildGridTheme(),
      // The language preference lives in the save file that just failed to
      // open, so this follows the device language instead.
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: appSupportedLocales(web: kIsWeb),
      localeResolutionCallback: resolveAppLocale,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Builder(
                builder: (context) {
                  final l10n = L10n.of(context);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🧩', style: TextStyle(fontSize: 44)),
                      const SizedBox(height: 12),
                      Text(
                        l10n.storageFailureTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.storageFailureBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
