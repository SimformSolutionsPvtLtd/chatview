import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_status/message_last_seen_ago.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Message _outgoing(String id, {MessageStatus status = MessageStatus.read}) =>
    Message(
      id: id,
      message: 'message $id',
      createdAt: DateTime(2026, 11, 18).add(Duration(minutes: int.parse(id))),
      sentBy: '1', // the current user
      status: status,
    );

Future<ChatController> _mount(
  WidgetTester tester,
  List<Message> messages, {
  bool lastSeenVisible = true,
}) async {
  tester.view
    ..physicalSize = const Size(720, 2400)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final controller = ChatController(
    initialMessageList: messages,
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
          featureActiveConfig: FeatureActiveConfig(
            enableTextField: false,
            lastSeenAgoBuilderVisibility: lastSeenVisible,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  return controller;
}

/// The "Seen" label shows under the newest message, once it is read.
void main() {
  testWidgets('shows under the newest message when it is read', (tester) async {
    await _mount(tester, [_outgoing('1'), _outgoing('2')]);

    expect(find.byType(MessageLastSeenAgo), findsOneWidget);
  });

  testWidgets('does not show while the message is not read yet', (
    tester,
  ) async {
    await _mount(tester, [
      _outgoing('1'),
      _outgoing('2', status: MessageStatus.delivered),
    ]);

    expect(find.byType(MessageLastSeenAgo), findsNothing);
  });

  testWidgets('does not show when it is switched off', (tester) async {
    await _mount(tester, [
      _outgoing('1'),
      _outgoing('2'),
    ], lastSeenVisible: false);

    expect(find.byType(MessageLastSeenAgo), findsNothing);
  });

  testWidgets('appears when the newest message becomes read', (tester) async {
    final messages = [
      _outgoing('1'),
      _outgoing('2', status: MessageStatus.delivered),
    ];
    await _mount(tester, messages);
    expect(find.byType(MessageLastSeenAgo), findsNothing);

    messages.last.setStatus = MessageStatus.read;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(MessageLastSeenAgo), findsOneWidget);
  });

  testWidgets('moves to a newer message, only one label at a time', (
    tester,
  ) async {
    final controller = await _mount(tester, [_outgoing('1'), _outgoing('2')]);
    expect(find.byType(MessageLastSeenAgo), findsOneWidget);

    controller.addMessage(_outgoing('3', status: MessageStatus.delivered));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // The new newest message is not read yet, so no label.
    expect(find.byType(MessageLastSeenAgo), findsNothing);
  });
}
