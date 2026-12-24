import 'package:flutter_test/flutter_test.dart';
import 'package:gridpop/game/free_rewards.dart';
import 'package:gridpop/game/tester_reward.dart';

void main() {
  test('pays 500 coins the first time a message is handed on', () {
    expect(TesterReward.payout(claimed: false, text: 'Too hard'), 500);
  });

  test('never pays twice', () {
    expect(TesterReward.payout(claimed: true, text: 'Too hard'), 0);
  });

  test('an empty or blank message pays nothing', () {
    expect(TesterReward.payout(claimed: false, text: ''), 0);
    expect(TesterReward.payout(claimed: false, text: '  \n '), 0);
  });

  test('is worth one free bonus video in the shop', () {
    expect(TesterReward.coins, FreeRewards.coins);
  });
}
