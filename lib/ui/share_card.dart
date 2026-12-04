/// The Daily result as a picture, for the share sheet (`docs/WACHSTUM.md`
/// §1b: "Daily-Ergebnis als Bild mit Mini-Brett").
///
/// A chat shows a picture more prominently than a line of text. The card shows
/// the board the run ended on, in the player's own look, under the brand and
/// the day, with the stars and the score below. The text that goes with it
/// (`buildDailyShareText`) still carries the link: a link inside a picture
/// cannot be tapped.
///
/// It is painted straight onto a canvas, not built as a widget. The card is
/// never on screen, so a widget would have to be mounted somewhere just to be
/// photographed.
///
/// Every word on it is a string the game already shows (the title, "Daily
/// Challenge", the stats line, the place), so the card reads in all 57
/// languages without a new string.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../game/accessory.dart';
import '../game/block_skin.dart';
import '../game/board.dart';
import '../game/daily.dart';
import '../game/daily_rewards.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets/accessory_painter.dart';
import 'widgets/cell_style.dart';

/// The words on the card, already in the player's language.
@immutable
class DailyCardText {
  const DailyCardText({
    required this.title,
    required this.subtitle,
    required this.stats,
    this.rank,
  });

  /// The card for one finished Daily, worded by [l10n].
  factory DailyCardText.of(
    L10n l10n, {
    required int score,
    required int bestCombo,
    required DateTime date,
    ({int rank, int total})? rank,
  }) {
    return DailyCardText(
      title: l10n.appTitle,
      subtitle:
          '${l10n.homeDailyChallenge} · ${DailyChallenge.dateKey(date)}',
      stats: l10n.dailyShareStats(l10n.count(score), bestCombo),
      rank: rank == null ? null : l10n.dailyRank(rank.rank, rank.total),
    );
  }

  /// The brand (`appTitle`).
  final String title;

  /// What and when: "Daily Challenge · 2026-12-04". The date is the same key
  /// the share text carries, the same in every language.
  final String subtitle;

  /// The score and the best combo (`dailyShareStats`).
  final String stats;

  /// The place in the day's ranking (`dailyRank`); null while unknown.
  final String? rank;
}

/// One line of text on the card, shrunk until it fits: never cut, never
/// "…" (CLAUDE.md).
class CardLine {
  CardLine._(this.painter, this.scale);

  final TextPainter painter;

  /// The share of its intended size the text needed to fit (1 = none lost).
  final double scale;

  double get height => painter.height;

  /// Lays out [text] at [style], smaller in steps until it fits [maxWidth]
  /// on at most [maxLines] lines.
  factory CardLine.fit(
    String text,
    TextStyle style, {
    required double maxWidth,
    required int maxLines,
    required TextDirection textDirection,
  }) {
    const minScale = 0.5;
    var scale = 1.0;
    while (true) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(
            fontSize: style.fontSize! * scale,
            letterSpacing: (style.letterSpacing ?? 0) * scale,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: textDirection,
        textWidthBasis: TextWidthBasis.longestLine,
        maxLines: maxLines,
      )..layout(maxWidth: maxWidth);
      final fits =
          !painter.didExceedMaxLines && painter.width <= maxWidth + 0.5;
      if (fits || scale <= minScale) return CardLine._(painter, scale);
      painter.dispose();
      scale -= 0.05;
    }
  }

  /// Draws the line centred on [centerX], its top at [top].
  void paint(Canvas canvas, double centerX, double top) =>
      painter.paint(canvas, Offset(centerX - painter.width / 2, top));

  void dispose() => painter.dispose();
}

/// Where everything on the card goes.
class DailyCardLayout {
  DailyCardLayout._({
    required this.title,
    required this.subtitle,
    required this.stats,
    required this.rank,
    required this.titleTop,
    required this.subtitleTop,
    required this.board,
    required this.starsTop,
    required this.statsTop,
    required this.rankTop,
  });

  /// Stacks the card from top to bottom; the board takes what the words
  /// leave, up to the full content width.
  factory DailyCardLayout.of(DailyCardText text, TextDirection direction) {
    const width = DailyShareCard.width - 2 * DailyShareCard.sideMargin;
    CardLine line(String s, TextStyle style, int maxLines) => CardLine.fit(
      s,
      style.copyWith(fontFamily: kAppFontFamily),
      maxWidth: width,
      maxLines: maxLines,
      textDirection: direction,
    );

    final title = line(
      text.title,
      const TextStyle(
        fontSize: 100,
        fontWeight: FontWeight.w900,
        letterSpacing: 1,
        color: Colors.white,
      ),
      1,
    );
    final subtitle = line(
      text.subtitle,
      const TextStyle(
        fontSize: 42,
        fontWeight: FontWeight.w800,
        color: GridColors.textMuted,
      ),
      2,
    );
    final stats = line(
      text.stats,
      const TextStyle(
        fontSize: 52,
        fontWeight: FontWeight.w800,
        color: GridColors.textPrimary,
      ),
      2,
    );
    final rankText = text.rank;
    final rank = rankText == null
        ? null
        : line(
            rankText,
            const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              color: GridColors.textMuted,
            ),
            2,
          );

