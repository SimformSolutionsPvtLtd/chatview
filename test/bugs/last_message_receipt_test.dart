import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_status/message_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The receipt tick (default `ShowReceiptsIn.lastMessage`) must move to a new
/// last message, whatever the list order, and never stay on the old one.
void main() {
  final base = DateTime(2026, 10, 1, 12);

  Message mine(String id, int minute) => Message(
        id: id,
        message: 'message $id',
        createdAt: base.add(Duration(minutes: minute)),
        sentBy: '1',
        status: MessageStatus.delivered,
      );

  for (final order in GroupedListOrder.values) {
    for (final sortEnable in [false, true]) {
      testWidgets('order: ${order.name}, sort: $sortEnable', (tester) async {
        tester.view
          ..physicalSize = const Size(800, 1600)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final controller = ChatController(
          initialMessageList: [mine('a', 0), mine('b', 1)],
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
                  sortEnable: sortEnable,
                  messageSorter: (a, b) => a.createdAt.compareTo(b.createdAt),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        List<String> lastIds() => tester
            .widgetList<MessageStatusIndicator>(
              find.byType(MessageStatusIndicator, skipOffstage: false),
            )
            .where((indicator) => indicator.isLast)
            .map((indicator) => indicator.message.id)
            .toList();

        expect(lastIds(), ['b']);

        controller.addMessage(mine('c', 2));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();

        expect(lastIds(), ['c'], reason: 'the old last message keeps its tick');
      });
    }
  }
}
