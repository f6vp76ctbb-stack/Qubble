// "Invite friends" on the main menu shares a line about the game and the Play
// link. Nobody gets anything for it (owner, 04.12.2026). Google: "We
// prohibit any manipulation of ratings, reviews, or install counts".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/daily_invite.dart';
import 'package:gridpop/l10n/app_localizations.dart';
import 'package:gridpop/services/sharing.dart';
import 'package:gridpop/services/storage.dart';
import 'package:gridpop/ui/screens/game_screen.dart';
import 'package:gridpop/ui/screens/home_screen.dart';
import 'package:gridpop/ui/state/game_controller.dart';
import 'package:gridpop/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Storage> _pump(
  WidgetTester tester,
  Future<ShareOutcome> Function(String text) sharer,
) async {
  SharedPreferences.setMockInitialValues({
    'onboardingDone': true,
    'playerName': 'Mia',
    'lifetimeStats': '{"games":3}',
  });
  final storage = await Storage.create();
  tester.view.physicalSize = const Size(412, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storageProvider.overrideWithValue(storage),
        sharerProvider.overrideWithValue(sharer),
      ],
      child: MaterialApp(
        theme: buildGridTheme(),
        locale: const Locale('en'),
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: const HomeScreen(),
      ),
    ),
  );
  await _frames(tester);
  return storage;
}

/// The home screen animates forever: fixed frames, never settle.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('the menu shares an invitation with the Play link, and pays '
      'nothing for it', (tester) async {
    String? shared;
    final storage = await _pump(tester, (text) async {
      shared = text;
      return ShareOutcome.shared;
    });
    final coins = storage.coins;
    final diamonds = storage.diamonds;

    await tester.tap(find.byKey(const ValueKey('home-invite')));
    await _frames(tester);

    expect(
      shared,
      'Play Qubble with me! A block puzzle with a new challenge every day.'
      '\n\nPlay: $kQubbleInviteUrl',
    );
    final link = Uri.parse(kQubbleInviteUrl);
    expect(link.host, 'play.google.com');
    expect(link.queryParameters['id'], 'com.thinkube.qubble');
    final referrer = link.queryParameters['referrer']!;
    expect(Uri.splitQueryString(referrer), {
      'utm_source': 'qubble',
      'utm_medium': 'invite',
    });
    // It opens no Daily for whoever installs from it: there is none in it.
    expect(DailyInvite.parse(referrer), isNull);
    expect(storage.coins, coins);
    expect(storage.diamonds, diamonds);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('without a share menu the invitation is copied, and says so', (
    tester,
  ) async {
    await _pump(tester, (_) async => ShareOutcome.copied);

    await tester.tap(find.text('Invite friends'));
    await _frames(tester);

    expect(find.text('Invitation copied to the clipboard'), findsOneWidget);
  });
}
