/// Visual constants for GridPop's calm "Zen" look. Kept in one place so the
/// theme system in Phase 2 can swap palettes.
library;

import 'package:flutter/material.dart';

import '../game/block_skin.dart';
import '../game/design_offer.dart';
import '../game/seasonal.dart';

class GridColors {
  const GridColors._();

  static const background = Color(0xFF0F1030);
  static const boardBackground = Color(0xFF191B40);

  /// Empty board cell. Read against [boardBackground], which shows through the
  /// 1.5 px inset between cells — that gap IS the visible grid, so this pair
  /// decides whether a player can see the cell boundaries at all. It used to
  /// sit at 1.14:1 (effectively invisible); every theme is now at ~1.77:1.
  static const emptyCell = Color(0xFF424467);
  static const gridLine = Color(0xFF2E3068);

  /// Uniform colour for cells that are locked onto the board.
  static const placed = Color(0xFF4FE0C6);

  /// Per-slot accent colours for tray pieces (purely cosmetic).
  static const traySlots = <Color>[
    Color(0xFF7C6BFF), // indigo
    Color(0xFF4FE0C6), // teal
    Color(0xFFFF6FB0), // pink
  ];

  static const validPreview = Color(0x664FE0C6);
  static const invalidPreview = Color(0x66FF5D5D);

  /// Gold accent — matched to the coin so highlights read as one system.
  static const fever = Color(0xFFFFC24B);
  static const textPrimary = Color(0xFFF4F4FF);
  static const textMuted = Color(0xFF9B9BC7);
}

/// The app's type family. Anything that builds a [TextStyle] from scratch
/// (e.g. `FilledButton.styleFrom(textStyle:)`, which replaces the theme's style
/// rather than merging into it) has to name it explicitly — [appTextStyle]
/// does.
const String kAppFontFamily = 'Nunito';

/// A from-scratch [TextStyle] in the app's family that still carries the
/// theme's fallback fonts.
///
/// The app sets none — phones fall back to their own fonts for scripts Nunito
/// lacks. The screenshot generator does set one (Noto Sans CJK for Japanese
/// and Korean, since the test engine has no system fonts), and a style built
/// from scratch would otherwise draw those labels as empty boxes.
TextStyle appTextStyle(
  BuildContext context, {
  required double fontSize,
  required FontWeight fontWeight,
}) {
  final fallback = Theme.of(context).textTheme.bodyMedium?.fontFamilyFallback;
  return TextStyle(
    fontFamily: kAppFontFamily,
    fontFamilyFallback: fallback,
    fontSize: fontSize,
    fontWeight: fontWeight,
  );
}

/// Letter spacing for a small label, in the locale the app is showing.
///
/// Tracking suits the Latin, Cyrillic and CJK labels it was set for. Arabic
/// and Urdu letters join, and the Indic scripts and Thai put marks on their
/// consonants; spacing those out tears the words apart, so they get none.
double labelTracking(BuildContext context, double spacing) {
  final language = Localizations.maybeLocaleOf(context)?.languageCode;
  return _untrackedScripts.contains(language) ? 0 : spacing;
}

const Set<String> _untrackedScripts = {
  'ar',
  'bn',
  'gu',
  'hi',
  'kn',
  'ml',
  'mr',
  'ne',
  'pa',
  'ta',
  'te',
  'th',
  'ur',
};

ThemeData buildGridTheme() {
  return ThemeData(
    useMaterial3: true,
    // Nunito everywhere — rounded and friendly, the app's premium voice.
    fontFamily: kAppFontFamily,
    scaffoldBackgroundColor: GridColors.background,
    colorScheme: const ColorScheme.dark(
      primary: GridColors.placed,
      surface: GridColors.boardBackground,
    ),
    textTheme: const TextTheme().apply(
      bodyColor: GridColors.textPrimary,
      displayColor: GridColors.textPrimary,
      fontFamily: kAppFontFamily,
    ),
    // The default Material "zoom" page transition composites shadows/clips
    // every frame and janks badly on Flutter web. A plain cross-fade is cheap
    // and smooth on every platform.
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const _FadePageTransitionsBuilder(),
      },
    ),
  );
}

/// A lightweight fade page transition used on all platforms (see
/// [buildGridTheme]).
class _FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    );
  }
}

/// A swappable board palette. Chrome text stays on [GridColors] (all themes
/// use dark backgrounds, so light text is always readable).
class GameTheme {
  const GameTheme({
    required this.background,
    required this.boardBackground,
    required this.emptyCell,
    required this.placed,
    required this.traySlots,
    required this.validPreview,
    required this.invalidPreview,
    required this.fever,
  });

  final Color background;
  final Color boardBackground;
  final Color emptyCell;
  final Color placed;
  final List<Color> traySlots;
  final Color validPreview;
  final Color invalidPreview;
  final Color fever;
}

/// A theme plus its store metadata.
class ThemeEntry {
  const ThemeEntry({
    required this.id,
    required this.cost,
    required this.theme,
    this.currency = SkinCurrency.gold,
    this.supporterOnly = false,
    this.saleMonth,
    this.eventReward = false,
  });

