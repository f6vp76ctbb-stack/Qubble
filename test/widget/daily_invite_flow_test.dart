// A shared Daily's link carries its day and score through the Play install
// (lib/game/daily_invite.dart). A new player who installs from it starts on
// that Daily, with the friend's score to beat where the best score is
// otherwise (owner, 04.12.2026: new players only; a day that is over starts
// the game as usual).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/board.dart';
import 'package:gridpop/game/daily.dart';
import 'package:gridpop/game/daily_invite.dart';
import 'package:gridpop/game/piece.dart';
import 'package:gridpop/l10n/app_localizations.dart';
import 'package:gridpop/services/install_referrer.dart';
import 'package:gridpop/services/leaderboard.dart';
import 'package:gridpop/services/storage.dart';
import 'package:gridpop/ui/app_bootstrap.dart';
import 'package:gridpop/ui/daily_link.dart';
import 'package:gridpop/ui/screens/game_screen.dart';
import 'package:gridpop/ui/state/game_controller.dart';
import 'package:gridpop/ui/theme.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What Play answers, and how often it was asked.
class _Play {
  _Play(this.answer);

  final String? answer;
  int asked = 0;

  Future<String?> read() async {
    asked++;
    return answer;
  }
}

Future<(ProviderContainer, Storage)> _container(
  _Play play, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final storage = await Storage.create();
  final container = ProviderContainer(
    overrides: [
      storageProvider.overrideWithValue(storage),
      launchUriProvider.overrideWithValue(null),
      installReferrerProvider.overrideWithValue(play.read),
      leaderboardServiceProvider.overrideWithValue(
        LeaderboardService(
          client: MockClient((_) async => http.Response('[]', 200)),
          storage: storage,
        ),
      ),
    ],
  );
  return (container, storage);
}

/// Boots the real AppBootstrap, as a launch of the app does.
Future<void> _boot(WidgetTester tester, ProviderContainer container) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildGridTheme(),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: const AppBootstrap(),
      ),
    ),
  );
  // _init runs in a post-frame callback and awaits several steps; the screens
  // animate forever, so pump fixed frames rather than settling.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

bool _placeSomething(GameController c) {
  for (var slot = 0; slot < c.state.tray.length; slot++) {
    final p = c.state.tray[slot];
    if (p == null) continue;
    for (var r = 0; r <= Board.size - p.height; r++) {
      for (var col = 0; col <= Board.size - p.width; col++) {
        if (c.canPlace(slot, Cell(r, col))) {
          c.place(slot, Cell(r, col));
          return true;
        }
      }
    }
  }
  return false;
}

/// Plays the first fit until nothing fits: the run ends on its own.
void _playToGameOver(GameController c) {
  var guard = 0;
  while (!c.state.gameOver && guard++ < 3000) {
    if (_placeSomething(c)) continue;
    var rotated = false;
    for (var slot = 0; slot < c.state.tray.length && !rotated; slot++) {
      if (c.state.tray[slot] == null) continue;
      for (var i = 0; i < 3; i++) {
        if (!c.rotateTray(slot)) break;
        if (_placeSomething(c)) {
          rotated = true;
          break;
        }
      }
    }
    if (!rotated) break;
  }
}

String _today() => DailyChallenge.dateKey(DateTime.now());

