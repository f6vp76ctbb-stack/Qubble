/// Seasonal designs (owner, 30.09.2026): a design with a sale month can be
/// bought only during that calendar month, every year; one already owned
/// stays owned and usable all year. Pure Dart, no Flutter imports.
///
/// The first is Halloween: a pumpkin theme and an animated ghost skin, for
/// sale in October. The month is the player's local calendar, like the Daily
/// and the deal of the day.
library;

/// October.
const int kHalloweenMonth = 10;

/// The Halloween theme (`kThemeCatalog`) and skin (`kSkinCatalog`).
const String kHalloweenThemeId = 'pumpkin';
const String kHalloweenSkinId = 'ghost';

/// Whether a design with [saleMonth] can be bought at [now]. Null means an
/// ordinary design, for sale all year.
bool forSaleIn(int? saleMonth, DateTime now) =>
    saleMonth == null || now.month == saleMonth;

/// Whether the Halloween event runs at [now]: the shop section and the home
/// banner show, and its two designs can be bought.
bool halloweenActive(DateTime now) => now.month == kHalloweenMonth;

/// The winter event (owner, 02.12.2026: "Weihnachtsupdate … als Event beim
/// Store"): from 1 December to 14 January, both days included, on the
/// player's local calendar — on from the first start of the update (owner,
/// 03.12.2026: "Am 18.12 ist Weihnachten ja fast vorbei … alles so früh wie
/// möglich") and over New Year, when the most games are installed
/// (docs/WACHSTUM.md §1b). The Play Store event card runs four weeks at most
/// and must lie inside this window (store-assets/event-winter/TEXTE.md). The
/// calendar, its gifts and what a player keeps are in
/// lib/game/winter_event.dart.
const int kWinterEventFirstDay = 1; // of December
const int kWinterEventLastDay = 14; // of January

/// The winter theme: the event's look, worn by everyone while the event
/// runs, kept for good by whoever opens every door of the calendar.
const String kWinterThemeId = 'xmas';

/// Whether the winter event runs on [now]'s calendar day.
bool winterEventActive(DateTime now) =>
    (now.month == 12 && now.day >= kWinterEventFirstDay) ||
    (now.month == 1 && now.day <= kWinterEventLastDay);

/// The year in which the winter event running on [now] began (its
/// December), or null outside the event.
int? winterEventYear(DateTime now) {
  if (!winterEventActive(now)) return null;
  return now.month == 12 ? now.year : now.year - 1;
}
