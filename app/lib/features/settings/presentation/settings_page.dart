import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_page.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../../shared/widgets/settings_group.dart';
import '../../profile/presentation/link_google_flow.dart';
import '../../profile/presentation/profile_controller.dart';
import 'settings_controller.dart';

const _languageNames = {'en': 'English', 'ar': 'العربية'};

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final s = controller.settings;
    return MrPage(
      title: l10n.settingsTitle,
      children: [
        Obx(
          () => SettingsGroup(
            title: l10n.settingsGame,
            children: [
              SettingsSwitchRow(
                icon: Icons.volume_up_outlined,
                title: l10n.soundEffects,
                value: s.soundEnabled.value,
                onChanged: (v) => s.setSound(enabled: v),
              ),
              SettingsSwitchRow(
                icon: Icons.music_note_outlined,
                title: l10n.music,
                value: s.musicEnabled.value,
                onChanged: (v) => s.setMusic(enabled: v),
              ),
              SettingsSwitchRow(
                icon: Icons.vibration_rounded,
                title: l10n.haptics,
                value: s.hapticsEnabled.value,
                onChanged: (v) => s.setHaptics(enabled: v),
              ),
            ],
          ),
        ),
        Obx(
          () => SettingsGroup(
            title: l10n.settingsGeneral,
            children: [
              SettingsRow(
                icon: Icons.language_rounded,
                title: l10n.language,
                value: _languageNames[s.locale.value.languageCode],
                onTap: () => _pickLanguage(context),
              ),
              SettingsRow(
                icon: Icons.shield_outlined,
                title: l10n.privacy,
                onTap: () => Get.toNamed<void>(AppRoutes.privacy),
              ),
              SettingsRow(
                icon: Icons.help_outline_rounded,
                title: l10n.helpSupport,
                onTap: () => Get.toNamed<void>(AppRoutes.help),
              ),
            ],
          ),
        ),
        Obx(() {
          final user = controller.session.user.value;
          final guest = user?.isGuest ?? true;
          return SettingsGroup(
            title: l10n.settingsAccount,
            children: [
              if (guest)
                SettingsRow(
                  icon: Icons.person_outline_rounded,
                  title: l10n.guestAccount,
                  subtitle: l10n.guestBannerBody,
                  trailing: MrButton(
                    label: l10n.linkShort,
                    size: MrButtonSize.small,
                    variant: MrButtonVariant.secondary,
                    onPressed: () =>
                        runLinkGoogle(context, Get.find<ProfileController>()),
                  ),
                )
              else
                SettingsRow(
                  icon: Icons.g_mobiledata_rounded,
                  title: l10n.signedInWithGoogle,
                  value: user?.email,
                ),
              SettingsRow(
                icon: Icons.logout_rounded,
                title: l10n.signOut,
                onTap: controller.busy.value
                    ? null
                    : () => _signOut(context, guest),
              ),
              SettingsRow(
                icon: Icons.delete_outline_rounded,
                title: l10n.deleteAccount,
                destructive: true,
                onTap: controller.busy.value
                    ? null
                    : () => confirmDeleteAccount(context),
              ),
            ],
          );
        }),
        if (controller.version.isNotEmpty) ...[
          const SizedBox(height: MrSpace.s5),
          Text(
            l10n.versionLabel(controller.version),
            textAlign: TextAlign.center,
            style: t.caption.copyWith(color: c.inkMuted),
          ),
        ],
        if (kDebugMode) ...[
          const SizedBox(height: MrSpace.s3),
          MrButton(
            label: l10n.openGallery,
            variant: MrButtonVariant.ghost,
            icon: Icons.widgets_outlined,
            onPressed: () => Get.toNamed<void>(AppRoutes.gallery),
          ),
        ],
      ],
    );
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    var selected = controller.settings.locale.value.languageCode;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: c.surface100,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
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
              Text(l10n.language, style: t.titleLg.copyWith(color: c.ink)),
              const SizedBox(height: MrSpace.s1),
              Text(
                l10n.languageSheetBody,
                style: t.body.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: MrSpace.s4),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(MrRadius.md),
                  border: Border.all(color: c.borderSubtle),
                ),
                child: RadioGroup<String>(
                  groupValue: selected,
                  onChanged: (v) => setState(() => selected = v ?? selected),
                  child: Column(
                    children: [
                      for (final e in _languageNames.entries)
                        RadioListTile<String>(
                          value: e.key,
                          activeColor: c.primary400,
                          controlAffinity: ListTileControlAffinity.trailing,
                          title: Text(
                            e.value,
                            // Each name in its own script and direction.
                            textDirection: e.key == 'ar'
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: t.body.copyWith(
                              color: c.ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: MrSpace.s4),
              MrButton(
                label: l10n.done,
                expand: true,
                onPressed: () => Navigator.of(ctx).pop(selected),
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) controller.settings.setLocale(Locale(chosen));
  }

  Future<void> _signOut(BuildContext context, bool guest) async {
    final l10n = context.l10n;
    if (guest) {
      final ok = await showMrConfirm(
        context,
        title: l10n.guestSignOutTitle,
        body: l10n.guestSignOutBody,
        confirm: l10n.signOut,
        cancel: l10n.cancel,
        destructive: true,
        icon: Icons.logout_rounded,
      );
      if (!ok) return;
    }
    final done = await controller.signOut();
    if (!done && context.mounted) {
      showMrToast(
        context,
        l10n.genericError,
        icon: Icons.error_outline_rounded,
      );
    }
  }
}

/// Delete-account confirmation, shared with the Privacy page.
Future<void> confirmDeleteAccount(BuildContext context) async {
  final l10n = context.l10n;
  final controller = Get.find<SettingsController>();
  final ok = await showMrConfirm(
    context,
    title: l10n.deleteTitle,
    body: l10n.deleteBody,
    confirm: l10n.deleteAccount,
    cancel: l10n.keepAccount,
    destructive: true,
    icon: Icons.delete_outline_rounded,
  );
  if (!ok) return;
  final outcome = await controller.deleteAccount();
  if (outcome == DeleteOutcome.failed && context.mounted) {
    showMrToast(context, l10n.genericError, icon: Icons.error_outline_rounded);
  }
}
