import 'dart:async';

import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/display_name.dart';

/// Asks a new guest for a nickname once, right after their account is made.
class NamePromptListener extends StatefulWidget {
  const NamePromptListener({required this.child, super.key});

  final Widget child;

  @override
  State<NamePromptListener> createState() => _NamePromptListenerState();
}

class _NamePromptListenerState extends State<NamePromptListener> {
  late final Worker _worker;
  final _session = Get.find<SessionController>();

  @override
  void initState() {
    super.initState();
    _worker = ever<bool>(_session.askForName, (ask) {
      if (ask) WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    });
    if (_session.askForName.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  Future<void> _show() async {
    if (!mounted || !_session.askForName.value) return;
    _session.askForName.value = false;
    final current = _session.profile.value?.displayName ?? '';
    final c = context.mrColors;
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      backgroundColor: c.surface100,
      showDragHandle: true,
      builder: (_) => _NameSheet(initial: current),
    );
    if (name != null && name != current) {
      unawaited(_session.updateProfile(displayName: name));
    }
  }

  @override
  void dispose() {
    _worker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.initial});
  final String initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _input = TextEditingController();
  String _value = '';

  bool get _valid => DisplayName.isValid(DisplayName.normalize(_value));

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _save() {
    if (_valid) Navigator.of(context).pop(DisplayName.normalize(_value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MrSpace.s5,
        0,
        MrSpace.s5,
        MediaQuery.viewInsetsOf(context).bottom + MrSpace.s5,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.chooseNameTitle, style: t.titleLg.copyWith(color: c.ink)),
          const SizedBox(height: MrSpace.s1),
          Text(l10n.chooseNameBody, style: t.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: MrSpace.s4),
          TextField(
            controller: _input,
            autofocus: true,
            maxLength: DisplayName.maxLength,
            onChanged: (v) => setState(() => _value = v),
            onSubmitted: (_) => _save(),
            style: t.titleMd.copyWith(color: c.ink),
            decoration: InputDecoration(
              hintText: widget.initial,
              hintStyle: t.titleMd.copyWith(color: c.inkDisabled),
              counterText: '',
              errorText: _value.isEmpty || _valid ? null : l10n.nameInvalid,
              filled: true,
              fillColor: c.surface200,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(MrRadius.md),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: MrSpace.s1),
          Text(l10n.nameHelper, style: t.caption.copyWith(color: c.inkMuted)),
          const SizedBox(height: MrSpace.s4),
          MrButton(
            label: l10n.save,
            expand: true,
            onPressed: _valid ? _save : null,
          ),
          MrButton(
            label: l10n.later,
            variant: MrButtonVariant.ghost,
            size: MrButtonSize.medium,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
