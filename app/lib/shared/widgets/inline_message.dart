import '../../core/theme/app_theme.dart';
import '../../core/ui/material.dart';

enum InlineMessageTone { info, error }

/// Info / error box (design "Inline message").
class InlineMessage extends StatelessWidget {
  const InlineMessage({
    required this.title,
    required this.body,
    this.tone = InlineMessageTone.info,
    super.key,
  });

  final String title;
  final String body;
  final InlineMessageTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    final error = tone == InlineMessageTone.error;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.all(MrSpace.s4),
        decoration: BoxDecoration(
          color: error ? c.errorTint : c.surface200,
          borderRadius: BorderRadius.circular(MrRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.info_outline_rounded,
              size: MrSize.iconMd,
              color: error ? c.error : c.inkMuted,
            ),
            const SizedBox(width: MrSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: t.label.copyWith(color: error ? c.error : c.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: t.caption.copyWith(color: c.inkMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
