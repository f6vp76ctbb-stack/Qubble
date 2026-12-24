/// Renders the social reels (owner, 16.11.2026: "5 weitere videos für die 3
/// plattformen … die sollen viral gehen und zum spielen animieren"): short
/// vertical clips for TikTok, Instagram Reels and YouTube Shorts, each built
/// around one moment.
///
/// * `turbo`    — the showreel, faster (owner: "mit den krassesten designs …
///   viele explosionen, mehrere hintereinander vom gleichen, alles
///   schneller"): the flashiest looks a player can get, three clears in a row
///   per look, so every scene builds a combo and most of them a fever burst.
/// * `allclear` — the bottom half of the board, a well, and the long piece
///   that empties the whole board.
/// * `clutch`   — a nearly full board and the one drop that clears three
///   lines at once.
/// * `looks`    — one board in ten looks, cut on the beat, then the clear.
/// * `pets`     — the same board and the same drop, nine times: every Qubbie
///   flies the line once (owner, 16.11.2026: "mach alle sinnvollen Aufgaben").
/// * `bursts`   — the same drop with each of the six explosions.
/// * `skins`    — one board in eleven animated block skins, then the clear.
/// * `turbo2`, `clutch2`, `clutch3` — the same formats in other looks and
///   games, so a series can run for a week; `clutch4`, `clutch5` (sunset +
///   Funki, glacier + Frosti) feed the CTA reels of 27./28.11.
/// * `chase`, `catmeme`, `soundon` — one uninterrupted stretch of a real run,
///   played by a combo-keeping player (owner, 28.11.2026: "die perfekten
///   viralen qubble videos"; the format is the one that did best, see
///   store-assets/social/README.md "Auswertung 28.11."). The game before the
///   stretch is played off camera.
/// * `rescue` — a board built up to over 70 % full, then cleared down by the
///   same player.
/// * `allclear2` — the all-clear position again, in wood with Bit.
/// * `botdaily-MMDD` — the Daily Challenge of that day, played to the end by
///   a plain bot (owner, 14.12.2026: "komplett neue ansätze die evt viral
///   gehen"; tool/social_new_formats.py): the challenge for the viewer is to
///   beat it on the same board. The bot's score is the game's own, never
///   sent anywhere (no leaderboard, see [_noNetwork]).
/// * `loop-<pet>` — a new run from the empty board that ends empty again
///   with an All Clear: the composer joins the end to the start, so the clip
///   plays as an endless loop.
/// * `quiz`, `dontdo`, `catvsdog`, `dotpov`, `worst3` — the scenes of the
///   formats of 28.11. evening (tool/social_formats.py): a quiz board with
///   three candidate spots, a run-ending move and the right one from the
///   same board, two players from the same start, the 1×1 that empties the
///   board, and three run-ending moves. They also write `layout.json`: where
///   the board and the tray sit in the frame, and the spots involved.
///
/// The run reels also write `story.json` next to the frames: frame, lines,
/// combo, fill and score after every move, so the captions
/// (tool/social_viral_reels.py) can only say what happened on screen.
///
/// Not a test; run it explicitly:
///
/// ```bash
/// QUBBLE_REEL=turbo flutter test tool/generate_reels.dart
/// python3 tool/encode_video.py reel-turbo   # -> store-assets/video/qubble-reel-turbo.mp4
/// ```
///
/// Everything on screen is the app, as in tool/generate_showreel.dart: the
/// real game screen, pieces moved with real drag gestures through the real
/// Draggable and DragTarget, and the sounds the game asked for on the frame
/// it asked for them. Three reels play seeded games found by search. The
/// all-clear reel resumes a saved run instead — the checkpoint the app writes
/// when a player leaves in the middle of a run — because a seed whose pieces
/// empty a half-full board is too rare to search for. Its position is legal,
/// its pieces are the game's own, and the game scores the clear.
///
/// These clips are for social media, not for the store listing: the
/// all-clear position is set up, and the encoder may put a line of text over
/// the opening (QUBBLE_HOOK in tool/encode_video.py).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/accessory.dart';
import 'package:gridpop/game/block_skin.dart';
import 'package:gridpop/game/board.dart';
import 'package:gridpop/game/burst_style.dart';
import 'package:gridpop/game/clear_effect.dart';
import 'package:gridpop/game/coach_hints.dart';
import 'package:gridpop/game/daily.dart';
import 'package:gridpop/game/daily_rewards.dart';
import 'package:gridpop/game/daily_share.dart';
import 'package:gridpop/game/game_session.dart';
import 'package:gridpop/game/generator.dart';
import 'package:gridpop/game/pet.dart';
import 'package:gridpop/game/piece.dart';
import 'package:gridpop/game/scoring.dart';
import 'package:gridpop/game/seasonal.dart';
import 'package:gridpop/l10n/app_localizations.dart';
import 'package:gridpop/services/audio.dart';
import 'package:gridpop/services/leaderboard.dart';
import 'package:gridpop/services/storage.dart';
import 'package:gridpop/ui/screens/game_screen.dart';
import 'package:gridpop/ui/state/game_controller.dart';
import 'package:gridpop/ui/theme.dart';
import 'package:gridpop/ui/widgets/board_view.dart';
import 'package:gridpop/ui/widgets/piece_view.dart';
import 'package:gridpop/ui/widgets/qubbie_wardrobe.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final String _reel = Platform.environment['QUBBLE_REEL'] ?? 'turbo';
String get _root => 'build/video/reel-$_reel';

/// Portrait phone at 3x: 1080x1920 frames.
const Size _logicalSize = Size(360, 640);
const double _pixelRatio = 3;

const int _fps = 30;
const Duration _frame = Duration(microseconds: 1000000 ~/ _fps);

typedef _Look = ({
  String theme,
  String skin,
  String burst,
  String clearEffect,
  String accessory,
  String pet,
  int stage,
});

enum _Kind {
  /// Three clears in a row with the tray the scene opens on.
  chain,

  /// The saved run whose last two moves empty the board.
  allClear,

  /// A nearly full board; one drop clears three lines.
  clutch,

  /// The board as it stands, no move: one cut of the looks reel.
  still,

  /// The looks reel's last cut: the same board, and the clear.
  stillThenClear,

  /// A beat on the board, then the clear: one cut of a reel that plays the
  /// same drop in every look.
  cut,

  /// One stretch of a run in which the combo climbs without breaking.
  chase,

  /// A board over 70 % full, cleared down by the same player.
  rescue,

  /// "A, B or C?": a still board while the composer shows three placements
  /// of one piece, then the one that clears.
  quiz,

  /// The move that ends the run on the spot (none of the other pieces fits
  /// any more, even turned), and the game-over screen.
  failWrong,

  /// The same board as [failWrong]: the same piece where it clears, and the
  /// rest of the tray after it.
  failRight,

  /// One side of the battle reel: the combo-keeping player.
  battleSmart,

  /// The other side, from the same start: a player who takes whatever
  /// clears now and otherwise the first spot that fits, until the run ends.
  battleGreedy,

  /// A saved run in which the 1×1 closes a row and a column at once and
  /// empties the board.
  dotCross,

  /// No move: the tray piece in slot 0 is turned by a tap, seven times. The
  /// bug-and-fix clip of 11.12.2026 renders it once on `main` (where the
  /// tray fitted width and height separately and a turned piece grew) and
  /// once with `trayCellSize`.
  trayTurn,

  /// The Daily Challenge of the scene's day (its seed is the day as
  /// yyyymmdd), played from the first move to the game over by
  /// [_dailyBotMove], and the app's game-over card.
  daily,

  /// A new game from the empty board to an All Clear, see [_armLoop].
  loop,
}

/// [seed] is where the search for the scene's game starts: scenes that share
/// it stage the very same board.
typedef _Scene = ({_Kind kind, _Look look, int seed});

/// Chains in [looks], each a different game: seeds are walked from
/// [firstSeed] in steps far apart.
List<_Scene> _chainScenes(int firstSeed, List<_Look> looks) => [
  for (var i = 0; i < looks.length; i++)
    (kind: _Kind.chain, look: looks[i], seed: firstSeed + i * 501),
];

/// The same board in every look; the last one plays the clear.
List<_Scene> _sameBoard(int seed, List<_Look> looks, {required _Kind last}) => [
  for (var i = 0; i < looks.length; i++)
    (
      kind: i == looks.length - 1 ? last : _Kind.still,
      look: looks[i],
      seed: seed,
    ),
];

/// The same board and the same drop in every look.
List<_Scene> _sameDrop(int seed, List<_Look> looks) => [
  for (final look in looks) (kind: _Kind.cut, look: look, seed: seed),
];

_Look _look(
  String theme,
  String skin,
  String burst,
  String pet, {
  String clearEffect = 'classic',
  String accessory = 'none',
  int stage = 3,
}) => (
  theme: theme,
  skin: skin,
  burst: burst,
  clearEffect: clearEffect,
  accessory: accessory,
  pet: pet,
  stage: stage,
);

