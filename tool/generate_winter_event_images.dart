/// Renders the images for the Play Store winter event (promotional content,
/// 01.12.–14.01.; docs/WACHSTUM.md §1b) from the game's own painters: the
/// winter theme's colours, the glossy block skin and the Qubbies in their
/// winter hats (lib/ui/widgets/qubbie_art.dart).
///
/// Not a test — it lives outside `test/` so `flutter test` never picks it up.
/// Run it explicitly:
///
/// ```bash
/// flutter test tool/generate_winter_event_images.dart
/// ```
///
/// Output: `store-assets/event-winter/` — a landscape image (1920×1080) and
/// a square one (1080×1080), each as PNG and JPG. No text on them: the Play
/// guidelines ask for event images without a logo, slogan or event name.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/block_skin.dart';
import 'package:gridpop/game/seasonal.dart';
import 'package:gridpop/ui/theme.dart';
import 'package:gridpop/ui/widgets/cell_style.dart';
import 'package:gridpop/ui/widgets/qubbie_art.dart';
import 'package:image/image.dart' as img;

const _outDir = 'store-assets/event-winter';

/// The board: a fir tree of blocks with a star, two baubles and presents.
/// G = fir green, R = holly red, Y = candle gold, T = trunk, . = empty.
const _board = [
  '...YY...',
  '...GG...',
  '..GRGG..',
  '..GGGG..',
  '.GGYGRG.',
  '.GGGGGG.',
  'GRGGGGYG',
  'RR.TT.YY',
];

GameTheme get _theme =>
    kThemeCatalog.firstWhere((t) => t.id == kWinterThemeId).theme;

const _trunk = Color(0xFF9A6A47);

Color _colorFor(String c, GameTheme t) => switch (c) {
  'R' => t.traySlots[0],
  'G' => t.traySlots[1],
  'Y' => t.traySlots[2],
  'T' => _trunk,
  _ => t.emptyCell,
};

void _paintBackground(Canvas canvas, Size size) {
  final rect = Offset.zero & size;
  canvas.drawRect(
    rect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1B3561), Color(0xFF07101F)],
      ).createShader(rect),
  );
  // A warm glow along the bottom, like lights in the windows below.
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 1.05),
      width: size.width * 1.3,
      height: size.height * 0.5,
    ),
    Paint()
      ..color = _theme.traySlots[2].withValues(alpha: 0.16)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * 0.08),
  );
  // Snow, the same every run: small sharp flakes far away, big soft ones
  // close by.
  final rnd = math.Random(24);
  final unit = size.shortestSide;
  for (var i = 0; i < 160; i++) {
    final p = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
    final near = rnd.nextDouble() < 0.18;
    final r = unit * (near ? 0.006 + rnd.nextDouble() * 0.006 : 0.0016 + rnd.nextDouble() * 0.0026);
    canvas.drawCircle(
      p,
      r,
      Paint()
        ..color = Colors.white.withValues(alpha: near ? 0.55 : 0.35 + rnd.nextDouble() * 0.4)
        ..maskFilter = near ? MaskFilter.blur(BlurStyle.normal, r * 0.6) : null,
    );
  }
}

/// Snow lying on the board's top edge, with a few drips over the rim.
void _paintSnowCap(Canvas canvas, Rect area) {
  final r = area.width * 0.05;
  final top = area.top;
  final path = Path()
    ..moveTo(area.left + r * 0.2, top + r * 0.35)
    ..quadraticBezierTo(area.left, top - r * 0.2, area.left + r * 1.2, top - r * 0.45);
  final bumps = 9;
  final step = (area.width - r * 2.4) / bumps;
  for (var i = 0; i < bumps; i++) {
    final x0 = area.left + r * 1.2 + i * step;
    path.quadraticBezierTo(x0 + step / 2, top - r * (0.95 + (i.isEven ? 0.2 : 0)), x0 + step, top - r * 0.45);
  }
  path
    ..quadraticBezierTo(area.right, top - r * 0.2, area.right - r * 0.2, top + r * 0.35)
    ..lineTo(area.right - r * 1.4, top + r * 0.35);
  // Drips back along the rim.
  for (final (x, len) in const [(0.82, 1.1), (0.55, 0.7), (0.3, 1.3), (0.12, 0.6)]) {
    final cx = area.left + area.width * x;
    path
      ..lineTo(cx + r * 0.32, top + r * 0.35)
      ..quadraticBezierTo(cx + r * 0.3, top + r * (0.35 + len), cx, top + r * (0.35 + len))
      ..quadraticBezierTo(cx - r * 0.3, top + r * (0.35 + len), cx - r * 0.32, top + r * 0.35);
  }
  path
    ..lineTo(area.left + r * 0.2, top + r * 0.35)
    ..close();
  canvas
    ..drawPath(
      path.shift(Offset(0, r * 0.12)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.2),
    )
    ..drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFDCE6F5)],
        ).createShader(path.getBounds()),
    );
}