  /// Stable catalog id; the displayed name comes from `themeName` in
  /// lib/ui/l10n_maps.dart.
  final String id;

  /// Price to unlock, in [currency] (0 = free / always owned; ignored if
  /// [supporterOnly]).
  final int cost;
  final GameTheme theme;

  /// Whether [cost] is in gold or diamonds (the same split as the skins).
  final SkinCurrency currency;

  /// Exclusive to the supporter pack — never purchasable with coins.
  final bool supporterOnly;

  /// The only month of the year this theme is for sale in (a seasonal
  /// design, lib/game/seasonal.dart); null for all year.
  final int? saleMonth;

  /// Earned in an event, never sold (the winter theme: everyone wears it
  /// while the event runs, whoever opens every calendar door keeps it).
  final bool eventReward;

  /// Whether it can be bought at [now].
  bool isForSaleAt(DateTime now) =>
      !supporterOnly && !eventReward && forSaleIn(saleMonth, now);
}

const String kDefaultThemeId = 'classic';

/// All available themes (classic is free; others cost coins per Anhang A.3).
const List<ThemeEntry> kThemeCatalog = [
  ThemeEntry(
    id: kDefaultThemeId,
    cost: 0,
    theme: GameTheme(
      background: Color(0xFF0F1030),
      boardBackground: Color(0xFF191B40),
      emptyCell: Color(0xFF424467),
      placed: Color(0xFF4FE0C6),
      traySlots: [Color(0xFF7C6BFF), Color(0xFF4FE0C6), Color(0xFFFF6FB0)],
      validPreview: Color(0x664FE0C6),
      invalidPreview: Color(0x66FF5D5D),
      fever: Color(0xFFFFC24B),
    ),
  ),
  ThemeEntry(
    id: 'fade',
    cost: 350,
    theme: GameTheme(
      background: Color(0xFF171A2D),
      boardBackground: Color(0xFF242842),
      emptyCell: Color(0xFF494E66),
      placed: Color(0xFF9EA8FF),
      traySlots: [Color(0xFF9EA8FF), Color(0xFFC4A7FF), Color(0xFF8AD9D0)],
      validPreview: Color(0x669EA8FF),
      invalidPreview: Color(0x66FF7A9B),
      fever: Color(0xFFFFCE72),
    ),
  ),
  // 150 💎 since 02.10.2026 (owner): 250 was a gold price carried over to
  // diamonds; 150 puts it with the animated skins. The direct purchase
  // (`qubble_neon_theme`, 2,49 EUR) is unchanged.
  ThemeEntry(
    id: 'neon',
    cost: 150,
    currency: SkinCurrency.diamond,
    theme: GameTheme(
      background: Color(0xFF07070C),
      boardBackground: Color(0xFF12121C),
      emptyCell: Color(0xFF3F3F4A),
      placed: Color(0xFF39FF14),
      traySlots: [Color(0xFF00E5FF), Color(0xFF39FF14), Color(0xFFFF2D95)],
      validPreview: Color(0x6639FF14),
      invalidPreview: Color(0x66FF2D95),
      fever: Color(0xFFFFE600),
    ),
  ),
  ThemeEntry(
    id: 'ocean',
    cost: 500,
    theme: GameTheme(
      background: Color(0xFF06263A),
      boardBackground: Color(0xFF0B3450),
      emptyCell: Color(0xFF2C5B76),
      placed: Color(0xFF35D0BA),
      traySlots: [Color(0xFF35D0BA), Color(0xFF4AA8FF), Color(0xFF8CE0FF)],
      validPreview: Color(0x6635D0BA),
      invalidPreview: Color(0x66FF6B6B),
      fever: Color(0xFFFFC24B),
    ),
  ),
  ThemeEntry(
    id: 'wood',
    cost: 700,
    theme: GameTheme(
      background: Color(0xFF241811),
      boardBackground: Color(0xFF33251A),
      emptyCell: Color(0xFF5B4B3C),
      placed: Color(0xFFD9A05B),
      traySlots: [Color(0xFFD9A05B), Color(0xFFB5763C), Color(0xFFE8C79A)],
      validPreview: Color(0x66D9A05B),
      invalidPreview: Color(0x66C1502F),
      fever: Color(0xFFFFD27F),
    ),
  ),
  ThemeEntry(
    id: 'sunset',
    cost: 800,
    theme: GameTheme(
      background: Color(0xFF1E1030),
      boardBackground: Color(0xFF2A1743),
      emptyCell: Color(0xFF543E6E),
      placed: Color(0xFFFF7E5F),
      traySlots: [Color(0xFFFF7E5F), Color(0xFFFEB47B), Color(0xFFFF5E9C)],
      validPreview: Color(0x66FF7E5F),
      invalidPreview: Color(0x66FF5D5D),
      fever: Color(0xFFFFD166),
    ),
  ),
  ThemeEntry(
    id: 'forest',
    cost: 800,
    theme: GameTheme(
      background: Color(0xFF0C1F14),
      boardBackground: Color(0xFF12301F),
      emptyCell: Color(0xFF365743),
      placed: Color(0xFF7BE382),
      traySlots: [Color(0xFF7BE382), Color(0xFF4FB477), Color(0xFFB8F2A0)],
      validPreview: Color(0x667BE382),
      invalidPreview: Color(0x66FF6B6B),
      fever: Color(0xFFFFD166),
    ),
  ),
  // --- Diamond themes in the daily rotation (owner, 28.09.2026) ---
  // Always for sale; one design a day is the deal of the day at a discount
  // (lib/game/design_offer.dart). The price here is the regular one.
  ThemeEntry(
    id: 'candy',
    cost: kRotatingDesignPrice,
    currency: SkinCurrency.diamond,
    theme: GameTheme(
      background: Color(0xFF26102F),
      boardBackground: Color(0xFF34183F),
      emptyCell: Color(0xFF5E3F70),
      placed: Color(0xFFFF9ECF),
      traySlots: [Color(0xFFFF9ECF), Color(0xFF9FF0D8), Color(0xFFC9A7FF)],
      validPreview: Color(0x66FF9ECF),
      invalidPreview: Color(0x66FF5D5D),
      fever: Color(0xFFFFE08A),
    ),
  ),
  ThemeEntry(
    id: 'volcano',
    cost: kRotatingDesignPrice,
    currency: SkinCurrency.diamond,
    theme: GameTheme(
      background: Color(0xFF150908),
      boardBackground: Color(0xFF231110),
      emptyCell: Color(0xFF58362F),
      placed: Color(0xFFFF7A3D),
      traySlots: [Color(0xFFFF7A3D), Color(0xFFFFB737), Color(0xFFFF4F64)],
      validPreview: Color(0x66FF7A3D),
      invalidPreview: Color(0x668FA7FF),
      fever: Color(0xFFFFE066),
    ),
  ),
  ThemeEntry(
    id: 'glacier',
    cost: kRotatingDesignPrice,
    currency: SkinCurrency.diamond,
    theme: GameTheme(
      background: Color(0xFF0A1A26),
      boardBackground: Color(0xFF12283A),
      emptyCell: Color(0xFF35546C),
      placed: Color(0xFFBFEFFF),
      traySlots: [Color(0xFFBFEFFF), Color(0xFF6EC8FF), Color(0xFFA9B8FF)],
      validPreview: Color(0x66BFEFFF),
      invalidPreview: Color(0x66FF7A8A),
      fever: Color(0xFFFFD166),
    ),
  ),
  // Halloween (owner, 30.09.2026): pumpkin orange, witch purple and slime
  // green on a night-black board. For sale in October only.
  ThemeEntry(
    id: kHalloweenThemeId,
    cost: kRotatingDesignPrice,
    currency: SkinCurrency.diamond,
    saleMonth: kHalloweenMonth,
    theme: GameTheme(
      background: Color(0xFF110A18),
      boardBackground: Color(0xFF1D1226),
      emptyCell: Color(0xFF4A3656),
      placed: Color(0xFFFF8A1F),
      traySlots: [Color(0xFFFF8A1F), Color(0xFFA066FF), Color(0xFF8FE35C)],
      validPreview: Color(0x66FF8A1F),
      invalidPreview: Color(0x66FF4D6D),
      fever: Color(0xFFFFD23F),
    ),
  ),
  // Winter event (owner, 02.12.2026): snow white, holly red, fir green and
  // candle gold on a winter night. Never sold: everyone has it while the
  // event runs, the full calendar keeps it for good.
  ThemeEntry(
    id: kWinterThemeId,
    cost: 0,
    eventReward: true,
    theme: GameTheme(
      background: Color(0xFF0B1A33),
      boardBackground: Color(0xFF13284A),
      emptyCell: Color(0xFF2F4A72),
      placed: Color(0xFFF2F6FF),
      traySlots: [Color(0xFFE63946), Color(0xFF2DBE7E), Color(0xFFFFC94D)],
      validPreview: Color(0x66F2F6FF),
      invalidPreview: Color(0x66FF7A8A),
      fever: Color(0xFFFFC94D),
    ),
  ),
  // Supporter-pack exclusive (polar-lights palette) — never sold for coins.
  ThemeEntry(
    id: 'aurora',
    cost: 0,
    supporterOnly: true,
    theme: GameTheme(
      background: Color(0xFF0B1026),
      boardBackground: Color(0xFF131A3C),
      emptyCell: Color(0xFF3C4368),
      placed: Color(0xFF6BF0C8),
      traySlots: [Color(0xFF6BF0C8), Color(0xFF7C9BFF), Color(0xFFC77CFF)],
      validPreview: Color(0x666BF0C8),
      invalidPreview: Color(0x66FF6B8A),
      fever: Color(0xFFFFD166),
    ),
  ),
];

GameTheme themeById(String id) {
  return kThemeCatalog
      .firstWhere((e) => e.id == id, orElse: () => kThemeCatalog.first)
      .theme;
}
