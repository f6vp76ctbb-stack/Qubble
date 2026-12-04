/// A shared Daily result, carried to a new player through the Play install.
///
/// The share text links to the Play listing (owner, 30.09.2026). Since 1.9.0
/// the link's `referrer` carries the day and the score of the shared result
/// next to the UTM tags. Play hands that string to the app after the install
/// (Install Referrer library, readable for 90 days; Google,
/// developer.android.com/games/playgames/user-acquisition: "included in the
/// referrer query parameter of the Google Play URL").
///
/// On its first start, a new player who came that way plays the same Daily,
/// with the friend's score to beat. Owner, 04.12.2026: new players only, and
/// a day that is over starts the game as usual. The day is the friend's
/// calendar day, and so is the board: on another date it is another board.
///
/// Pure Dart: no Flutter imports, no display text.
library;

import 'daily.dart';

class DailyInvite {
  const DailyInvite({required this.day, required this.score});

  /// The shared Daily's date key, `YYYY-MM-DD` ([DailyChallenge.dateKey]).
  final String day;

  /// The friend's score on it.
  final int score;

  /// Higher than any run reaches. A referrer above it was not made by the
  /// game.
  static const int maxScore = 99999999;

  static const String _dayKey = 'qubble_day';
  static const String _scoreKey = 'qubble_beat';

  /// The `referrer` of a share link, unencoded: the UTM tags Play's reports
  /// read, then the day and the score.
  static String referrer({required DateTime date, required int score}) => [
    'utm_source=qubble',
    'utm_medium=daily_share',
    '$_dayKey=${DailyChallenge.dateKey(date)}',
    '$_scoreKey=$score',
  ].join('&');

  /// The invite in an install referrer. Null for every other install (a
  /// search, an ad, a shared best score, a Daily shared before 1.9.0) and for
  /// anything malformed.
  ///
  /// Whether the referrer arrives decoded or still encoded as it stands in
  /// the link, it reads the same.
  static DailyInvite? parse(String? referrer) {
    if (referrer == null || referrer.isEmpty) return null;
    final Map<String, String> params;
    try {
      final decoded =
          !referrer.contains('=') && referrer.toLowerCase().contains('%3d')
          ? Uri.decodeComponent(referrer)
          : referrer;
      params = Uri.splitQueryString(decoded);
    } on ArgumentError {
      return null;
    } on FormatException {
      return null;
    }
    final day = params[_dayKey];
    final score = int.tryParse(params[_scoreKey] ?? '');
    if (day == null || !_isDateKey(day)) return null;
    if (score == null || score < 0 || score > maxScore) return null;
    return DailyInvite(day: day, score: score);
  }

  /// Whether [now] is still the shared day: the only date with this board.
  bool isFor(DateTime now) => day == DailyChallenge.dateKey(now);

  /// Whether [runScore] beats the friend's. The same score is not a win.
  bool beatenBy(int runScore) => runScore > score;

  /// For storage: `YYYY-MM-DD|score`.
  String encode() => '$day|$score';

  /// What [encode] wrote; null for nothing or anything else.
  static DailyInvite? decode(String? stored) {
    if (stored == null) return null;
    final parts = stored.split('|');
    if (parts.length != 2 || !_isDateKey(parts[0])) return null;
    final score = int.tryParse(parts[1]);
    if (score == null || score < 0 || score > maxScore) return null;
    return DailyInvite(day: parts[0], score: score);
  }

  /// A real calendar date written as [DailyChallenge.dateKey] writes it.
  static bool _isDateKey(String key) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key);
    if (match == null) return false;
    final date = DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    // DateTime rolls 2026-13-40 over into 2027; a real date survives.
    return DailyChallenge.dateKey(date) == key;
  }
}
