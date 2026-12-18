import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_inherited_widget.dart';
import 'package:chatview/src/widgets/message_list/chat_groupedlist_widget.dart';
import 'package:chatview/src/widgets/message_list/scroll_to_bottom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A custom text field (`sendMessageBuilder`) must receive the current reply,
/// and gets the package's reply preview only when `replyMessageBuilder` is set.
void main() {
  late ReplyMessage? lastReply;
  late BuildContext chatContext;
  // Lets a test switch replyMessageBuilder after mounting, as a host rebuild.
  late ValueNotifier<CustomViewForReplyMessage?> replyBuilder;

  Future<void> mount(
    WidgetTester tester, {
    CustomViewForReplyMessage? replyMessageBuilder,
  }) async {
    lastReply = null;
    replyBuilder = ValueNotifier(replyMessageBuilder);
    addTearDown(replyBuilder.dispose);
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
          body: ValueListenableBuilder(
            valueListenable: replyBuilder,
            builder: (_, replyMessageBuilder, __) => ChatView(
              chatController: controller,
              chatViewState: ChatViewState.hasMessages,
              featureActiveConfig: const FeatureActiveConfig(),
              replyMessageBuilder: replyMessageBuilder,
              sendMessageBuilder: (reply) => Builder(
                builder: (context) {
                  lastReply = reply;
                  chatContext = context;
                  return const Material(child: TextField(key: Key('custom')));
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> replyToHello(WidgetTester tester) async {
    await tester.longPress(find.text('hello'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
  }

  double bottomPadding(WidgetTester tester) => (tester
          .widget<SliverPadding>(find.descendant(
            of: find.byType(ChatGroupedListWidget),
            matching: find.byType(SliverPadding, skipOffstage: false),
            skipOffstage: false,
          ))
          .padding as EdgeInsets)
      .bottom;

  double fieldHeight(WidgetTester tester) => tester
      .widget<ChatViewInheritedWidget>(find.byType(ChatViewInheritedWidget))
      .chatTextFieldViewKey
      .currentContext!
      .size!
      .height;

  testWidgets(
      'with replyMessageBuilder, the custom field gets the reply and the '
      'custom preview shows above it', (tester) async {
    await mount(
      tester,
      replyMessageBuilder: (_, state) => SizedBox(
        height: 40,
        child: Text('preview: ${state.message}'),
      ),
    );
    final single = fieldHeight(tester);

    await replyToHello(tester);

    expect(lastReply?.message, 'hello');
    expect(lastReply?.messageId, '0');
    expect(find.text('preview: hello'), findsOneWidget);
    expect(fieldHeight(tester), single + 40);
    expect(bottomPadding(tester), fieldHeight(tester),
        reason: 'padding did not follow the reply preview');

    ChatView.closeReplyMessageView(chatContext);
    await tester.pumpAndSettle();

    expect(lastReply?.message, isEmpty, reason: 'closed reply still sent');
    expect(find.text('preview: hello'), findsNothing);
    expect(fieldHeight(tester), single);
  });

  testWidgets(
      'without replyMessageBuilder, the custom field gets the reply and no '
      'default preview is drawn', (tester) async {
    await mount(tester);
    final single = fieldHeight(tester);

    await replyToHello(tester);

    expect(lastReply?.message, 'hello');
    expect(find.textContaining('Reply to'), findsNothing);
    expect(fieldHeight(tester), single, reason: 'default preview was drawn');

    ChatView.closeReplyMessageView(chatContext);
    await tester.pumpAndSettle();
    expect(lastReply?.message, isEmpty);
  });

  testWidgets(
      'replyMessageBuilder set during a reply shows that reply, and closing '
      'clears it', (tester) async {
    await mount(tester);
    await replyToHello(tester);
    expect(lastReply?.message, 'hello');

    replyBuilder.value = (_, state) => Text('preview: ${state.message}');
    await tester.pumpAndSettle();
    expect(find.text('preview: hello'), findsOneWidget,
        reason: 'the new preview started empty');

    ChatView.closeReplyMessageView(chatContext);
    await tester.pumpAndSettle();
    expect(lastReply?.message, isEmpty, reason: 'closed reply still sent');
    expect(find.text('preview: hello'), findsNothing);
  });

  testWidgets('a custom field gets no scroll-to-bottom button or padding',
      (tester) async {
    await mount(tester);
    // Let the chat's startup timer finish before the test ends.
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ScrollToBottomButton), findsNothing);
    expect(
      fieldHeight(tester),
      tester.getSize(find.byKey(const Key('custom'))).height,
    );
  });
}
