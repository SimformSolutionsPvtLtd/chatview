import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_input/chatui_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// `onMessageTyping` must follow edits only, and keep following when the text
/// controller is swapped.
void main() {
  const threshold = Duration(milliseconds: 500);

  Widget field(
    TextEditingController controller,
    List<TypeWriterStatus> statuses,
  ) =>
      MaterialApp(
        home: Scaffold(
          body: ChatUITextField(
            focusNode: FocusNode(),
            textEditingController: controller,
            onPressed: () {},
            onRecordingComplete: (_) {},
            onImageSelected: (_, __) {},
            sendMessageConfig: SendMessageConfiguration(
              textFieldConfig: TextFieldConfiguration(
                compositionThresholdTime: threshold,
                onMessageTyping: statuses.add,
              ),
            ),
          ),
        ),
      );

  testWidgets('moving the cursor without editing is not typing', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'hello');
    addTearDown(controller.dispose);
    final statuses = <TypeWriterStatus>[];
    await tester.pumpWidget(field(controller, statuses));

    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 5);
    await tester.pump(threshold * 2);

    expect(statuses, isEmpty);
  });

  testWidgets('an edit reports typing, then typed after the threshold', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final statuses = <TypeWriterStatus>[];
    await tester.pumpWidget(field(controller, statuses));

    controller.text = 'h';
    await tester.pump();
    expect(statuses, [TypeWriterStatus.typing]);

    await tester.pump(threshold * 2);
    expect(statuses, [TypeWriterStatus.typing, TypeWriterStatus.typed]);
  });

  testWidgets('a swapped controller is listened to, the old one is not', (
    tester,
  ) async {
    final first = TextEditingController();
    final second = TextEditingController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final statuses = <TypeWriterStatus>[];
    await tester.pumpWidget(field(first, statuses));
    await tester.pumpWidget(field(second, statuses));

    first.text = 'ignored';
    await tester.pump();
    expect(statuses, isEmpty);

    second.text = 'typed';
    await tester.pump();
    expect(statuses, [TypeWriterStatus.typing]);

    await tester.pump(threshold * 2);
  });
}
