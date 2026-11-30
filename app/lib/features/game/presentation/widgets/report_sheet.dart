import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/material.dart';
import '../../../../shared/widgets/mr_button.dart';
import '../../domain/repositories/report_repository.dart';

/// Bottom sheet that returns the chosen reason and note, or null if closed.
Future<({ReportReason reason, String? note})?> showReportSheet(
  BuildContext context,
) {
  final c = context.mrColors;
  return showModalBottomSheet<({ReportReason reason, String? note})>(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.surface100,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(MrRadius.xl)),
    ),
    builder: (_) => const _ReportSheet(),
  );
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet();

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  ReportReason _reason = ReportReason.wrongAnswer;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    final labels = {
      ReportReason.wrongAnswer: l10n.reportReasonWrongAnswer,
      ReportReason.unclear: l10n.reportReasonUnclear,
      ReportReason.typo: l10n.reportReasonTypo,
      ReportReason.offensive: l10n.reportReasonOffensive,
      ReportReason.other: l10n.reportReasonOther,
    };

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MrSpace.s5,
        0,
        MrSpace.s5,
        MediaQuery.viewInsetsOf(context).bottom + MrSpace.s5,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.reportTitle, style: t.titleLg.copyWith(color: c.ink)),
            const SizedBox(height: MrSpace.s1),
            Text(l10n.reportBody, style: t.body.copyWith(color: c.inkMuted)),
            const SizedBox(height: MrSpace.s4),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(MrRadius.md),
                border: Border.all(color: c.borderSubtle),
              ),
              child: RadioGroup<ReportReason>(
                groupValue: _reason,
                onChanged: (r) => setState(() => _reason = r ?? _reason),
                child: Column(
                  children: [
                    for (final (i, e) in labels.entries.indexed) ...[
                      if (i > 0) Divider(height: 1, color: c.borderSubtle),
                      RadioListTile<ReportReason>(
                        value: e.key,
                        activeColor: c.primary400,
                        controlAffinity: ListTileControlAffinity.trailing,
                        title: Text(
                          e.value,
                          style: t.body.copyWith(
                            color: c.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: MrSpace.s3),
            TextField(
              controller: _note,
              maxLength: 280,
              style: t.body.copyWith(color: c.ink),
              decoration: InputDecoration(
                hintText: l10n.reportNoteHint,
                hintStyle: t.body.copyWith(color: c.inkMuted),
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(MrRadius.md),
                  borderSide: BorderSide(color: c.borderStrong),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(MrRadius.md),
                  borderSide: BorderSide(color: c.borderStrong),
                ),
              ),
            ),
            const SizedBox(height: MrSpace.s3),
            MrButton(
              label: l10n.reportSend,
              icon: Icons.flag_outlined,
              expand: true,
              onPressed: () {
                final note = _note.text.trim();
                Navigator.of(context)
                    .pop((reason: _reason, note: note.isEmpty ? null : note));
              },
            ),
          ],
        ),
      ),
    );
  }
}
