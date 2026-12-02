// The winter event in the running app (owner, 02.12.2026: "Weihnachtsupdate
// … als Event beim Store"): a finished run opens the calendar's next door and
// pays what is behind it, the twelfth keeps the look for good, the look goes
// on at the first start in the event and comes off after it, and the screens
// show the doors.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/seasonal.dart';
import 'package:gridpop/game/winter_event.dart';
import 'package:gridpop/l10n/app_localizations.dart';
import 'package:gridpop/monetization/ads.dart';
import 'package:gridpop/services/analytics.dart';
import 'package:gridpop/services/audio.dart';
import 'package:gridpop/services/haptics.dart';
import 'package:gridpop/services/storage.dart';
import 'package:gridpop/ui/screens/winter_calendar_screen.dart';
import 'package:gridpop/ui/state/game_controller.dart';
import 'package:gridpop/ui/state/theme_controller.dart';
import 'package:gridpop/ui/state/winter_controller.dart';
import 'package:gridpop/ui/theme.dart';
import 'package:gridpop/ui/widgets/qubbie_art.dart';
import 'package:gridpop/ui/widgets/qubbie_wardrobe.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/play_to_game_over.dart';

// Tuesday 22.12.2026, noon: in the event, no event weekend.
final _eventDay = DateTime(2026, 12, 22, 12);
// Tuesday 15.12.2026, noon: three days before it.
final _beforeDay = DateTime(2026, 12, 15, 12);

String _calendar(int opened, String lastDay) =>
    WinterCalendar(year: 2026, opened: opened, lastDay: lastDay).toJson();

Future<(GameController, Storage, List<String>)> _controller(
  DateTime day, [
  Map<String, Object> prefs = const {},
]) async {
  SharedPreferences.setMockInitialValues({'onboardingDone': true, ...prefs});
  final storage = await Storage.create();
  final granted = <String>[];
  final c = GameController(
    storage,
    Haptics(enabled: false),
    SilentAudio(),
    FakeAdService(),
    NoopAnalytics(),
    clock: SteppingClock().call,
    calendar: () => day,
    onCosmeticsGranted: () => granted.add('cosmetics'),
  );
  return (c, storage, granted);
}

Future<void> _playRound(GameController c) async {
  c.newGame(seed: 7);
  playToGameOver(c);
  await Future<void>.delayed(const Duration(milliseconds: 50));
}

