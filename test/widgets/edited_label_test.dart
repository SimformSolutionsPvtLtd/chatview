import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/chat_bubble/chat_bubble_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// By default only `Message.editedAt` marks a message as edited. `updatedAt`
/// also changes for other updates, such as reactions.
void main() {
  final sentAt = DateTime(2026, 10, 1, 12);

  Message message(
    String id, {
    DateTime? updatedAt,
    DateTime? editedAt,
    MessageType messageType = MessageType.text,
  }) => Message(
    id: id,
    messageType: messageType,
    message: 'message $id',
    createdAt: sentAt,
    sentBy: '1',
    updatedAt: updatedAt,
    editedAt: editedAt,
  );

  Future<void> pumpChat(
    WidgetTester tester,
    List<Message> messages, {
    EditMessageCallback? onEditTap,
    MessageConfig? messageConfig,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: messages,
              scrollController: ScrollController(),
              currentUser: const ChatUser(id: '1', name: 'me'),
              otherUsers: const [ChatUser(id: '2', name: 'Alice')],
            ),
            chatViewState: ChatViewState.hasMessages,
            features: const ChatViewFeatures(enableMessageEditing: true),
            onEditTap: onEditTap,
            messageConfig: messageConfig,
          ),
        ),
      ),
    );
    // scrollToLastMessage leaves a short timer behind.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  ChatBubbleWidget bubble(WidgetTester tester, String id) => tester.widget(
    find.byWidgetPredicate((w) => w is ChatBubbleWidget && w.message.id == id),
  );

  testWidgets('a message with only updatedAt is not marked as edited', (
    tester,
  ) async {
    await pumpChat(tester, [message('a'), message('b', updatedAt: sentAt)]);
    expect(find.text('Edited'), findsNothing);
    expect(bubble(tester, 'a').isLastInGroup, isFalse);
    expect(bubble(tester, 'b').isFirstInGroup, isFalse);
  });

  testWidgets('a message with editedAt shows the label and starts a group', (
    tester,
  ) async {
    await pumpChat(tester, [message('a'), message('b', editedAt: sentAt)]);
    expect(find.text('Edited'), findsOneWidget);
    expect(bubble(tester, 'a').isLastInGroup, isTrue);
    expect(bubble(tester, 'b').isFirstInGroup, isTrue);
  });

  testWidgets('isMessageEdited marks messages without editedAt', (
    tester,
  ) async {
    await pumpChat(
      tester,
      [message('a'), message('b', updatedAt: sentAt)],
      messageConfig: MessageConfig(
        isMessageEdited: (message) => message.updatedAt != null,
      ),
    );
    expect(find.text('Edited'), findsOneWidget);
    expect(bubble(tester, 'a').isLastInGroup, isTrue);
    expect(bubble(tester, 'b').isFirstInGroup, isTrue);
  });

  testWidgets('isMessageEdited can hide the label of an edited message', (
    tester,
  ) async {
    await pumpChat(tester, [
      message('a'),
      message('b', editedAt: sentAt),
    ], messageConfig: MessageConfig(isMessageEdited: (_) => false));
    expect(find.text('Edited'), findsNothing);
    expect(bubble(tester, 'a').isLastInGroup, isFalse);
    expect(bubble(tester, 'b').isFirstInGroup, isFalse);
  });

  testWidgets('a message that is not text has no label and keeps its group', (
    tester,
  ) async {
    await pumpChat(
      tester,
      [
        message('a'),
        message('b', editedAt: sentAt, messageType: MessageType.custom),
      ],
      messageConfig: MessageConfig(
        customMessageBuilder: (message) => Text(message.message),
      ),
    );
    expect(find.text('Edited'), findsNothing);
    expect(bubble(tester, 'a').isLastInGroup, isFalse);
    expect(bubble(tester, 'b').isFirstInGroup, isFalse);
  });

  testWidgets('editing a message sets editedAt and keeps updatedAt', (
    tester,
  ) async {
    Message? updated;
    await pumpChat(tester, [
      message('a', updatedAt: sentAt),
    ], onEditTap: (_, message) => updated = message);
    await tester.longPress(find.text('message a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'new text');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(updated?.message, 'new text');
    expect(updated?.editedAt, isNotNull);
    expect(updated?.updatedAt, sentAt);
  });
}
