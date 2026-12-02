/// Themes and block skins in one place (owner, 28.09.2026), with the player's
/// setup as a live stage at the top: tapping a theme or a skin shows it there
/// straight away — owned ones are equipped, locked ones are previewed with
/// what it takes to get them.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/accessory.dart';
import '../../game/achievements.dart';
import '../../game/block_skin.dart';
import '../../game/burst_style.dart';
import '../../game/clear_effect.dart';
import '../../game/design_offer.dart';
import '../../game/seasonal.dart';
import '../../l10n/app_localizations.dart';
import '../l10n_maps.dart';
import '../state/cosmetic_controller.dart';
import '../state/game_controller.dart';
import '../state/settings_controller.dart';
import '../state/skin_controller.dart';
import '../state/theme_controller.dart';
import '../theme.dart';
import '../widgets/app_icons.dart';
import '../widgets/clear_burst.dart';
import '../widgets/clear_sweep.dart';
import '../widgets/mini_board_preview.dart';
import '../widgets/screen_title.dart';
import 'shop_screen.dart';

/// What the stage can try on, one kind per tab, in the tabs' order.
enum _Slot { theme, skin, accessory, burst, clearEffect }

class DesignsScreen extends ConsumerStatefulWidget {
  const DesignsScreen({super.key, this.initialTab = 0});

  /// 0 = themes, 1 = skins, 2 = accessories, 3 = explosions.
  final int initialTab;

  @override
  ConsumerState<DesignsScreen> createState() => _DesignsScreenState();
}

