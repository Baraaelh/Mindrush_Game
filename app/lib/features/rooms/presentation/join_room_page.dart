import 'package:get/get.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/material.dart';
import '../../../shared/widgets/mr_button.dart';
import '../../../shared/widgets/mr_page.dart';
import 'join_room_controller.dart';
import 'room_widgets.dart';

class JoinRoomPage extends StatefulWidget {
  const JoinRoomPage({super.key});

  @override
  State<JoinRoomPage> createState() => _JoinRoomPageState();
}

class _JoinRoomPageState extends State<JoinRoomPage> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  JoinRoomController get _c => Get.find<JoinRoomController>();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _c.setCode(v);
    if (_input.text != _c.code.value) {
      _input.value = TextEditingValue(
        text: _c.code.value,
        selection: TextSelection.collapsed(offset: _c.code.value.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mrColors;
    final t = context.mrText;
    return MrPage(
      title: l10n.joinRoomTitle,
      children: [
        const SizedBox(height: MrSpace.s3),
        Text(l10n.enterRoomCode, style: t.titleLg.copyWith(color: c.ink)),
        const SizedBox(height: MrSpace.s1),
        Text(l10n.enterRoomCodeBody, style: t.body.copyWith(color: c.inkMuted)),
        const SizedBox(height: MrSpace.s5),
        Obx(() {
          final code = _c.code.value;
          final failure = _c.failure.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // One real text field (keyboard, paste, accessibility) drawn
              // as six boxes.
              Stack(
                children: [
                  GestureDetector(
                    onTap: () => _focus.requestFocus(),
                    child: CodeBoxes(
                      code: code,
                      cursorAt: code.length < JoinRoomController.codeLength
                          ? code.length
                          : null,
                      error: failure != null,
                    ),
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _input,
                        focusNode: _focus,
                        autofocus: true,
                        textCapitalization: TextCapitalization.characters,
                        autocorrect: false,
                        enableSuggestions: false,
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.go,
                        onChanged: _onChanged,
                        onSubmitted: (_) => _c.join(),
                        decoration: InputDecoration(
                          labelText: l10n.roomCodeField,
                          counterText: '',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (failure != null) ...[
                const SizedBox(height: MrSpace.s4),
                RoomErrorMessage(failure: failure),
              ],
              const SizedBox(height: MrSpace.s6),
              MrButton(
                label: _c.joining.value ? l10n.joining : l10n.joinButton,
                expand: true,
                glow: _c.complete && !_c.joining.value,
                onPressed: _c.complete && !_c.joining.value ? _c.join : null,
              ),
            ],
          );
        }),
      ],
    );
  }
}
