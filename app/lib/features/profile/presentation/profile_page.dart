import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../core/utils/format.dart';
import '../../../shared/widgets/mr_avatar.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_icon_button.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../domain/display_name.dart';
import '../domain/player_profile.dart';
import 'link_google_flow.dart';
import 'profile_controller.dart';

/// Profile tab. Achievements and Customize arrive with progression (M5).
class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Obx(() {
      final p = controller.session.profile.value;
      final user = controller.session.user.value;
      if (p == null) return const Center(child: CircularProgressIndicator());
      return ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MrSpace.s5,
          MrSpace.s4,
          MrSpace.s4,
          MrSpace.s6,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.profileTitle,
                  style: t.titleMd.copyWith(color: c.ink),
                ),
              ),
              CoinPill(coins: p.coins),
              MrIconButton(
                icon: Icons.settings_outlined,
                tooltip: l10n.settingsTooltip,
                onPressed: () => Get.toNamed<void>(AppRoutes.settings),
              ),
            ],
          ),
          const SizedBox(height: MrSpace.s4),
          Center(
            child: _AvatarWithBadge(
              avatar: p.avatar,
              tooltip: l10n.changeAvatarTooltip,
              onTap: () => _pickAvatar(context, p.avatar),
            ),
          ),
          const SizedBox(height: MrSpace.s4),
          if (controller.editingName.value)
            const _NameEditor()
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    p.displayName,
                    textAlign: TextAlign.center,
                    style: t.titleLg.copyWith(color: c.ink),
                  ),
                ),
                MrIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: l10n.editNameTooltip,
                  onPressed: controller.startEditing,
                ),
              ],
            ),
          const SizedBox(height: MrSpace.s5),
          XpBar(level: p.level, current: p.xp, total: xpForLevel(p.level)),
          if (user?.isGuest ?? false) ...[
            const SizedBox(height: MrSpace.s5),
            _GuestBanner(onLink: () => runLinkGoogle(context, controller)),
          ],
          const SizedBox(height: MrSpace.s6),
          Text(l10n.statsTitle, style: t.titleMd.copyWith(color: c.ink)),
          const SizedBox(height: MrSpace.s3),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: StatTile(
                    value: formatInt(p.stats.gamesPlayed),
                    label: l10n.statGamesPlayed,
                  ),
                ),
                const SizedBox(width: MrSpace.s2),
                Expanded(
                  child: StatTile(
                    value: formatInt(p.stats.wins),
                    label: l10n.statWins,
                  ),
                ),
                const SizedBox(width: MrSpace.s2),
                Expanded(
                  child: StatTile(
                    value: formatInt(p.stats.bestScore),
                    label: l10n.statBestScore,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: MrSpace.s2),
          Text(l10n.statsNote, style: t.caption.copyWith(color: c.inkMuted)),
        ],
      );
    });
  }

  Future<void> _pickAvatar(BuildContext context, AvatarKey current) async {
    final l10n = context.l10n;
    final c = context.mrColors;
    final picked = await showModalBottomSheet<AvatarKey>(
      context: context,
      backgroundColor: c.surface100,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MrSpace.s5,
          0,
          MrSpace.s5,
          MrSpace.s6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.avatarSheetTitle,
              style: ctx.mrText.titleLg.copyWith(color: c.ink),
            ),
            const SizedBox(height: MrSpace.s4),
            Wrap(
              spacing: MrSpace.s4,
              runSpacing: MrSpace.s4,
              alignment: WrapAlignment.center,
              children: [
                for (final a in AvatarKey.values)
                  Semantics(
                    button: true,
                    selected: a == current,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(ctx).pop(a),
                      child: MrAvatar(
                        avatar: a,
                        size: 72,
                        ring: a == current ? c.primary400 : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (picked == null || picked == current) return;
    final failure = await controller.setAvatar(picked);
    if (failure != null && context.mounted) {
      showMrToast(context, l10n.saveFailed, icon: Icons.error_outline_rounded);
    }
  }
}

class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({
    required this.avatar,
    required this.tooltip,
    required this.onTap,
  });

  final AvatarKey avatar;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Stack(
            children: [
              MrAvatar(avatar: avatar, size: 104, ring: c.primary400),
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.primary600,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.bgBase, width: 3),
                  ),
                  child: Icon(
                    Icons.palette_outlined,
                    size: 18,
                    color: c.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameEditor extends StatefulWidget {
  const _NameEditor();

  @override
  State<_NameEditor> createState() => _NameEditorState();
}

class _NameEditorState extends State<_NameEditor> {
  final _controller = TextEditingController();
  ProfileController get _c => Get.find<ProfileController>();

  @override
  void initState() {
    super.initState();
    _controller.text = _c.draftName.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final failure = await _c.saveName();
    if (failure != null && mounted) {
      showMrToast(context, l10n.saveFailed, icon: Icons.error_outline_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Obx(() {
      final valid = _c.draftValid;
      final length = DisplayName.normalize(_c.draftName.value).runes.length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: DisplayName.maxLength,
            onChanged: (v) => _c.draftName.value = v,
            onSubmitted: (_) => valid ? _save() : null,
            style: t.titleMd.copyWith(color: c.ink),
            decoration: InputDecoration(
              counterText: '',
              suffixText: '$length / ${DisplayName.maxLength}',
              suffixStyle: t.caption.copyWith(color: c.inkMuted),
              filled: true,
              fillColor: c.surface100,
              errorText: valid || _c.draftName.value.isEmpty
                  ? null
                  : l10n.nameInvalid,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(MrRadius.md),
                borderSide: BorderSide(color: c.primary400, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(MrRadius.md),
                borderSide: BorderSide(color: c.primary400, width: 2),
              ),
            ),
          ),
          const SizedBox(height: MrSpace.s2),
          Text(l10n.nameHelper, style: t.caption.copyWith(color: c.inkMuted)),
          const SizedBox(height: MrSpace.s3),
          Row(
            children: [
              Expanded(
                child: MrButton(
                  label: l10n.cancel,
                  variant: MrButtonVariant.secondary,
                  size: MrButtonSize.medium,
                  expand: true,
                  onPressed: _c.cancelEditing,
                ),
              ),
              const SizedBox(width: MrSpace.s3),
              Expanded(
                child: MrButton(
                  label: l10n.save,
                  size: MrButtonSize.medium,
                  expand: true,
                  onPressed: valid && !_c.saving.value ? _save : null,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}

class _GuestBanner extends StatelessWidget {
  const _GuestBanner({required this.onLink});

  final VoidCallback onLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Container(
      padding: const EdgeInsetsDirectional.all(MrSpace.s4),
      decoration: BoxDecoration(
        color: c.primaryTint,
        borderRadius: BorderRadius.circular(MrRadius.lg),
        border: Border.all(color: c.primary400),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.guestBannerTitle, style: t.titleMd.copyWith(color: c.ink)),
          const SizedBox(height: MrSpace.s1),
          Text(l10n.guestBannerBody, style: t.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: MrSpace.s3),
          Obx(
            () => MrButton(
              label: l10n.linkGoogle,
              icon: Icons.g_mobiledata_rounded,
              variant: MrButtonVariant.secondary,
              size: MrButtonSize.medium,
              expand: true,
              onPressed: Get.find<ProfileController>().linking.value
                  ? null
                  : onLink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Coin balance pill.
class CoinPill extends StatelessWidget {
  const CoinPill({required this.coins, super.key});

  final int coins;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return Container(
      height: 36,
      padding: const EdgeInsetsDirectional.fromSTEB(6, 0, MrSpace.s3, 0),
      decoration: BoxDecoration(
        color: c.surface200,
        borderRadius: BorderRadius.circular(MrRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(),
          const SizedBox(width: 6),
          Text(
            formatInt(coins),
            textDirection: TextDirection.ltr,
            style: context.mrText.button.copyWith(
              fontFamily: MrFonts.display,
              fontSize: 15,
              color: c.coin,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold coin glyph: filled disc with an inner ring.
class CoinIcon extends StatelessWidget {
  const CoinIcon({this.size = 22, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.coin, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Container(
        width: size * 0.55,
        height: size * 0.55,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: c.onAccent.withValues(alpha: 0.55),
            width: 2,
          ),
        ),
      ),
    );
  }
}
