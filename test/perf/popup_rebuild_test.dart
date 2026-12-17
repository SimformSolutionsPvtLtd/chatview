import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_inherited_widget.dart';
import 'package:chatview/src/widgets/message_list/chat_groupedlist_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opening the reaction popup must stop the list from scrolling without
/// rebuilding the list items.
void main() {
  testWidgets('popup toggle locks scrolling without rebuilding list items', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final now = DateTime(2026, 10, 1, 12);
    final scrollController = ScrollController();
    final controller = ChatController(
      initialMessageList: List.generate(
        200,
        (i) => Message(
          id: '$i',
          message: 'message $i',
          // 5 messages per day, so separators are visible on screen.
          createdAt: now.add(Duration(hours: i * 5)),
          sentBy: i.isEven ? '1' : '2',
        ),
      ),
      scrollController: scrollController,
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );

    // Each call is one build of a separator list item.
    var separatorBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            chatBackgroundConfig: ChatBackgroundConfiguration(
              groupSeparatorBuilder: (separator) {
                separatorBuilds++;
                return Text(separator);
              },
            ),
            featureActiveConfig: const FeatureActiveConfig(
              enableTextField: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(separatorBuilds, greaterThan(0));

    final showPopUp = ChatViewInheritedWidget.of(
      tester.element(find.byType(ChatGroupedListWidget)),
    )!.showPopUp;

    final buildsBefore = separatorBuilds;
    showPopUp.value = true;
    await tester.pumpAndSettle();
    expect(separatorBuilds, buildsBefore, reason: 'opening rebuilt the list');

    // Scrolling is locked while the popup is open.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(scrollController.offset, 0);

    showPopUp.value = false;
    await tester.pumpAndSettle();
    expect(separatorBuilds, buildsBefore, reason: 'closing rebuilt the list');

    // Scrolling works again after the popup closes.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(scrollController.offset, greaterThan(0));
  });
}
