/// The Qubbies, drawn (MASTERPLAN.md Phase 8, docs/HAUSTIERE.md).
///
/// Every creature is drawn here with Canvas paths: no image assets, no
/// downloads (CLAUDE.md: only self-made or CC0 art). The drawing was worked
/// out as concept art in tool/pet_concept.dart on 13.10.2026 and moved here
/// unchanged when the pets were built; the tool keeps its own copy for the
/// concept sheets in docs/haustiere/.
///
/// What a Qubbie is, costs and does is in lib/game/pet.dart; this file only
/// knows how one looks. [paintQubbie] draws one standing with the middle of
/// its body's bottom edge at a point, in one of three stages and in a pose;
/// [paintQubbieEgg] draws the egg it comes in.
// The art keeps the concept tool's long one-line calls.
// ignore_for_file: lines_longer_than_80_chars
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../game/block_skin.dart';
import '../theme.dart';
import 'cell_style.dart';

/// The palette the egg's band of blocks is drawn in.
GameTheme get _classic => themeById(kDefaultThemeId);

// ---------------------------------------------------------------------------
// Small drawing helpers
// ---------------------------------------------------------------------------

const _ink = Color(0xFF2A2142);
const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

Paint _fill(Color c) => Paint()..color = c;

Paint _stroke(Color c, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = c;

Paint _blur(Color c, double sigma) => Paint()
  ..color = c
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, math.max(0.1, sigma));

Paint _grad(
  Rect r,
  List<Color> colors, {
  Alignment begin = Alignment.topCenter,
  Alignment end = Alignment.bottomCenter,
  List<double>? stops,
}) => Paint()
  ..shader = LinearGradient(
    begin: begin,
    end: end,
    colors: colors,
    stops: stops,
  ).createShader(r);

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

Offset _bez(Offset a, Offset b, Offset c, Offset d, double t) {
  final u = 1 - t;
  return a * (u * u * u) +
      b * (3 * u * u * t) +
      c * (3 * u * t * t) +
      d * (t * t * t);
}

List<Offset> _cubicPts(Offset a, Offset b, Offset c, Offset d, [int n = 28]) =>
    [for (var i = 0; i <= n; i++) _bez(a, b, c, d, i / n)];

