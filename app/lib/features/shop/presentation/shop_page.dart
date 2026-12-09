import 'package:get/get.dart';

import '../../../core/audio/audio_controller.dart';
import '../../../core/audio/sounds.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/mr_segmented_control.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../profile/presentation/profile_page.dart' show CoinIcon, CoinPill;
import '../domain/cosmetics.dart';
import 'shop_controller.dart';

String cosmeticName(AppLocalizations l10n, ShopItem item) =>
    switch (item.kind) {
      CosmeticKind.avatar => l10n.avatarName(item.key),
      CosmeticKind.frame => l10n.frameName(item.key),
    };

/// Shop and customization: avatars and frames, bought with coins.
class ShopPage extends GetView<ShopController> {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          final p = controller.profile;
          if (p == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = controller.items;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  MrSpace.s4,
                  MrSpace.s2,
                  MrSpace.s5,
                  0,
                ),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        MrIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: l10n.backTooltip,
                          mirrorInRtl: true,
                          onPressed: () => Get.back<void>(),
                        ),
                        const SizedBox(width: MrSpace.s2),
                        Expanded(
                          child: Text(
                            l10n.shopTitle,
                            style: t.titleMd.copyWith(color: c.ink),
                          ),
                        ),
                        CoinPill(coins: p.coins),
                      ],
                    ),
                    const SizedBox(height: MrSpace.s4),
                    const _Preview(),
                    const SizedBox(height: MrSpace.s5),
                    MrSegmentedControl<CosmeticKind>(
                      segments: [
                        MrSegment(
                          value: CosmeticKind.avatar,
                          label: l10n.shopAvatars,
                        ),
                        MrSegment(
                          value: CosmeticKind.frame,
                          label: l10n.shopFrames,
                        ),
                      ],
                      selected: controller.tab.value,
                      onChanged: controller.selectTab,
                    ),
                    const SizedBox(height: MrSpace.s4),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  MrSpace.s5,
                  0,
                  MrSpace.s5,
                  MrSpace.s8,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 140,
                    mainAxisSpacing: MrSpace.s3,
                    crossAxisSpacing: MrSpace.s3,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _ItemTile(item: items[i]),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _Preview extends GetView<ShopController> {
  const _Preview();

  @override
  Widget build(BuildContext context) => Obx(() => _build(context));

  Widget _build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final item = controller.selected.value;
    final String title;
    final String subtitle;
    final Widget action;
    if (item == null) {
      title = l10n.shopYourLook;
      subtitle = l10n.shopPickHint;
      action = const SizedBox.shrink();
    } else {
      title = cosmeticName(l10n, item);
      final busy = controller.busy.value;
      if (controller.isEquipped(item)) {
        subtitle = l10n.shopEquipped;
        action = MrButton(
          key: const Key('shop-action'),
          label: l10n.shopEquipped,
          icon: Icons.check_rounded,
          variant: MrButtonVariant.secondary,
          expand: true,
          onPressed: null,
        );
      } else if (controller.owns(item)) {
        subtitle = item.price == 0 ? l10n.shopFree : l10n.shopOwned;
        action = MrButton(
          key: const Key('shop-action'),
          label: l10n.shopEquip,
          expand: true,
          onPressed: busy ? null : () => _equip(context, item),
        );
      } else if (controller.canAfford(item)) {
        subtitle = l10n.shopPrice(formatInt(item.price));
        action = MrButton(
          key: const Key('shop-action'),
          label: l10n.shopBuyFor(formatInt(item.price)),
          icon: Icons.lock_open_rounded,
          expand: true,
          glow: true,
          onPressed: busy ? null : () => _buy(context, item),
        );
      } else {
        final missing = item.price - (controller.profile?.coins ?? 0);
        subtitle = l10n.shopPrice(formatInt(item.price));
        action = MrButton(
          key: const Key('shop-action'),
          label: l10n.shopNeedMore(formatInt(missing)),
          variant: MrButtonVariant.secondary,
          expand: true,
          onPressed: null,
        );
      }
    }
    return Container(
      padding: const EdgeInsets.all(MrSpace.s5),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(MrRadius.lg),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        children: [
          MrAvatar(
            key: const Key('shop-preview'),
            avatar: controller.previewAvatar,
            frame: controller.previewFrame,
            size: 112,
          ),
          const SizedBox(height: MrSpace.s3),
          Text(title, style: t.titleMd.copyWith(color: c.ink)),
          const SizedBox(height: 2),
          Text(subtitle, style: t.caption.copyWith(color: c.inkMuted)),
          if (item != null) ...[const SizedBox(height: MrSpace.s4), action],
        ],
      ),
    );
  }

  Future<void> _equip(BuildContext context, ShopItem item) async {
    final r = await controller.equip(item);
    if (r is Err && context.mounted) {
      showMrToast(
        context,
        context.l10n.saveFailed,
        icon: Icons.error_outline_rounded,
      );
    }
  }

  Future<void> _buy(BuildContext context, ShopItem item) async {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final name = cosmeticName(l10n, item);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface100,
        title: Text(
          l10n.shopConfirmTitle(name),
          style: t.titleMd.copyWith(color: c.ink),
        ),
        content: Text(
          l10n.shopConfirmBody(formatInt(item.price)),
          style: t.body.copyWith(color: c.inkMuted),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actions: [
          MrButton(
            label: l10n.quitCancel,
            variant: MrButtonVariant.ghost,
            size: MrButtonSize.medium,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          MrButton(
            key: const Key('shop-confirm'),
            label: l10n.shopBuy,
            size: MrButtonSize.medium,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !context.mounted) return;
    final r = await controller.buy(item);
    if (!context.mounted) return;
    switch (r) {
      case Ok():
        Sounds.play(Sfx.purchase);
        showMrToast(
          context,
          l10n.shopUnlocked(name),
          icon: Icons.auto_awesome_rounded,
        );
      case Err(failure: NetworkFailure()):
        showMrToast(context, l10n.shopOffline, icon: Icons.wifi_off_rounded);
      case Err():
        showMrToast(
          context,
          l10n.shopFailed,
          icon: Icons.error_outline_rounded,
        );
    }
  }
}

class _ItemTile extends GetView<ShopController> {
  const _ItemTile({required this.item});

  final ShopItem item;

  @override
  Widget build(BuildContext context) => Obx(() => _build(context));

  Widget _build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final p = controller.profile!;
    final selected = controller.selected.value == item;
    final equipped = controller.isEquipped(item);
    final owned = controller.owns(item);
    final Widget label;
    if (equipped) {
      label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 14, color: c.success),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              l10n.shopEquipped,
              overflow: TextOverflow.ellipsis,
              style: t.caption.copyWith(color: c.success),
            ),
          ),
        ],
      );
    } else if (owned) {
      label = Text(
        item.price == 0 ? l10n.shopFree : l10n.shopOwned,
        style: t.caption.copyWith(color: c.inkMuted),
      );
    } else {
      label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(size: 14),
          const SizedBox(width: 4),
          Text(
            formatInt(item.price),
            textDirection: TextDirection.ltr,
            style: t.label.copyWith(
              fontFamily: MrFonts.display,
              color: controller.canAfford(item) ? c.coin : c.inkMuted,
            ),
          ),
        ],
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      label: cosmeticName(l10n, item),
      child: Material(
        color: selected ? c.primaryTint : c.surface100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MrRadius.md),
          side: BorderSide(
            color: selected ? c.primary400 : c.borderSubtle,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('shop-item-${item.id}'),
          onTap: () => controller.select(item),
          child: Padding(
            padding: const EdgeInsets.all(MrSpace.s2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    MrAvatar(
                      avatar: item.avatar ?? p.avatar,
                      frame: item.frame ?? FrameKey.none,
                      size: 64,
                    ),
                    if (!owned)
                      PositionedDirectional(
                        end: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: c.surface300,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.lock_rounded,
                            size: 12,
                            color: c.inkMuted,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: MrSpace.s2),
                Text(
                  cosmeticName(l10n, item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.label.copyWith(color: c.ink),
                ),
                const SizedBox(height: 2),
                label,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
