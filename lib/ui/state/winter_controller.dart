/// The winter event in the app (lib/game/winter_event.dart): the Qubbies'
/// winter hat and the gift calendar's state for the screens.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/seasonal.dart';
import '../../game/winter_event.dart';
import '../../services/storage.dart';
import 'game_controller.dart';
import 'theme_controller.dart';

/// The Qubbies' winter hat: whether it can be worn now (during the event,
/// or for good after the calendar's last door) and whether the player took
/// it off.
@immutable
class WinterHatState {
  const WinterHatState({required this.available, required this.off});

  final bool available;
  final bool off;

  bool get worn => available && !off;
}

final winterHatProvider =
    StateNotifierProvider<WinterHatController, WinterHatState>((ref) {
      final kept = ref.watch(
        themeControllerProvider.select(
          (s) => s.unlocked.contains(kWinterThemeId),
        ),
      );
      final now = ref.read(gameCalendarProvider)();
      return WinterHatController(
        ref.read(storageProvider),
        available: winterLookAvailable(now, kept: kept),
      );
    });

class WinterHatController extends StateNotifier<WinterHatState> {
  WinterHatController(this._storage, {required bool available})
    : super(WinterHatState(available: available, off: _storage.winterHatOff));

  final Storage _storage;

  Future<void> setWorn(bool worn) async {
    await _storage.setWinterHatOff(!worn);
    state = WinterHatState(available: state.available, off: !worn);
  }
}