/// A filled stroke along [pts] whose width runs from [w0] to [w1], with a
/// round end.
Path _taper(List<Offset> pts, double w0, double w1) {
  final left = <Offset>[];
  final right = <Offset>[];
  for (var i = 0; i < pts.length; i++) {
    final a = pts[math.max(0, i - 1)];
    final b = pts[math.min(pts.length - 1, i + 1)];
    final d = b - a;
    final len = d.distance == 0 ? 1.0 : d.distance;
    final n = Offset(-d.dy / len, d.dx / len);
    final hw = (w0 + (w1 - w0) * i / (pts.length - 1)) / 2;
    left.add(pts[i] + n * hw);
    right.add(pts[i] - n * hw);
  }
  final path = Path()..moveTo(left.first.dx, left.first.dy);
  for (final p in left.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  if (w1 > 0) {
    path.arcToPoint(
      right.last,
      radius: Radius.circular(w1 / 2),
      clockwise: false,
    );
  }
  for (final p in right.reversed) {
    path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// A triangle with a rounded [tip]; its base a–b is usually hidden behind
/// the body.
Path _roundTri(Offset a, Offset tip, Offset b, [double round = 0.22]) {
  final p1 = Offset.lerp(tip, a, round)!;
  final p2 = Offset.lerp(tip, b, round)!;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..lineTo(p1.dx, p1.dy)
    ..quadraticBezierTo(tip.dx, tip.dy, p2.dx, p2.dy)
    ..lineTo(b.dx, b.dy)
    ..close();
}

/// A polygon from unit points, placed at [o] and scaled by [sx]/[sy].
Path _poly(List<(double, double)> pts, Offset o, double sx, [double? sy]) {
  final path = Path();
  for (var i = 0; i < pts.length; i++) {
    final (x, y) = pts[i];
    final p = Offset(o.dx + x * sx, o.dy + y * (sy ?? sx));
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// A four-pointed sparkle.
Path _star4(Offset c, double r, [double waist = 0.22]) {
  final w = r * waist;
  return Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + w, c.dy - w, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + w, c.dy + w, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - w, c.dy + w, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - w, c.dy - w, c.dx, c.dy - r)
    ..close();
}


/// A glowing sparkle: soft halo, coloured star, white core.
void _sparkle(Canvas c, Offset at, double r, Color color, [double alpha = 1]) {
  c
    ..drawCircle(at, r * 0.9, _blur(color.withValues(alpha: 0.45 * alpha), r * 0.5))
    ..drawPath(_star4(at, r), _fill(color.withValues(alpha: alpha)))
    ..drawPath(_star4(at, r * 0.55), _fill(_white.withValues(alpha: alpha)));
}

// ---------------------------------------------------------------------------
// The Qubbies
// ---------------------------------------------------------------------------

enum QubbieKind {
  cat,
  dog,
  slime,
  dragon,
  penguin,
  thunderbird,
  owl,
  unicorn,
  phoenix,
  golden,
}

enum QubbieStage { baby, junior, adult }

enum QubbieEyes { open, happy, closed, squint, worried, fierce }

enum QubbieMouth { smile, grin, o, breath, wavy }

/// What a Qubbie is doing.
class QubbiePose {
  const QubbiePose({
    this.eyes = QubbieEyes.open,
    this.mouth = QubbieMouth.smile,
    this.wing = 0,
    this.look = Offset.zero,
    this.turn = 0,
    this.tilt = 0,
    this.facing = 1,
    this.flying = false,
    this.sweat = false,
    this.zzz = false,
    this.squash = 0,
    this.shadow = true,
    this.hat = false,
  });

  final QubbieEyes eyes;
  final QubbieMouth mouth;

  /// -1 wings down, 0 at rest, 1 up.
  final double wing;

  /// Where the pupils point, -1..1 on each axis.
  final Offset look;

  /// 0 faces the viewer, 1 turns the face towards where it is facing.
  final double turn;

  /// Radians, clockwise.
  final double tilt;

  /// 1 faces right, -1 faces left (the art is mirrored).
  final double facing;
  final bool flying;
  final bool sweat;
  final bool zzz;

  /// Positive is wider and flatter.
  final double squash;
  final bool shadow;

  /// Wears the winter event's hat (lib/game/winter_event.dart). The golden
  /// Qubbie takes its crown off for it.
  final bool hat;

  /// This pose with the winter hat on.
  QubbiePose withHat() => hat
      ? this
      : QubbiePose(
          eyes: eyes,
          mouth: mouth,
          wing: wing,
          look: look,
          turn: turn,
          tilt: tilt,
          facing: facing,
          flying: flying,
          sweat: sweat,
          zzz: zzz,
          squash: squash,
          shadow: shadow,
          hat: true,
        );
}

/// A species' colours.
class _Look {
  const _Look({
    required this.top,
    required this.bottom,
    required this.line,
    required this.iris,
    required this.glow,
    this.blush = const Color(0xFFFF8FB3),
    this.body,
    this.stops,
  });

  final Color top;
  final Color bottom;
  final Color line;
  final Color iris;
  final Color glow;
  final Color blush;

  /// A body gradient of more than two colours (metal, gold).
  final List<Color>? body;
  final List<double>? stops;

  Color get mid => _mix(top, bottom, 0.5);
  Color get shade => _mix(bottom, line, 0.3);
}

const Map<QubbieKind, _Look> _looks = {
  QubbieKind.cat: _Look(
    top: Color(0xFFA2F7E2),
    bottom: Color(0xFF3FCDAF),
    line: Color(0xFF1C6F66),
    iris: Color(0xFF2CC7A8),
    glow: Color(0xFF4FE0C6),
  ),
  QubbieKind.dog: _Look(
    top: Color(0xFFFFCB85),
    bottom: Color(0xFFF2892F),
    line: Color(0xFF8A4214),
    iris: Color(0xFFC0672A),
    glow: Color(0xFFFF9F43),
  ),
  QubbieKind.slime: _Look(
    top: Color(0xFFE6FFA0),
    bottom: Color(0xFF8DD63B),
    line: Color(0xFF468A1B),
    iris: Color(0xFF66BB2A),
    glow: Color(0xFFB4F05A),
  ),
  QubbieKind.dragon: _Look(
    top: Color(0xFFFF9A84),
    bottom: Color(0xFFE5474D),
    line: Color(0xFF861C2E),
    iris: Color(0xFFFF8A3D),
    glow: Color(0xFFFF6B5B),
    blush: Color(0xFFFFC4D0),
  ),
  QubbieKind.penguin: _Look(
    top: Color(0xFF93D9FF),
    bottom: Color(0xFF3F92E3),
    line: Color(0xFF1A4C8A),
    iris: Color(0xFF4FA8F0),
    glow: Color(0xFF6EC8FF),
  ),
  QubbieKind.thunderbird: _Look(
    top: Color(0xFFFFEE85),
    bottom: Color(0xFFFFB524),
    line: Color(0xFF94570A),
    iris: Color(0xFF8B5CF6),
    glow: Color(0xFFFFD43B),
    blush: Color(0xFFFFA0A8),
  ),
  QubbieKind.owl: _Look(
    top: Color(0xFFEEF3F8),
    bottom: Color(0xFF7488A0),
    line: Color(0xFF34445A),
    iris: Color(0xFF3FE6D6),
    glow: Color(0xFF3FE6D6),
    body: [
      Color(0xFFF1F5F9),
      Color(0xFFC6D2DE),
      Color(0xFF93A5B9),
      Color(0xFF6C8098),
    ],
    stops: [0, 0.38, 0.72, 1],
  ),
  QubbieKind.unicorn: _Look(
    top: Color(0xFFFFFFFF),
    bottom: Color(0xFFDCCBFF),
    line: Color(0xFF8B70CC),
    iris: Color(0xFFB07CFF),
    glow: Color(0xFFC4A7FF),
    blush: Color(0xFFFF9FC8),
  ),
  QubbieKind.phoenix: _Look(
    top: Color(0xFFFFD764),
    bottom: Color(0xFFFF7A22),
    line: Color(0xFFA2380A),
    iris: Color(0xFFFF5A1F),
    glow: Color(0xFFFF9A2E),
    blush: Color(0xFFFF8F9A),
  ),
  QubbieKind.golden: _Look(
    top: Color(0xFFFFF6C4),
    bottom: Color(0xFFD99520),
    line: Color(0xFF8E550C),
    iris: Color(0xFFB8761A),
    glow: Color(0xFFFFC24B),
    blush: Color(0xFFFF9F9F),
    body: [
      Color(0xFFFFF8D2),
      Color(0xFFFFDC6E),
      Color(0xFFF2B232),
      Color(0xFFC9851C),
    ],
    stops: [0, 0.36, 0.7, 1],
  ),
};

const _violet = Color(0xFF8E5CF6);
const _violetLight = Color(0xFFB792FF);
const _violetLine = Color(0xFF4C2A9A);
const _beakTop = Color(0xFFFFC23D);
const _beakBottom = Color(0xFFF0921C);
const _beakLine = Color(0xFFA85A0C);
const _teal = Color(0xFF3FE6D6);
const _cream = Color(0xFFFFF0D2);
const _gold = Color(0xFFFFC24B);
const _goldDeep = Color(0xFFE09A1E);
const _goldLine = Color(0xFF9A5E0A);
const _rainbow = [
  Color(0xFFFF8DB8),
  Color(0xFFFFB877),
  Color(0xFFFFE27A),
  Color(0xFF8FF0C2),
  Color(0xFF8CC8FF),
  Color(0xFFC3A0FF),
];

/// The geometry of one Qubbie in its local frame: the origin is the middle
/// of the body's bottom edge, the body spans x = ±w/2 and y = -h..0, and +x
/// is the way it faces.
class _G {
  _G(this.species, this.stage, this.pose, this.size);

  final QubbieKind species;
  final QubbieStage stage;
  final QubbiePose pose;

  /// The adult body width at this scale; line weights follow it, so the
  /// stages share one line weight.
  final double size;

  _Look get look => _looks[species]!;
  int get s => stage.index;
  double get scale => const [0.64, 0.82, 1.0][s];
  double get w => size * scale * (1 + pose.squash);
  double get h => size * scale * const [0.86, 0.89, 0.92][s] * (1 - pose.squash);
  double get radius => w * const [0.4, 0.33, 0.28][s];
  double get lw => size * 0.026;

  /// How grown the appendages are: horns, wings, tails.
  double get grow => const [0.36, 0.68, 1.0][s];

  /// Mirrors the art's x, so the light stays top left whichever way it faces.
  double get lightX => pose.facing;
  double get fx => pose.turn * w * 0.08;

  bool get beaked =>
      species == QubbieKind.penguin ||
      species == QubbieKind.thunderbird ||
      species == QubbieKind.owl ||
      species == QubbieKind.phoenix;
  bool get _faceHigh => beaked || species == QubbieKind.dragon;

  double get ew => w * const [0.29, 0.26, 0.235][s];
  double get eh => ew * 1.14;
  double get ex => w * const [0.205, 0.2, 0.195][s];
  double get ey => -h * ((_faceHigh ? 0.58 : 0.53) - const [0.03, 0.01, 0][s]);
  double get my => -h * (species == QubbieKind.dog
      ? 0.27
      : _faceHigh
      ? 0.4
      : 0.33);

  Rect get bodyRect => Rect.fromLTRB(-w / 2, -h, w / 2, 0);
  RRect get bodyRRect =>
      RRect.fromRectAndRadius(bodyRect, Radius.circular(radius));
}

/// Where the parts of a painted Qubbie ended up, in canvas coordinates.
class QubbieAnchors {
  const QubbieAnchors({
    required this.mouth,
    required this.eyeL,
    required this.eyeR,
    required this.center,
    required this.w,
    required this.h,
  });

  final Offset mouth;
  final Offset eyeL;
  final Offset eyeR;
  final Offset center;
  final double w;
  final double h;
}

/// Paints a Qubbie standing (or hovering) with the middle of its body's
/// bottom edge at [at]; [size] is the adult body width.
QubbieAnchors paintQubbie(
  Canvas c,
  QubbieKind species,
  Offset at,
  double size, {
  QubbieStage stage = QubbieStage.adult,
  QubbiePose pose = const QubbiePose(),
}) {
  final g = _G(species, stage, pose, size);
  if (pose.shadow && !pose.flying) {
    c.drawOval(
      Rect.fromCenter(
        center: at + Offset(0, g.h * 0.015),
        width: g.w * 1.05,
        height: g.w * 0.17,
      ),
      _blur(_black.withValues(alpha: 0.42), g.w * 0.035),
    );
  }
  c
    ..save()
    ..translate(at.dx, at.dy - g.h / 2)
    ..rotate(pose.tilt)
    ..scale(pose.facing, 1)
    ..translate(0, g.h / 2);
  _aura(c, g);
  _back(c, g);
  _feet(c, g);
  _body(c, g);
  _front(c, g);
  _face(c, g);
  _top(c, g);
  _extras(c, g);
  c.restore();

  Offset toCanvas(Offset p) {
    final q = Offset(p.dx * pose.facing, p.dy + g.h / 2);
    final cs = math.cos(pose.tilt);
    final sn = math.sin(pose.tilt);
    return Offset(
      at.dx + q.dx * cs - q.dy * sn,
      at.dy - g.h / 2 + q.dx * sn + q.dy * cs,
    );
  }

  return QubbieAnchors(
    mouth: toCanvas(Offset(g.fx, g.my + g.w * 0.02)),
    eyeL: toCanvas(Offset(g.fx - g.ex, g.ey)),
    eyeR: toCanvas(Offset(g.fx + g.ex, g.ey)),
    center: toCanvas(Offset(0, -g.h / 2)),
    w: g.w,
    h: g.h,
  );
}

/// Fills [p] and outlines it in the species' line colour.
void _part(
  Canvas c,
  _G g,
  Path p, {
  Color? color,
  List<Color>? colors,
  Alignment begin = Alignment.topCenter,
  Alignment end = Alignment.bottomCenter,
  Color? line,
  double lineScale = 1,
}) {
  final paint = colors != null
      ? _grad(p.getBounds(), colors, begin: begin, end: end)
      : _fill(color ?? g.look.mid);
  c
    ..drawPath(p, paint)
    ..drawPath(p, _stroke(line ?? g.look.line, g.lw * lineScale));
}

/// Gives a flat-filled [shape] the body's volume: darker bottom right, lit
/// top left, a soft highlight.
void _shade(Canvas c, _G g, Path shape, {double opacity = 1}) {
  final look = g.look;
  final rect = shape.getBounds();
  final colors = look.body ?? [look.top, look.bottom];
  c
    ..drawPath(shape, _fill(look.shade.withValues(alpha: opacity)))
    ..save()
    ..clipPath(shape)
    ..drawPath(
      shape.shift(Offset(-g.w * 0.045 * g.lightX, -g.h * 0.06)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final col in colors) col.withValues(alpha: opacity)],
          stops: look.stops,
        ).createShader(rect)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.w * 0.03),
    )
    ..drawOval(
      Rect.fromCenter(
        center: Offset(-g.w * 0.17 * g.lightX, -g.h * 0.8),
        width: g.w * 0.5,
        height: g.h * 0.26,
      ),
      _blur(_white.withValues(alpha: 0.3 * opacity), g.w * 0.06),
    );
  // A small glossy highlight, like on a toy.
  c
    ..save()
    ..translate(-g.w * 0.31 * g.lightX, -g.h * 0.83)
    ..rotate(-0.75 * g.lightX)
    ..drawOval(
      Rect.fromCenter(center: Offset.zero, width: g.w * 0.13, height: g.w * 0.06),
      _fill(_white.withValues(alpha: 0.6 * opacity)),
    )
    ..restore()
    ..restore()
    ..drawPath(shape, _stroke(look.line, g.lw));
}

void _aura(Canvas c, _G g) {
  final color = switch (g.species) {
    QubbieKind.phoenix => const Color(0xFFFF8A2A),
    QubbieKind.golden => _gold,
    _ => null,
  };
  if (color == null) return;
  c.drawCircle(
    Offset(0, -g.h * 0.55),
    g.w * 0.8,
    _blur(color.withValues(alpha: 0.32), g.w * 0.28),
  );
}

void _back(Canvas c, _G g) {
  switch (g.species) {
    case QubbieKind.cat:
      _catTail(c, g);
      _catEars(c, g);
    case QubbieKind.dog:
      _dogTail(c, g);
    case QubbieKind.slime:
      c.drawOval(
        Rect.fromCenter(
          center: Offset(0, g.h * 0.03),
          width: g.w * 1.1,
          height: g.w * 0.16,
        ),
        _fill(g.look.bottom.withValues(alpha: 0.45)),
      );
    case QubbieKind.dragon:
      _dragonTail(c, g);
      _batWing(c, g, -1);
      _batWing(c, g, 1);
      _dragonHorns(c, g);
    case QubbieKind.penguin:
      _flipper(c, g, -1);
      _flipper(c, g, 1);
      _penguinTuft(c, g);
    case QubbieKind.thunderbird:
      _zigTail(c, g);
      _featherWing(c, g, -1, _Feather.zig);
      _featherWing(c, g, 1, _Feather.zig);
      _zigCrest(c, g);
    case QubbieKind.owl:
      _featherWing(c, g, -1, _Feather.metal);
      _featherWing(c, g, 1, _Feather.metal);
      _owlTufts(c, g);
      _antenna(c, g);
    case QubbieKind.unicorn:
      _unicornTail(c, g);
      _maneBack(c, g);
      _unicornEars(c, g);
      _unicornHorn(c, g);
    case QubbieKind.phoenix:
      _phoenixTail(c, g);
      _featherWing(c, g, -1, _Feather.flame);
      _featherWing(c, g, 1, _Feather.flame);
      _flameCrest(c, g);
    case QubbieKind.golden:
      _catEars(c, g, gold: true);
  }
}

void _feet(Canvas c, _G g) {
  switch (g.species) {
    case QubbieKind.slime:
      return;
    case QubbieKind.penguin || QubbieKind.thunderbird || QubbieKind.phoenix:
      _birdFeet(c, g, _beakBottom, _beakLine);
    case QubbieKind.owl:
      _birdFeet(c, g, const Color(0xFF8293A8), g.look.line);
    case QubbieKind.unicorn:
      _nubFeet(c, g, const Color(0xFFCDB8FF));
    default:
      _nubFeet(c, g, g.look.shade);
  }
}

void _nubFeet(Canvas c, _G g, Color color) {
  final drop = g.pose.flying ? g.h * 0.05 : 0.0;
  for (final side in const [-1.0, 1.0]) {
    final r = Rect.fromCenter(
      center: Offset(side * g.w * 0.21, -g.h * 0.005 + drop),
      width: g.w * 0.21,
      height: g.w * 0.14,
    );
    c
      ..drawOval(r, _fill(color))
      ..drawOval(r, _stroke(g.look.line, g.lw));
  }
}

void _birdFeet(Canvas c, _G g, Color color, Color line) {
  final drop = g.pose.flying ? g.h * 0.05 : 0.0;
  for (final side in const [-1.0, 1.0]) {
    final base = Offset(side * g.w * 0.17, -g.h * 0.02 + drop);
    final toe = g.w * 0.075;
    final foot = Path()
      ..moveTo(base.dx - toe * 1.3, base.dy + toe * 0.9)
      ..quadraticBezierTo(base.dx - toe * 0.9, base.dy - toe * 0.6, base.dx, base.dy - toe * 0.6)
      ..quadraticBezierTo(base.dx + toe * 0.9, base.dy - toe * 0.6, base.dx + toe * 1.3, base.dy + toe * 0.9)
      ..quadraticBezierTo(base.dx + toe * 0.9, base.dy + toe * 0.55, base.dx + toe * 0.45, base.dy + toe * 1.0)
      ..quadraticBezierTo(base.dx, base.dy + toe * 0.6, base.dx - toe * 0.45, base.dy + toe * 1.0)
      ..quadraticBezierTo(base.dx - toe * 0.9, base.dy + toe * 0.55, base.dx - toe * 1.3, base.dy + toe * 0.9)
      ..close();
    c
      ..drawPath(foot, _fill(color))
      ..drawPath(foot, _stroke(line, g.lw * 0.9));
  }
}

void _body(Canvas c, _G g) {
  if (g.species == QubbieKind.slime) {
    _shade(c, g, _slimeShape(g), opacity: 0.9);
    return;
  }
  _shade(c, g, Path()..addRRect(g.bodyRRect));
}

void _front(Canvas c, _G g) {
  switch (g.species) {
    case QubbieKind.cat:
      _catStripes(c, g);
      _paws(c, g, _mix(g.look.top, _white, 0.45));
    case QubbieKind.dog:
      _dogPatch(c, g);
      _dogMuzzle(c, g);
      _paws(c, g, const Color(0xFFFFE9CF));
      _dogEars(c, g);
    case QubbieKind.slime:
      _slimeInner(c, g);
    case QubbieKind.dragon:
      _bellyPlate(c, g);
    case QubbieKind.penguin:
      _penguinBelly(c, g);
    case QubbieKind.thunderbird:
      _birdBelly(c, g, const Color(0xFFFFF8D6), const Color(0xFFFFE08A));
      _boltMark(c, g);
    case QubbieKind.owl:
      _owlFace(c, g);
    case QubbieKind.unicorn:
      break;
    case QubbieKind.phoenix:
      _birdBelly(c, g, const Color(0xFFFFF2B0), const Color(0xFFFFC84E));
    case QubbieKind.golden:
      _goldShine(c, g);
      _paws(c, g, const Color(0xFFFFF0B8));
  }
}

void _face(Canvas c, _G g) {
  // Blush first, so the eyes sit over it.
  if (g.species != QubbieKind.owl) {
    for (final side in const [-1.0, 1.0]) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(g.fx + side * g.w * 0.335, g.ey + g.eh * 0.66),
          width: g.w * 0.15,
          height: g.w * 0.085,
        ),
        _blur(g.look.blush.withValues(alpha: 0.62), g.w * 0.012),
      );
    }
  }
  for (final side in const [-1.0, 1.0]) {
    final ctr = Offset(g.fx + side * g.ex, g.ey);
    if (g.species == QubbieKind.owl) {
      _visorEye(c, g, ctr, side);
    } else {
      _eye(c, g, ctr, side);
    }
  }
  _mouth(c, g);
  if (g.species == QubbieKind.cat) _whiskers(c, g);
}

void _top(Canvas c, _G g) {
  switch (g.species) {
    case QubbieKind.penguin:
      _scarf(c, g);
    case QubbieKind.unicorn:
      _bangs(c, g);
    case QubbieKind.golden:
      if (!g.pose.hat) _crown(c, g);
    default:
      break;
  }
  if (g.pose.hat) _winterHat(c, g);
}