class _DesignsScreenState extends ConsumerState<DesignsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.initialTab,
  )..addListener(() => setState(() {}));

  /// What the stage shows. Null means "what is equipped".
  ///
  /// Every kind keeps its own preview while the player moves between the
  /// tabs (owner, 16.11.2026): a skin tried on stays on the stage when an
  /// accessory is tried on next, and the accessory goes on top of it. A new
  /// preview replaces only the one of its own kind.
  String? _previewTheme;
  String? _previewSkin;
  String? _previewAccessory;
  String? _previewBurst;
  String? _previewClearEffect;

  /// The kinds with a preview, the latest last.
  final List<_Slot> _previewOrder = [];

  String? _previewOf(_Slot slot) => switch (slot) {
    _Slot.theme => _previewTheme,
    _Slot.skin => _previewSkin,
    _Slot.accessory => _previewAccessory,
    _Slot.burst => _previewBurst,
    _Slot.clearEffect => _previewClearEffect,
  };

  /// Tries [id] on for [slot], or with null goes back to what is equipped
  /// there. The other kinds keep theirs.
  void _setPreview(_Slot slot, String? id) {
    switch (slot) {
      case _Slot.theme:
        _previewTheme = id;
      case _Slot.skin:
        _previewSkin = id;
      case _Slot.accessory:
        _previewAccessory = id;
      case _Slot.burst:
        _previewBurst = id;
      case _Slot.clearEffect:
        _previewClearEffect = id;
    }
    _previewOrder.remove(slot);
    if (id != null) _previewOrder.add(slot);
  }

  bool get _previewingAny => _previewOrder.isNotEmpty;

  /// The preview the bar under the stage offers to buy: the open tab's, or
  /// — when the open tab tries nothing on — the latest one.
  _Slot? get _barSlot {
    final open = _Slot.values[_tabs.index];
    if (_previewOf(open) != null) return open;
    return _previewOrder.isEmpty ? null : _previewOrder.last;
  }

  static _Slot _slotOf(CosmeticKind kind) => switch (kind) {
    CosmeticKind.accessory => _Slot.accessory,
    CosmeticKind.burst => _Slot.burst,
    CosmeticKind.clearEffect => _Slot.clearEffect,
  };

  static StateNotifierProvider<CosmeticController, CosmeticState> _providerOf(
    CosmeticKind kind,
  ) => switch (kind) {
    CosmeticKind.accessory => accessoryControllerProvider,
    CosmeticKind.burst => burstControllerProvider,
    CosmeticKind.clearEffect => clearEffectControllerProvider,
  };

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// An owned accessory, explosion or row effect is equipped; a locked one
  /// goes on the stage with a price under it.
  Future<void> _tapCosmetic(CosmeticKind kind, String id) async {
    final provider = _providerOf(kind);
    if (ref.read(provider).isUnlocked(id)) {
      await ref.read(provider.notifier).setActive(id);
      setState(() => _setPreview(_slotOf(kind), null));
    } else {
      setState(() => _setPreview(_slotOf(kind), id));
    }
  }

  /// The locked cosmetic the bar under the stage offers, if it offers one.
  (CosmeticKind, String)? get _previewedCosmetic {
    final slot = _barSlot;
    final id = slot == null ? null : _previewOf(slot);
    if (id == null) return null;
    return switch (slot) {
      _Slot.accessory => (CosmeticKind.accessory, id),
      _Slot.burst => (CosmeticKind.burst, id),
      _Slot.clearEffect => (CosmeticKind.clearEffect, id),
      _ => null,
    };
  }

  Future<void> _buyCosmetic() async {
    final l10n = L10n.of(context);
    final previewed = _previewedCosmetic;
    final ok =
        previewed != null &&
        await ref
            .read(_providerOf(previewed.$1).notifier)
            .selectOrUnlock(previewed.$2);
    if (!mounted) return;
    if (ok) {
      setState(() => _setPreview(_slotOf(previewed.$1), null));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.designsNotEnoughDiamonds)));
    }
  }

  ThemeEntry get _stageTheme {
    final id = _previewTheme ?? ref.read(themeControllerProvider).activeId;
    return kThemeCatalog.firstWhere(
      (e) => e.id == id,
      orElse: () => kThemeCatalog.first,
    );
  }

  BlockSkin get _stageSkin {
    final id = _previewSkin ?? ref.read(skinControllerProvider).activeId;
    return kSkinCatalog.firstWhere(
      (s) => s.id == id,
      orElse: () => kSkinCatalog.first,
    );
  }

  Future<void> _tapTheme(ThemeEntry entry) async {
    if (ref.read(themeControllerProvider).isUnlocked(entry.id)) {
      await ref.read(themeControllerProvider.notifier).selectOrUnlock(entry);
      setState(() => _setPreview(_Slot.theme, null));
    } else {
      setState(() => _setPreview(_Slot.theme, entry.id));
    }
  }

  Future<void> _tapSkin(BlockSkin skin) async {
    if (ref.read(skinControllerProvider).isUnlocked(skin.id)) {
      await ref.read(skinControllerProvider.notifier).selectOrUnlock(skin);
      setState(() => _setPreview(_Slot.skin, null));
    } else {
      setState(() => _setPreview(_Slot.skin, skin.id));
    }
  }

  /// The price a locked design costs right now: the deal of the day is
  /// cheaper ([designPrice]).
  int _priceOf(DesignKind kind, String id, int catalogCost) {
    final design = ShopDesign(kind, id);
    if (!kRotatingDesigns.contains(design)) return catalogCost;
    return designPrice(design, ref.read(gameCalendarProvider)());
  }

  Future<void> _buyPreview() async {
    final l10n = L10n.of(context);
    final slot = _barSlot;
    final theme = slot == _Slot.theme ? _previewTheme : null;
    final skin = slot == _Slot.skin ? _previewSkin : null;
    bool ok;
    SkinCurrency currency;
    if (theme != null) {
      final entry = _stageTheme;
      currency = entry.currency;
      ok = await ref
          .read(themeControllerProvider.notifier)
          .selectOrUnlock(
            entry,
            price: _priceOf(DesignKind.theme, entry.id, entry.cost),
          );
      if (ok) setState(() => _setPreview(_Slot.theme, null));
    } else if (skin != null) {
      final s = _stageSkin;
      currency = s.currency;
      ok = await ref
          .read(skinControllerProvider.notifier)
          .selectOrUnlock(s, price: _priceOf(DesignKind.skin, s.id, s.cost));
      if (ok) setState(() => _setPreview(_Slot.skin, null));
    } else {
      return;
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            currency == SkinCurrency.diamond
                ? l10n.designsNotEnoughDiamonds
                : l10n.skinsNotEnoughCoins,
          ),
        ),
      );
    }
  }

  /// Status line of an accessory or explosion card: equipped, owned, or its
  /// price in diamonds.
  Widget _cosmeticStatus(
    L10n l10n, {
    required bool owned,
    required bool active,
    required int cost,
  }) {
    const muted = TextStyle(color: GridColors.textMuted, fontSize: 12);
    if (active) {
      return Text(
        l10n.commonActive,
        style: muted.copyWith(color: GridColors.placed),
      );
    }
    if (owned) return Text(l10n.designsOwned, style: muted);
    return _Price(
      currency: SkinCurrency.diamond,
      cost: cost,
      price: cost,
      size: 13,
    );
  }

  /// A seasonal design outside its month (lib/game/seasonal.dart).
  static bool _outOfSeason(int? saleMonth, DateTime now) =>
      !forSaleIn(saleMonth, now);

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final themeState = ref.watch(themeControllerProvider);
    final skinState = ref.watch(skinControllerProvider);
    final snap = ref.watch(gameControllerProvider);
    final reduced = ref.watch(reducedEffectsProvider);
    final stageTheme = _stageTheme;
    final stageSkin = _stageSkin;
    final t = stageTheme.theme;
    final now = ref.watch(gameCalendarProvider)();
    final accessoryState = ref.watch(accessoryControllerProvider);
    final burstState = ref.watch(burstControllerProvider);
    final stageAccessory = accessoryStyleById(
      _previewAccessory ?? accessoryState.activeId,
    );
    final stageBurstId = _previewBurst ?? burstState.activeId;
    final clearState = ref.watch(clearEffectControllerProvider);
    final stageClearId = _previewClearEffect ?? clearState.activeId;

    return Scaffold(
      // The whole screen wears the theme on stage, so a theme is seen the way
      // it will be played, not as a swatch.
      backgroundColor: t.background,
      appBar: AppBar(
        title: ScreenTitle(l10n.designsTitle),
        backgroundColor: t.background,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: FittedBox(
                child: Row(
                  children: [
                    CoinAmount(
                      amount: snap.coins,
                      size: 15,
                      color: GridColors.textPrimary,
                    ),
                    const SizedBox(width: 10),
                    DiamondAmount(
                      amount: snap.diamonds,
                      size: 15,
                      color: GridColors.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          // Five labels, long in some languages: scroll rather than squeeze.
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          indicatorColor: t.placed,
          labelColor: GridColors.textPrimary,
          unselectedLabelColor: GridColors.textMuted,
          tabs: [
            Tab(text: l10n.themesTitle),
            Tab(text: l10n.skinsTitle),
            Tab(text: l10n.designsAccessories),
            Tab(text: l10n.designsBursts),
            Tab(text: l10n.designsClearEffects),
          ],
        ),
      ),
      body: Column(
        children: [
          _Stage(
            theme: stageTheme,
            skin: stageSkin,
            accessory: stageAccessory,
            // The explosions tab plays the explosion on the stage instead,
            // the row effects tab the row effect.
            burst: _tabs.index == 3 ? burstStyleById(stageBurstId) : null,
            burstName: burstName(l10n, stageBurstId),
            clearEffect: _tabs.index == 4
                ? clearEffectStyleById(stageClearId)
                : null,
            clearEffectName: clearEffectName(l10n, stageClearId),
            animate: stageSkin.style.isAnimated && !reduced,
            reduced: reduced,
            previewing: _previewingAny,
          ),
          // One bar: for what the open tab tries on, or else the latest.
          if (_previewedCosmetic case (final kind, final id))
            _CosmeticBar(
              price: kind.costOf(id) ?? 0,
              diamonds: snap.diamonds,
              onBuy: _buyCosmetic,
              onBack: () => setState(() => _setPreview(_slotOf(kind), null)),
            )
          else if (_barSlot case final slot?
              when slot == _Slot.theme || slot == _Slot.skin)
            _PreviewBar(
              kind: slot == _Slot.theme ? DesignKind.theme : DesignKind.skin,
              theme: stageTheme,
              skin: stageSkin,
              outOfSeason: slot == _Slot.theme
                  ? _outOfSeason(stageTheme.saleMonth, now)
                  : _outOfSeason(stageSkin.saleMonth, now),
              price: slot == _Slot.theme
                  ? _priceOf(DesignKind.theme, stageTheme.id, stageTheme.cost)
                  : _priceOf(DesignKind.skin, stageSkin.id, stageSkin.cost),
              coins: snap.coins,
              diamonds: snap.diamonds,
              onBuy: _buyPreview,
              onBack: () => setState(() => _setPreview(slot, null)),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _Grid(
                  children: [
                    // An event's reward theme shows once it is the
                    // player's; it is never for sale.
                    for (final entry in kThemeCatalog.where(
                      (e) => !e.eventReward || themeState.isUnlocked(e.id),
                    ))
                      _DesignCard(
                        key: ValueKey('theme-${entry.id}'),
                        preview: MiniBoardPreview(
                          theme: entry.theme,
                          // Cards wear what the stage tries on.
                          style: stageSkin.style,
                          accessory: stageAccessory,
                          size: 72,
                        ),
                        name: themeName(l10n, entry.id),
                        background: entry.theme.boardBackground,
                        accent: entry.theme.placed,
                        active: themeState.activeId == entry.id,
                        onStage: stageTheme.id == entry.id,
                        status: _status(
                          l10n,
                          owned: themeState.isUnlocked(entry.id),
                          active: themeState.activeId == entry.id,
                          supporterOnly: entry.supporterOnly,
                          achievementId: null,
                          outOfSeason: _outOfSeason(entry.saleMonth, now),
                          currency: entry.currency,
                          cost: entry.cost,
                          price: _priceOf(
                            DesignKind.theme,
                            entry.id,
                            entry.cost,
                          ),
                        ),
                        onTap: () => _tapTheme(entry),
                      ),
                  ],
                ),
                _Grid(
                  children: [
                    for (final skin in kSkinCatalog)
                      _DesignCard(
                        key: ValueKey('skin-${skin.id}'),
                        preview: MiniBoardPreview(
                          theme: t,
                          style: skin.style,
                          accessory: stageAccessory,
                          size: 72,
                          animate: skin.style.isAnimated && !reduced,
                        ),
                        name: skinName(l10n, skin.id),
                        background: GridColors.boardBackground,
                        accent: t.placed,
                        active: skinState.activeId == skin.id,
                        onStage: stageSkin.id == skin.id,
                        status: _status(
                          l10n,
                          owned: skinState.isUnlocked(skin.id),
                          active: skinState.activeId == skin.id,
                          supporterOnly: skin.supporterOnly,
                          achievementId: skin.achievementId,
                          outOfSeason: _outOfSeason(skin.saleMonth, now),
                          currency: skin.currency,
                          cost: skin.cost,
                          price: _priceOf(DesignKind.skin, skin.id, skin.cost),
                        ),
                        onTap: () => _tapSkin(skin),
                      ),
                  ],
                ),
                _Grid(
                  children: [
                    for (final a in kAccessoryCatalog)
                      _DesignCard(
                        key: ValueKey('accessory-${a.id}'),
                        preview: MiniBoardPreview(
                          theme: t,
                          style: stageSkin.style,
                          accessory: a.style,
                          size: 72,
                        ),
                        name: accessoryName(l10n, a.id),
                        background: GridColors.boardBackground,
                        accent: t.placed,
                        active: accessoryState.activeId == a.id,
                        onStage:
                            (_previewAccessory ?? accessoryState.activeId) ==
                            a.id,
                        status: _cosmeticStatus(
                          l10n,
                          owned: accessoryState.isUnlocked(a.id),
                          active: accessoryState.activeId == a.id,
                          cost: a.cost,
                        ),
                        onTap: () => _tapCosmetic(CosmeticKind.accessory, a.id),
                      ),
                  ],
                ),
                _Grid(
                  children: [
                    for (final b in kBurstCatalog)
                      _DesignCard(
                        key: ValueKey('burst-${b.id}'),
                        preview: BurstPreview(
                          style: b.style,
                          color: t.placed,
                          background: t.boardBackground,
                          size: 72,
                          animate: !reduced,
                        ),
                        name: burstName(l10n, b.id),
                        background: GridColors.boardBackground,
                        accent: t.placed,
                        active: burstState.activeId == b.id,
                        onStage: stageBurstId == b.id,
                        status: _cosmeticStatus(
                          l10n,
                          owned: burstState.isUnlocked(b.id),
                          active: burstState.activeId == b.id,
                          cost: b.cost,
                        ),
                        onTap: () => _tapCosmetic(CosmeticKind.burst, b.id),
                      ),
                  ],
                ),
                _Grid(
                  children: [
                    for (final e in kClearEffectCatalog)
                      _DesignCard(
                        key: ValueKey('clear-${e.id}'),
                        preview: ClearEffectPreview(
                          style: e.style,
                          colors: t.traySlots,
                          background: t.boardBackground,
                          size: 72,
                          animate: !reduced,
                        ),
                        name: clearEffectName(l10n, e.id),
                        background: GridColors.boardBackground,
                        accent: t.placed,
                        active: clearState.activeId == e.id,
                        onStage: stageClearId == e.id,
                        status: _cosmeticStatus(
                          l10n,
                          owned: clearState.isUnlocked(e.id),
                          active: clearState.activeId == e.id,
                          cost: e.cost,
                        ),
                        onTap: () =>
                            _tapCosmetic(CosmeticKind.clearEffect, e.id),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _status(
    L10n l10n, {
    required bool owned,
    required bool active,
    required bool supporterOnly,
    required String? achievementId,
    required bool outOfSeason,
    required SkinCurrency currency,
    required int cost,
    required int price,
  }) {
    const muted = TextStyle(color: GridColors.textMuted, fontSize: 12);
    if (active) {
      return Text(
        l10n.commonActive,
        style: muted.copyWith(color: GridColors.placed),
      );
    }
    if (owned) return Text(l10n.designsOwned, style: muted);
    if (achievementId != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 13,
            color: GridColors.fever,
          ),
          const SizedBox(width: 3),
          Text(l10n.designsAchievementOnly, style: muted),
        ],
      );
    }
    if (outOfSeason) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.nightlight_round, size: 13, color: GridColors.fever),
          const SizedBox(width: 3),
          Flexible(child: Text(l10n.designsBackInOctober, style: muted)),
        ],
      );
    }
    if (supporterOnly) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.favorite_rounded,
            size: 13,
            color: Color(0xFFFF6FB0),
          ),
          const SizedBox(width: 3),
          Text(l10n.designsSupporterOnly, style: muted),
        ],
      );
    }
    return _Price(currency: currency, cost: cost, price: price, size: 13);
  }
}