/// The cut lists. Every look is one a player can have all year: nothing
/// seasonal, nothing supporter-only — a clip should not advertise what most
/// players cannot get. The one exception are the winter reels: their look
/// is the one every player has while the winter event runs. The animated skins are the achievement skins (every
/// player can earn them) and the three for sale. A Qubbie with a row effect
/// of its own flies with it; a starter flies with an equipped one.
final Map<String, List<_Scene>> _reels = {
  'turbo': _chainScenes(1, [
    _look('neon', 'plasma', 'stars', 'zapp'),
    _look('volcano', 'ember', 'fire', 'pyra'),
    _look('sunset', 'prism', 'confetti', 'prisma', accessory: 'crown'),
    _look('ocean', 'ripple', 'bubbles', 'frosti'),
    _look('fade', 'stardust', 'stars', 'funki', accessory: 'sparkle'),
    _look('forest', 'circuit', 'pixels', 'optik'),
    _look(
      'candy',
      'fizz',
      'confetti',
      'kiki',
      clearEffect: 'blaze',
      accessory: 'flower',
      stage: 2,
    ),
    _look(
      'glacier',
      'shimmer',
      'bubbles',
      'glim',
      clearEffect: 'lightning',
      accessory: 'snowCap',
    ),
  ]),
  'turbo2': _chainScenes(10001, [
    _look('wood', 'liquid', 'fire', 'funki'),
    _look('glacier', 'pulse', 'bubbles', 'frosti', accessory: 'snowCap'),
    _look('neon', 'circuit', 'pixels', 'optik'),
    _look('candy', 'prism', 'confetti', 'prisma', accessory: 'flower'),
    _look('volcano', 'stardust', 'stars', 'pyra'),
    _look('sunset', 'wave', 'bubbles', 'zapp', accessory: 'crown'),
    _look('classic', 'fizz', 'confetti', 'bit', clearEffect: 'frost'),
    _look(
      'fade',
      'ripple',
      'stars',
      'kiki',
      clearEffect: 'laser',
      accessory: 'sparkle',
    ),
  ]),
  'allclear': [
    (
      kind: _Kind.allClear,
      look: _look('volcano', 'ember', 'fire', 'pyra'),
      seed: 0,
    ),
  ],
  'clutch': [
    (
      kind: _Kind.clutch,
      look: _look(
        'candy',
        'jelly',
        'confetti',
        'bit',
        accessory: 'flower',
        stage: 2,
      ),
      seed: 20001,
    ),
  ],
  'clutch2': [
    (
      kind: _Kind.clutch,
      look: _look('neon', 'glow', 'stars', 'zapp'),
      seed: 30001,
    ),
  ],
  'clutch3': [
    (
      kind: _Kind.clutch,
      look: _look(
        'wood',
        'bevel',
        'pixels',
        'glim',
        clearEffect: 'laser',
        accessory: 'dewdrop',
      ),
      seed: 40001,
    ),
  ],
  // CTA reels from 27.11.2026: the format again, in looks the clutch reels
  // had not used yet.
  'clutch4': [
    (
      kind: _Kind.clutch,
      look: _look('sunset', 'prism', 'fire', 'funki', accessory: 'crown'),
      seed: 50001,
    ),
  ],
  'clutch5': [
    (
      kind: _Kind.clutch,
      look: _look(
        'glacier',
        'marble',
        'bubbles',
        'frosti',
        accessory: 'snowCap',
      ),
      seed: 60001,
    ),
  ],
  // The viral series of 28.11.2026: one look per reel, all of them a player
  // can have.
  'chase': [
    (
      kind: _Kind.chase,
      look: _look('volcano', 'ember', 'fire', 'pyra'),
      seed: 70001,
    ),
  ],
  'rescue': [
    (
      kind: _Kind.rescue,
      look: _look(
        'glacier',
        'shimmer',
        'bubbles',
        'frosti',
        accessory: 'snowCap',
      ),
      seed: 80001,
    ),
  ],
  'allclear2': [
    (
      kind: _Kind.allClear,
      look: _look(
        'wood',
        'bevel',
        'pixels',
        'bit',
        clearEffect: 'laser',
        accessory: 'dewdrop',
      ),
      seed: 0,
    ),
  ],
  'catmeme': [
    (
      kind: _Kind.chase,
      look: _look('classic', 'glossy', 'stars', 'kiki'),
      seed: 90001,
    ),
  ],
  // The formats of 28.11. evening (owner: "Die videos sehen aus wie die die
  // wir schon haben … Schau dir den markt an"): store-assets/social/README.md
  // "Neue Formate 29.11.–03.12." has the sources for each.
  'quiz': [
    (
      kind: _Kind.quiz,
      look: _look('ocean', 'ripple', 'bubbles', 'glim'),
      seed: 110001,
    ),
  ],
  'dontdo': [
    for (final kind in const [_Kind.failWrong, _Kind.failRight])
      (
        kind: kind,
        look: _look('sunset', 'prism', 'confetti', 'funki', accessory: 'crown'),
        seed: 120001,
      ),
  ],
  'catvsdog': [
    (
      kind: _Kind.battleSmart,
      look: _look('candy', 'jelly', 'confetti', 'kiki', accessory: 'flower'),
      seed: 130001,
    ),
    (
      kind: _Kind.battleGreedy,
      look: _look('forest', 'pixel', 'stars', 'bit'),
      seed: 130001,
    ),
  ],
  'dotpov': [
    (
      kind: _Kind.dotCross,
      look: _look('fade', 'stardust', 'stars', 'prisma', accessory: 'sparkle'),
      seed: 0,
    ),
  ],
  'worst3': [
    (
      kind: _Kind.failWrong,
      look: _look('neon', 'glow', 'stars', 'zapp'),
      seed: 140001,
    ),
    (
      kind: _Kind.failWrong,
      look: _look('volcano', 'ember', 'fire', 'pyra'),
      seed: 150001,
    ),
    (
      kind: _Kind.failWrong,
      look: _look(
        'glacier',
        'marble',
        'bubbles',
        'frosti',
        accessory: 'snowCap',
      ),
      seed: 160001,
    ),
  ],
  // Solo-dev clip 1, bug and fix (store-assets/social/README.md
  // "Solo-Dev-Videos"): the same scene on the old and the new tray.
  'trayturn': [
    (
      kind: _Kind.trayTurn,
      look: _look('classic', 'glossy', 'stars', 'kiki'),
      seed: 0,
    ),
  ],
  'soundon': [
    (
      kind: _Kind.chase,
      look: _look('neon', 'plasma', 'stars', 'zapp'),
      seed: 100001,
    ),
  ],
  // The winter teasers (owner, 02.12.2026: "Werbevideos fürs
  // Weihnachtsupdate"): one Qubbie a day in its winter hat, in the winter
  // look with its snow and the default skin; the quizzes for the YouTube
  // series.
  for (final (i, pet) in const [
    'kiki',
    'frosti',
    'pyra',
    'zapp',
    'glim',
    'prisma',
    'bit',
  ].indexed)
    'winter-$pet': [
      (
        kind: _Kind.chase,
        look: _look(kWinterThemeId, kDefaultSkinId, 'stars', pet),
        seed: 170001 + i * 10000,
      ),
    ],
  for (final (i, pet) in const ['funki', 'optik'].indexed)
    'winterquiz-$pet': [
      (
        kind: _Kind.quiz,
        look: _look(kWinterThemeId, kDefaultSkinId, 'stars', pet),
        seed: 250001 + i * 10000,
      ),
    ],
  // 11.–24.12.: the two Qubbies the combo series of 04.–10.12. had not had,
  // then the rescue and a second combo run day by day, and the YouTube quiz
  // series for every Qubbie.
  for (final (i, pet) in const ['funki', 'optik'].indexed)
    'winter-$pet': [
      (
        kind: _Kind.chase,
        look: _look(kWinterThemeId, kDefaultSkinId, 'stars', pet),
        seed: 270001 + i * 10000,
      ),
    ],
  for (final (i, pet) in const [
    'kiki',
    'pyra',
    'glim',
    'bit',
    'funki',
    'optik',
  ].indexed)
    'winterrescue-$pet': [
      (
        kind: _Kind.rescue,
        look: _look(kWinterThemeId, kDefaultSkinId, 'stars', pet),
        seed: 300001 + i * 10000,
      ),
    ],
  for (final (i, pet) in const [
    'frosti',
    'zapp',
    'prisma',
    'kiki',
    'glim',
    'bit',
  ].indexed)
    'wintercombo-$pet': [
      (
        kind: _Kind.chase,
        look: _look(kWinterThemeId, kDefaultSkinId, 'stars', pet),
        seed: 400001 + i * 10000,
      ),
    ],
  for (final (i, pet) in const [
    'kiki',
    'frosti',
    'pyra',
    'zapp',
    'glim',
    'prisma',
    'bit',
  ].indexed)
    'winterquiz-$pet': [
      (
        kind: _Kind.quiz,
        look: _look(kWinterThemeId, kDefaultSkinId, 'stars', pet),
        seed: 500001 + i * 10000,
      ),
    ],
  for (final (i, pet) in const [
    'funki',
    'optik',
    'kiki',
    'frosti',
    'pyra',
    'zapp',
    'glim',
  ].indexed)
    'winterquiz2-$pet': [
      (
        kind: _Kind.quiz,
        look: _look(kWinterThemeId, kDefaultSkinId, 'stars', pet),
        seed: 600001 + i * 10000,
      ),
    ],
  // 25.12.–12.01., every third day: that day's Daily, played by the bot.
  // The winter look over the holidays and on 12.01., year-round looks
  // between.
  for (final (day, look) in [
    (20261225, _look(kWinterThemeId, kDefaultSkinId, 'stars', 'frosti')),
    (20261228, _look(kWinterThemeId, kDefaultSkinId, 'stars', 'kiki')),
    (20261231, _look(kWinterThemeId, kDefaultSkinId, 'stars', 'pyra')),
    (20270103, _look('neon', 'glow', 'stars', 'zapp')),
    (20270106, _look('ocean', 'wave', 'bubbles', 'glim', clearEffect: 'frost')),
    (20270109, _look('volcano', 'ember', 'fire', 'funki')),
    (20270112, _look(kWinterThemeId, kDefaultSkinId, 'stars', 'optik')),
  ])
    'botdaily-${(day % 10000).toString().padLeft(4, '0')}': [
      (kind: _Kind.daily, look: look, seed: day),
    ],
  // The loops (26.12.–13.01., every third day): year-round looks, one per
  // clip. Each seed is one [_armLoop] finds a run in at once.
  for (final (seed, look) in [
    (700001, _look('candy', 'jelly', 'confetti', 'glim')),
    (700123, _look('forest', 'pixel', 'stars', 'optik')),
    (
      700060,
      _look('sunset', 'prism', 'confetti', 'prisma', accessory: 'crown'),
    ),
    (
      700151,
      _look('glacier', 'marble', 'bubbles', 'frosti', accessory: 'snowCap'),
    ),
    (
      700062,
      _look(
        'wood',
        'bevel',
        'pixels',
        'bit',
        clearEffect: 'laser',
        accessory: 'dewdrop',
        stage: 2,
      ),
    ),
    (700175, _look('classic', 'fizz', 'stars', 'kiki', accessory: 'flower')),
    (700223, _look('fade', 'stardust', 'fire', 'pyra')),
  ])
    'loop-${look.pet}': [(kind: _Kind.loop, look: look, seed: seed)],
  'looks': _sameBoard(7001, [
    _look('classic', 'glossy', 'fire', 'funki', accessory: 'sparkle'),
    _look('neon', 'glow', 'stars', 'zapp'),
    _look('candy', 'jelly', 'confetti', 'kiki', accessory: 'flower', stage: 2),
    _look('volcano', 'ember', 'fire', 'pyra'),
    _look('glacier', 'marble', 'bubbles', 'frosti', accessory: 'snowCap'),
    _look(
      'wood',
      'bevel',
      'pixels',
      'bit',
      clearEffect: 'laser',
      accessory: 'dewdrop',
      stage: 2,
    ),
    _look('ocean', 'wave', 'bubbles', 'glim', clearEffect: 'frost'),
    _look('sunset', 'prism', 'stars', 'prisma', accessory: 'crown'),
    _look('forest', 'pixel', 'confetti', 'optik'),
    _look('fade', 'plasma', 'stars', 'funki', accessory: 'sparkle'),
  ], last: _Kind.stillThenClear),
  // One look, nine Qubbies: the starters fly with the row effect a new
  // player has, the others bring their own.
  'pets': _sameDrop(8001, [
    for (final pet in kPetCatalog) _look('classic', 'glossy', 'stars', pet.id),
  ]),
  'bursts': _sameDrop(9001, [
    for (final burst in kBurstCatalog)
      _look('classic', 'glossy', burst.id, 'kiki'),
  ]),
  'skins': _sameBoard(11001, [
    for (final skin in const [
      'liquid',
      'fizz',
      'plasma',
      'pulse',
      'shimmer',
      'wave',
      'ember',
      'prism',
      'stardust',
      'circuit',
      'ripple',
    ])
      _look('classic', skin, 'stars', 'funki'),
  ], last: _Kind.stillThenClear),
};