/// The winter event's hat (owner, 02.12.2026): red, a fluffy white brim and
/// a pompom, flopped over to the side the Qubbie faces. It sits on the top
/// edge of the body, above the eyes of every species and stage.
void _winterHat(Canvas c, _G g) {
  final k = 0.8 + 0.2 * g.grow;
  final bw = g.w * 0.8 * k;
  final bh = g.w * 0.17 * k;
  final tall = g.w * 0.62 * k;
  c
    ..save()
    ..translate(g.fx + g.w * 0.02, -g.h * 0.965)
    ..rotate(0.1);
  final cone = Path()
    ..moveTo(-bw * 0.42, -bh * 0.25)
    ..cubicTo(-bw * 0.34, -tall * 0.8, bw * 0.02, -tall * 1.08, bw * 0.4, -tall * 0.86)
    ..cubicTo(bw * 0.26, -tall * 0.74, bw * 0.34, -tall * 0.42, bw * 0.42, -bh * 0.25)
    ..close();
  c
    ..drawPath(cone, _grad(cone.getBounds(), const [Color(0xFFFF6B6B), Color(0xFFE63946), Color(0xFFA4161A)], begin: Alignment.topLeft, end: Alignment.bottomRight, stops: const [0, 0.5, 1]))
    ..drawPath(cone, _stroke(const Color(0xFF7A0F14), g.lw * 0.9));
  final shine = Path()
    ..moveTo(-bw * 0.3, -bh * 0.45)
    ..cubicTo(-bw * 0.24, -tall * 0.62, -bw * 0.06, -tall * 0.86, bw * 0.14, -tall * 0.92);
  c.drawPath(shine, _stroke(_white.withValues(alpha: 0.28), g.lw * 1.6));
  final brim = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: bw, height: bh), Radius.circular(bh / 2));
  c
    ..drawRRect(brim, _grad(brim.outerRect, const [_white, Color(0xFFE3EAF3)]))
    ..drawRRect(brim, _stroke(const Color(0xFFB8C4D3), g.lw * 0.8));
  for (var i = 0; i < 5; i++) {
    c.drawCircle(Offset(-bw * 0.34 + i * bw * 0.17, -bh * 0.05), bh * 0.16, _fill(_white.withValues(alpha: 0.75)));
  }
  final tip = Offset(bw * 0.42, -tall * 0.86);
  final r = g.w * 0.085 * k;
  c
    ..drawCircle(tip, r, _grad(Rect.fromCircle(center: tip, radius: r), const [_white, Color(0xFFDDE5EF)]))
    ..drawCircle(tip, r, _stroke(const Color(0xFFB8C4D3), g.lw * 0.8))
    ..restore();
}

void _extras(Canvas c, _G g) {
  if (g.pose.sweat) {
    final at = Offset(g.fx + g.w * 0.44, -g.h * 0.86);
    final s = g.w * 0.085;
    final drop = Path()
      ..moveTo(at.dx, at.dy - s * 1.35)
      ..cubicTo(at.dx + s * 0.25, at.dy - s * 0.7, at.dx + s, at.dy - s * 0.1, at.dx + s, at.dy + s * 0.35)
      ..arcToPoint(Offset(at.dx - s, at.dy + s * 0.35), radius: Radius.circular(s), clockwise: true)
      ..cubicTo(at.dx - s, at.dy - s * 0.1, at.dx - s * 0.25, at.dy - s * 0.7, at.dx, at.dy - s * 1.35)
      ..close();
    c
      ..drawPath(drop, _grad(drop.getBounds(), const [Color(0xFFE6F7FF), Color(0xFF8FD3FF)]))
      ..drawPath(drop, _stroke(const Color(0xFF3B86C9), g.lw * 0.85))
      ..drawOval(
        Rect.fromCenter(center: at + Offset(-s * 0.35, s * 0.15), width: s * 0.32, height: s * 0.5),
        _fill(_white.withValues(alpha: 0.9)),
      );
  }
  if (g.pose.zzz) {
    // Drawn with x times the facing, so the canvas mirror turns it back into
    // a proper Z.
    final f = g.pose.facing;
    var at = Offset(g.w * 0.5 * f, -g.h * 1.02);
    var s = g.w * 0.1;
    for (var i = 0; i < 3; i++) {
      final z = Path()
        ..moveTo(at.dx - s / 2 * f, at.dy - s / 2)
        ..lineTo(at.dx + s / 2 * f, at.dy - s / 2)
        ..lineTo(at.dx - s / 2 * f, at.dy + s / 2)
        ..lineTo(at.dx + s / 2 * f, at.dy + s / 2);
      c
        ..drawPath(z, _stroke(const Color(0xFF3A3570), g.lw * 1.9 + s * 0.12))
        ..drawPath(z, _stroke(const Color(0xFFEDEBFF), s * 0.16));
      at += Offset(s * 1.3 * f, -s * 1.25);
      s *= 1.3;
    }
  }
}

// --- Eyes and mouths -------------------------------------------------------

void _eye(Canvas c, _G g, Offset ctr, double side) {
  final ew = g.ew;
  final eh = g.eh;
  final toward = -side; // towards the middle of the face
  switch (g.pose.eyes) {
    case QubbieEyes.happy:
      final p = Path()
        ..moveTo(ctr.dx - ew * 0.42, ctr.dy + eh * 0.14)
        ..quadraticBezierTo(ctr.dx, ctr.dy - eh * 0.62, ctr.dx + ew * 0.42, ctr.dy + eh * 0.14);
      c.drawPath(p, _stroke(_ink, g.lw * 1.65));
      return;
    case QubbieEyes.closed:
      final p = Path()
        ..moveTo(ctr.dx - ew * 0.42, ctr.dy)
        ..quadraticBezierTo(ctr.dx, ctr.dy + eh * 0.42, ctr.dx + ew * 0.42, ctr.dy);
      c.drawPath(p, _stroke(_ink, g.lw * 1.55));
      if (g.species == QubbieKind.unicorn) _lashes(c, g, ctr, side, closed: true);
      return;
    case QubbieEyes.squint:
      final p = Path()
        ..moveTo(ctr.dx - toward * ew * 0.36, ctr.dy - eh * 0.3)
        ..lineTo(ctr.dx + toward * ew * 0.3, ctr.dy)
        ..lineTo(ctr.dx - toward * ew * 0.36, ctr.dy + eh * 0.3);
      c.drawPath(p, _stroke(_ink, g.lw * 1.65));
      return;
    case QubbieEyes.open || QubbieEyes.worried || QubbieEyes.fierce:
      break;
  }
  final eye = Rect.fromCenter(center: ctr, width: ew, height: eh);
  final look = g.pose.look;
  final small = g.pose.eyes == QubbieEyes.worried ? 0.86 : 1.0;
  final ic = ctr + Offset(look.dx * ew * 0.13, look.dy * eh * 0.1 + eh * 0.05);
  final iw = ew * 0.7 * small;
  final ih = eh * 0.74 * small;
  final iris = Rect.fromCenter(center: ic, width: iw, height: ih);
  c
    ..drawOval(eye, _fill(_white))
    ..save()
    ..clipPath(Path()..addOval(eye))
    ..drawOval(iris, _fill(_ink))
    ..save()
    ..clipPath(Path()..addOval(iris))
    ..drawOval(
      Rect.fromCenter(center: ic + Offset(0, ih * 0.38), width: iw * 0.92, height: ih * 0.56),
      _blur(g.look.iris.withValues(alpha: 0.9), iw * 0.09),
    )
    ..restore()
    ..drawCircle(ic + Offset(-iw * 0.2 * g.lightX, -ih * 0.2), ew * 0.155, _fill(_white))
    ..drawCircle(ic + Offset(iw * 0.22 * g.lightX, ih * 0.23), ew * 0.065, _fill(_white.withValues(alpha: 0.95)))
    ..restore()
    ..drawOval(eye, _stroke(_ink, g.lw * 0.8));
  if (g.pose.eyes == QubbieEyes.worried || g.pose.eyes == QubbieEyes.fierce) {
    final up = g.pose.eyes == QubbieEyes.worried;
    final outer = ctr + Offset(-toward * ew * 0.4, -eh * (up ? 0.7 : 0.9));
    final inner = ctr + Offset(toward * ew * 0.28, -eh * (up ? 0.93 : 0.66));
    c.drawLine(outer, inner, _stroke(_ink, g.lw * 1.3));
  }
  if (g.species == QubbieKind.unicorn) _lashes(c, g, ctr, side);
}

void _lashes(Canvas c, _G g, Offset ctr, double side, {bool closed = false}) {
  final ew = g.ew;
  final eh = g.eh;
  final base = closed
      ? ctr + Offset(side * ew * 0.4, 0)
      : ctr + Offset(side * ew * 0.36, -eh * 0.3);
  for (var i = 0; i < 2; i++) {
    final a = -0.5 - i * 0.55;
    final dir = Offset(side * math.cos(a), math.sin(a));
    final from = base + Offset(0, i * eh * 0.1);
    c.drawLine(from, from + dir * ew * 0.22, _stroke(_ink, g.lw * 0.8));
  }
}

void _visorEye(Canvas c, _G g, Offset ctr, double side) {
  final r = g.w * const [0.17, 0.16, 0.15][g.s];
  final rim = Rect.fromCircle(center: ctr, radius: r * 1.14);
  final glass = Rect.fromCircle(center: ctr, radius: r * 0.92);
  c
    ..drawCircle(ctr, r * 1.14, _grad(rim, const [Color(0xFFFAFCFF), Color(0xFF8395AA)]))
    ..drawCircle(ctr, r * 1.14, _stroke(g.look.line, g.lw * 0.9))
    ..drawCircle(ctr, r * 0.92, _grad(glass, const [Color(0xFF1F3B57), Color(0xFF0A1522)]))
    ..drawCircle(ctr, r * 0.92, _stroke(g.look.line, g.lw * 0.6));
  final glow = g.pose.mouth == QubbieMouth.breath ? const Color(0xFFFF4D6D) : _teal;
  final look = Offset(g.pose.look.dx * r * 0.18, g.pose.look.dy * r * 0.15);
  switch (g.pose.eyes) {
    case QubbieEyes.happy:
      final p = Path()
        ..moveTo(ctr.dx - r * 0.45, ctr.dy + r * 0.15)
        ..quadraticBezierTo(ctr.dx, ctr.dy - r * 0.6, ctr.dx + r * 0.45, ctr.dy + r * 0.15);
      c
        ..drawPath(p, _stroke(glow.withValues(alpha: 0.7), r * 0.3)..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12))
        ..drawPath(p, _stroke(_mix(glow, _white, 0.5), r * 0.14));
    case QubbieEyes.closed:
      c.drawLine(
        ctr + Offset(-r * 0.45, r * 0.05),
        ctr + Offset(r * 0.45, r * 0.05),
        _stroke(glow.withValues(alpha: 0.55), r * 0.13),
      );
    default:
      final small = g.pose.eyes == QubbieEyes.worried ? 0.75 : 1.0;
      final ic = ctr + look;
      c
        ..drawCircle(ic, r * 0.62 * small, _blur(glow.withValues(alpha: 0.55), r * 0.2))
        ..drawCircle(ic, r * 0.5 * small, _stroke(glow, r * 0.17))
        ..drawCircle(ic, r * 0.2 * small, _fill(_mix(glow, _white, 0.7)));
  }
  // The glass catches the light.
  final arc = Rect.fromCircle(center: ctr, radius: r * 0.72);
  c
    ..drawArc(arc, math.pi * 1.05, math.pi * 0.42, false, _stroke(_white.withValues(alpha: 0.5), r * 0.1))
    ..drawCircle(ctr + Offset(-r * 0.05, -r * 0.62), r * 0.06, _fill(_white.withValues(alpha: 0.7)));
  if (g.pose.eyes == QubbieEyes.worried) {
    final toward = -side;
    c.drawLine(
      ctr + Offset(-toward * r * 0.8, -r * 1.25),
      ctr + Offset(toward * r * 0.5, -r * 1.5),
      _stroke(g.look.line, g.lw * 1.3),
    );
  }
}

