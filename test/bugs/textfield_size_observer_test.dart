import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_inherited_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Many size changes in one frame must queue a single measurement of the text
/// field, not one per change.
void main() {
  testWidgets('size changes in one frame measure the text field once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: [
                Message(
                  id: '0',
                  message: 'hello',
                  createdAt: DateTime(2026, 10, 1, 12),
                  sentBy: '2',
                ),
              ],
              scrollController: ScrollController(),
              currentUser: ChatUser(id: '1', name: 'me'),
              otherUsers: [ChatUser(id: '2', name: 'other')],
            ),
            chatViewState: ChatViewState.hasMessages,
          ),
        ),
      ),
    );
    // The chat scrolls to the last message on a 300ms timer at startup.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final notifier = ChatViewInheritedWidget.of(
      tester.element(find.byType(SizeChangedLayoutNotifier).first),
    )!.chatTextFieldHeight;

    // A measurement writes the real height. Knock the value back to a marker
    // after each one, so the next measurement is a visible change.
    const marker = 1.0;
    var measurements = 0;
    void onChange() {
      if (notifier.value == marker) return;
      measurements++;
      notifier.value = marker;
    }

    notifier.value = marker;
    notifier.addListener(onChange);
    addTearDown(() => notifier.removeListener(onChange));

    final notifierContext = tester.element(
      find.byType(SizeChangedLayoutNotifier).first,
    );
    for (var i = 0; i < 5; i++) {
      SizeChangedLayoutNotification().dispatch(notifierContext);
    }
    await tester.pump();

    expect(measurements, 1);
  });
}
