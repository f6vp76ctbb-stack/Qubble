import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/seasonal.dart';
import 'package:gridpop/game/winter_event.dart';

void main() {
  group('event window', () {
    test('runs 1 December to 14 January, both days included', () {
      expect(winterEventActive(DateTime(2026, 11, 30, 23, 59)), isFalse);
      expect(winterEventActive(DateTime(2026, 12, 1)), isTrue);
      expect(winterEventActive(DateTime(2026, 12, 3, 12)), isTrue);
      expect(winterEventActive(DateTime(2026, 12, 31, 23, 59)), isTrue);
      expect(winterEventActive(DateTime(2027, 1, 1)), isTrue);
      expect(winterEventActive(DateTime(2027, 1, 14, 23, 59)), isTrue);
      expect(winterEventActive(DateTime(2027, 1, 15)), isFalse);
      expect(winterEventActive(DateTime(2027, 6, 1)), isFalse);
    });

    test('is 45 days long: all of December and two weeks of January', () {
      var days = 0;
      for (
        var d = DateTime(2026, 11, 1);
        d.isBefore(DateTime(2027, 2, 1));
        d = DateTime(d.year, d.month, d.day + 1)
      ) {
        if (winterEventActive(d)) days++;
      }
      // Room for the Play Store event card (four weeks at most) anywhere
      // in December, and for the twelve doors of a player who joins late.
      expect(days, 45);
    });

    test(
      'a January day belongs to the event that began the December before',
      () {
        expect(winterEventYear(DateTime(2026, 12, 20)), 2026);
        expect(winterEventYear(DateTime(2027, 1, 3)), 2026);
        expect(winterEventYear(DateTime(2027, 3, 3)), isNull);
      },
    );
  });

  group('gift calendar', () {
    test('twelve doors; the last keeps the look and the hat', () {
      expect(kWinterGifts, hasLength(kWinterDoors));
      expect(kWinterDoors, 12);
      expect(kWinterGifts.last.keepsLook, isTrue);
      expect(kWinterGifts.where((g) => g.keepsLook), hasLength(1));
      for (final gift in kWinterGifts) {
        expect(gift.coins >= 0 && gift.diamonds >= 0, isTrue);
        expect(
          gift.coins > 0 || gift.diamonds > 0,
          isTrue,
          reason: 'every door holds something',
        );
      }
    });

    test('a finished run on an event day opens the next door, once a day', () {
      final day1 = DateTime(2026, 12, 18, 10);
      var calendar = WinterCalendar.empty;
      final first = calendar.open(day1)!;
      expect(first.door, 1);
      expect(first.gift, kWinterGifts[0]);
      calendar = first.calendar;
      expect(calendar.opened, 1);
      // Same day, later run: nothing.
      expect(calendar.open(DateTime(2026, 12, 18, 22)), isNull);
      expect(calendar.doorWaiting(DateTime(2026, 12, 18, 23)), isFalse);
      // Next day: the next door.
      expect(calendar.doorWaiting(DateTime(2026, 12, 19, 8)), isTrue);
      final second = calendar.open(DateTime(2026, 12, 19, 8))!;
      expect(second.door, 2);
      expect(second.gift, kWinterGifts[1]);
    });

    test(
      'days without a run are not lost: doors count playing days, not dates',
      () {
        final calendar = WinterCalendar.empty
            .open(DateTime(2026, 12, 18))!
            .calendar;
        final later = calendar.open(DateTime(2026, 12, 27))!;
        expect(later.door, 2);
      },
    );

    test('no doors outside the event', () {
      expect(WinterCalendar.empty.open(DateTime(2026, 11, 30)), isNull);
      expect(WinterCalendar.empty.open(DateTime(2027, 1, 15)), isNull);
      expect(WinterCalendar.empty.doorWaiting(DateTime(2026, 11, 30)), isFalse);
      expect(WinterCalendar.empty.doorWaiting(DateTime(2026, 12, 1)), isTrue);
    });

    test('after twelve doors the calendar is complete', () {
      var calendar = WinterCalendar.empty;
      var day = DateTime(2026, 12, 18, 12);
      final doors = <int>[];
      for (var i = 0; i < 20; i++) {
        final result = calendar.open(day);
        if (result != null) {
          doors.add(result.door);
          calendar = result.calendar;
        }
        day = DateTime(day.year, day.month, day.day + 1, 12);
      }
      expect(doors, List.generate(12, (i) => i + 1));
      expect(calendar.complete, isTrue);
      expect(calendar.doorWaiting(DateTime(2027, 1, 10)), isFalse);
    });

    test('a calendar from an earlier year starts over', () {
      const old = WinterCalendar(year: 2025, opened: 12, lastDay: '2026-01-14');
      final fresh = old.open(DateTime(2026, 12, 18))!;
      expect(fresh.door, 1);
      expect(fresh.calendar.year, 2026);
    });

    test('survives storage as JSON', () {
      final calendar = WinterCalendar.empty
          .open(DateTime(2026, 12, 18))!
          .calendar
          .open(DateTime(2026, 12, 20))!
          .calendar;
      final back = WinterCalendar.fromJson(calendar.toJson());
      expect(back.year, 2026);
      expect(back.opened, 2);
      expect(back.lastDay, '2026-12-20');
      expect(WinterCalendar.fromJson(null).opened, 0);
      expect(WinterCalendar.fromJson('not json').opened, 0);
    });

    test('opened() of the current event, 0 for another year', () {
      final calendar = WinterCalendar.empty
          .open(DateTime(2026, 12, 18))!
          .calendar;
      expect(calendar.openedAt(DateTime(2027, 1, 2)), 1);
      expect(calendar.openedAt(DateTime(2027, 12, 20)), 0);
    });
  });

  group('the look when the app starts', () {
    WinterLookChange? start(
      DateTime now, {
      String active = 'ocean',
      String? previous,
      int lookYear = 0,
      bool kept = false,
    }) => winterLookOnStart(
      now: now,
      activeId: active,
      previousId: previous,
      lookYear: lookYear,
      kept: kept,
      fallbackId: 'classic',
    );

    test('the first start in the event puts the winter look on', () {
      final change = start(DateTime(2026, 12, 18, 9))!;
      expect(change.activeId, kWinterThemeId);
      expect(change.previousId, 'ocean');
      expect(change.lookYear, 2026);
    });

    test('only once per event: afterwards the player picks freely', () {
      expect(start(DateTime(2026, 12, 20), lookYear: 2026), isNull);
      expect(
        start(DateTime(2027, 1, 5), active: 'classic', lookYear: 2026),
        isNull,
      );
    });

    test('nothing changes before the event', () {
      expect(start(DateTime(2026, 11, 30, 23)), isNull);
    });

    test('after the event the look worn before comes back', () {
      final change = start(
        DateTime(2027, 1, 15),
        active: kWinterThemeId,
        previous: 'ocean',
        lookYear: 2026,
      )!;
      expect(change.activeId, 'ocean');
      expect(change.previousId, isNull);
      expect(change.lookYear, 2026);
      // Then nothing more.
      expect(
        start(DateTime(2027, 1, 16), active: 'ocean', lookYear: 2026),
        isNull,
      );
    });

    test('whoever opened the last door keeps it', () {
      expect(
        start(
          DateTime(2027, 1, 15),
          active: kWinterThemeId,
          previous: 'ocean',
          lookYear: 2026,
          kept: true,
        ),
        isNull,
      );
    });

    test('a player who switched away keeps their choice after the event', () {
      expect(
        start(
          DateTime(2027, 1, 15),
          active: 'forest',
          previous: 'ocean',
          lookYear: 2026,
        ),
        isNull,
      );
    });

    test('without a remembered look, the fallback', () {
      expect(
        start(DateTime(2027, 2, 1), active: kWinterThemeId)!.activeId,
        'classic',
      );
    });

    test('a kept look worn into the next event keeps the old memory', () {
      final change = start(
        DateTime(2027, 12, 18),
        active: kWinterThemeId,
        previous: 'ocean',
        lookYear: 2026,
        kept: true,
      )!;
      expect(change.activeId, kWinterThemeId);
      expect(change.previousId, 'ocean');
      expect(change.lookYear, 2027);
    });
  });

  group('look and hat', () {
    test(
      'everyone wears them during the event; afterwards only who kept them',
      () {
        expect(
          winterLookAvailable(DateTime(2026, 12, 24), kept: false),
          isTrue,
        );
        expect(winterLookAvailable(DateTime(2027, 2, 1), kept: false), isFalse);
        expect(winterLookAvailable(DateTime(2027, 2, 1), kept: true), isTrue);
      },
    );
  });
}