void _paintBoard(Canvas canvas, Rect area) {
  final t = _theme;
  final pad = area.width * 0.035;
  final outer = RRect.fromRectAndRadius(area, Radius.circular(area.width * 0.05));
  canvas.drawRRect(
    outer.shift(Offset(0, area.width * 0.02)),
    Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, area.width * 0.03),
  );
  canvas.drawRRect(outer, Paint()..color = t.boardBackground);
  final inner = area.deflate(pad);
  final cell = inner.width / 8;
  final gap = cell * 0.08;
  for (var r = 0; r < 8; r++) {
    for (var c = 0; c < 8; c++) {
      final ch = _board[r][c];
      final rect = Rect.fromLTWH(
        inner.left + c * cell + gap / 2,
        inner.top + r * cell + gap / 2,
        cell - gap,
        cell - gap,
      );
      final radius = rect.width * 0.22;
      if (ch == '.') {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(radius)),
          Paint()..color = t.emptyCell,
        );
      } else {
        paintCell(canvas, rect, radius, _colorFor(ch, t), BlockSkinStyle.glossy);
      }
    }
  }
  // The star's glow.
  final star = Offset(inner.left + cell * 4, inner.top + cell * 0.5);
  canvas.drawCircle(
    star,
    cell * 1.4,
    Paint()
      ..color = t.traySlots[2].withValues(alpha: 0.28)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * 0.7),
  );
  _paintSnowCap(canvas, area);
}

/// A tray piece in glossy blocks, cells given as (row, col).
void _paintPiece(
  Canvas canvas,
  Offset topLeft,
  double cell,
  List<(int, int)> cells,
  Color color,
) {
  final gap = cell * 0.08;
  canvas.drawCircle(
    topLeft + Offset(cell, cell),
    cell * 1.6,
    Paint()
      ..color = color.withValues(alpha: 0.18)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, cell * 0.8),
  );
  for (final (r, c) in cells) {
    final rect = Rect.fromLTWH(
      topLeft.dx + c * cell + gap / 2,
      topLeft.dy + r * cell + gap / 2,
      cell - gap,
      cell - gap,
    );
    paintCell(canvas, rect, rect.width * 0.22, color, BlockSkinStyle.glossy);
  }
}

void _qubbie(
  Canvas canvas,
  QubbieKind kind,
  Offset feet,
  double size, {
  double facing = 1,
  QubbieEyes eyes = QubbieEyes.happy,
  QubbieMouth mouth = QubbieMouth.grin,
  double tilt = 0,
}) {
  paintQubbie(
    canvas,
    kind,
    feet,
    size,
    pose: QubbiePose(
      hat: true,
      eyes: eyes,
      mouth: mouth,
      facing: facing,
      turn: 0.35,
      tilt: tilt,
    ),
  );
}

void _paintLandscape(Canvas canvas, Size size) {
  final t = _theme;
  _paintBackground(canvas, size);
  const side = 800.0;
  final board = Rect.fromLTWH(size.width * 0.4 - side / 2, (size.height - side) / 2 + 30, side, side);
  _paintBoard(canvas, board);
  // Kiki on the right, looking at the tree; Frosti on the left.
  _qubbie(canvas, QubbieKind.cat, Offset(board.right + 290, board.bottom - 40), 300, facing: -1, tilt: -0.05);
  _qubbie(canvas, QubbieKind.penguin, Offset(board.left - 175, board.bottom - 60), 210, tilt: 0.06);
  const cell = 84.0;
  _paintPiece(canvas, Offset(board.right + 110, board.top + 40), cell, const [
    (0, 0), (0, 1), (0, 2), (1, 1),
  ], t.traySlots[0]);
  _paintPiece(canvas, Offset(board.left - 300, board.top + 90), cell, const [
    (0, 0), (0, 1), (1, 0), (1, 1),
  ], t.traySlots[2]);
}

void _paintSquare(Canvas canvas, Size size) {
  final t = _theme;
  _paintBackground(canvas, size);
  const side = 680.0;
  final board = Rect.fromLTWH((size.width - side) / 2, size.height * 0.31, side, side);
  _paintBoard(canvas, board);
  // Kiki sits on the board's top edge, as the Qubbie does in the game.
  _qubbie(canvas, QubbieKind.cat, Offset(board.right - 150, board.top - 6), 210, facing: -1);
  const cell = 62.0;
  _paintPiece(canvas, const Offset(90, 90), cell, const [
    (0, 0), (0, 1), (0, 2), (1, 1),
  ], t.traySlots[0]);
  _paintPiece(canvas, const Offset(860, 110), cell, const [
    (0, 0), (1, 0), (1, 1),
  ], t.traySlots[2]);
}

Future<void> _render(
  WidgetTester tester,
  String name,
  Size size,
  void Function(Canvas, Size) paint,
) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder), size);
  final picture = recorder.endRecording();
  final bytes = await tester.runAsync(() async {
    final image = await picture.toImage(size.width.toInt(), size.height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  Directory(_outDir).createSync(recursive: true);
  File('$_outDir/$name.png').writeAsBytesSync(bytes!);
  final decoded = img.decodePng(bytes)!;
  File('$_outDir/$name.jpg').writeAsBytesSync(img.encodeJpg(decoded, quality: 92));
}

void main() {
  testWidgets('winter event images', (tester) async {
    await _render(tester, 'winter-1920x1080', const Size(1920, 1080), _paintLandscape);
    await _render(tester, 'winter-1080x1080', const Size(1080, 1080), _paintSquare);
  });
}