/// A price with its currency icon; a deal shows the old price struck out.
class _Price extends StatelessWidget {
  const _Price({
    required this.currency,
    required this.cost,
    required this.price,
    this.size = 14,
  });

  final SkinCurrency currency;
  final int cost;
  final int price;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = currency == SkinCurrency.diamond
        ? DiamondIcon(size: size)
        : CoinIcon(size: size);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 3),
          if (price < cost) ...[
            Text(
              '$cost',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: GridColors.textMuted,
                fontSize: size - 1,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            '$price',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: price < cost ? GridColors.fever : GridColors.textPrimary,
              fontSize: size,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// The player's setup — or the design being previewed — shown large.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.theme,
    required this.skin,
    required this.animate,
    required this.previewing,
    this.accessory = AccessoryStyle.none,
    this.burst,
    this.burstName = '',
    this.clearEffect,
    this.clearEffectName = '',
    this.reduced = false,
  });

  final ThemeEntry theme;
  final BlockSkin skin;
  final bool animate;
  final bool previewing;
  final AccessoryStyle accessory;

  /// On the explosions tab: the explosion to play instead of the board.
  final BurstStyle? burst;
  final String burstName;

  /// On the row effects tab: the row effect to play instead of the board.
  final ClearEffectStyle? clearEffect;
  final String clearEffectName;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final height = MediaQuery.sizeOf(context).height;
    // A third of a tall phone; less on a short one so the grid keeps room.
    final size = (height * 0.26).clamp(120.0, 260.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: theme.theme.placed.withValues(alpha: 0.25),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: clearEffect != null
                    ? ClearEffectPreview(
                        key: ValueKey(clearEffect),
                        style: clearEffect!,
                        colors: theme.theme.traySlots,
                        background: theme.theme.boardBackground,
                        size: size,
                        animate: !reduced,
                      )
                    : burst != null
                    ? BurstPreview(
                        key: ValueKey(burst),
                        style: burst!,
                        color: theme.theme.placed,
                        background: theme.theme.boardBackground,
                        size: size,
                        animate: !reduced,
                      )
                    : MiniBoardPreview(
                        theme: theme.theme,
                        style: skin.style,
                        accessory: accessory,
                        size: size,
                        animate: animate,
                      ),
              ),
              if (previewing)
                PositionedDirectional(
                  top: -8,
                  end: -8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: GridColors.fever,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      l10n.designsPreview,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            clearEffect != null
                ? clearEffectName
                : burst != null
                ? burstName
                : [
                    themeName(l10n, theme.id),
                    skinName(l10n, skin.id),
                    if (accessory != AccessoryStyle.none)
                      accessoryName(l10n, accessory.name),
                  ].join(' · '),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GridColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Under the stage while a locked accessory or explosion is previewed: its
/// price in diamonds, or the way to get more.
class _CosmeticBar extends StatelessWidget {
  const _CosmeticBar({
    required this.price,
    required this.diamonds,
    required this.onBuy,
    required this.onBack,
  });

  final int price;
  final int diamonds;
  final VoidCallback onBuy;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final action = diamonds >= price
        ? FilledButton(
            onPressed: onBuy,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(l10n.commonBuy)),
                const SizedBox(width: 8),
                _Price(
                  currency: SkinCurrency.diamond,
                  cost: price,
                  price: price,
                ),
              ],
            ),
          )
        : FilledButton.icon(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const ShopScreen())),
            icon: const DiamondIcon(size: 16),
            label: Text(l10n.designsGetDiamonds),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.commonCancel,
            onPressed: onBack,
            icon: const Icon(Icons.close_rounded, color: GridColors.textMuted),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: action,
            ),
          ),
        ],
      ),
    );
  }
}