    const pad = 56.0;
    const gapAboveBoard = 30.0;
    const gapBelowBoard = 38.0;
    const gapBelowStars = 18.0;
    const gapAboveRank = 6.0;
    final words =
        title.height +
        subtitle.height +
        gapAboveBoard +
        gapBelowBoard +
        DailyShareCard.starSize +
        gapBelowStars +
        stats.height +
        (rank == null ? 0 : gapAboveRank + rank.height);
    final boardSize = math.min(
      width,
      DailyShareCard.height - 2 * pad - words,
    );
    // Whatever height is left over when the board reaches full width is
    // shared out above and below, so the stack stays centred.
    var y = pad + (DailyShareCard.height - 2 * pad - words - boardSize) / 2;
    final titleTop = y;
    y += title.height;
    final subtitleTop = y;
    y += subtitle.height + gapAboveBoard;
    final board = Rect.fromLTWH(
      (DailyShareCard.width - boardSize) / 2,
      y,
      boardSize,
      boardSize,
    );
    y += boardSize + gapBelowBoard;
    final starsTop = y;
    y += DailyShareCard.starSize + gapBelowStars;
    final statsTop = y;
    y += stats.height + gapAboveRank;
    return DailyCardLayout._(
      title: title,
      subtitle: subtitle,
      stats: stats,
      rank: rank,
      titleTop: titleTop,
      subtitleTop: subtitleTop,
      board: board,
      starsTop: starsTop,
      statsTop: statsTop,
      rankTop: y,
    );
  }

  final CardLine title;
  final CardLine subtitle;
  final CardLine stats;
  final CardLine? rank;
  final double titleTop;
  final double subtitleTop;
  final Rect board;
  final double starsTop;
  final double statsTop;
  final double rankTop;

  List<CardLine> get lines => [title, subtitle, stats, ?rank];

  void dispose() {
    for (final line in lines) {
      line.dispose();
    }
  }
}

/// Paints the card and encodes it as a PNG.
class DailyShareCard {
  const DailyShareCard._();

  /// 4:5 portrait, 1080 px wide: the tallest a photo may be in an Instagram
  /// feed, and comfortable in a chat.
  static const double width = 1080;
  static const double height = 1350;
  static const double sideMargin = 72;

  /// One star of the day's goal, edge to edge.
  static const double starSize = 80;

  /// Paints the whole card onto [canvas] at 0,0.
  static void paint(
    Canvas canvas, {
    required DailyCardLayout layout,
    required Board board,
    required int stars,
    required GameTheme theme,
    required BlockSkinStyle skin,
    required AccessoryStyle accessory,
    required TextDirection direction,
  }) {
    _paintBackdrop(canvas, theme);
    _paintTitle(canvas, layout, theme);
    layout.subtitle.paint(canvas, width / 2, layout.subtitleTop);
    _paintBoard(canvas, layout.board, board, theme, skin, accessory);
    _paintStars(canvas, layout.starsTop, stars, direction);
    layout.stats.paint(canvas, width / 2, layout.statsTop);
    layout.rank?.paint(canvas, width / 2, layout.rankTop);
  }