void main() {
  group('a finished run', () {
    test('opens the next door and pays it on top of the run', () async {
      // The same run on the same day, once with today's door still shut
      // and once with it already open: the difference is the gift.
      final (c, storage, _) = await _controller(_eventDay);
      await _playRound(c);
      final (other, otherStorage, _) = await _controller(_eventDay, {
        'winter.calendar': _calendar(1, '2026-12-22'),
      });
      await _playRound(other);

      expect(c.state.winterDoorThisRun, 1);
      expect(c.state.winterGiftThisRun, kWinterGifts[0]);
      expect(storage.winterCalendar.opened, 1);
      expect(storage.winterCalendar.lastDay, '2026-12-22');
      expect(storage.coins - otherStorage.coins, kWinterGifts[0].coins);
      expect(other.state.winterDoorThisRun, 0);
      expect(other.state.winterGiftThisRun, isNull);
    });

    test('opens one door a day', () async {
      final (c, storage, _) = await _controller(_eventDay);
      await _playRound(c);
      await _playRound(c);
      expect(c.state.winterDoorThisRun, 0, reason: 'reset for the new run');
      expect(storage.winterCalendar.opened, 1);
    });

    test('pays diamonds behind a diamond door', () async {
      final (c, storage, _) = await _controller(_eventDay, {
        'winter.calendar': _calendar(2, '2026-12-21'),
      });
      final (other, otherStorage, _) = await _controller(_eventDay, {
        'winter.calendar': _calendar(3, '2026-12-22'),
      });
      await _playRound(c);
      await _playRound(other);
      expect(c.state.winterDoorThisRun, 3);
      expect(
        storage.diamonds - otherStorage.diamonds,
        kWinterGifts[2].diamonds,
      );
    });

    test('the twelfth door keeps the winter look for good', () async {
      final (c, storage, granted) = await _controller(_eventDay, {
        'winter.calendar': _calendar(11, '2026-12-21'),
      });
      await _playRound(c);
      expect(c.state.winterDoorThisRun, 12);
      expect(c.state.winterGiftThisRun!.keepsLook, isTrue);
      expect(storage.unlockedThemes, contains(kWinterThemeId));
      expect(granted, isNotEmpty, reason: 'the theme caches are rebuilt');
    });

    test('opens nothing before the event', () async {
      final (c, storage, _) = await _controller(_beforeDay);
      await _playRound(c);
      expect(c.state.winterDoorThisRun, 0);
      expect(storage.winterCalendar.opened, 0);
    });
  });

  group('the look', () {
    Future<ProviderContainer> container(
      DateTime day, [
      Map<String, Object> prefs = const {},
    ]) async {
      SharedPreferences.setMockInitialValues(prefs);
      final storage = await Storage.create();
      final c = ProviderContainer(
        overrides: [
          storageProvider.overrideWithValue(storage),
          hapticsProvider.overrideWithValue(Haptics(enabled: false)),
          audioProvider.overrideWithValue(SilentAudio()),
          gameCalendarProvider.overrideWithValue(() => day),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('is free to wear during the event, but never stored as owned', () async {
      final c = await container(_eventDay, {'coins': 600});
      final notifier = c.read(themeControllerProvider.notifier);
      expect(c.read(themeControllerProvider).isUnlocked(kWinterThemeId), isTrue);
      await notifier.setActive(kWinterThemeId);
      expect(c.read(themeControllerProvider).activeId, kWinterThemeId);
      // Buying another theme writes the owned set: still without it.
      await notifier.selectOrUnlock(
        kThemeCatalog.firstWhere((e) => e.id == 'fade'),
      );
      expect(c.read(storageProvider).unlockedThemes, isNot(contains(kWinterThemeId)));
    });

    test('is not there before the event', () async {
      final c = await container(_beforeDay);
      expect(c.read(themeControllerProvider).isUnlocked(kWinterThemeId), isFalse);
    });

    test('goes on at the first start in the event and off after it', () async {
      SharedPreferences.setMockInitialValues({'activeTheme': 'fade'});
      final storage = await Storage.create();

      await applyWinterLookOnStart(storage, _eventDay);
      expect(storage.activeTheme, kWinterThemeId);
      expect(storage.winterPreviousTheme, 'fade');

      // The player switches back; a later start in the event leaves it.
      await storage.setActiveTheme('classic');
      await applyWinterLookOnStart(storage, DateTime(2026, 12, 30));
      expect(storage.activeTheme, 'classic');

      // Wearing it again when the event ends: the look from before.
      await storage.setActiveTheme(kWinterThemeId);
      await applyWinterLookOnStart(storage, DateTime(2027, 1, 15));
      expect(storage.activeTheme, 'fade');
    });

    test('stays after the event for whoever opened the twelfth door', () async {
      SharedPreferences.setMockInitialValues({
        'activeTheme': kWinterThemeId,
        'unlockedThemes': [kWinterThemeId],
        'winter.lookYear': 2026,
        'winter.previousTheme': 'fade',
      });
      final storage = await Storage.create();
      await applyWinterLookOnStart(storage, DateTime(2027, 1, 20));
      expect(storage.activeTheme, kWinterThemeId);
    });
  });

  group('the hat', () {
    Future<ProviderContainer> container(
      DateTime day, [
      Map<String, Object> prefs = const {},
    ]) async {
      SharedPreferences.setMockInitialValues(prefs);
      final storage = await Storage.create();
      final c = ProviderContainer(
        overrides: [
          storageProvider.overrideWithValue(storage),
          gameCalendarProvider.overrideWithValue(() => day),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('every Qubbie wears it during the event; it can come off', () async {
      final c = await container(_eventDay);
      expect(c.read(winterHatProvider).worn, isTrue);
      await c.read(winterHatProvider.notifier).setWorn(false);
      expect(c.read(winterHatProvider).worn, isFalse);
      expect(c.read(winterHatProvider).available, isTrue);
      expect(c.read(storageProvider).winterHatOff, isTrue);
    });

    test('after the event only for whoever kept it', () async {
      expect(
        (await container(DateTime(2027, 2, 1))).read(winterHatProvider).worn,
        isFalse,
      );
      final kept = await container(DateTime(2027, 2, 1), {
        'unlockedThemes': [kWinterThemeId],
      });
      expect(kept.read(winterHatProvider).worn, isTrue);
    });

    test('a pose keeps everything else when the hat goes on', () {
      const pose = QubbiePose(
        eyes: QubbieEyes.happy,
        mouth: QubbieMouth.grin,
        wing: 0.5,
        look: Offset(0.2, -0.1),
        turn: 0.3,
        tilt: 0.1,
        facing: -1,
        flying: true,
        sweat: true,
        zzz: true,
        squash: 0.05,
        shadow: false,
      );
      final hat = pose.withHat();
      expect(hat.hat, isTrue);
      expect(hat.eyes, pose.eyes);
      expect(hat.mouth, pose.mouth);
      expect(hat.wing, pose.wing);
      expect(hat.look, pose.look);
      expect(hat.turn, pose.turn);
      expect(hat.tilt, pose.tilt);
      expect(hat.facing, pose.facing);
      expect(hat.flying, pose.flying);
      expect(hat.sweat, pose.sweat);
      expect(hat.zzz, pose.zzz);
      expect(hat.squash, pose.squash);
      expect(hat.shadow, pose.shadow);
      expect(identical(hat.withHat(), hat), isTrue);
    });

    testWidgets('pictures wear it only inside the wardrobe', (tester) async {
      late bool outside;
      late bool inside;
      await tester.pumpWidget(
        Column(
          children: [
            Builder(
              builder: (context) {
                outside = QubbieWardrobe.winterHatOf(context);
                return const SizedBox();
              },
            ),
            QubbieWardrobe(
              winterHat: true,
              child: Builder(
                builder: (context) {
                  inside = QubbieWardrobe.winterHatOf(context);
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      );
      expect(outside, isFalse);
      expect(inside, isTrue);
    });
  });

  group('the calendar screen', () {
    Future<void> pump(
      WidgetTester tester,
      Map<String, Object> prefs, {
      Locale locale = const Locale('en'),
    }) async {
      SharedPreferences.setMockInitialValues({'onboardingDone': true, ...prefs});
      final storage = await Storage.create();
      tester.view.physicalSize = const Size(412, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            storageProvider.overrideWithValue(storage),
            gameCalendarProvider.overrideWithValue(() => _eventDay),
          ],
          child: MaterialApp(
            theme: buildGridTheme(),
            locale: locale,
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: const WinterCalendarScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    WinterDoor door(WidgetTester tester, int n) =>
        tester.widget<WinterDoor>(find.byKey(ValueKey('winter-door-$n')));

    testWidgets('shows twelve doors: open ones, today\'s, the rest shut', (
      tester,
    ) async {
      await pump(tester, {'winter.calendar': _calendar(2, '2026-12-21')});
      expect(find.byType(WinterDoor), findsNWidgets(12));
      expect(door(tester, 1).state, WinterDoorState.open);
      expect(door(tester, 2).state, WinterDoorState.open);
      expect(door(tester, 3).state, WinterDoorState.today);
      expect(door(tester, 4).state, WinterDoorState.closed);
      expect(find.text('Today'), findsOneWidget);
      // What the last door holds is shown before it opens.
      expect(find.text('Look + hat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('after today\'s door, the next says tomorrow', (tester) async {
      await pump(tester, {'winter.calendar': _calendar(3, '2026-12-22')});
      expect(door(tester, 4).state, WinterDoorState.tomorrow);
      expect(find.text('Tomorrow'), findsOneWidget);
    });

    testWidgets('puts the winter look on', (tester) async {
      await pump(tester, const {});
      await tester.ensureVisible(find.text('Wear the winter look'));
      await tester.tap(find.text('Wear the winter look'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Winter look on'), findsOneWidget);
    });

    testWidgets('reads in German', (tester) async {
      await pump(tester, const {}, locale: const Locale('de'));
      expect(find.text('Geschenk-Kalender'), findsOneWidget);
      expect(find.text('Heute'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
