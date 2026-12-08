@TestOn('browser')
library;

import 'package:chatview/chatview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// On web, Enter in the chat field sends, Shift+Enter does not, and Enter
/// while IME text is still being composed only confirms the composition.
///
/// The handler is gated on `kIsWeb`, so this only runs on a browser:
/// `flutter test --platform chrome test/features/web_enter_to_send_test.dart`
void main() {
  late List<String> sent;

  Future<TextField> mount(WidgetTester tester) async {
    sent = [];
    final controller = ChatController(
      initialMessageList: [],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.noData,
            featureActiveConfig: const FeatureActiveConfig(),
            onSendTap: (message, replyMessage, messageType) =>
                sent.add(message),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pump();
    return tester.widget<TextField>(find.byType(TextField));
  }

  testWidgets('Enter sends the typed text', (tester) async {
    final field = await mount(tester);
    field.controller!.text = 'hi';
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    // Let the send flow's short timer finish.
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(sent, ['hi']);
  });

  testWidgets('Enter on an empty or blank field sends nothing', (tester) async {
    final field = await mount(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    field.controller!.text = '   ';
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sent, isEmpty);
  });

  testWidgets('Shift+Enter does not send', (tester) async {
    final field = await mount(tester);
    field.controller!.text = 'hi';
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    expect(sent, isEmpty);
  });

  testWidgets('Enter while IME text is composing does not send', (
    tester,
  ) async {
    final field = await mount(tester);
    field.controller!.value = const TextEditingValue(
      text: 'こん',
      composing: TextRange(start: 0, end: 2),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sent, isEmpty);
  });

  testWidgets('Enter does nothing when the field is not focused', (
    tester,
  ) async {
    final field = await mount(tester);
    field.controller!.text = 'hi';
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(sent, isEmpty);
  });
}
