import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/chat_bubble/chat_bubble_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// `MessageGroupingConfig.threshold` decides whether two messages of one
/// sender, 90 seconds apart, share a group.
void main() {
  Future<bool> grouped(WidgetTester tester, ChatBubbleConfig? config) async {
    final today = DateTime.now();
    Message at(String id, int second) => Message(
      id: id,
      message: 'message $id',
      createdAt: DateTime(today.year, today.month, today.day, 0, 1, second),
      sentBy: '2',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: [at('a', 0), at('b', 90)],
              scrollController: ScrollController(),
              currentUser: ChatUser(id: '1', name: 'me'),
              otherUsers: [ChatUser(id: '2', name: 'other')],
            ),
            chatViewState: ChatViewState.hasMessages,
            features: const ChatViewFeatures(enableTextField: false),
            chatBubbleConfig: config,
          ),
        ),
      ),
    );
    // scrollToLastMessage leaves a short timer behind.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    final older = tester.widget<ChatBubbleWidget>(
      find.byWidgetPredicate(
        (w) => w is ChatBubbleWidget && w.message.id == 'a',
      ),
    );
    return !older.isLastInGroup;
  }

  testWidgets('the default 1 minute threshold splits them', (tester) async {
    expect(await grouped(tester, null), isFalse);
  });

  testWidgets('a 2 minute threshold groups them', (tester) async {
    expect(
      await grouped(
        tester,
        const ChatBubbleConfig(
          messageGroupingConfig: MessageGroupingConfig(
            threshold: Duration(minutes: 2),
          ),
        ),
      ),
      isTrue,
    );
  });
}
