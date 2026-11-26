import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_list/end_message_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ChatController _controller(List<Message> messages) => ChatController(
      initialMessageList: messages,
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );

List<Message> _messages(int count) => [
      for (var i = 0; i < count; i++)
        Message(
          id: '$i',
          message: 'm$i',
          createdAt: DateTime(2026, 10, 1, 12, i * 5),
          sentBy: '2',
        ),
    ];

Widget _chat(
  ChatController controller, {
  SendMessageConfiguration sendMessageConfig = const SendMessageConfiguration(),
}) =>
    MaterialApp(
      home: Scaffold(
        body: ChatView(
          chatController: controller,
          chatViewState: ChatViewState.hasMessages,
          replySuggestionsConfig: const ReplySuggestionsConfig(),
          sendMessageConfig: sendMessageConfig,
        ),
      ),
    );

void main() {
  testWidgets('deleting the newest message keeps the footer mounted',
      (tester) async {
    final controller = _controller(_messages(3));
    await tester.pumpWidget(_chat(controller));
    await tester.pumpAndSettle();
    final footer = tester.state(find.byType(EndMessageFooter));

    controller.replaceMessageList(_messages(2));
    await tester.pumpAndSettle();

    expect(tester.state(find.byType(EndMessageFooter)), same(footer));
    await tester.pump(const Duration(seconds: 1)); // library's 300ms timer
  });
}
