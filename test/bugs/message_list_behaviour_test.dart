import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/chat_bubble/chat_bubble_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Message list behaviour the changelog promises: notifications reach the
/// host, edge drags don't reveal the time, bubbles keep their state when
/// messages are inserted, a replaced sender shows up, and a throwing sorter
/// is reported instead of leaving the loader up.
void main() {
  final base = DateTime(2026, 10, 1, 12);

  Message message(String id, int minute, {String sentBy = '2'}) => Message(
        id: id,
        message: 'message $id',
        createdAt: base.add(Duration(minutes: minute)),
        sentBy: sentBy,
      );

  ChatController controller(List<Message> messages) => ChatController(
        initialMessageList: messages,
        scrollController: ScrollController(),
        currentUser: ChatUser(id: '1', name: 'me'),
        otherUsers: [ChatUser(id: '2', name: 'other')],
      );

  Widget chat(
    ChatController controller, {
    FeatureActiveConfig featureActiveConfig = const FeatureActiveConfig(
      enableTextField: false,
    ),
    ChatBackgroundConfiguration chatBackgroundConfig =
        const ChatBackgroundConfiguration(),
    PaginationCallback? loadMoreData,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            featureActiveConfig: featureActiveConfig,
            chatBackgroundConfig: chatBackgroundConfig,
            loadMoreData: loadMoreData,
          ),
        ),
      );

  // Lets the library's 300ms scroll-to-last-message timer finish.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('scroll notifications reach a host NotificationListener',
      (tester) async {
    final chatController = controller([
      for (var i = 0; i < 40; i++) message('$i', i),
    ]);
    var hostNotifications = 0;
    await tester.pumpWidget(
      NotificationListener<ScrollUpdateNotification>(
        onNotification: (_) {
          hostNotifications++;
          return false;
        },
        child: chat(
          chatController,
          featureActiveConfig: const FeatureActiveConfig(
            enableTextField: false,
            enablePagination: true,
          ),
          loadMoreData: (_, __) async {},
        ),
      ),
    );
    await settle(tester);

    await tester.drag(find.text('message 39'), const Offset(0, 300));
    await settle(tester);

    expect(hostNotifications, greaterThan(0));
  });

  testWidgets('a drag from the system gesture area does not reveal the time',
      (tester) async {
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1
      ..systemGestureInsets = const FakeViewPadding(right: 40);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(chat(controller([message('a', 0)])));
    await settle(tester);
    final text = find.text('message a');
    final start = tester.getTopLeft(text);
    final y = tester.getCenter(text).dy;

    // From the right edge, where an Android back swipe starts.
    final edge = await tester.startGesture(Offset(790, y));
    await edge.moveBy(const Offset(-60, 0));
    await edge.moveBy(const Offset(-30, 0));
    await tester.pump();
    expect(tester.getTopLeft(text), start);
    await edge.up();
    await settle(tester);

    // The same drag away from the edge does reveal it.
    final inside = await tester.startGesture(Offset(600, y));
    await inside.moveBy(const Offset(-60, 0));
    await inside.moveBy(const Offset(-30, 0));
    await tester.pump();
    expect(tester.getTopLeft(text).dx, lessThan(start.dx));
    await inside.up();
    await settle(tester);
  });

  testWidgets('a bubble keeps its state when a message is inserted',
      (tester) async {
    final chatController = controller([message('a', 0), message('b', 10)]);
    await tester.pumpWidget(chat(chatController));
    await settle(tester);
    State<ChatBubbleWidget> bubbleOf(String id) => tester.state(
          find.ancestor(
            of: find.text('message $id'),
            matching: find.byType(ChatBubbleWidget),
          ),
        );
    final before = bubbleOf('a');

    chatController.addMessage(message('c', 20));
    await settle(tester);

    expect(bubbleOf('a'), same(before));
  });

  testWidgets('a replaced sender shows on the next list change',
      (tester) async {
    final chatController = controller([message('a', 0)]);
    await tester.pumpWidget(chat(chatController));
    await settle(tester);
    expect(find.text('other'), findsOneWidget);

    chatController
      ..updateOtherUser(ChatUser(id: '2', name: 'renamed'))
      ..addMessage(message('b', 30, sentBy: '1'));
    await settle(tester);

    expect(find.text('renamed'), findsOneWidget);
    expect(find.text('other'), findsNothing);
  });

  testWidgets('a throwing messageSorter is reported, not hidden by the loader',
      (tester) async {
    final chatController = controller([message('a', 0), message('b', 10)]);
    var throwNow = false;
    await tester.pumpWidget(
      chat(
        chatController,
        chatBackgroundConfig: ChatBackgroundConfiguration(
          sortEnable: true,
          messageSorter: (a, b) {
            if (throwNow) throw StateError('bad sorter');
            return a.createdAt.compareTo(b.createdAt);
          },
        ),
      ),
    );
    await settle(tester);

    throwNow = true;
    chatController.addMessage(message('c', 20));
    // One frame delivers the stream error, the next rebuilds with it.
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isA<StateError>());
    await tester.pump(const Duration(milliseconds: 500));
  });
}
