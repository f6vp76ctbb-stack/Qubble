/// The one-time thank-you for playtest feedback (owner, 24.12.2026:
/// "500 Münzen einbauen"; store-assets/social/README.md "Testspieler-Video").
///
/// Paid the first time the feedback screen hands a non-empty message to the
/// player's mail app (or the GitHub composer). The app cannot see whether the
/// message is then really sent — the reward is for opening it, and the screen
/// says so. Once per install: the flag lives in local storage, so a reinstall
/// starts over. Not paid in the web build (see GameController).
///
/// Pure Dart: no Flutter imports, no display text.
library;

class TesterReward {
  const TesterReward._();

  /// As much as one free bonus video in the shop (`FreeRewards.coins`).
  static const int coins = 500;

  /// Coins to pay for handing [text] on, given whether the reward was
  /// [claimed] before: [coins] the first time with a message, else 0.
  static int payout({required bool claimed, required String text}) =>
      !claimed && text.trim().isNotEmpty ? coins : 0;
}