/// Under the stage while a locked design is previewed: what it takes.
class _PreviewBar extends StatelessWidget {
  const _PreviewBar({
    required this.kind,
    required this.theme,
    required this.skin,
    required this.price,
    required this.coins,
    required this.diamonds,
    required this.onBuy,
    required this.onBack,
    this.outOfSeason = false,
  });

  final DesignKind kind;

  /// A seasonal design outside its month: it can be looked at, not bought.
  final bool outOfSeason;
  final ThemeEntry theme;
  final BlockSkin skin;
  final int price;
  final int coins;
  final int diamonds;
  final VoidCallback onBuy;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final isTheme = kind == DesignKind.theme;
    final supporterOnly = isTheme ? theme.supporterOnly : skin.supporterOnly;
    final achievementId = isTheme ? null : skin.achievementId;
    final currency = isTheme ? theme.currency : skin.currency;
    final cost = isTheme ? theme.cost : skin.cost;
    final affordable = currency == SkinCurrency.diamond
        ? diamonds >= price
        : coins >= price;

    Widget action;
    if (achievementId != null) {
      action = Text(
        l10n.skinsAchievementReward(
          achievementTrackTitle(l10n, AchievementTracks.byId(achievementId)),
        ),
        style: const TextStyle(color: GridColors.textMuted),
      );
    } else if (supporterOnly) {
      action = Text(
        l10n.themesSupporterOnly,
        style: const TextStyle(color: GridColors.textMuted),
      );
    } else if (outOfSeason) {
      action = Text(
        l10n.designsBackInOctober,
        style: const TextStyle(color: GridColors.textMuted),
      );
    } else if (!affordable && currency == SkinCurrency.diamond) {
      action = FilledButton.icon(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const ShopScreen())),
        icon: const DiamondIcon(size: 16),
        label: Text(l10n.designsGetDiamonds),
      );
    } else {
      action = FilledButton(
        onPressed: affordable ? onBuy : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(l10n.commonBuy)),
            const SizedBox(width: 8),
            _Price(currency: currency, cost: cost, price: price),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.commonCancel,
            onPressed: onBack,
            icon: const Icon(Icons.close_rounded, color: GridColors.textMuted),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: action,
            ),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 4 : 3;
        return GridView.count(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.72,
          children: children,
        );
      },
    );
  }
}

class _DesignCard extends StatelessWidget {
  const _DesignCard({
    super.key,
    required this.preview,
    required this.name,
    required this.background,
    required this.accent,
    required this.active,
    required this.onStage,
    required this.status,
    required this.onTap,
  });

  final Widget preview;
  final String name;
  final Color background;
  final Color accent;
  final bool active;

  /// Shown on the stage right now (equipped or previewed).
  final bool onStage;
  final Widget status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: onStage ? accent : GridColors.gridLine,
            width: onStage ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: FittedBox(
                child: Stack(
                  children: [
                    preview,
                    if (active)
                      PositionedDirectional(
                        top: 2,
                        end: 2,
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: accent,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            // A long name or a large system font shrinks rather than being
            // cut off: the card's height is fixed by the grid.
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  style: const TextStyle(
                    color: GridColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              width: double.infinity,
              child: FittedBox(fit: BoxFit.scaleDown, child: status),
            ),
          ],
        ),
      ),
    );
  }
}