/// Frames a still cut of the looks reel stays on screen.
const int _stillFrames = 11;

// --- Sound recording -------------------------------------------------------

int _currentFrame = 0;

class _Event {
  _Event(this.frame, this.sfx, this.pitch);
  final int frame;
  final Sfx sfx;
  final double pitch;
  Map<String, Object> toJson() => {
    'frame': frame,
    'sfx': sfx.name,
    'pitch': pitch,
  };
}

/// Stands in for the game's audio: remembers what was played, and when.
class _RecordingAudio implements AudioService {
  final events = <_Event>[];

  @override
  bool enabled = true;

  @override
  void play(Sfx sfx, {double pitch = 1.0}) {
    events.add(_Event(_currentFrame, sfx, pitch));
  }
}

// --- Fonts (same set the screenshot generator loads) -----------------------

Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<void> _loadFonts() async {
  const nunito = 'assets/fonts/Nunito.ttf';
  await _loadFont('Nunito', nunito);
  await _loadFont('Roboto', nunito);
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/.flutter-sdk';
  await _loadFont(
    'MaterialIcons',
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  for (final path in const [
    '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf',
    '/System/Library/Fonts/Apple Color Emoji.ttc',
  ]) {
    if (File(path).existsSync()) {
      await _loadFont('NotoColorEmoji', path);
      break;
    }
  }
}

// --- Staging ---------------------------------------------------------------

/// The demo profile of the store screenshots, in this scene's look, with its
/// Qubbie hatched and grown to the scene's stage. [checkpoint] is a saved run
/// for the controller to resume.
Future<Storage> _seededStorage(
  _Look look, {
  Map<String, Object?>? checkpoint,
}) async {
  SharedPreferences.setMockInitialValues({});
  final storage = await Storage.create();
  await storage.setPlayerName('Puzzlerin');
  await storage.setHighscore(18740);
  await storage.setCoins(2480);
  await storage.setDiamonds(12);
  await storage.setPlayerLevel(14);
  await storage.setXp(120);
  await storage.setStreak(6);
  await storage.setAppOpenCount(37);
  await storage.setOnboardingDone(true);
  for (final hint in CoachHintType.values) {
    await storage.markCoachHintSeen(hint);
  }
  await storage.addUnlockedTheme(look.theme);
  await storage.setActiveTheme(look.theme);
  await storage.addUnlockedSkin(look.skin);
  await storage.setActiveSkin(look.skin);
  await storage.setUnlockedCosmetics('accessory', {look.accessory});
  await storage.setActiveCosmetic('accessory', look.accessory);
  await storage.setUnlockedCosmetics('burst', {look.burst});
  await storage.setActiveCosmetic('burst', look.burst);
  await storage.setUnlockedCosmetics('clearEffect', {look.clearEffect});
  await storage.setActiveCosmetic('clearEffect', look.clearEffect);

  // A starter is the free first egg; any other Qubbie is bought after it.
  final starter = kStarterPetIds.contains(look.pet) ? look.pet : 'kiki';
  var pets = PetState.empty
      .chooseStarter(starter)
      .addLines(PetRules.starterEggLines);
  pets = pets.hatchReady().state;
  if (look.pet != starter) {
    pets = pets.addBoughtEgg(look.pet)!.addLines(PetRules.boughtEggLines);
    pets = pets.hatchReady().state.withActive(look.pet);
  }
  final xp = switch (look.stage) {
    3 => PetRules.stage3Xp + 40,
    2 => PetRules.stage2Xp + 20,
    _ => 0,
  };
  await storage.setPets(pets.addLines(xp));
  if (checkpoint != null) await storage.setActiveRunCheckpoint(checkpoint);
  return storage;
}

/// Row and column fill counts, for scoring candidate moves cheaply.
class _Lines {
  _Lines(Board board)
    : rows = List<int>.filled(Board.size, 0),
      cols = List<int>.filled(Board.size, 0) {
    for (var r = 0; r < Board.size; r++) {
      for (var c = 0; c < Board.size; c++) {
        if (board.filledAt(r, c)) {
          rows[r]++;
          cols[c]++;
        }
      }
    }
  }

  final List<int> rows;
  final List<int> cols;

  /// How close the board gets to lines after the move: rewards building
  /// lines up instead of scattering blocks (tool/generate_video.dart).
  int shape(Piece piece, Cell origin) {
    final r2 = [...rows];
    final c2 = [...cols];
    for (final cell in piece.cells) {
      r2[origin.row + cell.row]++;
      c2[origin.col + cell.col]++;
    }
    var s = 0;
    for (final v in [...r2, ...c2]) {
      s += v * v;
    }
    return s;
  }
}

/// Plays the placement that builds lines up the most without clearing one;
/// false if every legal move would clear.
bool _buildOne(GameController c) {
  final board = c.state.board;
  final lines = _Lines(board);
  ({int slot, Cell cell})? best;
  var bestScore = -1;
  for (var slot = 0; slot < 3; slot++) {
    final piece = c.state.tray[slot];
    if (piece == null) continue;
    for (var row = 0; row <= Board.size - piece.height; row++) {
      for (var col = 0; col <= Board.size - piece.width; col++) {
        final cell = Cell(row, col);
        if (!board.canPlace(piece, cell)) continue;
        if (board.place(piece, cell).clearedLines > 0) continue;
        final score = lines.shape(piece, cell);
        if (score > bestScore) {
          bestScore = score;
          best = (slot: slot, cell: cell);
        }
      }
    }
  }
  if (best == null) return false;
  c.place(best.slot, best.cell);
  return true;
}

double _fill(Board board) => board.filledCount / (Board.size * Board.size);

/// Fills a fresh game of [seed] to [target] without clearing, then until the
/// tray is full again. False if the game got stuck on the way.
bool _stage(GameController c, int seed, double target) {
  c.newGame(seed: seed);
  for (var i = 0; i < 200 && _fill(c.state.board) < target; i++) {
    if (c.state.gameOver || !_buildOne(c)) return false;
  }
  for (var i = 0; i < 12 && c.state.tray.any((p) => p == null); i++) {
    if (c.state.gameOver || !_buildOne(c)) return false;
  }
  return !c.state.gameOver && c.state.tray.every((p) => p != null);
}

typedef _Step = ({int slot, Cell cell, int lines});

/// Every order and position of the tray in which each move clears; the best
/// by [score]. Simulated on [Board], which is what the session plays on.
List<_Step> _bestChain(
  Board board,
  List<Piece?> tray,
  int Function(List<_Step>) score,
) {
  var best = const <_Step>[];
  var bestScore = -1;
  void search(Board b, List<Piece?> t, List<_Step> path) {
    final s = score(path);
    if (s > bestScore) {
      bestScore = s;
      best = List.of(path);
    }
    for (var slot = 0; slot < 3; slot++) {
      final piece = t[slot];
      if (piece == null) continue;
      for (var row = 0; row <= Board.size - piece.height; row++) {
        for (var col = 0; col <= Board.size - piece.width; col++) {
          final cell = Cell(row, col);
          if (!b.canPlace(piece, cell)) continue;
          final result = b.place(piece, cell);
          if (result.clearedLines == 0) continue;
          search(result.board, List.of(t)..[slot] = null, [
            ...path,
            (slot: slot, cell: cell, lines: result.clearedLines),
          ]);
        }
      }
    }
  }

  search(board, tray, const []);
  return best;
}

int _lines(List<_Step> path) => path.fold(0, (s, e) => s + e.lines);

/// Three clears, as many lines as possible, at least one of them a
/// multi-line clear — and five lines in all fill the fever meter.
int _chainScore(List<_Step> path) {
  final lines = _lines(path);
  final multi = path.where((e) => e.lines >= 2).length;
  return path.length * 100 + lines * 10 + multi * 15 + (lines >= 5 ? 60 : 0);
}

/// Stages a busy board whose tray clears three times in a row. Seeds are
/// walked from [firstSeed], so every scene is a different game.
List<_Step>? _armChain(GameController c, int firstSeed) {
  List<_Step>? fallback;
  int? fallbackSeed;
  for (var seed = firstSeed; seed < firstSeed + 500; seed++) {
    if (!_stage(c, seed, 0.56)) continue;
    final chain = _bestChain(c.state.board, c.state.tray, _chainScore);
    if (chain.length < 3) continue;
    if (_lines(chain) >= 5 && chain.any((e) => e.lines >= 2)) return chain;
    if (fallback == null || _chainScore(chain) > _chainScore(fallback)) {
      fallback = chain;
      fallbackSeed = seed;
    }
  }
  if (fallbackSeed == null) return null;
  _stage(c, fallbackSeed, 0.56);
  return fallback;
}

/// Stages a nearly full board with a single drop that clears three lines (or
/// more). Seeds are walked from [firstSeed].
List<_Step>? _armClutch(GameController c, int firstSeed) {
  for (final need in const [3, 2]) {
    for (var seed = firstSeed; seed < firstSeed + 1500; seed++) {
      if (!_stage(c, seed, 0.70)) continue;
      final board = c.state.board;
      for (var slot = 0; slot < 3; slot++) {
        final piece = c.state.tray[slot]!;
        for (var row = 0; row <= Board.size - piece.height; row++) {
          for (var col = 0; col <= Board.size - piece.width; col++) {
            final cell = Cell(row, col);
            if (!board.canPlace(piece, cell)) continue;
            final lines = board.place(piece, cell).clearedLines;
            if (lines >= need) {
              // ignore: avoid_print
              print(
                '  clutch: seed $seed, ${piece.id} clears $lines lines, '
                'board ${(_fill(board) * 100).round()} % full',
              );
              return [(slot: slot, cell: cell, lines: lines)];
            }
          }
        }
      }
    }
  }
  return null;
}

/// Stages the looks reel's board: busy, with a drop that clears two lines.
/// Deterministic, so every cut of the reel stages the very same board.
List<_Step>? _armLooks(GameController c, int firstSeed) {
  for (var seed = firstSeed; seed < firstSeed + 600; seed++) {
    if (!_stage(c, seed, 0.62)) continue;
    final board = c.state.board;
    for (var slot = 0; slot < 3; slot++) {
      final piece = c.state.tray[slot]!;
      for (var row = 0; row <= Board.size - piece.height; row++) {
        for (var col = 0; col <= Board.size - piece.width; col++) {
          final cell = Cell(row, col);
          if (!board.canPlace(piece, cell)) continue;
          final lines = board.place(piece, cell).clearedLines;
          if (lines >= 2) return [(slot: slot, cell: cell, lines: lines)];
        }
      }
    }
  }
  return null;
}

// --- The run reels -----------------------------------------------------------

/// What a board is worth to a player who wants to keep clearing: empty
/// cells, and lines that are nearly complete.
int _boardValue(Board board) {
  final lines = _Lines(board);
  var near = 0;
  for (final v in [...lines.rows, ...lines.cols]) {
    near += v * v;
  }
  return near - board.filledCount * 25;
}

/// The best way to play out [tray] for a player who keeps the combo alive:
/// every clear counts, a move that lets a running combo lapse costs, and the
/// board left behind is worth [_boardValue]. [since] is the non-clearing
/// moves made since the last clear. Null if the tray cannot be played out.
List<_Step>? _planTray(
  Board board,
  List<Piece?> tray,
  int since,
  bool comboOn,
) {
  const window = ScoreKeeper.defaultComboWindowMoves;
  const keep = 6;
  List<_Step>? best;
  var bestScore = -1 << 40;

  void search(
    Board b,
    List<Piece?> t,
    List<_Step> path,
    int since,
    bool on,
    int score,
  ) {
    final open = [
      for (var s = 0; s < 3; s++)
        if (t[s] != null) s,
    ];
    if (open.isEmpty) {
      final total = score + _boardValue(b);
      if (total > bestScore) {
        bestScore = total;
        best = List.of(path);
      }
      return;
    }
    for (final slot in open) {
      final piece = t[slot]!;
      final options = <({Cell cell, PlacementResult result, int quick})>[];
      for (var row = 0; row <= Board.size - piece.height; row++) {
        for (var col = 0; col <= Board.size - piece.width; col++) {
          final cell = Cell(row, col);
          if (!b.canPlace(piece, cell)) continue;
          final result = b.place(piece, cell);
          options.add((
            cell: cell,
            result: result,
            quick: result.clearedLines * 1000 + _boardValue(result.board),
          ));
        }
      }
      options.sort((a, z) => z.quick.compareTo(a.quick));
      for (final o in options.take(keep)) {
        final lines = o.result.clearedLines;
        var s = score;
        var nextSince = since;
        var nextOn = on;
        if (lines > 0) {
          s += 1000 + lines * 150;
          nextSince = 0;
          nextOn = true;
        } else {
          nextSince = since + 1;
          if (on && nextSince > window) s -= 4000;
        }
        search(
          o.result.board,
          List.of(t)..[slot] = null,
          [...path, (slot: slot, cell: o.cell, lines: lines)],
          nextSince,
          nextOn,
          s,
        );
      }
    }
  }

  search(board, tray, const [], since, comboOn, 0);
  return best;
}

typedef _Played = ({_Step step, int combo, double fill});

/// Plays [c]'s game on from where it stands with the [_planTray] player, at
/// most [maxMoves] moves; every move and the combo and fill after it.
List<_Played> _playOut(GameController c, int maxMoves) {
  final out = <_Played>[];
  while (out.length < maxMoves && !c.state.gameOver) {
    final combo = c.state.combo;
    final since = combo > 0
        ? ScoreKeeper.defaultComboWindowMoves - (c.state.comboMovesLeft ?? 0)
        : 0;
    final plan = _planTray(c.state.board, c.state.tray, since, combo > 0);
    if (plan == null || plan.isEmpty) break;
    for (final step in plan) {
      c.place(step.slot, step.cell);
      out.add((step: step, combo: c.state.combo, fill: _fill(c.state.board)));
      if (c.state.gameOver) break;
    }
  }
  return out;
}

/// Moves the camera shows at most in a run reel.
const int _maxShown = 18;

/// Finds a game in which the combo climbs high within [_maxShown] moves
/// without breaking, from no more than x3; stages it up to the start of that
/// stretch (played off camera) and returns the stretch. Seeds are walked
/// from [firstSeed].
List<_Step>? _armChase(GameController c, int firstSeed) {
  ({int seed, int start, int end, int peak, List<_Played> run})? best;
  for (var seed = firstSeed; seed < firstSeed + 40; seed++) {
    c.newGame(seed: seed);
    final run = _playOut(c, 60);
    for (var end = 0; end < run.length; end++) {
      var start = end;
      while (start > 0 &&
          run[start - 1].combo >= 1 &&
          run[start - 1].combo <= run[start].combo &&
          end - (start - 1) < _maxShown) {
        start--;
      }
      // The stretch opens on a low combo, so the climb is on camera.
      while (start < end && run[start].combo > 3) {
        start++;
      }
      if (run[start].combo > 3) continue;
      final peak = run[end].combo;
      if (best == null ||
          peak > best.peak ||
          (peak == best.peak && end - start < best.end - best.start)) {
        best = (seed: seed, start: start, end: end, peak: peak, run: run);
      }
    }
  }
  if (best == null) return null;
  c.newGame(seed: best.seed);
  for (var i = 0; i < best.start; i++) {
    final step = best.run[i].step;
    c.place(step.slot, step.cell);
  }
  // ignore: avoid_print
  print(
    '  chase: seed ${best.seed}, moves ${best.start}..${best.end}, '
    'combo x${c.state.combo} -> x${best.peak}',
  );
  return [for (var i = best.start; i <= best.end; i++) best.run[i].step];
}

/// Finds a board built up past 70 % that the [_planTray] player clears down
/// the furthest within [_maxShown] moves; stages it and returns the moves.
List<_Step>? _armRescue(GameController c, int firstSeed) {
  ({int seed, int end, double from, double to, List<_Played> run})? best;
  for (var seed = firstSeed; seed < firstSeed + 120; seed++) {
    if (!_stage(c, seed, 0.72)) continue;
    final from = _fill(c.state.board);
    final run = _playOut(c, _maxShown);
    if (run.isEmpty || c.state.gameOver) continue;
    var end = 0;
    for (var i = 1; i < run.length; i++) {
      if (run[i].fill < run[end].fill) end = i;
    }
    // A rescue over in fewer moves ends before its question can be read
    // (two of the winter rescues found one in 4 moves: a 3-second clip).
    if (end + 1 < 6) continue;
    final to = run[end].fill;
    if (best == null || from - to > best.from - best.to) {
      best = (seed: seed, end: end, from: from, to: to, run: run);
    }
  }
  if (best == null) return null;
  _stage(c, best.seed, 0.72);
  // ignore: avoid_print
  print(
    '  rescue: seed ${best.seed}, '
    '${(best.from * 100).round()} % -> ${(best.to * 100).round()} % '
    'in ${best.end + 1} moves',
  );
  return [for (var i = 0; i <= best.end; i++) best.run[i].step];
}

// --- The Daily bot -------------------------------------------------------------

/// The Beat-the-Bot player: the placement that leaves the best board by
/// [_boardValue], looking no further than this one piece. It turns a piece
/// (a tap, as a player turns it) only when none fits as it lies, which
/// spends a charge outside the free beginner levels. On the Dailys of
/// 25.12.2026–14.01.2027 it scores 463 to 27,659, median 4,752 (measured
/// 14.12.): a player who plans ahead beats it. Ties go to the first slot,
/// then the top-left cell, then the fewest turns. [turns] is the number of
/// taps before the drag.
({_Step step, int turns})? _dailyBotMove(GameSession session) {
  ({_Step step, int turns})? best;
  var bestValue = -1 << 40;
  void consider(int slot, Piece piece, int turns) {
    final board = session.board;
    for (var row = 0; row <= Board.size - piece.height; row++) {
      for (var col = 0; col <= Board.size - piece.width; col++) {
        final cell = Cell(row, col);
        if (!board.canPlace(piece, cell)) continue;
        final result = board.place(piece, cell);
        final value = _boardValue(result.board);
        if (value > bestValue) {
          bestValue = value;
          best = (
            step: (slot: slot, cell: cell, lines: result.clearedLines),
            turns: turns,
          );
        }
      }
    }
  }

  for (var slot = 0; slot < 3; slot++) {
    final piece = session.tray[slot];
    if (piece != null) consider(slot, piece, 0);
  }
  if (best != null) return best;
  for (var slot = 0; slot < 3; slot++) {
    var piece = session.tray[slot];
    if (piece == null || !session.canRotate(slot)) continue;
    for (var turns = 1; turns <= 3; turns++) {
      piece = piece!.rotatedCw();
      consider(slot, piece, turns);
    }
  }
  return best;
}

/// Taps on the tray before each move of the Daily scene, see [_armDaily].
List<int> _dailyTurns = [];

/// The day of a [_Kind.daily] scene: its seed is the day as yyyymmdd.
DateTime _dayOf(int seed) =>
    DateTime(seed ~/ 10000, seed ~/ 100 % 100, seed % 100);

/// Five seconds per read of the game clock, as in the tests
/// (test/support/play_to_game_over.dart): every move is slower than the
/// speed bonus, so the bot's score does not depend on how fast the machine
/// renders.
class _SteppingClock {
  DateTime _t = DateTime.utc(2026);

  DateTime call() => _t = _t.add(const Duration(seconds: 5));
}

/// Plays [day]'s Daily to the end with [_dailyBotMove] off camera, in a
/// session built as [GameController.startDaily] builds it, then starts the
/// same Daily in [c] and returns the moves.
List<_Step>? _armDaily(GameController c, DateTime day) {
  final session = GameSession.newGame(
    seed: DailyChallenge.seedForDate(day),
    clock: _SteppingClock().call,
  );
  final moves = <_Step>[];
  _dailyTurns = [];
  while (!session.isGameOver) {
    final move = _dailyBotMove(session);
    if (move == null) return null;
    for (var i = 0; i < move.turns; i++) {
      session.rotate(move.step.slot);
    }
    session.place(move.step.slot, move.step.cell);
    moves.add(move.step);
    _dailyTurns.add(move.turns);
  }
  c.startDaily(now: day);
  _sceneFacts = {
    'day': DailyChallenge.dateKey(day),
    'score': session.score,
    'stars': DailyGoal.starsFor(session.score),
    'starScores': DailyGoal.starScores,
    'moves': moves.length,
    'lines': session.linesCleared,
    'maxCombo': session.maxCombo,
    'turns': _dailyTurns.fold<int>(0, (a, b) => a + b),
    'grid': DailyShare.grid(session.board),
  };
  // ignore: avoid_print
  print(
    '  daily ${_sceneFacts['day']}: ${session.score} points in '
    '${moves.length} moves, ${_sceneFacts['stars']} stars',
  );
  return moves;
}

// --- The loop ------------------------------------------------------------------

/// Filled cells of [board] as bits, to drop duplicate boards from a beam.
int _boardBits(Board board) {
  var bits = 0;
  for (var r = 0; r < Board.size; r++) {
    for (var c = 0; c < Board.size; c++) {
      if (board.filledAt(r, c)) bits |= 1 << (r * Board.size + c);
    }
  }
  return bits;
}

/// Runs of one new game (seed [seed], built as the controller builds the
/// first run of a new player: [GameController.firstRunEarlyPhaseMoves] and
/// the welcome assist, which the demo profile gets) that start on the empty
/// board and end empty after [minMoves] to [maxMoves] moves. A beam search
/// over whole trays: the next tray is only known once the game has drawn it,
/// so every candidate is replayed from the start.
List<List<_Step>> _allClearRuns(
  int seed, {
  int minMoves = 8,
  int maxMoves = 18,
  int width = 24,
  int keep = 6,
}) {
  GameSession fresh() => GameSession.newGame(
    seed: seed,
    clock: _SteppingClock().call,
    earlyPhaseMoves: GameController.firstRunEarlyPhaseMoves,
    assist: SpawnAssist.forEndlessRun(0),
  );
  int value(Board b) => _boardValue(b) - b.filledCount * 15;

  final found = <List<_Step>>[];
  var beam = <List<_Step>>[const []];
  for (var depth = 0; depth * 3 < maxMoves; depth++) {
    final next = <({List<_Step> moves, int value, int bits})>[];
    for (final prefix in beam) {
      final session = fresh();
      for (final m in prefix) {
        session.place(m.slot, m.cell);
      }
      if (session.isGameOver) continue;
      void search(Board b, List<Piece?> t, List<_Step> path) {
        final open = [
          for (var i = 0; i < 3; i++)
            if (t[i] != null) i,
        ];
        if (open.isEmpty) {
          next.add((
            moves: [...prefix, ...path],
            value: value(b),
            bits: _boardBits(b),
          ));
          return;
        }
        for (final slot in open) {
          final piece = t[slot]!;
          final options = <({Cell cell, PlacementResult result, int quick})>[];
          for (var row = 0; row <= Board.size - piece.height; row++) {
            for (var col = 0; col <= Board.size - piece.width; col++) {
              final cell = Cell(row, col);
              if (!b.canPlace(piece, cell)) continue;
              final result = b.place(piece, cell);
              options.add((
                cell: cell,
                result: result,
                quick: result.clearedLines * 1000 + value(result.board),
              ));
            }
          }
          options.sort((a, z) => z.quick.compareTo(a.quick));
          for (final o in options.take(keep)) {
            final steps = [
              ...path,
              (slot: slot, cell: o.cell, lines: o.result.clearedLines),
            ];
            if (o.result.board.isEmpty &&
                prefix.length + steps.length >= minMoves) {
              found.add([...prefix, ...steps]);
              continue;
            }
            search(o.result.board, List.of(t)..[slot] = null, steps);
          }
        }
      }

      search(session.board, session.tray, const []);
    }
    next.sort((a, z) => z.value.compareTo(a.value));
    final seen = <int>{};
    beam = [];
    for (final n in next) {
      if (seen.add(n.bits)) beam.add(n.moves);
      if (beam.length >= width) break;
    }
  }
  return found;
}

/// The loop reel's run: from the seeds from [firstSeed] on, the first that
/// has [_allClearRuns], and of its runs the one with the most clears, then
/// closest to 12 moves. Checked move by move in [c], then [c] starts the
/// same game for the camera.
List<_Step>? _armLoop(GameController c, int firstSeed) {
  for (var seed = firstSeed; seed < firstSeed + 80; seed++) {
    final runs = _allClearRuns(seed);
    if (runs.isEmpty) continue;
    int rank(List<_Step> run) =>
        run.where((m) => m.lines > 0).length * 10 - (run.length - 12).abs();
    runs.sort((a, z) => rank(z).compareTo(rank(a)));
    final run = runs.first;
    c.newGame(seed: seed);
    for (final m in run) {
      expect(c.canPlace(m.slot, m.cell), isTrue, reason: 'loop seed $seed');
      c.place(m.slot, m.cell);
    }
    expect(c.state.board.isEmpty, isTrue, reason: 'loop seed $seed');
    c.newGame(seed: seed);
    _sceneFacts = {
      'seed': seed,
      'moves': run.length,
      'clears': run.where((m) => m.lines > 0).length,
      'lines': run.fold<int>(0, (a, m) => a + m.lines),
    };
    // ignore: avoid_print
    print('  loop: seed $seed, $_sceneFacts');
    return run;
  }
  return null;
}

/// The reels never reach the leaderboards: every request the game makes is
/// refused here, so a bot's or a staged run's score cannot land on a real
/// list (Bestenlisten-Fairness). After a Daily the game sends its entry on
/// its own (GameController.autoUploadBestScore); [_requests] counts the
/// refused attempts.
int _requests = 0;
final _noNetwork = MockClient((request) async {
  _requests++;
  return http.Response('', 403);
});

/// Frames after a clear before the next piece is picked up in a run reel.
/// The cat reel waits out the Qubbie's whole 600 ms flight.
int get _afterClear => _reel == 'catmeme' ? 20 : 8;

// --- The formats of 28.11. evening ------------------------------------------

/// What a scene's composer needs beyond the frames — where a quiz's decoys
/// or a fail's right spot lie — written to layout.json. Set by the arm.
Map<String, Object?> _sceneFacts = {};

/// The board cells [piece] covers at [origin], as [row, col] pairs.
List<List<int>> _cellsOf(Piece piece, Cell origin) => [
  for (final c in piece.cells) [origin.row + c.row, origin.col + c.col],
];

/// Whether [piece] fits anywhere on [board], as it is or turned: stricter
/// than the game's own check, which only counts turns a player can pay for.
bool _fitsAnywhere(Board board, Piece piece) {
  var p = piece;
  for (var turn = 0; turn < 4; turn++) {
    for (var row = 0; row <= Board.size - p.height; row++) {
      for (var col = 0; col <= Board.size - p.width; col++) {
        if (board.canPlace(p, Cell(row, col))) return true;
      }
    }
    p = p.rotatedCw();
  }
  return false;
}

/// [cells] and the cells next to them, as "row,col" keys.
Set<String> _withRing(List<List<int>> cells) => {
  for (final c in cells)
    for (final d in const [
      [0, 0],
      [1, 0],
      [-1, 0],
      [0, 1],
      [0, -1],
    ])
      '${c[0] + d[0]},${c[1] + d[1]}',
};

/// The answer a quiz must have, where it matters: the first hit of the
/// search is mostly "A", and a daily series should not be guessable.
const _quizLetter = {
  'winterquiz-kiki': 'C',
  'winterquiz-bit': 'C',
  'winterquiz2-zapp': 'C',
};

/// Stages a busy board with a piece that has exactly one placement clearing
/// two lines or more; two placements of it that clear nothing — snug against
/// the blocks, so they look as if they could work — are the decoys.
List<_Step>? _armQuiz(GameController c, int firstSeed) {
  for (var seed = firstSeed; seed < firstSeed + 800; seed++) {
    if (!_stage(c, seed, 0.6)) continue;
    final board = c.state.board;
    final lines = _Lines(board);
    for (var slot = 0; slot < 3; slot++) {
      final piece = c.state.tray[slot]!;
      if (piece.cells.length < 3) continue;
      final right = <_Step>[];
      final wrong = <({Cell cell, int shape})>[];
      for (var row = 0; row <= Board.size - piece.height; row++) {
        for (var col = 0; col <= Board.size - piece.width; col++) {
          final cell = Cell(row, col);
          if (!board.canPlace(piece, cell)) continue;
          final n = board.place(piece, cell).clearedLines;
          if (n >= 2) right.add((slot: slot, cell: cell, lines: n));
          if (n == 0) wrong.add((cell: cell, shape: lines.shape(piece, cell)));
        }
      }
      if (right.length != 1) continue;
      wrong.sort((a, z) => z.shape.compareTo(a.shape));
      final answer = _cellsOf(piece, right.single.cell);
      final taken = _withRing(answer);
      final decoys = <List<List<int>>>[];
      for (final w in wrong) {
        final cells = _cellsOf(piece, w.cell);
        if (cells.any((e) => taken.contains('${e[0]},${e[1]}'))) continue;
        decoys.add(cells);
        taken.addAll(_withRing(cells));
        if (decoys.length == 2) break;
      }
      if (decoys.length < 2) continue;
      // The composer letters the three spots top to bottom, then left to
      // right (tool/social_formats.py); a series asks for its answers mixed.
      if (_quizLetter[_reel] case final want?) {
        int key(List<List<int>> cells) =>
            cells.map((e) => e[0]).reduce((a, b) => a < b ? a : b) *
                Board.size +
            cells.map((e) => e[1]).reduce((a, b) => a < b ? a : b);
        final above = decoys.where((d) => key(d) < key(answer)).length;
        if ('ABC'[above] != want) continue;
      }
      _sceneFacts = {
        'piece': piece.id,
        'slot': slot,
        'answer': answer,
        'answerLines': right.single.lines,
        'decoys': decoys,
      };
      // ignore: avoid_print
      print(
        '  quiz: seed $seed, ${piece.id} clears ${right.single.lines} '
        'lines at ${right.single.cell.row},${right.single.cell.col}',
      );
      return right;
    }
  }
  return null;
}

typedef _Fail = ({int seed, _Step wrong, List<_Step> right});

/// A busy board on which one placement of a piece ends the run on the spot
/// — neither of the other two pieces fits any more, even turned — while the
/// same piece elsewhere clears two lines or more and the rest of the tray
/// still goes down. A wrong move that clears a line itself is preferred: it
/// looks like the right one.
_Fail? _findFail(GameController c, int firstSeed) {
  _Fail? best;
  var bestScore = -1;
  for (var seed = firstSeed; seed < firstSeed + 400; seed++) {
    if (!_stage(c, seed, 0.64)) continue;
    final board = c.state.board;
    final tray = c.state.tray;
    for (var slot = 0; slot < 3; slot++) {
      final piece = tray[slot]!;
      final rest = [
        for (var s = 0; s < 3; s++)
          if (s != slot) tray[s]!,
      ];
      _Step? wrong;
      _Step? right;
      List<_Step>? follow;
      for (var row = 0; row <= Board.size - piece.height; row++) {
        for (var col = 0; col <= Board.size - piece.width; col++) {
          final cell = Cell(row, col);
          if (!board.canPlace(piece, cell)) continue;
          final result = board.place(piece, cell);
          final n = result.clearedLines;
          if (!rest.any((p) => _fitsAnywhere(result.board, p))) {
            if (wrong == null || n > wrong.lines) {
              wrong = (slot: slot, cell: cell, lines: n);
            }
          } else if (n >= 2 && (right == null || n > right.lines)) {
            final plan = _planTray(
              result.board,
              List<Piece?>.of(tray)..[slot] = null,
              0,
              true,
            );
            if (plan != null && plan.length == 2) {
              right = (slot: slot, cell: cell, lines: n);
              follow = plan;
            }
          }
        }
      }
      if (wrong == null || right == null) continue;
      final score = wrong.lines * 10 + right.lines;
      if (score > bestScore) {
        bestScore = score;
        best = (seed: seed, wrong: wrong, right: [right, ...follow!]);
      }
    }
    if (bestScore >= 12) break;
  }
  return best;
}

/// Stages [_findFail]'s board; the wrong move, or the right one and the
/// rest of the tray.
List<_Step>? _armFail(GameController c, int firstSeed, {required bool wrong}) {
  final fail = _findFail(c, firstSeed);
  if (fail == null) return null;
  _stage(c, fail.seed, 0.64);
  final piece = c.state.tray[fail.wrong.slot]!;
  _sceneFacts = {
    'piece': piece.id,
    'slot': fail.wrong.slot,
    'wrong': _cellsOf(piece, fail.wrong.cell),
    'wrongLines': fail.wrong.lines,
    'right': _cellsOf(piece, fail.right.first.cell),
    'rightLines': fail.right.first.lines,
    'fill': (_fill(c.state.board) * 100).round(),
  };
  // ignore: avoid_print
  print(
    '  fail: seed ${fail.seed}, ${piece.id}: wrong clears '
    '${fail.wrong.lines} and ends the run, right clears '
    '${fail.right.first.lines}',
  );
  return wrong ? [fail.wrong] : fail.right;
}

/// Moves both sides of the battle play off camera first, the same moves.
const int _battleLead = 6;

/// Frames a battle move takes on both sides, so move n lands on the same
/// frame left and right.
const int _battleBeat = 14;

/// The greedy player: whatever clears the most lines now, else the first
/// spot that fits, top left first — no thought for the next piece.
_Step? _greedyMove(Board board, List<Piece?> tray) {
  _Step? best;
  for (var slot = 0; slot < 3; slot++) {
    final piece = tray[slot];
    if (piece == null) continue;
    for (var row = 0; row <= Board.size - piece.height; row++) {
      for (var col = 0; col <= Board.size - piece.width; col++) {
        final cell = Cell(row, col);
        if (!board.canPlace(piece, cell)) continue;
        final n = board.place(piece, cell).clearedLines;
        if (best == null || n > best.lines) {
          best = (slot: slot, cell: cell, lines: n);
        }
      }
    }
  }
  return best;
}

typedef _Battle = ({
  int seed,
  List<_Step> lead,
  List<_Step> smart,
  List<_Step> greedy,
});

/// A game whose start the greedy player loses within 6–14 moves while the
/// combo player is still going three moves later, with more points.
_Battle? _findBattle(GameController c, int firstSeed) {
  for (var seed = firstSeed; seed < firstSeed + 300; seed++) {
    c.newGame(seed: seed);
    final leadRun = _playOut(c, _battleLead);
    if (leadRun.length < _battleLead || c.state.gameOver) continue;
    final lead = [for (final p in leadRun) p.step];
    final greedy = <_Step>[];
    while (!c.state.gameOver && greedy.length < 15) {
      final move = _greedyMove(c.state.board, c.state.tray);
      if (move == null) break;
      c.place(move.slot, move.cell);
      greedy.add(move);
    }
    if (!c.state.gameOver || greedy.length < 6 || greedy.length > 14) continue;
    final greedyScore = c.state.score;
    c.newGame(seed: seed);
    for (final s in lead) {
      c.place(s.slot, s.cell);
    }
    final smartRun = _playOut(c, greedy.length + 3);
    if (smartRun.length < greedy.length + 3) continue;
    final smart = [for (final p in smartRun.take(greedy.length + 3)) p.step];
    // The score the combo player has after its shown moves.
    c.newGame(seed: seed);
    for (final s in [...lead, ...smart]) {
      c.place(s.slot, s.cell);
    }
    if (c.state.gameOver || c.state.score <= greedyScore) continue;
    // ignore: avoid_print
    print(
      '  battle: seed $seed, greedy out after ${greedy.length} moves '
      'with $greedyScore, combo player ${c.state.score} after ${smart.length}',
    );
    return (seed: seed, lead: lead, smart: smart, greedy: greedy);
  }
  return null;
}

/// Stages the battle's start; one side's moves.
List<_Step>? _armBattle(
  GameController c,
  int firstSeed, {
  required bool smart,
}) {
  final battle = _findBattle(c, firstSeed);
  if (battle == null) return null;
  c.newGame(seed: battle.seed);
  for (final s in battle.lead) {
    c.place(s.slot, s.cell);
  }
  _sceneFacts = {
    'side': smart ? 'smart' : 'greedy',
    'greedyMoves': battle.greedy.length,
    'smartMoves': battle.smart.length,
  };
  return smart ? battle.smart : battle.greedy;
}

/// A run in progress, as the app saves it: column two filled but for row
/// six, row six filled but for column two. The 1×1 closes both at once and
/// takes every block on the board with them.
Map<String, Object?> _dotCheckpoint() {
  const board = [
    '..#.....',
    '..#.....',
    '..#.....',
    '..#.....',
    '..#.....',
    '..#.....',
    '##.#####',
    '..#.....',
  ];
  const colors = [
    [0, 0, 1, 0, 0, 0, 0, 0],
    [0, 0, 2, 0, 0, 0, 0, 0],
    [0, 0, 2, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 1, 0, 0, 0, 0, 0],
    [0, 0, 1, 0, 0, 0, 0, 0],
    [2, 2, 0, 0, 1, 1, 2, 0],
    [0, 0, 0, 0, 0, 0, 0, 0],
  ];
  return {
    'version': 1,
    'seed': 515151,
    'earlyPhaseMoves': 0,
    'freeRotation': false,
    'board': board,
    'boardColors': colors,
    'tray': [_pieceJson('square3'), _pieceJson('dot'), _pieceJson('line5_h')],
    'placements': 26,
    'generatedTrays': 9,
    'rotationCharges': 3,
    'rotationPaid': [false, false, false],
    'linesCleared': 11,
    'maxCombo': 2,
    'score': {'total': 1860, 'combo': 0, 'fever': 0.3, 'movesSinceClear': 2},
  };
}

/// A run in progress with a long piece in slot 0 for the tray-turn scene.
/// The board only sets the scene; nothing is placed.
Map<String, Object?> _trayTurnCheckpoint() {
  const board = [
    '........',
    '........',
    '........',
    '......##',
    '##....##',
    '###..###',
    '####.###',
    '###.####',
  ];
  const colors = [
    [0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 1, 1],
    [2, 2, 0, 0, 0, 0, 1, 0],
    [2, 0, 1, 0, 0, 2, 0, 0],
    [0, 0, 1, 1, 0, 2, 2, 1],
    [1, 1, 0, 0, 2, 2, 0, 0],
  ];
  return {
    'version': 1,
    'seed': 616161,
    'earlyPhaseMoves': 0,
    'freeRotation': false,
    'board': board,
    'boardColors': colors,
    'tray': [
      _pieceJson(_trayTurnPiece),
      _pieceJson('dot'),
      _pieceJson('square2'),
    ],
    'placements': 18,
    'generatedTrays': 6,
    'rotationCharges': 3,
    'rotationPaid': [false, false, false],
    'linesCleared': 7,
    'maxCombo': 2,
    'score': {'total': 1240, 'combo': 0, 'fever': 0.2, 'movesSinceClear': 1},
  };
}

final String _trayTurnPiece =
    Platform.environment['QUBBLE_TRAYTURN_PIECE'] ?? 'line3_v';

/// The 1×1 at row six, column two — worked out on the board itself.
List<_Step> _dotMoves(GameController c) {
  final tray = c.state.tray;
  final dot = tray.indexWhere((p) => p?.id == 'dot');
  const cell = Cell(6, 2);
  final result = c.state.board.place(tray[dot]!, cell);
  expect(result.isAllClear, isTrue, reason: 'the dot must empty the board');
  _sceneFacts = {
    'slot': dot,
    'cell': [6, 2],
    'lines': result.clearedLines,
  };
  return [(slot: dot, cell: cell, lines: result.clearedLines)];
}

// --- The all-clear position --------------------------------------------------

Map<String, Object?> _pieceJson(String id) {
  final piece = buildCatalog().firstWhere((p) => p.id == id);
  return {
    'id': piece.id,
    'weight': piece.weight,
    'cells': [
      for (final cell in piece.cells) [cell.row, cell.col],
    ],
  };
}

/// A run in progress, as the app saves it: the bottom half built up around a
/// well in column five, one gap left in the row above it. The dot closes the
/// row (the combo opens), the long piece drops down the well and takes the
/// four rows with it — and with them the last block on the board.
Map<String, Object?> _allClearCheckpoint() {
  const board = [
    '........',
    '........',
    '........',
    '#.######',
    '#####.##',
    '#####.##',
    '#####.##',
    '#####.##',
  ];
  // Tray-slot colours, mixed the way a run mixes them.
  const colors = [
    [0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0],
    [2, 0, 1, 1, 1, 0, 0, 2],
    [2, 2, 1, 0, 0, 0, 1, 2],
    [0, 2, 1, 0, 2, 0, 1, 1],
    [0, 0, 2, 2, 2, 0, 1, 0],
    [1, 1, 1, 2, 2, 0, 0, 0],
  ];
  return {
    'version': 1,
    'seed': 424242,
    'earlyPhaseMoves': 0,
    'freeRotation': false,
    'board': board,
    'boardColors': colors,
    'tray': [_pieceJson('square2'), _pieceJson('dot'), _pieceJson('line4_v')],
    'placements': 31,
    'generatedTrays': 11,
    'rotationCharges': 3,
    'rotationPaid': [false, false, false],
    'linesCleared': 14,
    'maxCombo': 3,
    'score': {'total': 2140, 'combo': 1, 'fever': 0.6, 'movesSinceClear': 1},
  };
}

/// The all-clear position's two moves, worked out on the board itself: the
/// dot that closes row three, then the long piece in the well.
List<_Step> _allClearMoves(GameController c) {
  final tray = c.state.tray;
  final dot = tray.indexWhere((p) => p?.id == 'dot');
  final long = tray.indexWhere((p) => p?.id == 'line4_v');
  var board = c.state.board;
  final first = board.place(tray[dot]!, const Cell(3, 1));
  board = first.board;
  final last = board.place(tray[long]!, const Cell(4, 5));
  expect(last.isAllClear, isTrue, reason: 'the position must end empty');
  return [
    (slot: dot, cell: const Cell(3, 1), lines: first.clearedLines),
    (slot: long, cell: const Cell(4, 5), lines: last.clearedLines),
  ];
}

/// Frames between two turns of the tray-turn scene.
const int _turnHold = 30;

/// A Wednesday in March: no weekend banner, nothing seasonal.
final _renderDay = DateTime(2026, 3, 11);

/// The winter reels play on a Tuesday in the winter event (01.12.–14.01.,
/// lib/game/winter_event.dart): the look every player has then, with its
/// snow, and the winter hat on every Qubbie.
final _winterRenderDay = DateTime(2026, 12, 22);

void main() {
  setUpAll(_loadFonts);

  final scenes =
      _reels[_reel] ??
      (throw ArgumentError('QUBBLE_REEL must be one of ${_reels.keys}'));
  for (var index = 0; index < scenes.length; index++) {
    final scene = scenes[index];
    final look = scene.look;
    final number = (index + 1).toString().padLeft(2, '0');
    testWidgets('$_reel $number: ${scene.kind.name} in ${look.theme}', (
      tester,
    ) async {
      tester.view.physicalSize = _logicalSize * _pixelRatio;
      tester.view.devicePixelRatio = _pixelRatio;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // The looks in the cut list must exist and be ones a player can get:
      // a typo would silently fall back to the default.
      final theme = kThemeCatalog.firstWhere((t) => t.id == look.theme);
      expect(theme.supporterOnly || theme.saleMonth != null, isFalse);
      final skin = kSkinCatalog.firstWhere((s) => s.id == look.skin);
      expect(skin.supporterOnly || skin.saleMonth != null, isFalse);
      expect(kBurstCatalog.map((b) => b.id), contains(look.burst));
      expect(kClearEffectCatalog.map((e) => e.id), contains(look.clearEffect));
      expect(kAccessoryCatalog.map((a) => a.id), contains(look.accessory));
      expect(petById(look.pet), isNotNull);

      final storage = await _seededStorage(
        look,
        checkpoint: switch (scene.kind) {
          _Kind.allClear => _allClearCheckpoint(),
          _Kind.dotCross => _dotCheckpoint(),
          _Kind.trayTurn => _trayTurnCheckpoint(),
          _ => null,
        },
      );
      final audio = _RecordingAudio();
      final winter = look.theme == kWinterThemeId;
      final daily = scene.kind == _Kind.daily;
      // A Daily plays on its own day, so the game shows what a player saw
      // that day.
      final day = daily
          ? _dayOf(scene.seed)
          : (winter ? _winterRenderDay : _renderDay);
      final container = ProviderContainer(
        overrides: [
          storageProvider.overrideWithValue(storage),
          audioProvider.overrideWithValue(audio),
          gameCalendarProvider.overrideWithValue(() => day),
          leaderboardServiceProvider.overrideWithValue(
            LeaderboardService(client: _noNetwork, storage: storage),
          ),
          // The loop: the speed bar stays empty, so it looks the same at
          // the end as at the start.
          if (daily || scene.kind == _Kind.loop)
            gameClockProvider.overrideWithValue(_SteppingClock().call),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(gameControllerProvider.notifier);
      _sceneFacts = {};
      final moves = switch (scene.kind) {
        _Kind.quiz => _armQuiz(controller, scene.seed),
        _Kind.failWrong => _armFail(controller, scene.seed, wrong: true),
        _Kind.failRight => _armFail(controller, scene.seed, wrong: false),
        _Kind.battleSmart => _armBattle(controller, scene.seed, smart: true),
        _Kind.battleGreedy => _armBattle(controller, scene.seed, smart: false),
        _Kind.dotCross => _dotMoves(controller),
        _Kind.trayTurn => <_Step>[],
        _Kind.chain => _armChain(controller, scene.seed),
        _Kind.allClear => _allClearMoves(controller),
        _Kind.clutch => _armClutch(controller, scene.seed),
        _Kind.still ||
        _Kind.stillThenClear ||
        _Kind.cut => _armLooks(controller, scene.seed),
        _Kind.chase => _armChase(controller, scene.seed),
        _Kind.rescue => _armRescue(controller, scene.seed),
        _Kind.daily => _armDaily(controller, day),
        _Kind.loop => _armLoop(controller, scene.seed),
      };
      expect(moves, isNotNull, reason: 'no position for scene $number');
      // ignore: avoid_print
      print('  scene $number: ${moves!.map((m) => m.lines).join('+')} lines');
      audio.events.clear();

      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildGridTheme().copyWith(
                textTheme: buildGridTheme().textTheme.apply(
                  fontFamilyFallback: const ['NotoColorEmoji'],
                ),
              ),
              locale: const Locale('en'),
              localizationsDelegates: L10n.localizationsDelegates,
              supportedLocales: L10n.supportedLocales,
              // As in lib/main.dart: the winter hat while the event runs.
              builder: (context, child) => QubbieWardrobe(
                winterHat: winter,
                child: child ?? const SizedBox.shrink(),
              ),
              home: const GameScreen(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // The tray pieces where the scene opens, in pixels.
      final trayRects = <String, List<double>>{};
      for (var slot = 0; slot < 3; slot++) {
        final piece = find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is Draggable<int> && w.data == slot,
          ),
          matching: find.byType(PieceView),
        );
        if (piece.evaluate().isEmpty) continue;
        final r = tester.getRect(piece.first);
        trayRects['$slot'] = [
          for (final v in [r.left, r.top, r.width, r.height]) v * _pixelRatio,
        ];
      }

      final outDir = '$_root/scene-$number';
      final dir = Directory(outDir);
      if (dir.existsSync()) dir.deleteSync(recursive: true);
      dir.createSync(recursive: true);
      _currentFrame = 0;

      Future<void> snap() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final png = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: _pixelRatio);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          return bytes;
        });
        final name = 'frame_${(_currentFrame + 1).toString().padLeft(5, '0')}';
        File('$outDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
        _currentFrame++;
      }

      Future<void> tick([int frames = 1]) async {
        for (var i = 0; i < frames; i++) {
          await tester.pump(_frame);
          await snap();
        }
      }

      // What the board says after every move, for the captions.
      final story = <Map<String, Object>>[];
      void note(int frame, int lines) => story.add({
        'frame': frame,
        'lines': lines,
        'combo': controller.state.combo,
        'fill': (_fill(controller.state.board) * 100).round(),
        'score': controller.state.score,
        'allClear': controller.state.board.isEmpty,
      });

      /// Drags the piece of [move] onto its cell in [steps] frames and drops
      /// it; a move meant to clear must clear, any other must not.
      Future<void> drop(_Step move, {required int steps}) async {
        final boardBox = find.descendant(
          of: find.byType(BoardView),
          matching: find.byWidgetPredicate((w) => w.key is GlobalKey),
        );
        final board = tester.getRect(boardBox.first);
        final cell = board.width / Board.size;
        final piece = controller.state.tray[move.slot]!;
        final draggable = find.byWidgetPredicate(
          (w) => w is Draggable<int> && w.data == move.slot,
        );
        final start = tester.getCenter(
          find
              .descendant(of: draggable, matching: find.byType(PieceView))
              .first,
        );
        // Where the finger has to be for the piece to land on the target
        // cell: the tray holds the piece kFingerLiftCells above it.
        final end =
            board.topLeft +
            Offset(
              move.cell.col * cell + piece.width * cell / 2,
              move.cell.row * cell +
                  piece.height * cell / 2 +
                  kFingerLiftCells * cell,
            );
        final gesture = await tester.startGesture(start);
        for (var i = 1; i <= steps; i++) {
          await gesture.moveTo(
            Offset.lerp(
              start,
              end,
              Curves.easeInOutCubic.transform(i / steps),
            )!,
          );
          await tick();
        }
        await tick();
        final clearsBefore = controller.state.clearEventId;
        final placedBefore = controller.state.lastPlacementAt;
        await gesture.up();
        expect(
          controller.state.lastPlacementAt,
          isNot(placedBefore),
          reason: 'scene $number: the piece did not land',
        );
        if (move.lines > 0) {
          expect(
            controller.state.clearEventId,
            isNot(clearsBefore),
            reason: 'scene $number: the drop cleared nothing',
          );
        } else {
          expect(controller.state.clearEventId, clearsBefore);
        }
        note(_currentFrame, move.lines);
      }

      switch (scene.kind) {
        case _Kind.chain:
          // Three clears back to back: the next piece is picked up while the
          // last burst is still in the air. The Qubbie's flight takes 600 ms;
          // the cut comes once the last one has landed.
          await snap();
          for (var i = 0; i < moves.length; i++) {
            await drop(moves[i], steps: 5);
            await tick(i == moves.length - 1 ? 21 : 8);
          }
        case _Kind.allClear:
          // A beat to take the board in, the dot, then the long piece down
          // the well, slow enough to follow; the banner gets its time.
          await snap();
          await tick(14);
          await drop(moves[0], steps: 7);
          await tick(9);
          await drop(moves[1], steps: 12);
          await tick(48);
        case _Kind.clutch:
          // Long enough on the full board to look for the spot yourself.
          await snap();
          await tick(44);
          await drop(moves.single, steps: 14);
          await tick(36);
        case _Kind.still:
          await snap();
          await tick(_stillFrames - 1);
        case _Kind.stillThenClear:
          await snap();
          await tick(_stillFrames);
          await drop(moves.single, steps: 8);
          await tick(34);
        case _Kind.cut:
          // Short: the drop, the burst, the Qubbie's 600 ms flight, cut.
          await snap();
          await tick(3);
          await drop(moves.single, steps: 6);
          await tick(24);
        case _Kind.chase || _Kind.rescue:
          // Moving from the first frame: no beat to take the board in, the
          // first piece is on its way at once (owner's data, 28.11.: the
          // reels that opened on a still board were swiped away at ~2 s).
          note(0, 0);
          await snap();
          await tick(2);
          for (var i = 0; i < moves.length; i++) {
            await drop(moves[i], steps: 5);
            final last = i == moves.length - 1;
            await tick(last ? 40 : (moves[i].lines > 0 ? _afterClear : 4));
          }
        case _Kind.quiz:
          // Four seconds on the board for the question, the three options
          // and the countdown the composer lays over it; then the answer.
          note(0, 0);
          await snap();
          await tick(119);
          await drop(moves.single, steps: 9);
          await tick(42);
        case _Kind.failWrong:
          note(0, 0);
          await snap();
          await tick(15);
          await drop(moves.single, steps: 9);
          expect(
            controller.state.gameOver,
            isTrue,
            reason: 'scene $number: the wrong move must end the run',
          );
          await tick(66);
        case _Kind.failRight:
          // In step with failWrong: the piece lands on the same frame, and
          // the scene is as long.
          note(0, 0);
          await snap();
          await tick(15);
          await drop(moves[0], steps: 9);
          await tick(12);
          await drop(moves[1], steps: 6);
          await tick(8);
          await drop(moves[2], steps: 6);
          await tick(32);
        case _Kind.battleSmart || _Kind.battleGreedy:
          // One move every _battleBeat frames on both sides; the side that
          // is out holds its game-over screen while the other plays on.
          note(0, 0);
          await snap();
          await tick(2);
          for (final move in moves) {
            await drop(move, steps: 5);
            await tick(_battleBeat - 6);
          }
          final greedyMoves = _sceneFacts['greedyMoves']! as int;
          final smartMoves = _sceneFacts['smartMoves']! as int;
          await tick(
            30 +
                (scene.kind == _Kind.battleGreedy
                    ? (smartMoves - greedyMoves) * _battleBeat
                    : 0),
          );
        case _Kind.dotCross:
          note(0, 0);
          await snap();
          await tick(36);
          await drop(moves.single, steps: 16);
          await tick(60);
        case _Kind.trayTurn:
          // The piece in slot 0 as drawn, before and after every turn: the
          // composer states its size from these, not from a guess.
          final sizes = <Map<String, Object>>[];
          void measure() {
            final view = find.descendant(
              of: find.byWidgetPredicate(
                (w) => w is Draggable<int> && w.data == 0,
              ),
              matching: find.byType(PieceView),
            );
            final r = tester.getRect(view.first);
            final piece = controller.state.tray[0]!;
            sizes.add({
              'frame': _currentFrame,
              'piece': piece.id,
              'rect': [
                for (final v in [r.left, r.top, r.width, r.height])
                  v * _pixelRatio,
              ],
              'cellPx': r.width / piece.width * _pixelRatio,
            });
          }

          note(0, 0);
          await snap();
          await tick(_turnHold - 1);
          measure();
          for (var turn = 0; turn < 7; turn++) {
            await tester.tap(
              find
                  .descendant(
                    of: find.byWidgetPredicate(
                      (w) => w is Draggable<int> && w.data == 0,
                    ),
                    matching: find.byType(PieceView),
                  )
                  .first,
            );
            await tick(_turnHold);
            measure();
          }
          _sceneFacts = {'sizes': sizes};

        case _Kind.daily:
          // The whole run at the pace of the run reels (the composer speeds
          // it up), then the game over and the app's card with the day's
          // stars.
          note(0, 0);
          await snap();
          await tick(2);
          for (final (i, move) in moves.indexed) {
            // Stuck: the piece turns with a tap, as a player turns it.
            for (var t = 0; t < _dailyTurns[i]; t++) {
              await tester.tap(
                find
                    .descendant(
                      of: find.byWidgetPredicate(
                        (w) => w is Draggable<int> && w.data == move.slot,
                      ),
                      matching: find.byType(PieceView),
                    )
                    .first,
              );
              await tick(6);
            }
            await drop(move, steps: 4);
            await tick(move.lines > 0 ? 6 : 3);
          }
          await tick(150);
          // The game's own score, as the bot's game off camera had it.
          expect(controller.state.score, _sceneFacts['score']);
        case _Kind.loop:
          // Unhurried: a beat on the empty board, every piece at an easy
          // pace, the clears given their time, and after the All Clear long
          // enough for the banner and the bursts to be gone — the composer
          // joins that empty board to the first one.
          note(0, 0);
          await snap();
          await tick(14);
          for (final move in moves) {
            await drop(move, steps: 7);
            await tick(move.lines > 0 ? 14 : 6);
          }
          expect(controller.state.board.isEmpty, isTrue);
          // The banner and the bursts are gone after ~43 frames.
          await tick(66);
      }
      expect(
        controller.state.gameOver,
        scene.kind == _Kind.failWrong ||
            scene.kind == _Kind.battleGreedy ||
            scene.kind == _Kind.daily,
      );
      if (_requests > 0) {
        // ignore: avoid_print
        print('  $_requests leaderboard request(s) refused');
      }

      // Where the board and the tray pieces sit in the frame (pixels), for
      // overlays drawn by the composer.
      final boardRect = tester.getRect(
        find
            .descendant(
              of: find.byType(BoardView),
              matching: find.byWidgetPredicate((w) => w.key is GlobalKey),
            )
            .first,
      );
      List<double> px(Rect r) => [
        r.left * _pixelRatio,
        r.top * _pixelRatio,
        r.width * _pixelRatio,
        r.height * _pixelRatio,
      ];
      File('$outDir/layout.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'board': px(boardRect),
          'boardSize': Board.size,
          'facts': _sceneFacts,
          'trayRects': trayRects,
        }),
      );

      File(
        '$outDir/story.json',
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(story));
      File('$outDir/events.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'fps': _fps,
          'frames': _currentFrame,
          'events': [for (final e in audio.events) e.toJson()],
        }),
      );
      // ignore: avoid_print
      print(
        '  ✓ $_reel $number: $_currentFrame frames, '
        '${audio.events.length} sounds -> $outDir',
      );
    });
  }
}
