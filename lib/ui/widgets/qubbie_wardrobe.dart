/// What the Qubbies wear wherever the app draws them: for now the winter
/// event's hat (lib/game/winter_event.dart). Set once above every screen
/// (lib/main.dart); a picture outside it wears nothing, so tests and the
/// store-image tools draw the Qubbies as they are unless they ask for it.
library;

import 'package:flutter/widgets.dart';

class QubbieWardrobe extends InheritedWidget {
  const QubbieWardrobe({
    super.key,
    required this.winterHat,
    required super.child,
  });

  final bool winterHat;

  /// Whether the Qubbies below [context] wear the winter hat.
  static bool winterHatOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<QubbieWardrobe>()?.winterHat ??
      false;

  @override
  bool updateShouldNotify(QubbieWardrobe oldWidget) =>
      oldWidget.winterHat != winterHat;
}
