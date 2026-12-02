/// The winter event's gift calendar (lib/game/winter_event.dart): twelve
/// doors, one opened by the first finished run of each day, and the home
/// banner that leads here. Everything on it is free; no door asks for a
/// video. What each door holds is shown before it opens.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/seasonal.dart';
import '../../game/winter_event.dart';
import '../../l10n/app_localizations.dart';
import '../state/game_controller.dart';
import '../state/theme_controller.dart';
import '../state/winter_controller.dart';
import '../theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/screen_title.dart';

const _ice = Color(0xFF8FD3FF);
const _holly = Color(0xFFE63946);
const _hollyDeep = Color(0xFFA81E2C);
const _ribbon = Color(0xFFFFC94D);
const _openTop = Color(0xFF2B4A7A);
const _openBottom = Color(0xFF1C355C);

/// Where a door stands at the moment.
enum WinterDoorState { open, today, tomorrow, closed }

/// The state of door [door] (1–12) for a calendar with [opened] doors open,
/// [waiting] when a finished run today would open the next one.
WinterDoorState winterDoorState(
  int door, {
  required int opened,
  required bool waiting,
}) {
  if (door <= opened) return WinterDoorState.open;
  if (door == opened + 1) {
    return waiting ? WinterDoorState.today : WinterDoorState.tomorrow;
  }
  return WinterDoorState.closed;
}

class WinterCalendarScreen extends ConsumerWidget {
  const WinterCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final now = ref.watch(gameCalendarProvider)();
    // Rebuilt after every run, so a door opened in the meantime shows.
    ref.watch(gameControllerProvider.select((s) => s.winterDoorThisRun));
    final calendar = ref.watch(storageProvider).winterCalendar;
    final opened = calendar.openedAt(now);
    final waiting = calendar.doorWaiting(now);
    final themes = ref.watch(themeControllerProvider);
    final hat = ref.watch(winterHatProvider);

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.winterCalendarTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  l10n.winterCalendarIntro,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: GridColors.textMuted,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) => GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: constraints.maxWidth >= 480 ? 4 : 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.92,
                    children: [
                      for (var door = 1; door <= kWinterDoors; door++)
                        WinterDoor(
                          key: ValueKey('winter-door-$door'),
                          door: door,
                          gift: kWinterGifts[door - 1],
                          state: winterDoorState(
                            door,
                            opened: opened,
                            waiting: waiting,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (themes.isUnlocked(kWinterThemeId))
                  Center(
                    child: themes.activeId == kWinterThemeId
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: _ice,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  l10n.winterLookOn,
                                  style: const TextStyle(
                                    color: _ice,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : FilledButton.icon(
                            onPressed: () => ref
                                .read(themeControllerProvider.notifier)
                                .setActive(kWinterThemeId),
                            icon: const Icon(Icons.ac_unit_rounded),
                            label: Text(l10n.winterWearLook),
                          ),
                  ),
                if (hat.available) ...[
                  const SizedBox(height: 8),
                  WinterHatSwitch(
                    worn: hat.worn,
                    onChanged: (worn) =>
                        ref.read(winterHatProvider.notifier).setWorn(worn),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One door of the calendar: its number, what it holds, and where it
/// stands — open, the one today's run opens, the next one, or later.
class WinterDoor extends StatelessWidget {
  const WinterDoor({
    super.key,
    required this.door,
    required this.gift,
    required this.state,
  });

  final int door;
  final WinterGift gift;
  final WinterDoorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final open = state == WinterDoorState.open;
    final today = state == WinterDoorState.today;
    final label = switch (state) {
      WinterDoorState.today => l10n.winterDoorToday,
      WinterDoorState.tomorrow => l10n.winterDoorTomorrow,
      _ => null,
    };
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: open
              ? const [_openTop, _openBottom]
              : const [_holly, _hollyDeep],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: today
              ? GridColors.fever
              : open
              ? _ice.withValues(alpha: 0.5)
              : Colors.white24,
          width: today ? 2.5 : 1,
        ),
        boxShadow: today
            ? [
                BoxShadow(
                  color: GridColors.fever.withValues(alpha: 0.45),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          // A ribbon round the closed ones.
          if (!open) ...[
            Center(
              child: Container(
                width: 9,
                color: _ribbon.withValues(alpha: 0.85),
              ),
            ),
            Center(
              child: Container(
                height: 9,
                color: _ribbon.withValues(alpha: 0.85),
              ),
            ),
          ],
          PositionedDirectional(
            top: 6,
            start: 9,
            child: Text(
              '$door',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
          if (open)
            const PositionedDirectional(
              top: 7,
              end: 7,
              child: Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: Color(0xFF2DBE7E),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 22, 8, 20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: open ? 0.2 : 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (gift.coins > 0)
                        CoinAmount(
                          amount: gift.coins,
                          size: 16,
                          color: GridColors.textPrimary,
                        ),
                      if (gift.diamonds > 0)
                        DiamondAmount(
                          amount: gift.diamonds,
                          size: 16,
                          color: GridColors.textPrimary,
                        ),
                      if (gift.keepsLook)
                        Text(
                          l10n.winterGiftKeep,
                          style: const TextStyle(
                            color: _ice,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (label != null)
            Positioned(
              left: 4,
              right: 4,
              bottom: 4,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: today
                            ? GridColors.fever
                            : GridColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The switch for the Qubbies' winter hat.
class WinterHatSwitch extends StatelessWidget {
  const WinterHatSwitch({
    super.key,
    required this.worn,
    required this.onChanged,
  });

  final bool worn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: worn,
      onChanged: onChanged,
      secondary: const Icon(Icons.ac_unit_rounded, color: _ice),
      title: Text(
        L10n.of(context).winterHat,
        style: const TextStyle(
          color: GridColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// On the home screen while the event runs: what today's run brings, and
/// the way to the calendar.
class WinterBanner extends StatelessWidget {
  const WinterBanner({
    super.key,
    required this.calendar,
    required this.now,
    required this.onTap,
  });

  final WinterCalendar calendar;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final opened = calendar.openedAt(now);
    final body = opened >= kWinterDoors
        ? l10n.winterBannerDone
        : calendar.doorWaiting(now)
        ? l10n.winterBannerNext(opened + 1)
        : l10n.winterBannerTomorrow;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _ice.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _ice),
        ),
        child: Row(
          children: [
            const Icon(Icons.ac_unit_rounded, size: 18, color: _ice),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.winterTitle,
                    style: const TextStyle(
                      color: _ice,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    body,
                    style: const TextStyle(
                      color: GridColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: GridColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
