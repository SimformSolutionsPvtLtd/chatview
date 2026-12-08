import 'package:chatview/chatview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Turning swipe-to-see-time off must not break the chat list.
void main() {
  testWidgets('swipe to see time disabled still shows messages', (
    tester,
  ) async {
    final controller = ChatController(
      initialMessageList: [
        Message(
          id: '1',
          message: 'hello',
          createdAt: DateTime(2026, 11, 18),
          sentBy: '1',
        ),
      ],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            featureActiveConfig: const FeatureActiveConfig(
              enableSwipeToSeeTime: false,
              enableTextField: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Let the 300ms scroll-to-last-message timer finish.
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('tapping the message list calls onChatListTap', (tester) async {
    final controller = ChatController(
      initialMessageList: [
        Message(
          id: '1',
          message: 'hello',
          createdAt: DateTime(2026, 11, 18),
          sentBy: '1',
        ),
      ],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            onChatListTap: () => taps++,
            featureActiveConfig: const FeatureActiveConfig(
              enableTextField: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('hello'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(taps, 1);
  });
}