void _mouth(Canvas c, _G g) {
  final m = Offset(g.fx, g.my);
  final mw = g.w * 0.13;
  if (g.beaked) {
    _beak(c, g, m);
    return;
  }
  if (g.species == QubbieKind.dog) {
    _dogMouth(c, g, m);
    return;
  }
  switch (g.pose.mouth) {
    case QubbieMouth.smile:
      if (g.species == QubbieKind.cat) {
        _catNose(c, g, m + Offset(0, -mw * 0.32));
        final p = Path()
          ..moveTo(m.dx - mw * 0.62, m.dy - mw * 0.08)
          ..quadraticBezierTo(m.dx - mw * 0.31, m.dy + mw * 0.45, m.dx, m.dy - mw * 0.04)
          ..quadraticBezierTo(m.dx + mw * 0.31, m.dy + mw * 0.45, m.dx + mw * 0.62, m.dy - mw * 0.08);
        c.drawPath(p, _stroke(_ink, g.lw));
      } else {
        final p = Path()
          ..moveTo(m.dx - mw * 0.5, m.dy - mw * 0.05)
          ..quadraticBezierTo(m.dx, m.dy + mw * 0.55, m.dx + mw * 0.5, m.dy - mw * 0.05);
        c.drawPath(p, _stroke(_ink, g.lw * 1.05));
      }
    case QubbieMouth.grin:
      if (g.species == QubbieKind.cat) _catNose(c, g, m + Offset(0, -mw * 0.38));
      _openMouth(c, g, m, mw * 1.05, mw * 0.8);
    case QubbieMouth.o:
      if (g.species == QubbieKind.cat) _catNose(c, g, m + Offset(0, -mw * 0.45));
      final r = Rect.fromCenter(center: m + Offset(0, mw * 0.1), width: mw * 0.42, height: mw * 0.5);
      c
        ..drawOval(r, _fill(const Color(0xFF6E2140)))
        ..drawOval(r, _stroke(_ink, g.lw * 0.9));
    case QubbieMouth.breath:
      if (g.species == QubbieKind.cat) _catNose(c, g, m + Offset(0, -mw * 0.55));
      final r = Rect.fromCenter(center: m + Offset(0, mw * 0.12), width: mw * 0.82, height: mw * 0.74);
      c
        ..drawOval(r, _fill(const Color(0xFF5A1430)))
        ..drawOval(
          Rect.fromCenter(center: r.center + Offset(0, r.height * 0.12), width: r.width * 0.6, height: r.height * 0.5),
          _blur(const Color(0xFFFFB347).withValues(alpha: 0.85), r.width * 0.1),
        )
        ..drawOval(r, _stroke(_ink, g.lw));
    case QubbieMouth.wavy:
      final p = Path()
        ..moveTo(m.dx - mw * 0.55, m.dy + mw * 0.08)
        ..cubicTo(m.dx - mw * 0.3, m.dy - mw * 0.22, m.dx - mw * 0.1, m.dy - mw * 0.22, m.dx, m.dy + mw * 0.05)
        ..cubicTo(m.dx + mw * 0.1, m.dy + mw * 0.3, m.dx + mw * 0.3, m.dy + mw * 0.3, m.dx + mw * 0.55, m.dy + mw * 0.02);
      c.drawPath(p, _stroke(_ink, g.lw));
  }
}

void _openMouth(Canvas c, _G g, Offset m, double mw, double mh) {
  final top = m.dy - mh * 0.18;
  final p = Path()
    ..moveTo(m.dx - mw / 2, top)
    ..quadraticBezierTo(m.dx, top + mh * 0.12, m.dx + mw / 2, top)
    ..cubicTo(m.dx + mw / 2, top + mh * 0.95, m.dx - mw / 2, top + mh * 0.95, m.dx - mw / 2, top)
    ..close();
  c
    ..drawPath(p, _fill(const Color(0xFF7A2442)))
    ..save()
    ..clipPath(p)
    ..drawOval(
      Rect.fromCenter(center: Offset(m.dx, top + mh * 0.78), width: mw * 0.7, height: mh * 0.6),
      _fill(const Color(0xFFFF7FA2)),
    )
    ..restore()
    ..drawPath(p, _stroke(_ink, g.lw));
}

void _catNose(Canvas c, _G g, Offset at) {
  final s = g.w * 0.05;
  final p = Path()
    ..moveTo(at.dx - s, at.dy - s * 0.45)
    ..quadraticBezierTo(at.dx, at.dy - s * 0.75, at.dx + s, at.dy - s * 0.45)
    ..quadraticBezierTo(at.dx + s * 0.4, at.dy + s * 0.5, at.dx, at.dy + s * 0.55)
    ..quadraticBezierTo(at.dx - s * 0.4, at.dy + s * 0.5, at.dx - s, at.dy - s * 0.45)
    ..close();
  c
    ..drawPath(p, _fill(const Color(0xFFFF7FA8)))
    ..drawPath(p, _stroke(_ink, g.lw * 0.6));
}

void _beak(Canvas c, _G g, Offset m) {
  final open = switch (g.pose.mouth) {
    QubbieMouth.grin => 0.55,
    QubbieMouth.o => 0.4,
    QubbieMouth.breath => 1.0,
    _ => 0.0,
  };
  final metal = g.species == QubbieKind.owl;
  final topColor = metal ? const Color(0xFFFFD27A) : _beakTop;
  final bottomColor = metal ? const Color(0xFFE59A2E) : _beakBottom;
  final bw = g.w * 0.15;
  final bh = g.w * 0.105;
  final drop = bh * 0.55 * open;
  final l = Offset(m.dx - bw / 2, m.dy);
  final r = Offset(m.dx + bw / 2, m.dy);
  if (open > 0) {
    final inside = Path()
      ..moveTo(l.dx + bw * 0.05, l.dy)
      ..lineTo(r.dx - bw * 0.05, r.dy)
      ..lineTo(m.dx + bw * 0.32, m.dy + drop + bh * 0.1)
      ..lineTo(m.dx - bw * 0.32, m.dy + drop + bh * 0.1)
      ..close();
    c.drawPath(inside, _fill(const Color(0xFF6E1F3A)));
  }
  final lower = Path()
    ..moveTo(m.dx - bw * 0.36, m.dy + drop)
    ..lineTo(m.dx + bw * 0.36, m.dy + drop)
    ..quadraticBezierTo(m.dx + bw * 0.12, m.dy + drop + bh * 0.62, m.dx, m.dy + drop + bh * 0.62)
    ..quadraticBezierTo(m.dx - bw * 0.12, m.dy + drop + bh * 0.62, m.dx - bw * 0.36, m.dy + drop)
    ..close();
  final upper = Path()
    ..moveTo(l.dx, l.dy)
    ..quadraticBezierTo(m.dx - bw * 0.28, m.dy - bh * 0.62, m.dx, m.dy - bh * 0.62)
    ..quadraticBezierTo(m.dx + bw * 0.28, m.dy - bh * 0.62, r.dx, r.dy)
    ..quadraticBezierTo(m.dx, m.dy + bh * 0.32, l.dx, l.dy)
    ..close();
  c
    ..drawPath(lower, _fill(bottomColor))
    ..drawPath(lower, _stroke(_beakLine, g.lw * 0.8))
    ..drawPath(upper, _grad(upper.getBounds(), [_mix(topColor, _white, 0.25), topColor]))
    ..drawPath(upper, _stroke(_beakLine, g.lw * 0.8))
    ..drawOval(
      Rect.fromCenter(center: Offset(m.dx - bw * 0.12, m.dy - bh * 0.3), width: bw * 0.18, height: bh * 0.16),
      _fill(_white.withValues(alpha: 0.6)),
    );
}

// --- Cat -------------------------------------------------------------------

void _catEars(Canvas c, _G g, {bool gold = false}) {
  final inner = gold ? const Color(0xFFFFB0A0) : const Color(0xFFFF9EC4);
  final size = gold ? 0.6 : 1.0;
  for (final side in const [-1.0, 1.0]) {
    final a = Offset(side * g.w * 0.44, -g.h * 0.74);
    final b = Offset(side * g.w * 0.06, -g.h * 0.985);
    final tip = Offset(side * g.w * 0.38, -g.h - g.h * 0.3 * g.grow * size);
    final ear = _roundTri(a, tip, b, 0.24);
    _part(c, g, ear, colors: [g.look.top, g.look.mid]);
    final cen = (a + tip + b) / 3;
    c.drawPath(
      _roundTri(
        Offset.lerp(a, cen, 0.42)!,
        Offset.lerp(tip, cen, 0.36)!,
        Offset.lerp(b, cen, 0.42)!,
        0.28,
      ),
      _fill(inner),
    );
  }
}

void _catTail(Canvas c, _G g) {
  final k = 0.55 + 0.45 * g.grow;
  final o = Offset(-g.w * 0.3, -g.h * 0.12);
  Offset p(double x, double y) => o + Offset(x, y) * g.w * k;
  final path = Path()
    ..moveTo(o.dx, o.dy)
    ..cubicTo(p(-0.42, 0.06).dx, p(-0.42, 0.06).dy, p(-0.58, -0.34).dx, p(-0.58, -0.34).dy, p(-0.4, -0.52).dx, p(-0.4, -0.52).dy)
    ..cubicTo(p(-0.3, -0.62).dx, p(-0.3, -0.62).dy, p(-0.14, -0.56).dx, p(-0.14, -0.56).dy, p(-0.22, -0.44).dx, p(-0.22, -0.44).dy);
  final tw = g.w * 0.125;
  c
    ..drawPath(path, _stroke(g.look.line, tw + g.lw * 2))
    ..drawPath(path, _stroke(g.look.mid, tw))
    ..drawPath(
      path,
      _stroke(_white.withValues(alpha: 0.25), tw * 0.3)..strokeCap = StrokeCap.round,
    );
}

void _catStripes(Canvas c, _G g) {
  final paint = _stroke(g.look.line.withValues(alpha: 0.32), g.lw * 1.25);
  c
    ..save()
    ..clipRRect(g.bodyRRect);
  for (final (dx, len) in const [(-0.085, 0.09), (0.0, 0.13), (0.085, 0.09)]) {
    final x = g.fx + dx * g.w;
    c.drawLine(Offset(x, -g.h * 1.02), Offset(x * 0.96, -g.h + g.h * len), paint);
  }
  c.restore();
}

void _paws(Canvas c, _G g, Color color) {
  final drop = g.pose.flying ? g.h * 0.03 : 0.0;
  for (final side in const [-1.0, 1.0]) {
    final r = Rect.fromCenter(
      center: Offset(g.fx * 0.5 + side * g.w * 0.17, -g.h * 0.05 + drop),
      width: g.w * 0.2,
      height: g.w * 0.13,
    );
    c
      ..drawOval(r, _fill(color))
      ..drawOval(r, _stroke(g.look.line, g.lw * 0.85));
    for (final t in const [-0.22, 0.22]) {
      c.drawLine(
        Offset(r.center.dx + t * r.width, r.bottom - r.height * 0.1),
        Offset(r.center.dx + t * r.width * 0.9, r.bottom - r.height * 0.42),
        _stroke(g.look.line.withValues(alpha: 0.75), g.lw * 0.6),
      );
    }
  }
}

void _whiskers(Canvas c, _G g) {
  final paint = _stroke(g.look.line.withValues(alpha: 0.85), g.lw * 0.6);
  final y = g.my - g.w * 0.02;
  for (final side in const [-1.0, 1.0]) {
    final x0 = g.fx + side * g.w * 0.31;
    c
      ..drawLine(Offset(x0, y - g.w * 0.025), Offset(x0 + side * g.w * 0.3, y - g.w * 0.085), paint)
      ..drawLine(Offset(x0, y + g.w * 0.025), Offset(x0 + side * g.w * 0.3, y + g.w * 0.05), paint);
  }
}

// --- Dog -------------------------------------------------------------------

void _dogEars(Canvas c, _G g) {
  // Pixel-step edges: the outline walks a grid, like a sprite.
  const pts = [
    (4.0, 0.0), (-0.7, 0.0), (-0.7, 1.0), (-1.5, 1.0), (-1.5, 5.4),
    (-0.7, 5.4), (-0.7, 6.2), (1.1, 6.2), (1.1, 5.4), (1.9, 5.4),
    (1.9, 2.3), (2.7, 2.3), (2.7, 1.3), (4.0, 1.3),
  ];
  final u = g.w * 0.066 * (0.8 + 0.2 * g.grow);
  for (final side in const [-1.0, 1.0]) {
    final o = Offset(side * g.w * 0.5, -g.h - g.h * 0.03);
    final ear = _poly([for (final (x, y) in pts) (-side * x, y)], o, u);
    c
      ..drawPath(ear, _grad(ear.getBounds(), const [Color(0xFFC86D2B), Color(0xFF9C4B17)]))
      ..drawPath(ear, _stroke(g.look.line, g.lw)..strokeJoin = StrokeJoin.miter)
      ..drawRect(
        Rect.fromLTWH(o.dx + (side < 0 ? -0.7 : -0.1) * u, o.dy + 1.4 * u, 0.8 * u, 0.8 * u),
        _fill(const Color(0xFFE09656)),
      );
  }
}

