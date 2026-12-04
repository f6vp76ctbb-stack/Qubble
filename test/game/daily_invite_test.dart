// A shared Daily result carries its day and score through the Play install,
// so a friend who installs from it starts on the same board with the score
// to beat (owner, 04.12.2026: new players only; a day that is over starts the
// game as usual).
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/daily_invite.dart';

void main() {
  group('the referrer of a share link', () {
    test('keeps the UTM tags Play reports on and adds day and score', () {
      final referrer = DailyInvite.referrer(
        date: DateTime(2026, 12, 4, 21, 30),
        score: 4213,
      );
      expect(Uri.splitQueryString(referrer), {
        'utm_source': 'qubble',
        'utm_medium': 'daily_share',
        'qubble_day': '2026-12-04',
        'qubble_beat': '4213',
      });
    });

    test('reads back as the invite it was made from', () {
      final invite = DailyInvite.parse(
        DailyInvite.referrer(date: DateTime(2026, 12, 4), score: 4213),
      );
      expect(invite?.day, '2026-12-04');
      expect(invite?.score, 4213);
    });

    test('reads the same when it arrives still encoded, as in the link', () {
      final invite = DailyInvite.parse(
        Uri.encodeComponent(
          DailyInvite.referrer(date: DateTime(2026, 12, 4), score: 4213),
        ),
      );
      expect(invite?.day, '2026-12-04');
      expect(invite?.score, 4213);
    });

    test('stays well inside the 512 characters Play passes on', () {
      // Google (developer.android.com/games/playgames/user-acquisition): "The
      // referrer string must be URL encoded, 512 characters or less".
      final referrer = DailyInvite.referrer(
        date: DateTime(2026, 12, 31),
        score: DailyInvite.maxScore,
      );
      expect(Uri.encodeComponent(referrer).length, lessThan(512));
    });
  });

  group('any other install is no invite', () {
    for (final (name, referrer) in [
      ('no referrer', null),
      ('an empty one', ''),
      ('a search on Play', 'utm_source=google-play&utm_medium=organic'),
      ('a shared best score', 'utm_source=qubble&utm_medium=best_share'),
      ('an invitation from the menu', 'utm_source=qubble&utm_medium=invite'),
      (
        'a Daily shared before 1.9.0',
        'utm_source=qubble&utm_medium=daily_share',
      ),
      ('no score', 'qubble_day=2026-12-04'),
      ('no day', 'qubble_beat=4213'),
      ('a score that is no number', 'qubble_day=2026-12-04&qubble_beat=lots'),
      ('a negative score', 'qubble_day=2026-12-04&qubble_beat=-5'),
      (
        'a score no run reaches',
        'qubble_day=2026-12-04&qubble_beat=${DailyInvite.maxScore + 1}',
      ),
      ('a day that is no date', 'qubble_day=2026-13-40&qubble_beat=4213'),
      ('a day in another format', 'qubble_day=04.12.2026&qubble_beat=4213'),
      ('broken percent encoding', 'qubble_day=%E0%A4%A&qubble_beat=4213'),
      ('broken encoding, all encoded', 'qubble_day%3D%E0%A4%A'),
    ]) {
      test(name, () => expect(DailyInvite.parse(referrer), isNull));
    }
  });

  group('the day', () {
    const invite = DailyInvite(day: '2026-12-04', score: 4213);

    test('counts on its own date, at any hour', () {
      expect(invite.isFor(DateTime(2026, 12, 4)), isTrue);
      expect(invite.isFor(DateTime(2026, 12, 4, 23, 59)), isTrue);
    });

    test('is over at midnight: another board, nothing to beat', () {
      expect(invite.isFor(DateTime(2026, 12, 5)), isFalse);
      expect(invite.isFor(DateTime(2027, 12, 4)), isFalse);
      expect(invite.isFor(DateTime(2026, 12, 3, 23, 59)), isFalse);
    });
  });

  test('beating means scoring more; the same score is not enough', () {
    const invite = DailyInvite(day: '2026-12-04', score: 4213);
    expect(invite.beatenBy(4214), isTrue);
    expect(invite.beatenBy(4213), isFalse);
    expect(invite.beatenBy(0), isFalse);
  });

  group('stored', () {
    test('round-trips', () {
      const invite = DailyInvite(day: '2026-12-04', score: 4213);
      final back = DailyInvite.decode(invite.encode());
      expect(back?.day, invite.day);
      expect(back?.score, invite.score);
    });

    test('nothing stored, or something unreadable, is no invite', () {
      expect(DailyInvite.decode(null), isNull);
      expect(DailyInvite.decode(''), isNull);
      expect(DailyInvite.decode('2026-12-04'), isNull);
      expect(DailyInvite.decode('2026-12-04|x'), isNull);
      expect(DailyInvite.decode('yesterday|4213'), isNull);
    });
  });
}
