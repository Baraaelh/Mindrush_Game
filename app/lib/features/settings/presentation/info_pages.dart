import '../../../core/config/app_links.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_page.dart';
import '../../../shared/widgets/mr_toast.dart';
import '../../../shared/widgets/settings_group.dart';
import 'settings_page.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    Widget item(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsetsDirectional.all(MrSpace.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: MrSize.iconMd, color: c.primary300),
          const SizedBox(width: MrSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.body.copyWith(
                    color: c.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(body, style: t.caption.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
        ],
      ),
    );
    Future<void> open(String url) async {
      if (!await AppLinks.open(url) && context.mounted) {
        showMrToast(context, l10n.linkFailed, icon: Icons.link_off_rounded);
      }
    }

    return MrPage(
      title: l10n.privacy,
      children: [
        SettingsGroup(
          title: l10n.privacyWhatWeStore,
          children: [
            item(
              Icons.person_outline_rounded,
              l10n.privacyProfileTitle,
              l10n.privacyProfileBody,
            ),
            item(
              Icons.emoji_events_outlined,
              l10n.privacyActivityTitle,
              l10n.privacyActivityBody,
            ),
            item(
              Icons.g_mobiledata_rounded,
              l10n.privacyGoogleTitle,
              l10n.privacyGoogleBody,
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.privacyDocuments,
          children: [
            SettingsRow(
              icon: Icons.shield_outlined,
              title: l10n.privacyPolicy,
              onTap: () => open(AppLinks.privacy),
              trailing: Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: c.inkMuted,
              ),
            ),
            SettingsRow(
              icon: Icons.info_outline_rounded,
              title: l10n.termsOfService,
              onTap: () => open(AppLinks.terms),
              trailing: Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: c.inkMuted,
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.privacyYourData,
          children: [
            SettingsRow(
              icon: Icons.delete_outline_rounded,
              title: l10n.deleteAccountAndData,
              destructive: true,
              onTap: () => confirmDeleteAccount(context),
            ),
          ],
        ),
      ],
    );
  }
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final faqs = [
      (l10n.faqRoomQ, l10n.faqRoomA),
      (l10n.faqCoinsQ, l10n.faqCoinsA),
      (l10n.faqOfflineQ, l10n.faqOfflineA),
      (l10n.faqProgressQ, l10n.faqProgressA),
    ];
    return MrPage(
      title: l10n.helpSupport,
      children: [
        SettingsGroup(
          title: l10n.helpCommon,
          children: [
            for (final (q, a) in faqs)
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(
                    q,
                    style: t.body.copyWith(
                      color: c.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  iconColor: c.inkMuted,
                  collapsedIconColor: c.inkMuted,
                  childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                    MrSpace.s4,
                    0,
                    MrSpace.s4,
                    MrSpace.s4,
                  ),
                  expandedAlignment: AlignmentDirectional.centerStart,
                  children: [
                    Text(a, style: t.body.copyWith(color: c.inkMuted)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: MrSpace.s5),
        Container(
          padding: const EdgeInsetsDirectional.all(MrSpace.s5),
          decoration: BoxDecoration(
            color: c.surface100,
            borderRadius: BorderRadius.circular(MrRadius.lg),
            border: Border.all(color: c.borderSubtle),
          ),
          child: Column(
            children: [
              Icon(Icons.help_outline_rounded, color: c.primary300),
              const SizedBox(height: MrSpace.s2),
              Text(l10n.stillNeedHelp, style: t.titleMd.copyWith(color: c.ink)),
              const SizedBox(height: MrSpace.s1),
              Text(
                l10n.helpReplyTime,
                style: t.caption.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: MrSpace.s3),
              MrButton(
                label: l10n.contactSupport,
                variant: MrButtonVariant.secondary,
                size: MrButtonSize.medium,
                onPressed: () async {
                  final ok = await AppLinks.emailSupport('MindRush support');
                  if (!ok && context.mounted) {
                    showMrToast(
                      context,
                      l10n.emailUs(AppLinks.supportEmail),
                      icon: Icons.mail_outline_rounded,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
