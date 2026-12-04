/// The friend's Daily a new player was invited to through the install
/// (lib/game/daily_invite.dart), once [AppBootstrap] has read it. Null for
/// everyone else.
///
/// The game controller does not know about it: the game screen shows the
/// score to beat beside the run, and the run stays the same Daily as anyone
/// else's.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/daily_invite.dart';
import 'game_controller.dart';

final dailyInviteProvider = Provider<DailyInvite?>(
  (ref) => DailyInvite.decode(ref.watch(storageProvider).dailyInvite),
);

/// The score to beat on today's Daily, or null when there is none: no
/// invite, or the invited day is over.
int? scoreToBeatToday(DailyInvite? invite, {DateTime? now}) {
  if (invite == null || !invite.isFor(now ?? DateTime.now())) return null;
  return invite.score;
}
