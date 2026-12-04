// The daily share text is the only viral loop the game has. It must not
// depend on a server, and since 1.5.0 it leads to the Play listing.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/board.dart';
import 'package:gridpop/game/daily_invite.dart';
import 'package:gridpop/game/daily_share.dart';
import 'package:gridpop/game/piece.dart';
import 'package:gridpop/l10n/app_localizations.dart';
import 'package:gridpop/services/sharing.dart';
import 'package:gridpop/services/storage.dart';
import 'package:gridpop/ui/screens/game_screen.dart';
import 'package:gridpop/ui/state/game_controller.dart';
import 'package:gridpop/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DailyShare.grid', () {
    test('renders one emoji per cell, eight rows of eight', () {
      final grid = DailyShare.grid(Board.empty());
      final rows = grid.split('\n');
      expect(rows.length, Board.size);
      for (final row in rows) {
        // Emoji are outside the BMP, so count runes, not code units.
        expect(row.runes.length, Board.size);
      }
    });

    test('an empty board is all empty cells, a filled one is not', () {
      final empty = DailyShare.grid(Board.empty());
      expect(empty.contains(DailyShare.filledCell), isFalse);

      final withPiece = Board.empty()
          .place(buildCatalog().firstWhere((p) => p.id == 'square2'), const Cell(0, 0))
          .board;
      final grid = DailyShare.grid(withPiece);
      expect(grid.contains(DailyShare.filledCell), isTrue);
      expect(grid.contains(DailyShare.emptyCell), isTrue);
      // The piece sits in the top-left corner, so the first row starts filled.
      expect(grid.split('\n').first.runes.first,
          DailyShare.filledCell.runes.first);
    });

    test('the stars: reached first, then the open ones', () {
      expect(DailyShare.stars(0), '☆☆☆');
      expect(DailyShare.stars(2), '★★☆');
      expect(DailyShare.stars(3), '★★★');
    });

    test('the two cell glyphs are distinct', () {
      // A share text where filled and empty look alike carries no information.
      expect(DailyShare.filledCell, isNot(DailyShare.emptyCell));
    });
  });

  testWidgets('the share text carries date, score, grid and a working link', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await Storage.create();
    late String captured;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageProvider.overrideWithValue(storage),
          sharerProvider.overrideWithValue((text) async {
            captured = text;
            return ShareOutcome.shared;
          }),
        ],
        child: MaterialApp(
          theme: buildGridTheme(),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Builder(
            builder: (context) => Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => ref.read(sharerProvider)(
                  buildDailyShareText(
                    l10n: L10n.of(context),
                    board: Board.empty()
                        .place(buildCatalog().firstWhere((p) => p.id == 'square2'), const Cell(0, 0))
                        .board,
                    score: 4213,
                    bestCombo: 7,
                    date: DateTime(2026, 9, 2),
                    stars: 2,
                    rank: (rank: 4, total: 23),
                  ),
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pump();

    expect(captured, contains('2026-09-02'));
    // Grouped by the app's own number format, not raw digits — the share text
    // should read the way the score reads on screen.
    expect(captured, contains('4,213'));
    expect(captured, contains('x7'));
    // The day's goal and the place: something for the reader to beat.
    expect(captured, contains('★★☆'));
    expect(captured, contains('Place 4 of 23 today'));
    expect(captured, contains(DailyShare.filledCell));
    // The link leads to an install (owner, 30.09.2026: the web version has
    // no priority): the Play listing of this app, tagged as a share, and
    // since 1.9.0 with the day and the score for whoever installs from it
    // (owner, 04.12.2026).
    final url = dailyShareUrl(date: DateTime(2026, 9, 2), score: 4213);
    expect(captured, contains(url));
    final link = Uri.parse(url);
    expect(link.host, 'play.google.com');
    expect(link.queryParameters['id'], 'com.thinkube.qubble');
    final referrer = link.queryParameters['referrer']!;
    expect(Uri.splitQueryString(referrer), {
      'utm_source': 'qubble',
      'utm_medium': 'daily_share',
      'qubble_day': '2026-09-02',
      'qubble_beat': '4213',
    });
    final invite = DailyInvite.parse(referrer);
    expect((invite?.day, invite?.score), ('2026-09-02', 4213));
    expect(captured, isNot(contains(kQubbleWebUrl)));
    // The id in the link is the app's own (a typo would send every share to
    // a "not found" page).
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "${link.queryParameters['id']}"'));
  });

  testWidgets('the caption under the picture leaves the grid to the picture', (
    tester,
  ) async {
    late L10n l10n;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = L10n.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    String text({required bool withGrid}) => buildDailyShareText(
      l10n: l10n,
      board: Board.empty()
          .place(buildCatalog().firstWhere((p) => p.id == 'square2'), const Cell(0, 0))
          .board,
      score: 4213,
      bestCombo: 7,
      date: DateTime(2026, 9, 2),
      stars: 2,
      withGrid: withGrid,
    );
    final caption = text(withGrid: false);
    expect(caption, isNot(contains(DailyShare.filledCell)));
    expect(caption, isNot(contains(DailyShare.emptyCell)));
    // Everything else stays, the link above all: a link inside a picture
    // cannot be tapped.
    expect(caption, contains('2026-09-02'));
    expect(caption, contains('4,213'));
    expect(caption, contains('★★☆'));
    expect(
      caption,
      contains(dailyShareUrl(date: DateTime(2026, 9, 2), score: 4213)),
    );
    expect(text(withGrid: true), contains(DailyShare.filledCell));
  });

  testWidgets('a Daily goes out as the result card with its caption', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await Storage.create();
    Uint8List? sentPng;
    String? sentName;
    String? sentCaption;
    String? sentFallback;
    var textShares = 0;
    late BuildContext context;
    late WidgetRef ref;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageProvider.overrideWithValue(storage),
          sharerProvider.overrideWithValue((_) async {
            textShares++;
            return ShareOutcome.shared;
          }),
          imageSharerProvider.overrideWithValue(({
            required png,
            required fileName,
            required caption,
            required fallbackText,
          }) async {
            (sentPng, sentName, sentCaption, sentFallback) =
                (png, fileName, caption, fallbackText);
            return ShareOutcome.shared;
          }),
        ],
        child: MaterialApp(
          theme: buildGridTheme(),
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          home: Consumer(
            builder: (c, r, _) {
              (context, ref) = (c, r);
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    final outcome = await tester.runAsync(
      () => shareDailyResult(
        context: context,
        ref: ref,
        l10n: L10n.of(context),
        board: Board.empty()
            .place(buildCatalog().firstWhere((p) => p.id == 'square2'), const Cell(0, 0))
            .board,
        score: 4213,
        bestCombo: 7,
        date: DateTime(2026, 9, 2),
        rank: (rank: 4, total: 23),
      ),
    );

    expect(outcome, ShareOutcome.shared);
    expect(textShares, 0);
    // A PNG (its signature), named after the day.
    expect(sentPng!.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(sentName, 'qubble-daily-2026-09-02.png');
    // The caption leaves the board to the picture; the clipboard, where no
    // picture can go, gets the whole result.
    final url = dailyShareUrl(date: DateTime(2026, 9, 2), score: 4213);
    expect(sentCaption, contains(url));
    expect(sentCaption, contains('Place 4 of 23 today'));
    expect(sentCaption, isNot(contains(DailyShare.filledCell)));
    expect(sentFallback, contains(DailyShare.filledCell));
    expect(sentFallback, contains(url));
  });

  testWidgets('no share sheet for a picture: the whole result is copied', (
    tester,
  ) async {
    // The test machine has no share sheet, as most desktop browsers have
    // no file sharing: the text with its grid goes to the clipboard.
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final outcome = await tester.runAsync(
      () => shareImage(
        png: Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
        fileName: 'qubble-daily-2026-09-02.png',
        caption: 'caption',
        fallbackText: 'the whole result',
      ),
    );
    expect(outcome, ShareOutcome.copied);
    expect(copied, 'the whole result');
  });

  testWidgets('a copy is confirmed, a share and a cancel are not', (
    tester,
  ) async {
    // The button must never claim something that did not happen. A share sheet
    // that opened is its own feedback; a cancel was the player's decision; only
    // the silent clipboard route needs saying out loud.
    for (final (outcome, expectSnack) in [
      (ShareOutcome.copied, true),
      (ShareOutcome.shared, false),
      (ShareOutcome.dismissed, false),
      (ShareOutcome.failed, false),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharerProvider.overrideWithValue((_) async => outcome),
          ],
          child: MaterialApp(
            // A fresh key per case, so the previous case's SnackBar is torn
            // down instead of lingering into the next assertion.
            key: ValueKey(outcome),
            theme: buildGridTheme(),
            localizationsDelegates: L10n.localizationsDelegates,
            supportedLocales: L10n.supportedLocales,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    final result = await ref.read(sharerProvider)('x');
                    if (result != ShareOutcome.copied) return;
                    messenger?.showSnackBar(
                      SnackBar(content: Text(L10n.of(context).dailyShareCopied)),
                    );
                  },
                  child: const Text('go'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(
        find.byType(SnackBar),
        expectSnack ? findsOneWidget : findsNothing,
        reason: '$outcome',
      );
    }
  });
}