void _dogPatch(Canvas c, _G g) {
  const pts = [
    (-2.4, -2.6), (2.0, -2.6), (2.0, -1.8), (2.8, -1.8), (2.8, 2.0),
    (2.0, 2.0), (2.0, 2.8), (-2.0, 2.8), (-2.0, 2.0), (-2.8, 2.0),
    (-2.8, -1.8), (-2.4, -1.8),
  ];
  final o = Offset(g.fx + g.ex, g.ey);
  c.drawPath(
    _poly(pts, o, g.w * 0.056),
    _fill(_mix(g.look.bottom, g.look.line, 0.18)),
  );
}

void _dogMuzzle(Canvas c, _G g) {
  final r = Rect.fromCenter(
    center: Offset(g.fx, g.my - g.w * 0.035),
    width: g.w * 0.4,
    height: g.w * 0.24,
  );
  c.drawOval(r, _grad(r, const [Color(0xFFFFF3E2), Color(0xFFFFDDB8)]));
}

void _dogMouth(Canvas c, _G g, Offset m) {
  final mw = g.w * 0.13;
  final nose = m + Offset(0, -mw * 0.72);
  final ns = g.w * 0.062;
  final np = Path()
    ..moveTo(nose.dx - ns, nose.dy - ns * 0.45)
    ..quadraticBezierTo(nose.dx, nose.dy - ns * 0.8, nose.dx + ns, nose.dy - ns * 0.45)
    ..quadraticBezierTo(nose.dx + ns * 0.55, nose.dy + ns * 0.55, nose.dx, nose.dy + ns * 0.6)
    ..quadraticBezierTo(nose.dx - ns * 0.55, nose.dy + ns * 0.55, nose.dx - ns, nose.dy - ns * 0.45)
    ..close();
  c
    ..drawPath(np, _fill(const Color(0xFF3A2317)))
    ..drawOval(
      Rect.fromCenter(center: nose + Offset(-ns * 0.3, -ns * 0.25), width: ns * 0.5, height: ns * 0.28),
      _fill(_white.withValues(alpha: 0.7)),
    )
    ..drawLine(nose + Offset(0, ns * 0.55), m + Offset(0, -mw * 0.08), _stroke(_ink, g.lw * 0.8));
  if (g.pose.mouth == QubbieMouth.grin || g.pose.mouth == QubbieMouth.breath) {
    _openMouth(c, g, m + Offset(0, mw * 0.12), mw * 1.05, mw * 0.85);
    return;
  }
  if (g.pose.mouth == QubbieMouth.wavy) {
    final p = Path()
      ..moveTo(m.dx - mw * 0.5, m.dy + mw * 0.12)
      ..quadraticBezierTo(m.dx - mw * 0.25, m.dy - mw * 0.12, m.dx, m.dy + mw * 0.06)
      ..quadraticBezierTo(m.dx + mw * 0.25, m.dy + mw * 0.25, m.dx + mw * 0.5, m.dy + mw * 0.02);
    c.drawPath(p, _stroke(_ink, g.lw * 0.9));
    return;
  }
  // The tongue hangs out of a happy "w".
  final tongue = RRect.fromRectAndCorners(
    Rect.fromLTWH(m.dx - mw * 0.02, m.dy - mw * 0.02, mw * 0.55, mw * 0.68),
    bottomLeft: Radius.circular(mw * 0.27),
    bottomRight: Radius.circular(mw * 0.27),
  );
  c
    ..drawRRect(tongue, _fill(const Color(0xFFFF7FA2)))
    ..drawRRect(tongue, _stroke(_ink, g.lw * 0.75))
    ..drawLine(
      Offset(tongue.center.dx, tongue.top + mw * 0.12),
      Offset(tongue.center.dx, tongue.bottom - mw * 0.2),
      _stroke(const Color(0xFFD9507A), g.lw * 0.6),
    );
  final p = Path()
    ..moveTo(m.dx - mw * 0.62, m.dy - mw * 0.12)
    ..quadraticBezierTo(m.dx - mw * 0.31, m.dy + mw * 0.32, m.dx, m.dy - mw * 0.06)
    ..quadraticBezierTo(m.dx + mw * 0.31, m.dy + mw * 0.32, m.dx + mw * 0.62, m.dy - mw * 0.12);
  c.drawPath(p, _stroke(_ink, g.lw * 0.9));
}

void _dogTail(Canvas c, _G g) {
  final path = Path()
    ..moveTo(-g.w * 0.36, -g.h * 0.28)
    ..quadraticBezierTo(-g.w * 0.62, -g.h * 0.32, -g.w * (0.6 + 0.04 * g.grow), -g.h * (0.5 + 0.12 * g.grow));
  final tw = g.w * 0.13;
  c
    ..drawPath(path, _stroke(g.look.line, tw + g.lw * 2))
    ..drawPath(path, _stroke(const Color(0xFFC86D2B), tw));
}

// --- Slime -----------------------------------------------------------------

Path _drip(double cx, double top, double len, double wd, double flare) {
  final hw = wd / 2;
  return Path()
    ..moveTo(cx - hw - flare, top)
    ..quadraticBezierTo(cx - hw, top, cx - hw, top + flare)
    ..lineTo(cx - hw, len - hw)
    ..arcToPoint(Offset(cx + hw, len - hw), radius: Radius.circular(hw), clockwise: false)
    ..lineTo(cx + hw, top + flare)
    ..quadraticBezierTo(cx + hw, top, cx + hw + flare, top)
    ..close();
}

Path _slimeShape(_G g) {
  var shape = Path()..addRRect(g.bodyRRect);
  for (final (x, len, wd) in const [(-0.27, 0.1, 0.13), (0.05, 0.17, 0.15), (0.3, 0.07, 0.11)]) {
    shape = Path.combine(
      PathOperation.union,
      shape,
      _drip(x * g.w, -g.h * 0.004, len * g.h, wd * g.w, g.w * 0.05),
    );
  }
  final k = g.grow;
  final tip = Path()
    ..moveTo(g.fx - g.w * 0.13, -g.h + g.h * 0.06)
    ..cubicTo(g.fx - g.w * 0.11, -g.h - g.h * 0.08 * k, g.fx + g.w * 0.0, -g.h - g.h * 0.1 * k, g.fx + g.w * 0.1, -g.h - g.h * 0.2 * (0.5 + 0.5 * k))
    ..cubicTo(g.fx + g.w * 0.07, -g.h - g.h * 0.06 * k, g.fx + g.w * 0.13, -g.h - g.h * 0.02, g.fx + g.w * 0.15, -g.h + g.h * 0.06)
    ..close();
  return Path.combine(PathOperation.union, shape, tip);
}

void _slimeInner(Canvas c, _G g) {
  final shape = _slimeShape(g);
  c
    ..save()
    ..clipPath(shape)
    // Light gathers along the bottom, like in a jelly.
    ..drawOval(
      Rect.fromCenter(center: Offset(0, -g.h * 0.04), width: g.w * 0.8, height: g.h * 0.22),
      _blur(const Color(0xFFF4FFC0).withValues(alpha: 0.55), g.w * 0.06),
    )
    ..restore();
  final bubble = Offset(-g.w * 0.2, -g.h * 0.66);
  final br = g.w * 0.12;
  c
    ..drawCircle(bubble, br, _fill(_white.withValues(alpha: 0.2)))
    ..drawArc(
      Rect.fromCircle(center: bubble, radius: br * 0.75),
      math.pi * 1.0,
      math.pi * 0.6,
      false,
      _stroke(_white.withValues(alpha: 0.75), g.lw * 0.9),
    )
    ..drawCircle(bubble + Offset(br * 0.35, br * 0.35), br * 0.16, _fill(_white.withValues(alpha: 0.55)));
  for (final (x, y, r) in const [(0.3, -0.22, 0.035), (0.36, -0.42, 0.022), (-0.33, -0.2, 0.028)]) {
    final at = Offset(x * g.w, y * g.h);
    c
      ..drawCircle(at, r * g.w, _fill(_white.withValues(alpha: 0.3)))
      ..drawCircle(at, r * g.w, _stroke(_white.withValues(alpha: 0.65), g.lw * 0.5));
  }
  // A long glossy streak down the left.
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(-g.w * 0.39, -g.h * 0.42), width: g.w * 0.05, height: g.h * 0.3),
      Radius.circular(g.w * 0.025),
    ),
    _fill(_white.withValues(alpha: 0.4)),
  );
}

// --- Dragon ----------------------------------------------------------------