  /// The card as PNG bytes.
  static Future<Uint8List> render({
    required DailyCardText text,
    required Board board,
    required int stars,
    required GameTheme theme,
    required BlockSkinStyle skin,
    AccessoryStyle accessory = AccessoryStyle.none,
    required TextDirection direction,
  }) async {
    final layout = DailyCardLayout.of(text, direction);
    final recorder = ui.PictureRecorder();
    paint(
      Canvas(recorder, const Rect.fromLTWH(0, 0, width, height)),
      layout: layout,
      board: board,
      stars: stars,
      theme: theme,
      skin: skin,
      accessory: accessory,
      direction: direction,
    );
    final picture = recorder.endRecording();
    layout.dispose();
    try {
      final image = await picture.toImage(width.toInt(), height.toInt());
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('the card could not be encoded');
        return data.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  /// The home screen's backdrop (`VividBackdrop`): the theme's background
  /// lifted into a gradient, with three soft glows in its block colours.
  static void _paintBackdrop(Canvas canvas, GameTheme theme) {
    const full = Rect.fromLTWH(0, 0, width, height);
    final base = theme.background;
    final glows = theme.traySlots;
    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(base, glows.first, 0.22)!,
            base,
            Color.lerp(base, Colors.black, 0.18)!,
          ],
          stops: const [0, 0.45, 1],
        ).createShader(full),
    );
    void glow(int i, double dx, double dy, double radius) {
      final color = glows[i % glows.length];
      final center = Offset(dx * width, dy * height);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.34), color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    glow(0, 0.05, 0.12, width * 0.7);
    glow(1, 1.0, 0.42, width * 0.65);
    glow(2, 0.1, 0.92, width * 0.75);
  }

  /// The brand in the theme's block colours, as on the home screen
  /// (`VividGradientText`).
  static void _paintTitle(
    Canvas canvas,
    DailyCardLayout layout,
    GameTheme theme,
  ) {
    final painter = layout.title.painter;
    final rect = Rect.fromLTWH(
      (width - painter.width) / 2,
      layout.titleTop,
      painter.width,
      painter.height,
    );
    // A little room around the text, so a heavy glyph that overshoots its
    // box keeps its edge.
    final layer = rect.inflate(16);
    canvas.saveLayer(layer, Paint());
    layout.title.paint(canvas, width / 2, layout.titleTop);
    canvas.drawRect(
      layer,
      Paint()
        ..blendMode = BlendMode.srcIn
        ..shader = LinearGradient(colors: theme.traySlots).createShader(rect),
    );
    canvas.restore();
  }

  /// The board as the game draws it (`BoardView`), scaled up: the theme's
  /// cells, the player's block skin as a still frame, the accessory.
  static void _paintBoard(
    Canvas canvas,
    Rect rect,
    Board board,
    GameTheme theme,
    BlockSkinStyle skin,
    AccessoryStyle accessory,
  ) {
    final cell = rect.width / Board.size;
    final frame = RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.25));
    canvas.drawRRect(
      frame.shift(Offset(0, cell * 0.16)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * 0.25),
    );
    canvas.drawRRect(frame, Paint()..color = theme.boardBackground);
    canvas.drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.025
        ..color = theme.emptyCell,
    );
    // The game's 1.5 px gap on a cell of about 44 px, kept in proportion.
    final inset = cell * 0.034;
    final radius = cell * 0.22;
    final colors = theme.traySlots;
    for (var r = 0; r < Board.size; r++) {
      for (var c = 0; c < Board.size; c++) {
        final cellRect = Rect.fromLTWH(
          rect.left + c * cell + inset,
          rect.top + r * cell + inset,
          cell - inset * 2,
          cell - inset * 2,
        );
        if (board.filledAt(r, c)) {
          paintCell(
            canvas,
            cellRect,
            radius,
            colors[(board.colorAt(r, c) ?? 0) % colors.length],
            skin,
            phase: (r + c).toDouble(),
          );
          if (wearsAccessory(r, c)) {
            paintAccessory(canvas, cellRect, accessory);
          }
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(cellRect, Radius.circular(radius)),
            Paint()..color = theme.emptyCell,
          );
        }
      }
    }
  }

  /// The day's three stars, reached ones gold, as on the Daily screen
  /// (`DailyStars`). Drawn as shapes, not as "★" glyphs, so no font has to
  /// carry them. Reached stars come first in reading order.
  static void _paintStars(
    Canvas canvas,
    double top,
    int stars,
    TextDirection direction,
  ) {
    const count = 3;
    assert(DailyGoal.starScores.length == count);
    const gap = 18.0;
    const total = count * starSize + (count - 1) * gap;
    for (var i = 0; i < count; i++) {
      final slot = direction == TextDirection.rtl ? count - 1 - i : i;
      final center = Offset(
        (width - total) / 2 + slot * (starSize + gap) + starSize / 2,
        top + starSize / 2,
      );
      final path = _star(center, starSize * 0.47);
      if (i < stars) {
        final paint = Paint()
          ..color = GridColors.fever
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = starSize * 0.1;
        canvas.drawPath(path, paint);
        canvas.drawPath(path, paint..style = PaintingStyle.stroke);
      } else {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = starSize * 0.07
            ..color = GridColors.textMuted,
        );
      }
    }
  }

  /// A five-pointed star around [center], its points [radius] out.
  static Path _star(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }
}
