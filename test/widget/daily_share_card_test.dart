// The Daily result card (lib/ui/share_card.dart): a picture of the board the
// run ended on, for the share sheet. It is painted rather than laid out as
// widgets, so neither screen_overflow_test nor no_cut_off_text_test sees its
// words. They are measured here, with the real Nunito.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/accessory.dart';
import 'package:gridpop/game/block_skin.dart';
import 'package:gridpop/game/board.dart';
import 'package:gridpop/l10n/app_localizations.dart';
import 'package:gridpop/ui/locale.dart';
import 'package:gridpop/ui/share_card.dart';
import 'package:gridpop/ui/theme.dart';

Future<void> _loadNunito() async {
  final bytes = File('assets/fonts/Nunito.ttf').readAsBytesSync();
  await (FontLoader(
    kAppFontFamily,
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

/// A board a run could end on: the top-left corner and the bottom row
/// filled, the top-right cell free.
final Board _board = Board.fromAscii([
  '##......',
  '##...#..',
  '.....#..',
  '..###...',
  '........',
  '#.......',
  '##....##',
  '###.####',
]);

DailyCardText _text(L10n l10n, {bool withRank = true}) => DailyCardText.of(
  l10n,
  score: 4213,
  bestCombo: 7,
  date: DateTime(2026, 12, 4),
  rank: withRank ? (rank: 4, total: 23) : null,
);

/// Renders the card and returns its pixels.
Future<({ui.Image image, ByteData rgba})> _render(
  WidgetTester tester, {
  required DailyCardText text,
  required GameTheme theme,
  int stars = 2,
  TextDirection direction = TextDirection.ltr,
}) async {
  final result = await tester.runAsync(() async {
    final png = await DailyShareCard.render(
      text: text,
      board: _board,
      stars: stars,
      theme: theme,
      skin: BlockSkinStyle.solid,
      accessory: AccessoryStyle.none,
      direction: direction,
    );
    final codec = await ui.instantiateImageCodec(png);
    final image = (await codec.getNextFrame()).image;
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return (image: image, rgba: rgba!);
  });
  return result!;
}

Color _pixel(({ui.Image image, ByteData rgba}) card, Offset at) {
  final i = (at.dy.round() * card.image.width + at.dx.round()) * 4;
  final b = card.rgba;
  return Color.fromARGB(
    b.getUint8(i + 3),
    b.getUint8(i),
    b.getUint8(i + 1),
    b.getUint8(i + 2),
  );
}

void main() {
  setUpAll(_loadNunito);

  testWidgets('a 1080 × 1350 picture with the board where the layout says', (
    tester,
  ) async {
    final text = _text(lookupL10n(const Locale('en')));
    final theme = themeById(kThemeCatalog.first.id);
    final card = await _render(tester, text: text, theme: theme);
    expect(card.image.width, DailyShareCard.width);
    expect(card.image.height, DailyShareCard.height);

    final layout = DailyCardLayout.of(text, TextDirection.ltr);
    final cell = layout.board.width / Board.size;
    Offset centre(int row, int col) =>
        layout.board.topLeft + Offset((col + 0.5) * cell, (row + 0.5) * cell);
    // An empty cell is drawn flat in the theme's colour; a filled one is a
    // block in one of its tray colours.
    expect(_pixel(card, centre(0, 7)), theme.emptyCell);
    expect(_pixel(card, centre(7, 0)), isNot(theme.emptyCell));
    expect(_pixel(card, centre(7, 0)), isNot(theme.boardBackground));
    layout.dispose();
  });

  testWidgets('reached stars are gold and come first in reading order', (
    tester,
  ) async {
    final theme = themeById(kThemeCatalog.first.id);
    final text = _text(lookupL10n(const Locale('en')));
    final layout = DailyCardLayout.of(text, TextDirection.ltr);
    const step = DailyShareCard.starSize + 18;
    Offset star(int slot) => Offset(
      DailyShareCard.width / 2 + (slot - 1) * step,
      layout.starsTop + DailyShareCard.starSize / 2,
    );
    layout.dispose();

    final ltr = await _render(tester, text: text, theme: theme, stars: 1);
    expect(_pixel(ltr, star(0)), GridColors.fever);
    expect(_pixel(ltr, star(2)), isNot(GridColors.fever));

    // Right to left (Arabic, Hebrew, Urdu): the first star is on the right,
    // as the Daily screen's row of stars has it.
    final rtl = await _render(
      tester,
      text: text,
      theme: theme,
      stars: 1,
      direction: TextDirection.rtl,
    );
    expect(_pixel(rtl, star(2)), GridColors.fever);
    expect(_pixel(rtl, star(0)), isNot(GridColors.fever));
  });

  test('every line fits, unshrunk or nearly, in every language Nunito '
      'draws', () {
    // The longest the numbers get: a score in the millions, a two-digit
    // combo, a five-digit place. The other languages use the phone's own
    // fonts (lib/ui/locale.dart), which a test machine does not have.
    for (final locale in L10n.supportedLocales) {
      if (kNativeOnlyLanguages.contains(locale.languageCode)) continue;
      final l10n = lookupL10n(locale);
      for (final withRank in [true, false]) {
        final layout = DailyCardLayout.of(
          DailyCardText.of(
            l10n,
            score: 9999999,
            bestCombo: 99,
            date: DateTime(2026, 12, 24),
            rank: withRank ? (rank: 99999, total: 99999) : null,
          ),
          TextDirection.ltr,
        );
        for (final line in layout.lines) {
          final words = line.painter.plainText;
          expect(line.painter.didExceedMaxLines, isFalse, reason: '$locale "$words"');
          expect(line.scale, greaterThanOrEqualTo(0.7), reason: '$locale "$words"');
        }
        // The board stays the picture, and nothing runs off the bottom.
        expect(layout.board.width, greaterThan(640), reason: '$locale');
        final bottom = withRank
            ? layout.rankTop + layout.rank!.height
            : layout.statsTop + layout.stats.height;
        expect(bottom, lessThanOrEqualTo(DailyShareCard.height - 40), reason: '$locale');
        layout.dispose();
      }
    }
  });
}