void _batWing(Canvas c, _G g, double side) {
  final span = g.w * const [0.3, 0.5, 0.74][g.s];
  final root = Offset(side * g.w * 0.34, -g.h * 0.68);
  c
    ..save()
    ..translate(root.dx, root.dy)
    ..scale(side, 1)
    ..rotate(0.12 - g.pose.wing * 0.6);
  Offset p(double x, double y) => Offset(x * span, y * span);
  final elbow = p(0.42, -0.5);
  final membrane = Path()
    ..moveTo(0, span * 0.14)
    ..lineTo(0, -span * 0.06)
    ..quadraticBezierTo(p(0.14, -0.46).dx, p(0.14, -0.46).dy, elbow.dx, elbow.dy)
    ..quadraticBezierTo(p(0.76, -0.54).dx, p(0.76, -0.54).dy, p(1.0, -0.3).dx, p(1.0, -0.3).dy)
    ..quadraticBezierTo(p(0.86, -0.14).dx, p(0.86, -0.14).dy, p(0.9, 0.08).dx, p(0.9, 0.08).dy)
    ..quadraticBezierTo(p(0.72, -0.04).dx, p(0.72, -0.04).dy, p(0.6, 0.2).dx, p(0.6, 0.2).dy)
    ..quadraticBezierTo(p(0.44, 0.04).dx, p(0.44, 0.04).dy, p(0.28, 0.22).dx, p(0.28, 0.22).dy)
    ..quadraticBezierTo(p(0.14, 0.08).dx, p(0.14, 0.08).dy, 0, span * 0.14)
    ..close();
  c
    ..drawPath(
      membrane,
      _grad(membrane.getBounds(), const [Color(0xFFFF8A7F), Color(0xFFC2304B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
    )
    ..save()
    ..clipPath(membrane);
  final bone = _stroke(const Color(0xFFFFB0A3), g.lw * 0.9);
  for (final tip in [p(0.9, 0.08), p(0.6, 0.2), p(0.28, 0.22)]) {
    c.drawLine(elbow, tip, bone);
  }
  c
    ..restore()
    ..drawPath(membrane, _stroke(g.look.line, g.lw))
    ..drawPath(
      Path()
        ..moveTo(0, -span * 0.04)
        ..quadraticBezierTo(p(0.14, -0.44).dx, p(0.14, -0.44).dy, elbow.dx, elbow.dy)
        ..quadraticBezierTo(p(0.76, -0.52).dx, p(0.76, -0.52).dy, p(0.98, -0.3).dx, p(0.98, -0.3).dy),
      _stroke(const Color(0xFFFF9C8C), g.lw * 1.1),
    );
  // A little claw at the elbow.
  final claw = _roundTri(elbow + Offset(-span * 0.05, 0), elbow + Offset(span * 0.02, -span * 0.13), elbow + Offset(span * 0.07, 0), 0.3);
  _part(c, g, claw, color: _cream, lineScale: 0.8);
  c.restore();
}

void _dragonHorns(Canvas c, _G g) {
  final len = g.h * (0.06 + 0.22 * g.grow);
  final width = g.w * (0.09 + 0.04 * g.grow);
  for (final side in const [-1.0, 1.0]) {
    final base = Offset(g.fx + side * g.w * 0.21, -g.h * 0.93);
    final tip = base + Offset(side * len * 0.42, -len);
    final horn = Path()
      ..moveTo(base.dx - width / 2, base.dy)
      ..quadraticBezierTo(base.dx - width * 0.45 + side * len * 0.05, base.dy - len * 0.6, tip.dx, tip.dy)
      ..quadraticBezierTo(base.dx + width * 0.45 + side * len * 0.3, base.dy - len * 0.4, base.dx + width / 2, base.dy)
      ..close();
    _part(c, g, horn, colors: const [Color(0xFFFFF6E2), Color(0xFFE8C08A)]);
    if (g.grow > 0.5) {
      final ridge = _stroke(const Color(0xFFC9955C), g.lw * 0.7);
      for (final t in const [0.42, 0.66]) {
        final y = base.dy - len * t;
        final x = base.dx + side * len * 0.42 * t * t;
        final hw = width * 0.5 * (1 - t * 0.85);
        c.drawLine(Offset(x - hw, y + hw * 0.25 * side), Offset(x + hw, y - hw * 0.25 * side), ridge);
      }
    }
  }
}

void _dragonTail(Canvas c, _G g) {
  final s = g.w * (0.5 + 0.5 * g.grow);
  final o = Offset(-g.w * 0.3, -g.h * 0.16);
  final pts = _cubicPts(o, o + const Offset(-0.5, 0.14) * s, o + const Offset(-0.8, -0.08) * s, o + const Offset(-0.78, -0.5) * s);
  final spike = _fill(_gold);
  // Spikes along the back of the tail, behind it.
  for (final t in const [0.3, 0.55, 0.78]) {
    final i = (t * (pts.length - 1)).round();
    final a = pts[i - 1];
    final b = pts[i + 1];
    final d = (b - a) / (b - a).distance;
    var n = Offset(-d.dy, d.dx);
    if (n.dx + n.dy > 0) n = -n;
    final at = pts[i];
    final wHere = g.w * (0.2 - 0.13 * t) / 2;
    final tri = _roundTri(at - d * s * 0.06 + n * wHere * 0.6, at + n * (wHere + s * 0.1), at + d * s * 0.06 + n * wHere * 0.6, 0.25);
    c
      ..drawPath(tri, spike)
      ..drawPath(tri, _stroke(g.look.line, g.lw * 0.85));
  }
  _part(c, g, _taper(pts, g.w * 0.2, g.w * 0.07), colors: [g.look.top, g.look.bottom], begin: Alignment.topLeft, end: Alignment.bottomRight);
  // A spade at the tip.
  final e = pts.last;
  final d = (pts.last - pts[pts.length - 3]) / (pts.last - pts[pts.length - 3]).distance;
  final n = Offset(-d.dy, d.dx);
  final ts = s * 0.15;
  final spade = Path()
    ..moveTo(e.dx + d.dx * ts * 1.2, e.dy + d.dy * ts * 1.2)
    ..quadraticBezierTo(e.dx + n.dx * ts + d.dx * ts * 0.4, e.dy + n.dy * ts + d.dy * ts * 0.4, e.dx + n.dx * ts * 0.75 - d.dx * ts * 0.35, e.dy + n.dy * ts * 0.75 - d.dy * ts * 0.35)
    ..lineTo(e.dx + d.dx * ts * 0.05, e.dy + d.dy * ts * 0.05)
    ..lineTo(e.dx - n.dx * ts * 0.75 - d.dx * ts * 0.35, e.dy - n.dy * ts * 0.75 - d.dy * ts * 0.35)
    ..quadraticBezierTo(e.dx - n.dx * ts + d.dx * ts * 0.4, e.dy - n.dy * ts + d.dy * ts * 0.4, e.dx + d.dx * ts * 1.2, e.dy + d.dy * ts * 1.2)
    ..close();
  _part(c, g, spade, colors: const [Color(0xFFFFD87A), _goldDeep], lineScale: 0.9);
}

void _bellyPlate(Canvas c, _G g) {
  final rect = Rect.fromLTRB(g.fx - g.w * 0.27, -g.h * 0.35, g.fx + g.w * 0.27, g.h * 0.05);
  final plate = RRect.fromRectAndCorners(
    rect,
    topLeft: Radius.circular(g.w * 0.22),
    topRight: Radius.circular(g.w * 0.22),
    bottomLeft: Radius.circular(g.w * 0.08),
    bottomRight: Radius.circular(g.w * 0.08),
  );
  c
    ..save()
    ..clipRRect(g.bodyRRect.deflate(g.lw * 0.5))
    ..drawRRect(plate, _grad(rect, const [Color(0xFFFFF3DA), Color(0xFFFFCF94)]));
  final seg = _stroke(const Color(0xFFDDA062), g.lw * 0.75);
  for (final t in const [0.3, 0.6]) {
    final y = rect.top + rect.height * t;
    c.drawPath(
      Path()
        ..moveTo(rect.left + g.w * 0.05, y)
        ..quadraticBezierTo(rect.center.dx, y + g.h * 0.035, rect.right - g.w * 0.05, y),
      seg,
    );
  }
  c
    ..drawRRect(plate, _stroke(g.look.line.withValues(alpha: 0.55), g.lw * 0.8))
    ..restore();
}

// --- Penguin ---------------------------------------------------------------

void _flipper(Canvas c, _G g, double side) {
  final root = Offset(side * g.w * 0.44, -g.h * 0.5);
  final len = g.w * (0.18 + 0.12 * g.grow);
  final wid = g.w * 0.13;
  c
    ..save()
    ..translate(root.dx, root.dy)
    ..scale(side, 1)
    ..rotate(0.55 - g.pose.wing * 0.85);
  final p = Path()
    ..moveTo(0, -wid / 2)
    ..quadraticBezierTo(len * 0.85, -wid * 0.6, len, 0)
    ..quadraticBezierTo(len * 0.7, wid * 0.75, 0, wid / 2)
    ..close();
  _part(c, g, p, colors: const [Color(0xFF5AAEF0), Color(0xFF2A6FC0)]);
  c.restore();
}

void _penguinTuft(Canvas c, _G g) {
  for (final (dx, a, len) in const [(-0.03, -0.35, 0.16), (0.05, 0.3, 0.12)]) {
    final base = Offset(g.fx + dx * g.w, -g.h * 0.97);
    final l = len * g.h * (0.6 + 0.4 * g.grow);
    final tip = base + Offset(math.sin(a) * l, -math.cos(a) * l);
    final p = Path()
      ..moveTo(base.dx - g.w * 0.035, base.dy)
      ..quadraticBezierTo(base.dx - g.w * 0.04, tip.dy + l * 0.2, tip.dx, tip.dy)
      ..quadraticBezierTo(base.dx + g.w * 0.04, tip.dy + l * 0.5, base.dx + g.w * 0.035, base.dy)
      ..close();
    _part(c, g, p, colors: [g.look.top, g.look.mid], lineScale: 0.85);
  }
}

void _penguinBelly(Canvas c, _G g) {
  final lobe = g.w * 0.205;
  final mask = Path.combine(
    PathOperation.union,
    Path()
      ..addOval(Rect.fromCircle(center: Offset(g.fx - g.w * 0.165, g.ey - g.h * 0.02), radius: lobe))
      ..addOval(Rect.fromCircle(center: Offset(g.fx + g.w * 0.165, g.ey - g.h * 0.02), radius: lobe)),
    Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(g.fx - g.w * 0.35, g.ey, g.fx + g.w * 0.35, g.h * 0.1),
          Radius.circular(g.w * 0.26),
        ),
      ),
  );
  c
    ..save()
    ..clipRRect(g.bodyRRect.deflate(g.lw * 0.5))
    ..drawPath(mask, _grad(mask.getBounds(), const [Color(0xFFFFFFFF), Color(0xFFD5EAFA)]))
    ..drawPath(mask, _stroke(g.look.line.withValues(alpha: 0.35), g.lw * 0.7))
    ..restore();
}

void _scarf(Canvas c, _G g) {
  final y = g.my + g.h * 0.11;
  final band = Path()
    ..moveTo(-g.w * 0.53, y - g.h * 0.03)
    ..quadraticBezierTo(g.fx, y + g.h * 0.06, g.w * 0.53, y - g.h * 0.03)
    ..lineTo(g.w * 0.53, y + g.h * 0.09)
    ..quadraticBezierTo(g.fx, y + g.h * 0.18, -g.w * 0.53, y + g.h * 0.09)
    ..close();
  const red = [Color(0xFFFF7A8E), Color(0xFFE63E5C)];
  const line = Color(0xFF8F1C35);
  // The loose end hangs at the back.
  final end = Path()
    ..moveTo(-g.w * 0.3, y + g.h * 0.06)
    ..lineTo(-g.w * 0.15, y + g.h * 0.08)
    ..lineTo(-g.w * 0.21, y + g.h * 0.34)
    ..lineTo(-g.w * 0.38, y + g.h * 0.31)
    ..close();
  _part(c, g, end, colors: red, line: line, lineScale: 0.85);
  final fringe = _stroke(const Color(0xFFE63E5C), g.lw * 0.8);
  for (var i = 0; i < 4; i++) {
    final x = -g.w * (0.37 - i * 0.05);
    final yy = y + g.h * (0.31 + i * 0.008);
    c.drawLine(Offset(x, yy), Offset(x - g.w * 0.005, yy + g.h * 0.06), fringe);
  }
  c
    ..save()
    ..clipRRect(g.bodyRRect.inflate(g.w * 0.035));
  _part(c, g, band, colors: red, line: line, lineScale: 0.85);
  final stripe = _stroke(_white.withValues(alpha: 0.85), g.lw * 0.75);
  for (final t in const [0.33, 0.66]) {
    c.drawPath(
      Path()
        ..moveTo(-g.w * 0.53, y - g.h * 0.03 + g.h * 0.12 * t)
        ..quadraticBezierTo(g.fx, y + g.h * 0.06 + g.h * 0.12 * t, g.w * 0.53, y - g.h * 0.03 + g.h * 0.12 * t),
      stripe,
    );
  }
  c.restore();
}

// --- Birds -----------------------------------------------------------------

enum _Feather { zig, flame, metal }

void _featherWing(Canvas c, _G g, double side, _Feather kind) {
  final span = g.w * const [0.28, 0.48, 0.66][g.s] * (kind == _Feather.metal ? 0.82 : 1);
  final root = Offset(side * g.w * 0.4, -g.h * (kind == _Feather.metal ? 0.5 : 0.6));
  final (base, tip, line) = switch (kind) {
    _Feather.zig => (const Color(0xFFFFE680), _violet, _violetLine),
    _Feather.flame => (const Color(0xFFFFD45A), const Color(0xFFFF4A2A), const Color(0xFFA2300A)),
    _Feather.metal => (const Color(0xFFE6EDF4), const Color(0xFF7E92A8), g.look.line),
  };
  c
    ..save()
    ..translate(root.dx, root.dy)
    ..scale(side, 1)
    ..rotate(0.18 - g.pose.wing * 0.6);
  const angles = [-0.95, -0.5, -0.08, 0.34];
  const lens = [1.0, 0.92, 0.78, 0.6];
  for (var i = angles.length - 1; i >= 0; i--) {
    final len = span * lens[i];
    final wid = span * 0.3;
    c
      ..save()
      ..rotate(angles[i]);
    final p = switch (kind) {
      _Feather.zig => Path()
        ..moveTo(0, -wid / 2)
        ..quadraticBezierTo(len * 0.55, -wid * 0.62, len, -wid * 0.08)
        ..lineTo(len * 0.8, wid * 0.08)
        ..lineTo(len * 0.86, wid * 0.26)
        ..quadraticBezierTo(len * 0.5, wid * 0.62, 0, wid / 2)
        ..close(),
      _Feather.flame => Path()
        ..moveTo(0, -wid / 2)
        ..cubicTo(len * 0.4, -wid * 0.7, len * 0.7, -wid * 0.1, len * 1.04, -wid * 0.3)
        ..cubicTo(len * 0.86, wid * 0.05, len * 0.8, wid * 0.3, len * 0.6, wid * 0.42)
        ..quadraticBezierTo(len * 0.3, wid * 0.6, 0, wid / 2)
        ..close(),
      _Feather.metal => Path()
        ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(0, -wid * 0.42, len, wid * 0.42), Radius.circular(wid * 0.42))),
    };
    c.drawPath(
      p,
      _grad(p.getBounds(), [base, tip], begin: Alignment.centerLeft, end: Alignment.centerRight),
    );
    if (kind == _Feather.metal) {
      c.drawLine(Offset(len * 0.62, -wid * 0.3), Offset(len * 0.62, wid * 0.3), _stroke(_teal, g.lw * 0.8));
    }
    c
      ..drawPath(p, _stroke(line, g.lw * 0.9))
      ..restore();
  }
  // The covert hides where the feathers meet.
  final covert = Rect.fromCenter(center: Offset(span * 0.1, -span * 0.08), width: span * 0.46, height: span * 0.42);
  c
    ..drawOval(covert, _grad(covert, [_mix(base, _white, 0.2), base]))
    ..drawOval(covert, _stroke(line, g.lw * 0.9))
    ..restore();
}

Path _boltShape(double s) => _poly(const [
  (-0.17, 0.08), (-0.03, -0.5), (-0.16, -0.46), (0.1, -1.0),
  (0.05, -0.42), (0.18, -0.46), (0.11, 0.08),
], Offset.zero, s);

void _zigCrest(Canvas c, _G g) {
  final s = g.h * (0.2 + 0.28 * g.grow);
  final base = Offset(g.fx - g.w * 0.01, -g.h * 0.95);
  for (final side in const [-1.0, 1.0]) {
    c
      ..save()
      ..translate(base.dx + side * g.w * 0.1, base.dy + g.h * 0.03)
      ..rotate(side * 0.5)
      ..scale(side, 1);
    _part(c, g, _boltShape(s * 0.62), colors: const [_violetLight, _violet], line: _violetLine, lineScale: 0.9);
    c.restore();
  }
  c
    ..save()
    ..translate(base.dx, base.dy);
  _part(c, g, _boltShape(s), colors: const [Color(0xFFFFF7C2), Color(0xFFFFD43B)], line: _violetLine);
  c.restore();
}

