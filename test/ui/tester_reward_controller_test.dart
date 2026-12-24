// The one-time feedback thank-you (owner, 24.12.2026): 500 coins the first
// time the feedback screen hands a message on, never a second time.
import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/tester_reward.dart';
import 'package:gridpop/monetization/ads.dart';
import 'package:gridpop/services/audio.dart';
import 'package:gridpop/services/haptics.dart';
import 'package:gridpop/services/storage.dart';
import 'package:gridpop/ui/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/recording_analytics.dart';

void main() {
  Future<(GameController, Storage)> make([
    Map<String, Object> prefs = const {},
  ]) async {
    SharedPreferences.setMockInitialValues({'coins': 0, ...prefs});
    final storage = await Storage.create();
    final c = GameController(
      storage,
      Haptics(enabled: false),
      SilentAudio(),
      FakeAdService(),
      RecordingAnalytics(),
    );
    return (c, storage);
  }

  test('pays once, then never again', () async {
    final (c, storage) = await make();
    expect(c.testerRewardAvailable, isTrue);
    expect(
      await c.claimTesterReward('The rotate button is too small'),
      TesterReward.coins,
    );
    expect(storage.coins, 500);
    expect(c.testerRewardAvailable, isFalse);
    expect(await c.claimTesterReward('And one more thing'), 0);
    expect(storage.coins, 500);
  });

  test('two taps at once still pay only once', () async {
    final (c, storage) = await make();
    final paid = await Future.wait([
      c.claimTesterReward('a'),
      c.claimTesterReward('b'),
    ]);
    expect(paid.where((p) => p > 0), hasLength(1));
    expect(storage.coins, 500);
  });

  test('a blank message pays nothing and keeps the offer', () async {
    final (c, storage) = await make();
    expect(await c.claimTesterReward('   '), 0);
    expect(storage.coins, 0);
    expect(c.testerRewardAvailable, isTrue);
  });

  test('survives a restart: paid stays paid', () async {
    final (_, storage) = await make({'testerRewardClaimed': true});
    expect(storage.testerRewardClaimed, isTrue);
    final c = GameController(
      storage,
      Haptics(enabled: false),
      SilentAudio(),
      FakeAdService(),
      RecordingAnalytics(),
    );
    expect(c.testerRewardAvailable, isFalse);
    expect(await c.claimTesterReward('hi'), 0);
  });
}
