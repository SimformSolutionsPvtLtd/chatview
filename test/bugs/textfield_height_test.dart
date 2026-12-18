import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_input/send_message_widget.dart';
import 'package:chatview/src/widgets/message_list/chat_groupedlist_widget.dart';
import 'package:chatview/src/widgets/message_list/scroll_to_bottom_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The message list reserves bottom padding equal to the text field's height.
/// It must follow the field as it grows and shrinks while typing, in the same
/// frame, and so must the scroll-to-bottom button above the field.
void main() {
  Future<void> mount(
    WidgetTester tester, {
    ReplyMessageWithReturnWidget? sendMessageBuilder,
  }) async {
    final controller = ChatController(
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
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            featureActiveConfig: const FeatureActiveConfig(
              enableScrollToBottomButton: true,
            ),
            sendMessageBuilder: sendMessageBuilder,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double bottomPadding(WidgetTester tester) =>
      (tester
                  .widget<SliverPadding>(
                    find.descendant(
                      of: find.byType(ChatGroupedListWidget),
                      matching: find.byType(SliverPadding, skipOffstage: false),
                      skipOffstage: false,
                    ),
                  )
                  .padding
              as EdgeInsets)
          .bottom;

  double fieldHeight(WidgetTester tester) =>
      tester.getSize(find.byType(SendMessageWidget)).height;

  testWidgets('padding follows the default text field while typing', (
    tester,
  ) async {
    await mount(tester);
    final single = bottomPadding(tester);
    expect(single, fieldHeight(tester));

    await tester.enterText(find.byType(TextField), 'one\ntwo\nthree\nfour');
    // One frame: the padding must not lag the field by a frame.
    await tester.pump();
    expect(fieldHeight(tester), greaterThan(single), reason: 'field grew');
    expect(
      bottomPadding(tester),
      fieldHeight(tester),
      reason: 'padding did not follow the grown field in the same frame',
    );

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(bottomPadding(tester), single, reason: 'padding did not shrink');
  });

  testWidgets('padding follows a custom text field while typing', (
    tester,
  ) async {
    await mount(
      tester,
      sendMessageBuilder: (_) =>
          const Material(child: TextField(maxLines: null)),
    );
    final single = bottomPadding(tester);
    expect(single, fieldHeight(tester));

    await tester.enterText(find.byType(TextField), 'one\ntwo\nthree\nfour');
    // One frame: the padding must not lag the field by a frame.
    await tester.pump();
    expect(fieldHeight(tester), greaterThan(single), reason: 'field grew');
    expect(
      bottomPadding(tester),
      fieldHeight(tester),
      reason: 'padding did not follow the grown custom field in the same frame',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('padding follows the field when a reply preview appears', (
    tester,
  ) async {
    await mount(tester);
    final single = bottomPadding(tester);

    await tester.longPress(find.text('hello'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();

    expect(fieldHeight(tester), greaterThan(single), reason: 'preview shown');
    expect(
      bottomPadding(tester),
      fieldHeight(tester),
      reason: 'padding did not follow the reply preview',
    );
  });

  testWidgets('scroll-to-bottom button stays right above the growing field', (
    tester,
  ) async {
    await mount(tester);
    double buttonBottom() =>
        tester.getBottomLeft(find.byType(ScrollToBottomButton)).dy;
    double fieldTop() => tester.getTopLeft(find.byType(SendMessageWidget)).dy;

    final singleLineTop = fieldTop();
    expect(buttonBottom(), singleLineTop);

    await tester.enterText(find.byType(TextField), 'one\ntwo\nthree\nfour');
    // One frame: the button must not lag the field by a frame.
    await tester.pump();
    expect(fieldTop(), lessThan(singleLineTop), reason: 'field grew');
    expect(
      buttonBottom(),
      fieldTop(),
      reason: 'button did not follow the grown field in the same frame',
    );
    await tester.pumpAndSettle();
  });
}
