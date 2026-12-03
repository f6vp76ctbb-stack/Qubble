/// The winter event's gift calendar (owner, 02.12.2026: "Weihnachtsupdate …
/// als Event beim Store"; contents as proposed in ANLEITUNG.md 15.4 b).
/// Pure Dart, no Flutter imports.
///
/// From 1 December to 14 January (lib/game/seasonal.dart) everyone plays in
/// the winter look and every Qubbie wears a winter hat. The calendar has
/// twelve doors: the first finished run of a day opens the next one — days
/// without a run are not lost, so a player who joins late can still open all
/// twelve before the event ends. The twelfth door keeps the look and the hat
/// for good. Everything is free; no door asks for a video.
library;

import 'dart:convert';

import 'daily.dart';
import 'seasonal.dart';

/// Doors in the calendar.
const int kWinterDoors = 12;

/// What one door holds.
class WinterGift {
  const WinterGift({this.coins = 0, this.diamonds = 0, this.keepsLook = false});

  final int coins;
  final int diamonds;

  /// The last door: the winter look and the winter hat stay the player's
  /// after the event.
  final bool keepsLook;

  @override
  bool operator ==(Object other) =>
      other is WinterGift &&
      other.coins == coins &&
      other.diamonds == diamonds &&
      other.keepsLook == keepsLook;

  @override
  int get hashCode => Object.hash(coins, diamonds, keepsLook);
}

/// The twelve doors in order. Together 1.900 coins and 80 diamonds — the
/// price of one diamond design (BALANCE.md Nachtrag 5 has the free shop
/// bonus at up to 1.500 gold and 18 diamonds a day for comparison) — and
/// the look and the hat for good behind the last door.
const List<WinterGift> kWinterGifts = [
  WinterGift(coins: 100),
  WinterGift(coins: 150),
  WinterGift(diamonds: 5),
  WinterGift(coins: 200),
  WinterGift(coins: 250),
  WinterGift(diamonds: 10),
  WinterGift(coins: 300),
  WinterGift(diamonds: 15),
  WinterGift(coins: 400),
  WinterGift(diamonds: 20),
  WinterGift(coins: 500),
  WinterGift(diamonds: 30, keepsLook: true),
];

/// Whether the winter look and the hat are worn at [now]: by everyone while
/// the event runs, afterwards by whoever opened the last door.
bool winterLookAvailable(DateTime now, {required bool kept}) =>
    winterEventActive(now) || kept;

/// A change to the board look when the app starts.
typedef WinterLookChange = ({
  String activeId,
  String? previousId,
  int lookYear,
});

/// What the app does with the board look when it starts at [now]. The event
/// text promises "until 14 January everyone plays in the new look":
///
/// * on the first start in an event the winter look goes on, and the look
///   worn before is remembered as the new `previousId`;
/// * after the event, a player still in the winter look who did not open
///   the last door ([kept]) gets the remembered look back, or [fallbackId].
///
/// [lookYear] is the event the look was last put on for (0 for none). Null
/// leaves everything as it is: in between, the player picks freely.
WinterLookChange? winterLookOnStart({
  required DateTime now,
  required String activeId,
  required String? previousId,
  required int lookYear,
  required bool kept,
  required String fallbackId,
}) {
  final year = winterEventYear(now);
  if (year != null) {
    if (lookYear == year) return null;
    return (
      activeId: kWinterThemeId,
      previousId: activeId == kWinterThemeId ? previousId : activeId,
      lookYear: year,
    );
  }
  if (activeId != kWinterThemeId || kept) return null;
  return (
    activeId: previousId ?? fallbackId,
    previousId: null,
    lookYear: lookYear,
  );
}

/// A door the run opened.
typedef WinterDoorOpened = ({
  WinterCalendar calendar,
  WinterGift gift,
  int door,
});

/// The calendar's state, as Storage keeps it.
class WinterCalendar {
  const WinterCalendar({
    required this.year,
    required this.opened,
    this.lastDay,
  });

  /// No door opened yet.
  static const WinterCalendar empty = WinterCalendar(year: 0, opened: 0);

  /// The event these doors belong to (the year of its December).
  final int year;

  /// Doors opened, 0 to [kWinterDoors].
  final int opened;

  /// The local day ([DailyChallenge.dateKey]) the last door opened on.
  final String? lastDay;

  bool get complete => opened >= kWinterDoors;

  /// Doors opened in the event running at [now]; 0 outside it or for a
  /// calendar from an earlier year.
  int openedAt(DateTime now) => winterEventYear(now) == year ? opened : 0;

  /// The calendar as it applies at [now]: an earlier year's starts over.
  WinterCalendar _current(DateTime now) {
    final eventYear = winterEventYear(now);
    if (eventYear == null || eventYear == year) return this;
    return WinterCalendar(year: eventYear, opened: 0);
  }

  /// Whether a finished run at [now] would open a door.
  bool doorWaiting(DateTime now) {
    if (!winterEventActive(now)) return false;
    final c = _current(now);
    return !c.complete && c.lastDay != DailyChallenge.dateKey(now);
  }

  /// Opens the next door for a run finished at [now]; null when none
  /// opens (not the event, a door already opened today, all twelve open).
  WinterDoorOpened? open(DateTime now) {
    if (!doorWaiting(now)) return null;
    final c = _current(now);
    final door = c.opened + 1;
    return (
      calendar: WinterCalendar(
        year: winterEventYear(now)!,
        opened: door,
        lastDay: DailyChallenge.dateKey(now),
      ),
      gift: kWinterGifts[door - 1],
      door: door,
    );
  }

  String toJson() => jsonEncode({
    'year': year,
    'opened': opened,
    if (lastDay != null) 'lastDay': lastDay,
  });

  /// Reads what [toJson] wrote; anything unreadable is an empty calendar.
  static WinterCalendar fromJson(String? raw) {
    if (raw == null) return empty;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return WinterCalendar(
        year: map['year'] as int,
        opened: (map['opened'] as int).clamp(0, kWinterDoors),
        lastDay: map['lastDay'] as String?,
      );
    } on Object {
      return empty;
    }
  }
}
