import '../../../core/errors/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/inline_message.dart';
import '../domain/rooms_repository.dart';

/// Big letter boxes for a room code (display only).
class CodeBoxes extends StatelessWidget {
  const CodeBoxes({
    required this.code,
    this.length = 6,
    this.cursorAt,
    this.error = false,
    this.size = 48,
    super.key,
  });

  final String code;
  final int length;

  /// Index of the box showing the cursor, if any.
  final int? cursorAt;
  final bool error;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.mrColors;
    final t = context.mrText;
    // Codes are Latin and read left to right in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Flexible(
              child: AspectRatio(
                aspectRatio: 0.9,
                child: Container(
                  constraints: BoxConstraints(maxWidth: size),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == cursorAt ? c.primaryTint : c.surface100,
                    borderRadius: BorderRadius.circular(MrRadius.md),
                    border: Border.all(
                      color: error
                          ? c.error
                          : i == cursorAt
                          ? c.primary400
                          : c.borderStrong,
                      width: error || i == cursorAt ? 2 : 1.5,
                    ),
                  ),
                  child: i < code.length
                      ? Text(
                          code[i],
                          style: t.numeric.copyWith(fontSize: 26, color: c.ink),
                        )
                      : i == cursorAt
                      ? Container(width: 2, height: 22, color: c.secondary400)
                      : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Maps a room failure to the design's inline error.
class RoomErrorMessage extends StatelessWidget {
  const RoomErrorMessage({required this.failure, super.key});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, body) = switch (failure) {
      RejectedFailure(code: RoomErrorCodes.notFound) => (
        l10n.errNotFoundTitle,
        l10n.errNotFoundBody,
      ),
      RejectedFailure(code: RoomErrorCodes.full) => (
        l10n.errFullTitle,
        l10n.errFullBody,
      ),
      RejectedFailure(code: RoomErrorCodes.expired) => (
        l10n.errExpiredTitle,
        l10n.errExpiredBody,
      ),
      RejectedFailure(code: RoomErrorCodes.alreadyStarted) => (
        l10n.errStartedTitle,
        l10n.errStartedBody,
      ),
      NetworkFailure() => (l10n.loadErrorTitle, l10n.connectionErrorBody),
      _ => (l10n.loadErrorTitle, l10n.genericError),
    };
    return InlineMessage(
      title: title,
      body: body,
      tone: InlineMessageTone.error,
    );
  }
}
