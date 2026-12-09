import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_list/chat_group_header.dart';
import 'package:chatview/src/widgets/message_list/message_timeline_adapter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// A new message on the same day must not remount that day's separator.
void main() {
  // Run with `TZ=Asia/Kolkata` too: in UTC the local and UTC days match.
  test('keys follow the local day, so UTC times on two local days differ', () {
    final n = DateTime.now();
    final lateYesterday = DateTime(n.year, n.month, n.day - 1, 23).toUtc();
    final earlyToday = DateTime(n.year, n.month, n.day, 1).toUtc();
    expect(
      MessageTimelineAdapter.separatorKey(lateYesterday),
      DateTime(n.year, n.month, n.day - 1),
    );
    expect(
      MessageTimelineAdapter.separatorKey(earlyToday),
      DateTime(n.year, n.month, n.day),
    );
  });

  for (final order in GroupedListOrder.values) {
    testWidgets('order: ${order.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final today = DateTime.now();
      Message at(String id, int minute) => Message(
        id: id,
        message: 'message $id',
        createdAt: DateTime(today.year, today.month, today.day, 0, minute),
        sentBy: '2',
      );

      final controller = ChatController(
        initialMessageList: [at('a', 1), at('b', 2)],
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
                enableTextField: false,
              ),
              chatBackgroundConfig: ChatBackgroundConfiguration(
                groupedListOrder: order,
                sortEnable: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      final header = find.byType(ChatGroupHeader, skipOffstage: false);
      expect(header, findsOneWidget);
      final before = tester.element(header);

      controller.addMessage(at('c', 3));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(header, findsOneWidget);
      expect(
        identical(tester.element(header), before),
        isTrue,
        reason: 'the same-day separator was remounted',
      );
    });
  }
}