void main() {
  testWidgets('a new player from a shared Daily starts on it, with the score '
      'to beat in place of the best', (tester) async {
    final play = _Play(
      DailyInvite.referrer(date: DateTime.now(), score: 4213),
    );
    final (container, storage) = await _container(play);
    addTearDown(container.dispose);
    await _boot(tester, container);

    expect(find.byType(GameScreen), findsOneWidget);
    expect(container.read(gameControllerProvider).isDaily, isTrue);
    expect(find.text('TO BEAT'), findsOneWidget);
    expect(find.text('4,213'), findsOneWidget);
    expect(find.text('BEST'), findsNothing);
    expect(play.asked, 1);
    expect(storage.installReferrerRead, isTrue);
    expect(storage.dailyInvite, '${_today()}|4213');
  });

  testWidgets('its game over says whether the friend\'s score was beaten', (
    tester,
  ) async {
    // A score no run reaches here, so the run misses it.
    final play = _Play(
      DailyInvite.referrer(date: DateTime.now(), score: DailyInvite.maxScore),
    );
    final (container, _) = await _container(play);
    addTearDown(container.dispose);
    await _boot(tester, container);

    _playToGameOver(container.read(gameControllerProvider.notifier));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    final snap = container.read(gameControllerProvider);
    expect(snap.gameOver, isTrue);
    expect(snap.dailyStarsThisRun, isNotNull);
    expect(
      find.text('The score to beat was 99,999,999 points.'),
      findsOneWidget,
    );
  });

  testWidgets('a day that is over starts the game as usual', (tester) async {
    final play = _Play(
      DailyInvite.referrer(
        date: DateTime.now().subtract(const Duration(days: 1)),
        score: 4213,
      ),
    );
    final (container, storage) = await _container(play);
    addTearDown(container.dispose);
    await _boot(tester, container);

    // The first board, as for every new player: endless, no score to beat.
    expect(find.byType(GameScreen), findsOneWidget);
    expect(container.read(gameControllerProvider).isDaily, isFalse);
    expect(find.text('TO BEAT'), findsNothing);
    expect(storage.installReferrerRead, isTrue);
    expect(storage.dailyInvite, isNull);
  });

  testWidgets('any other install starts as usual', (tester) async {
    final play = _Play('utm_source=google-play&utm_medium=organic');
    final (container, storage) = await _container(play);
    addTearDown(container.dispose);
    await _boot(tester, container);

    expect(find.byType(GameScreen), findsOneWidget);
    expect(container.read(gameControllerProvider).isDaily, isFalse);
    expect(storage.installReferrerRead, isTrue);
    expect(storage.dailyInvite, isNull);
  });

  testWidgets('no answer from Play: asked again on the next launch', (
    tester,
  ) async {
    final play = _Play(null);
    final (container, storage) = await _container(play);
    addTearDown(container.dispose);
    await _boot(tester, container);

    expect(play.asked, 1);
    expect(container.read(gameControllerProvider).isDaily, isFalse);
    expect(storage.installReferrerRead, isFalse);
  });

  testWidgets('Play is asked once: not again after it has answered', (
    tester,
  ) async {
    final play = _Play(
      DailyInvite.referrer(date: DateTime.now(), score: 4213),
    );
    final (container, _) = await _container(
      play,
      prefs: {'invite.referrerRead': true},
    );
    addTearDown(container.dispose);
    await _boot(tester, container);

    expect(play.asked, 0);
    expect(container.read(gameControllerProvider).isDaily, isFalse);
  });

  testWidgets('a player who has finished a run is not asked at all', (
    tester,
  ) async {
    final play = _Play(
      DailyInvite.referrer(date: DateTime.now(), score: 4213),
    );
    final (container, _) = await _container(
      play,
      prefs: {'lifetimeStats': '{"games":1}'},
    );
    addTearDown(container.dispose);
    await _boot(tester, container);

    expect(play.asked, 0);
    expect(find.byType(GameScreen), findsNothing);
  });

  group('the line under the stars', () {
    Future<void> pumpLine(WidgetTester tester, int score) =>
        tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: Scaffold(
              body: DailyInviteResult(
                invite: const DailyInvite(day: '2026-12-04', score: 4213),
                score: score,
              ),
            ),
          ),
        );

    testWidgets('more than the friend: beaten', (tester) async {
      await pumpLine(tester, 4214);
      expect(find.text('You beat 4,213 points!'), findsOneWidget);
    });

    testWidgets('the same score is not enough', (tester) async {
      await pumpLine(tester, 4213);
      expect(
        find.text('The score to beat was 4,213 points.'),
        findsOneWidget,
      );
    });
  });
}
