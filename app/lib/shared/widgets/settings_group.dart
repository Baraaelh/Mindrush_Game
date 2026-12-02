import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

/// Section title + rounded group of rows (design "Settings list").
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: MrSpace.s1,
            top: MrSpace.s6,
            bottom: MrSpace.s2,
          ),
          child: Text(
            title.toUpperCase(),
            style: t.overline.copyWith(color: c.inkMuted),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.surface100,
            borderRadius: BorderRadius.circular(MrRadius.lg),
            border: Border.all(color: c.borderSubtle),
          ),
          child: Column(
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0) Divider(height: 1, color: c.borderSubtle),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One row: icon box, title, optional value/trailing, chevron when tappable.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.destructive = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final fg = destructive ? c.error : c.ink;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: MrSpace.s4,
            vertical: MrSpace.s2,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: destructive ? c.errorTint : c.surface200,
                  borderRadius: BorderRadius.circular(MrRadius.sm),
                ),
                child: Icon(
                  icon,
                  size: MrSize.iconMd,
                  color: destructive ? c.error : c.inkMuted,
                ),
              ),
              const SizedBox(width: MrSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.body.copyWith(
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: t.caption.copyWith(color: c.inkMuted),
                      ),
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: MrSpace.s2),
                Flexible(
                  child: Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.body.copyWith(color: c.inkMuted),
                  ),
                ),
              ],
              ?trailing,
              if (onTap != null && trailing == null)
                Icon(
                  rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: c.inkMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Switch row.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    return MergeSemantics(
      child: SettingsRow(
        icon: icon,
        title: title,
        onTap: () => onChanged(!value),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: c.primary600,
          activeThumbColor: c.onPrimary,
          inactiveTrackColor: c.surface300,
          inactiveThumbColor: c.inkMuted,
        ),
      ),
    );
  }
}