void _zigTail(Canvas c, _G g) {
  final s = g.w * (0.18 + 0.2 * g.grow);
  for (final (a, l) in const [(-2.2, 0.9), (-1.75, 1.0), (-1.35, 0.8)]) {
    c
      ..save()
      ..translate(-g.w * 0.36, -g.h * 0.2)
      ..rotate(a + math.pi / 2);
    final len = s * l;
    final p = Path()
      ..moveTo(-s * 0.13, 0)
      ..quadraticBezierTo(-s * 0.16, -len * 0.6, 0, -len)
      ..quadraticBezierTo(s * 0.16, -len * 0.6, s * 0.13, 0)
      ..close();
    _part(c, g, p, colors: const [_violet, _violetLight], line: _violetLine, lineScale: 0.9);
    c.restore();
  }
}

void _birdBelly(Canvas c, _G g, Color top, Color bottom) {
  final r = Rect.fromLTRB(g.fx - g.w * 0.28, -g.h * 0.36, g.fx + g.w * 0.28, g.h * 0.12);
  c
    ..save()
    ..clipRRect(g.bodyRRect.deflate(g.lw * 0.5))
    ..drawOval(r, _grad(r, [top, bottom]))
    ..restore();
}

void _boltMark(Canvas c, _G g) {
  c
    ..save()
    ..translate(g.fx + g.w * 0.01, -g.h * 0.06)
    ..rotate(0.15);
  final bolt = _boltShape(g.h * 0.24);
  c
    ..drawPath(bolt, _fill(_violet))
    ..drawPath(bolt, _stroke(_violetLine, g.lw * 0.7))
    ..restore();
}

void _flameCrest(Canvas c, _G g) {
  final base = Offset(g.fx - g.w * 0.02, -g.h * 0.93);
  final len = g.h * (0.2 + 0.26 * g.grow);
  for (final (dx, a, l) in const [(-0.12, -0.55, 0.62), (0.12, 0.45, 0.6), (0.0, -0.08, 1.0)]) {
    c
      ..save()
      ..translate(base.dx + dx * g.w, base.dy)
      ..rotate(a);
    _flame(c, g, len * l, g.w * 0.17 * (0.7 + 0.3 * l));
    c.restore();
  }
}

/// A flame feather pointing up from the origin.
void _flame(Canvas c, _G g, double len, double wid, {bool outline = true}) {
  Path shape(double l, double w) => Path()
    ..moveTo(-w / 2, 0)
    ..cubicTo(-w * 0.65, -l * 0.35, -w * 0.05, -l * 0.5, -w * 0.25, -l * 0.74)
    ..quadraticBezierTo(-w * 0.1, -l * 0.9, w * 0.14, -l)
    ..cubicTo(w * 0.06, -l * 0.8, w * 0.6, -l * 0.6, w * 0.46, -l * 0.3)
    ..quadraticBezierTo(w * 0.5, -l * 0.1, w / 2, 0)
    ..close();
  final outer = shape(len, wid);
  c.drawPath(
    outer,
    _grad(outer.getBounds(), const [Color(0xFFFF3D3D), Color(0xFFFF8A1F), Color(0xFFFFD45A)], stops: const [0, 0.55, 1]),
  );
  if (outline) c.drawPath(outer, _stroke(const Color(0xFFA2300A), g.lw * 0.85));
  final inner = shape(len * 0.62, wid * 0.5);
  c.drawPath(inner, _grad(inner.getBounds(), const [Color(0xFFFFC23D), Color(0xFFFFF4B0)]));
}

void _phoenixTail(Canvas c, _G g) {
  final len = g.w * (0.35 + 0.45 * g.grow);
  for (final (a, l) in const [(-2.05, 0.75), (-1.55, 1.0), (-1.1, 0.8)]) {
    c
      ..save()
      ..translate(-g.w * 0.34, -g.h * 0.22)
      ..rotate(a);
    _flame(c, g, len * l, g.w * 0.2);
    c.restore();
  }
}

// --- Robot owl -------------------------------------------------------------

void _owlTufts(Canvas c, _G g) {
  for (final side in const [-1.0, 1.0]) {
    final a = Offset(side * g.w * 0.45, -g.h * 0.76);
    final b = Offset(side * g.w * 0.12, -g.h * 0.985);
    final tip = Offset(side * g.w * 0.5, -g.h - g.h * 0.22 * (0.4 + 0.6 * g.grow));
    final tuft = _roundTri(a, tip, b, 0.12);
    _part(c, g, tuft, colors: const [Color(0xFFE9EFF5), Color(0xFF8A9CB0)]);
    c.drawLine(Offset.lerp(tip, a, 0.12)!, Offset.lerp(tip, a, 0.7)!, _stroke(_teal, g.lw * 0.9));
  }
}

void _antenna(Canvas c, _G g) {
  final base = Offset(g.fx * 0.5, -g.h * 0.96);
  final tip = base + Offset(g.w * 0.05, -g.h * 0.26 * (0.5 + 0.5 * g.grow));
  final r = g.w * 0.05;
  c
    ..drawLine(base, tip, _stroke(g.look.line, g.lw * 2.1))
    ..drawLine(base, tip, _stroke(const Color(0xFFB8C6D4), g.lw * 0.9))
    ..drawCircle(tip, r * 2.1, _blur(_teal.withValues(alpha: 0.55), r))
    ..drawCircle(tip, r, _grad(Rect.fromCircle(center: tip, radius: r), const [Color(0xFFCFFFFA), _teal]))
    ..drawCircle(tip, r, _stroke(g.look.line, g.lw * 0.8))
    ..drawCircle(tip + Offset(-r * 0.35, -r * 0.35), r * 0.28, _fill(_white.withValues(alpha: 0.9)));
}

void _owlFace(Canvas c, _G g) {
  final r = g.w * const [0.17, 0.16, 0.15][g.s];
  // The facial disc: two plates behind the visors.
  final disc = Path.combine(
    PathOperation.union,
    Path()..addOval(Rect.fromCircle(center: Offset(g.fx - g.ex, g.ey), radius: r * 1.42)),
    Path()..addOval(Rect.fromCircle(center: Offset(g.fx + g.ex, g.ey), radius: r * 1.42)),
  );
  c
    ..save()
    ..clipRRect(g.bodyRRect.deflate(g.lw * 0.5))
    ..drawPath(disc, _grad(disc.getBounds(), const [Color(0xFFF8FBFE), Color(0xFFB9C7D5)]))
    ..drawPath(disc, _stroke(g.look.line.withValues(alpha: 0.4), g.lw * 0.7))
    ..restore();
  // A seam with rivets, and a chest light.
  final seamY = -g.h * 0.24;
  c
    ..save()
    ..clipRRect(g.bodyRRect)
    ..drawLine(Offset(-g.w * 0.5, seamY), Offset(g.w * 0.5, seamY), _stroke(g.look.line.withValues(alpha: 0.45), g.lw * 0.7))
    ..restore();
  for (final x in const [-0.36, 0.36]) {
    c.drawCircle(Offset(x * g.w, seamY + g.h * 0.06), g.w * 0.016, _fill(g.look.line.withValues(alpha: 0.6)));
  }
  final light = Offset(g.fx, -g.h * 0.12);
  c
    ..drawCircle(light, g.w * 0.07, _blur(_teal.withValues(alpha: 0.55), g.w * 0.035))
    ..drawCircle(light, g.w * 0.042, _fill(const Color(0xFFB8FFF6)))
    ..drawCircle(light, g.w * 0.042, _stroke(g.look.line, g.lw * 0.7));
}

// --- Unicorn ---------------------------------------------------------------

/// A lock of mane from [root] to [tip], bent by [bend] (a fraction of its
/// length, to the left of the direction of travel).
Path _lock(Offset root, Offset tip, double width, double bend) {
  final d = tip - root;
  final len = d.distance;
  final n = Offset(-d.dy, d.dx) / len;
  final mid = root + d * 0.5 + n * len * bend;
  return Path()
    ..moveTo(root.dx + n.dx * width / 2, root.dy + n.dy * width / 2)
    ..quadraticBezierTo(mid.dx + n.dx * width * 0.55, mid.dy + n.dy * width * 0.55, tip.dx, tip.dy)
    ..quadraticBezierTo(mid.dx - n.dx * width * 0.45, mid.dy - n.dy * width * 0.45, root.dx - n.dx * width / 2, root.dy - n.dy * width / 2)
    ..close();
}

void _unicornEars(Canvas c, _G g) {
  for (final side in const [-1.0, 1.0]) {
    final a = Offset(side * g.w * 0.43, -g.h * 0.8);
    final b = Offset(side * g.w * 0.16, -g.h * 0.99);
    final tip = Offset(side * g.w * 0.39, -g.h - g.h * 0.2 * (0.5 + 0.5 * g.grow));
    _part(c, g, _roundTri(a, tip, b, 0.35), colors: [g.look.top, g.look.bottom]);
    final cen = (a + tip + b) / 3;
    c.drawPath(
      _roundTri(Offset.lerp(a, cen, 0.45)!, Offset.lerp(tip, cen, 0.4)!, Offset.lerp(b, cen, 0.45)!, 0.35),
      _fill(const Color(0xFFFFB6D5)),
    );
  }
}

void _unicornHorn(Canvas c, _G g) {
  final base = Offset(g.fx + g.w * 0.03, -g.h * 0.95);
  final len = g.h * (0.12 + 0.34 * g.grow);
  final width = g.w * (0.1 + 0.06 * g.grow);
  final tip = base + Offset(len * 0.12, -len);
  final horn = Path()
    ..moveTo(base.dx - width / 2, base.dy)
    ..quadraticBezierTo(base.dx - width * 0.3, base.dy - len * 0.55, tip.dx, tip.dy)
    ..quadraticBezierTo(base.dx + width * 0.42, base.dy - len * 0.5, base.dx + width / 2, base.dy)
    ..close();
  c.drawPath(
    horn,
    _grad(horn.getBounds(), const [Color(0xFFFFF4C2), Color(0xFFFFCF4A), Color(0xFFE39A22)], begin: Alignment.centerLeft, end: Alignment.centerRight, stops: const [0, 0.45, 1]),
  );
  c
    ..save()
    ..clipPath(horn);
  final spiral = _stroke(const Color(0xFFC57F14).withValues(alpha: 0.75), g.lw * 0.8);
  for (var i = 1; i <= 4; i++) {
    final t = i / 5;
    final y = base.dy - len * t;
    final x = base.dx + (tip.dx - base.dx) * t;
    final hw = width * 0.62 * (1 - t);
    c.drawLine(Offset(x - hw, y + hw * 0.55), Offset(x + hw, y - hw * 0.55), spiral);
  }
  c
    ..restore()
    ..drawPath(horn, _stroke(_goldLine, g.lw * 0.9));
  if (g.grow > 0.5) _sparkle(c, tip + Offset(g.w * 0.02, -g.w * 0.02), g.w * 0.06, const Color(0xFFFFE680));
}

void _maneBack(Canvas c, _G g) {
  final locks = [
    (Offset(-g.w * 0.15, -g.h * 0.96), Offset(-g.w * 0.62, -g.h * 0.84), 0),
    (Offset(-g.w * 0.28, -g.h * 0.8), Offset(-g.w * 0.67, -g.h * 0.58), 2),
    (Offset(-g.w * 0.3, -g.h * 0.6), Offset(-g.w * 0.64, -g.h * 0.35), 3),
    (Offset(-g.w * 0.3, -g.h * 0.42), Offset(-g.w * 0.57, -g.h * 0.14), 4),
  ];
  final k = 0.6 + 0.4 * g.grow;
  for (final (root, tip, ci) in locks) {
    final t = root + (tip - root) * k;
    _part(c, g, _lock(root, t, g.w * 0.22, -0.18), colors: [_rainbow[ci], _mix(_rainbow[ci], _white, 0.35)], line: g.look.line, lineScale: 0.85);
  }
}

void _unicornTail(Canvas c, _G g) {
  final k = 0.55 + 0.45 * g.grow;
  final root = Offset(-g.w * 0.36, -g.h * 0.22);
  for (final (dx, dy, ci) in const [(-0.42, -0.36, 5), (-0.46, -0.08, 0), (-0.36, 0.16, 2)]) {
    _part(c, g, _lock(root, root + Offset(dx, dy) * g.w * k, g.w * 0.2, 0.2), colors: [_rainbow[ci], _mix(_rainbow[ci], _white, 0.3)], lineScale: 0.85);
  }
}

void _bangs(Canvas c, _G g) {
  final top = -g.h * 0.985;
  final locks = [
    (Offset(g.fx + g.w * 0.16, top), Offset(g.fx - g.w * 0.14, -g.h * 0.76), 4),
    (Offset(g.fx + g.w * 0.06, top), Offset(g.fx - g.w * 0.3, -g.h * 0.78), 2),
    (Offset(g.fx - g.w * 0.02, top), Offset(g.fx - g.w * 0.42, -g.h * 0.86), 0),
  ];
  for (final (root, tip, ci) in locks) {
    _part(c, g, _lock(root, tip, g.w * 0.17, 0.22), colors: [_mix(_rainbow[ci], _white, 0.3), _rainbow[ci]], lineScale: 0.85);
  }
}

// --- Golden founder ----------------------------------------------------------

void _goldShine(Canvas c, _G g) {
  c
    ..save()
    ..clipRRect(g.bodyRRect.deflate(g.lw * 0.5))
    ..translate(-g.w * 0.05, -g.h * 0.62)
    ..rotate(-0.7);
  c
    ..drawRect(Rect.fromCenter(center: Offset(-g.w * 0.12, 0), width: g.w * 0.09, height: g.w * 1.6), _fill(_white.withValues(alpha: 0.28)))
    ..drawRect(Rect.fromCenter(center: Offset(-g.w * 0.25, 0), width: g.w * 0.035, height: g.w * 1.6), _fill(_white.withValues(alpha: 0.22)))
    ..restore();
  _sparkle(c, Offset(g.w * 0.3, -g.h * 0.78), g.w * 0.06, _white);
}

void _crown(Canvas c, _G g) {
  final k = 0.75 + 0.25 * g.grow;
  final s = g.w * 0.42 * k;
  c
    ..save()
    ..translate(g.fx + g.w * 0.05, -g.h * 0.98)
    ..rotate(0.14);
  final crown = Path()
    ..moveTo(-s / 2, 0)
    ..lineTo(-s / 2, -s * 0.42)
    ..lineTo(-s * 0.24, -s * 0.2)
    ..lineTo(0, -s * 0.55)
    ..lineTo(s * 0.24, -s * 0.2)
    ..lineTo(s / 2, -s * 0.42)
    ..lineTo(s / 2, 0)
    ..close();
  c
    ..drawPath(crown, _grad(crown.getBounds(), const [Color(0xFFFFF0A0), _gold, _goldDeep], stops: const [0, 0.5, 1]))
    ..drawPath(crown, _stroke(_goldLine, g.lw * 0.9))
    ..drawLine(Offset(-s / 2, -s * 0.1), Offset(s / 2, -s * 0.1), _stroke(_goldLine.withValues(alpha: 0.6), g.lw * 0.7));
  for (final (x, y) in const [(-0.5, -0.42), (0.0, -0.55), (0.5, -0.42)]) {
    final at = Offset(x * s, y * s);
    c
      ..drawCircle(at, s * 0.07, _fill(const Color(0xFFFFFBF0)))
      ..drawCircle(at, s * 0.07, _stroke(_goldLine, g.lw * 0.6));
  }
  for (final (x, color) in const [(-0.27, Color(0xFF4FE0C6)), (0.0, Color(0xFFFF6FB0)), (0.27, Color(0xFF7C6BFF))]) {
    final at = Offset(x * s, -s * 0.2);
    c
      ..drawCircle(at, s * 0.065, _fill(color))
      ..drawCircle(at + Offset(-s * 0.02, -s * 0.02), s * 0.022, _fill(_white.withValues(alpha: 0.8)));
  }
  c.restore();
}

// --- The egg ------------------------------------------------------------------

Path _eggPath(double w, double h) {
  final yMax = h * 0.1; // the widest point sits below the middle
  return Path()
    ..moveTo(0, -h / 2)
    ..cubicTo(w * 0.31, -h / 2, w / 2, -h * 0.2, w / 2, yMax)
    ..cubicTo(w / 2, h * 0.36, w * 0.29, h / 2, 0, h / 2)
    ..cubicTo(-w * 0.29, h / 2, -w / 2, h * 0.36, -w / 2, yMax)
    ..cubicTo(-w / 2, -h * 0.2, -w * 0.31, -h / 2, 0, -h / 2)
    ..close();
}

/// One part of the shell: cream with a band of blocks, dots and a gloss.
void _shell(Canvas c, Path part, double w, double h, double lw) {
  final bounds = Rect.fromCenter(center: Offset.zero, width: w, height: h);
  c
    ..drawPath(
      part,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-w * 0.2, -h * 0.24),
          h * 0.74,
          const [Color(0xFFFFFFFF), Color(0xFFFFF3DE), Color(0xFFD6C4FF)],
          const [0, 0.46, 1],
        ),
    )
    ..save()
    ..clipPath(part);
  // A band of the game's blocks round the middle, curving with the shell.
  final colors = [..._classic.traySlots, _gold];
  final s = w * 0.15;
  final bandY = h * 0.13;
  for (var i = -3; i <= 3; i++) {
    final a = i * 0.43;
    c
      ..save()
      ..translate(math.sin(a) * w * 0.5, bandY + math.cos(a) * h * 0.035)
      ..scale(math.cos(a), 1);
    paintCell(c, Rect.fromCenter(center: Offset.zero, width: s, height: s), s * 0.24, colors[(i + 7) % colors.length], BlockSkinStyle.solid);
    c.restore();
  }
  for (final (x, y, r, k) in const [
    (-0.2, -0.36, 0.034, 2), (0.15, -0.3, 0.025, 1), (0.27, -0.13, 0.03, 0),
    (-0.3, -0.07, 0.022, 3), (-0.22, 0.31, 0.03, 1), (0.05, 0.37, 0.024, 2),
    (0.3, 0.27, 0.028, 3),
  ]) {
    c.drawCircle(Offset(x * w, y * h), r * h, _fill(_mix(colors[k], _white, 0.3)));
  }
  // Shade to the right and along the bottom, a gloss top left.
  c
    ..drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(bounds.centerLeft, bounds.centerRight, [
          const Color(0x007C5FD0),
          const Color(0x007C5FD0),
          const Color(0xFF7C5FD0).withValues(alpha: 0.28),
        ], const [0, 0.55, 1]),
    )
    ..drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(bounds.topCenter, bounds.bottomCenter, [
          const Color(0x007C5FD0),
          const Color(0x007C5FD0),
          const Color(0xFF7C5FD0).withValues(alpha: 0.22),
        ], const [0, 0.7, 1]),
    )
    ..save()
    ..translate(-w * 0.25, -h * 0.26)
    ..rotate(-0.55)
    ..drawOval(Rect.fromCenter(center: Offset.zero, width: w * 0.2, height: h * 0.075), _fill(_white.withValues(alpha: 0.9)))
    ..restore()
    ..drawCircle(Offset(-w * 0.13, -h * 0.36), w * 0.025, _fill(_white.withValues(alpha: 0.9)))
    ..restore()
    ..drawPath(part, _stroke(const Color(0xFF7F67C8), lw));
}

/// An egg, [h] tall, standing on [bottom]. Whole while it is being hatched,
/// with a crack that grows across it as [cracks] goes from 0 to 1; with
/// [open] the cap above the crack is lifted off and light pours out of the
/// opening — the moment a Qubbie arrives.
void paintQubbieEgg(
  Canvas c,
  Offset bottom,
  double h, {
  double tilt = 0,
  double cracks = 0,
  bool open = false,
  bool shadow = true,
}) {
  final w = h * 0.76;
  final lw = h * 0.013;
  if (shadow) {
    c.drawOval(
      Rect.fromCenter(center: bottom, width: w * 1.05, height: w * 0.2),
      _blur(_black.withValues(alpha: 0.45), w * 0.04),
    );
  }
  c
    ..save()
    ..translate(bottom.dx, bottom.dy - h / 2)
    ..rotate(tilt);
  final egg = _eggPath(w, h);
  final crackY = -h * 0.17;
  final zig = [
    for (var i = 0; i <= 8; i++)
      Offset(-w * 0.6 + i * w * 1.2 / 8, crackY + (i.isEven ? -1 : 1) * h * 0.04 + i * h * 0.005),
  ];
  if (!open) {
    _shell(c, egg, w, h, lw);
    if (cracks > 0) {
      // The crack runs along the line the cap will come off at, from the
      // left; near the end two short branches reach out of it.
      final upTo = cracks.clamp(0.0, 1.0) * (zig.length - 1);
      final line = Path()..moveTo(zig.first.dx, zig.first.dy);
      for (var i = 1; i < zig.length; i++) {
        if (i <= upTo) {
          line.lineTo(zig[i].dx, zig[i].dy);
        } else {
          final part = Offset.lerp(zig[i - 1], zig[i], upTo - (i - 1))!;
          line.lineTo(part.dx, part.dy);
          break;
        }
      }
      if (cracks > 0.45) {
        line
          ..moveTo(zig[3].dx, zig[3].dy)
          ..lineTo(zig[3].dx + w * 0.07, zig[3].dy + h * 0.1);
      }
      if (cracks > 0.8) {
        line
          ..moveTo(zig[6].dx, zig[6].dy)
          ..lineTo(zig[6].dx - w * 0.06, zig[6].dy - h * 0.09);
      }
      c
        ..save()
        ..clipPath(egg)
        ..drawPath(line, _stroke(const Color(0xFF5B479E), lw * 1.5))
        ..translate(0, lw * 1.1)
        ..drawPath(line, _stroke(_white.withValues(alpha: 0.7), lw * 0.7))
        ..restore();
    }
    c.restore();
    return;
  }
  c.drawPath(egg, _blur(const Color(0xFFFFE6A0).withValues(alpha: 0.75), h * 0.06));
  Path side(double y) {
    final p = Path()..moveTo(zig.first.dx, zig.first.dy);
    for (final z in zig.skip(1)) {
      p.lineTo(z.dx, z.dy);
    }
    return p
      ..lineTo(w * 0.6, y)
      ..lineTo(-w * 0.6, y)
      ..close();
  }

  final base = Path.combine(PathOperation.intersect, egg, side(h));
  final cap = Path.combine(PathOperation.intersect, egg, side(-h));
  // Light pouring out of the opening.
  final mouth = Offset(0, crackY - h * 0.04);
  c
    ..drawOval(Rect.fromCenter(center: mouth, width: w * 1.25, height: h * 0.42), _blur(const Color(0xFFFFE39A).withValues(alpha: 0.9), h * 0.07))
    ..drawOval(Rect.fromCenter(center: mouth, width: w * 0.85, height: h * 0.2), _blur(const Color(0xFFFFFCEB), h * 0.025));
  _shell(c, base, w, h, lw);
  // The broken edge glows, and light spills up out of it.
  c
    ..save()
    ..clipPath(egg)
    ..drawPath(Path()..addPolygon(zig, false), _stroke(const Color(0xFFFFF2B8), lw * 2.2)..maskFilter = MaskFilter.blur(BlurStyle.normal, lw * 0.9))
    ..drawPath(Path()..addPolygon(zig, false), _stroke(const Color(0xFFFFFDF0), lw * 0.7))
    ..restore();
  _rays(c, mouth, h * 0.62, 9, const Color(0xFFFFF4CC), from: -math.pi * 0.94, to: -math.pi * 0.06, alpha: 0.55);
  // The cap, lifted off and tipped.
  final capMid = Offset(0, -h * 0.34);
  c
    ..save()
    ..translate(capMid.dx - w * 0.06, capMid.dy - h * 0.13)
    ..rotate(-0.24)
    ..translate(-capMid.dx, -capMid.dy);
  _shell(c, cap, w, h, lw);
  c
    ..restore()
    ..restore();
}

/// Light rays fanning out from [at].
void _rays(Canvas c, Offset at, double len, int n, Color color, {double from = -math.pi, double to = 0, double alpha = 0.16}) {
  for (var i = 0; i < n; i++) {
    final a = from + (to - from) * (i + 0.5) / n;
    final half = (to - from) / n * 0.28;
    final p = Path()
      ..moveTo(at.dx, at.dy)
      ..lineTo(at.dx + math.cos(a - half) * len, at.dy + math.sin(a - half) * len)
      ..lineTo(at.dx + math.cos(a + half) * len, at.dy + math.sin(a + half) * len)
      ..close();
    c.drawPath(
      p,
      Paint()
        ..shader = ui.Gradient.radial(at, len, [
          color.withValues(alpha: alpha * (i.isEven ? 1 : 0.6)),
          color.withValues(alpha: 0),
        ])
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, len * 0.012),
    );
  }
}
