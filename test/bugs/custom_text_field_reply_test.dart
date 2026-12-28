import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_input/send_message_widget.dart';
import 'package:chatview/src/widgets/message_list/chat_groupedlist_widget.dart';
import 'package:chatview/src/widgets/message_list/scroll_to_bottom_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A custom text field (`sendMessageBuilder`) must receive the current reply,
/// and gets the package's reply preview only when `replyMessageBuilder` is set.
void main() {
  late ReplyMessage? lastReply;
  late BuildContext chatContext;
  late int fieldBuilds;
  // Lets a test switch replyMessageBuilder after mounting, as a host rebuild.
  late ValueNotifier<CustomViewForReplyMessage?> replyBuilder;
  // Lets a test switch back to the built-in text field after mounting.
  late ValueNotifier<bool> useCustomField;
  late ChatController controller;

  Future<void> mount(
    WidgetTester tester, {
    CustomViewForReplyMessage? replyMessageBuilder,
    TextEditingController? text,
  }) async {
    lastReply = null;
    fieldBuilds = 0;
    replyBuilder = ValueNotifier(replyMessageBuilder);
    addTearDown(replyBuilder.dispose);
    useCustomField = ValueNotifier(true);
    addTearDown(useCustomField.dispose);
    controller = ChatController(
      initialMessageList: [
        Message(
          id: '0',
          message: 'hello',
          createdAt: DateTime(2026, 10, 1, 12),
          sentBy: '2',
        ),
        Message(
          id: '1',
          message: 'second',
          createdAt: DateTime(2026, 10, 1, 12, 1),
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
          body: ListenableBuilder(
            listenable: Listenable.merge([replyBuilder, useCustomField]),
            builder: (_, _) => ChatView(
              chatController: controller,
              chatViewState: ChatViewState.hasMessages,
              features: const ChatViewFeatures(),
              replyMessageBuilder: replyBuilder.value,
              sendMessageBuilder: !useCustomField.value
                  ? null
                  : (reply) {
                      fieldBuilds++;
                      return Builder(
                        builder: (context) {
                          lastReply = reply;
                          chatContext = context;
                          return Material(
                            child: TextField(
                              key: const Key('custom'),
                              controller: text,
                              maxLines: null,
                            ),
                          );
                        },
                      );
                    },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The title of the package's own reply preview.
  Finder defaultPreview() =>
      find.textContaining(PackageStrings.currentLocale.replyTo);

  Widget preview(BuildContext _, ReplyMessage state) =>
      SizedBox(height: 40, child: Text('preview: ${state.message}'));

  Future<void> replyTo(WidgetTester tester, String message) async {
    await tester.longPress(find.text(message));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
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

  testWidgets(
    'with replyMessageBuilder, the custom field gets the reply and the '
    'custom preview shows above it',
    (tester) async {
      await mount(
        tester,
        replyMessageBuilder: (_, state) =>
            SizedBox(height: 40, child: Text('preview: ${state.message}')),
      );
      final single = fieldHeight(tester);

      await replyTo(tester, 'hello');

      expect(lastReply?.message, 'hello');
      expect(lastReply?.messageId, '0');
      expect(find.text('preview: hello'), findsOneWidget);
      expect(fieldHeight(tester), single + 40);
      expect(
        bottomPadding(tester),
        fieldHeight(tester),
        reason: 'padding did not follow the reply preview',
      );

      ChatView.closeReplyMessageView(chatContext);
      await tester.pumpAndSettle();

      expect(lastReply?.message, isEmpty, reason: 'closed reply still sent');
      expect(find.text('preview: hello'), findsNothing);
      expect(fieldHeight(tester), single);
    },
  );

  testWidgets(
    'without replyMessageBuilder, the custom field gets the reply and no '
    'default preview is drawn',
    (tester) async {
      await mount(tester);
      final single = fieldHeight(tester);

      await replyTo(tester, 'hello');

      expect(lastReply?.message, 'hello');
      expect(defaultPreview(), findsNothing);
      expect(fieldHeight(tester), single, reason: 'default preview was drawn');

      ChatView.closeReplyMessageView(chatContext);
      await tester.pumpAndSettle();
      expect(lastReply?.message, isEmpty);
    },
  );

  testWidgets(
    'replyMessageBuilder set during a reply shows that reply, and closing '
    'clears it',
    (tester) async {
      await mount(tester);
      await replyTo(tester, 'hello');
      expect(lastReply?.message, 'hello');

      replyBuilder.value = (_, state) => Text('preview: ${state.message}');
      await tester.pumpAndSettle();
      expect(
        find.text('preview: hello'),
        findsOneWidget,
        reason: 'the new preview started empty',
      );

      ChatView.closeReplyMessageView(chatContext);
      await tester.pumpAndSettle();
      expect(lastReply?.message, isEmpty, reason: 'closed reply still sent');
      expect(find.text('preview: hello'), findsNothing);
    },
  );

  testWidgets('a custom field gets no scroll-to-bottom button or padding', (
    tester,
  ) async {
    await mount(tester);
    // Let the chat's startup timer finish before the test ends.
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ScrollToBottomButton), findsNothing);
    expect(
      fieldHeight(tester),
      tester.getSize(find.byKey(const Key('custom'))).height,
    );
  });

  testWidgets('a tall custom field scrolls instead of overflowing', (
    tester,
  ) async {
    final text = TextEditingController(
      text: List.filled(80, 'line').join('\n'),
    );
    addTearDown(text.dispose);
    await mount(tester, text: text);
    await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);
    expect(
      fieldHeight(tester),
      lessThanOrEqualTo(tester.getSize(find.byType(ChatView)).height),
    );
    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const Key('custom')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('a tall custom field leaves room for the reply preview', (
    tester,
  ) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await mount(tester, replyMessageBuilder: preview, text: text);
    await replyTo(tester, 'hello');

    text.text = List.filled(80, 'line').join('\n');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('preview: hello').hitTestable(), findsOneWidget);
  });

  // The heights left in landscape with the keyboard open.
  for (final height in [134.0, 100.0, 60.0]) {
    testWidgets(
      'a ${height.toInt()} px chat area keeps the custom field usable with a '
      'reply',
      (tester) async {
        final text = TextEditingController();
        addTearDown(text.dispose);
        await mount(tester, replyMessageBuilder: preview, text: text);
        await replyTo(tester, 'hello');
        text.text = List.filled(6, 'line').join('\n');

        tester.view.physicalSize =
            Size(800, height) * tester.view.devicePixelRatio;
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byKey(const Key('custom'))).height,
          greaterThanOrEqualTo(height < 72 ? height : 72),
        );
        expect(fieldHeight(tester), lessThanOrEqualTo(height));

        // The reply is only out of view, not dropped.
        tester.view.resetPhysicalSize();
        await tester.pumpAndSettle();
        expect(lastReply?.message, 'hello');
        expect(find.text('preview: hello').hitTestable(), findsOneWidget);
      },
    );
  }

  testWidgets('a long reply preview scrolls above the custom field', (
    tester,
  ) async {
    await mount(
      tester,
      replyMessageBuilder: (_, _) => Column(
        children: [
          for (var i = 0; i < 50; i++)
            SizedBox(height: 30, child: Text('row $i')),
        ],
      ),
    );
    await replyTo(tester, 'hello');

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('custom')).hitTestable(), findsOneWidget);
    await tester.drag(find.text('row 2'), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(find.text('row 49').hitTestable(), findsOneWidget);
  });

  testWidgets('the keyboard animation does not rebuild the custom field', (
    tester,
  ) async {
    var previewBuilds = 0;
    await mount(
      tester,
      replyMessageBuilder: (context, state) {
        previewBuilds++;
        return preview(context, state);
      },
    );
    await replyTo(tester, 'hello');
    fieldBuilds = previewBuilds = 0;
    double top() => tester.getTopLeft(find.byKey(const Key('custom'))).dy;
    final initialTop = top();

    addTearDown(tester.view.resetViewInsets);
    for (var frame = 1; frame <= 20; frame++) {
      tester.view.viewInsets = FakeViewPadding(bottom: frame * 30);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(top(), lessThan(initialTop), reason: 'the area did not shrink');
    expect(fieldBuilds, 0);
    expect(previewBuilds, 0);
  });

  testWidgets('replying to a second message replaces the active reply', (
    tester,
  ) async {
    await mount(tester, replyMessageBuilder: preview);
    await replyTo(tester, 'hello');
    await replyTo(tester, 'second');

    expect(lastReply?.messageId, '1');
    expect(find.text('preview: second'), findsOneWidget);
    expect(find.text('preview: hello'), findsNothing);
  });

  testWidgets('removing replyMessageBuilder during a reply keeps the reply', (
    tester,
  ) async {
    await mount(tester, replyMessageBuilder: preview);
    await replyTo(tester, 'hello');

    replyBuilder.value = null;
    await tester.pumpAndSettle();
    expect(find.text('preview: hello'), findsNothing);
    expect(lastReply?.message, 'hello');

    ChatView.closeReplyMessageView(chatContext);
    await tester.pumpAndSettle();
    expect(lastReply?.message, isEmpty);
  });

  testWidgets('a message sent before closing the reply carries the reply', (
    tester,
  ) async {
    await mount(tester, replyMessageBuilder: preview);
    await replyTo(tester, 'hello');

    // What a custom bar does on send: add the message, then close the reply.
    controller.addMessage(
      Message(
        id: '2',
        message: 'answer',
        createdAt: DateTime(2026, 10, 1, 12, 2),
        sentBy: '1',
        replyMessage: lastReply!,
      ),
    );
    ChatView.closeReplyMessageView(chatContext);
    await tester.pumpAndSettle();

    expect(controller.initialMessageList.last.replyMessage.messageId, '0');
    expect(lastReply?.message, isEmpty);
    expect(find.text('preview: hello'), findsNothing);
    // Let the scroll to the sent message finish before the test ends.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('typed text is kept when the preview appears and closes', (
    tester,
  ) async {
    await mount(tester, replyMessageBuilder: preview);
    await tester.enterText(find.byKey(const Key('custom')), 'draft');

    await replyTo(tester, 'hello');
    expect(find.text('preview: hello'), findsOneWidget);
    expect(find.text('draft'), findsOneWidget);

    ChatView.closeReplyMessageView(chatContext);
    await tester.pumpAndSettle();
    expect(find.text('draft'), findsOneWidget);
  });

  testWidgets('closing without an active reply does nothing', (tester) async {
    await mount(tester, replyMessageBuilder: preview);
    final single = fieldHeight(tester);

    ChatView.closeReplyMessageView(chatContext);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(lastReply?.message, isEmpty);
    expect(fieldHeight(tester), single);
    // Let the chat's startup timer finish before the test ends.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets(
    'switching to the built-in text field during a reply shows that reply, '
    'and closing clears it',
    (tester) async {
      await mount(tester);
      await replyTo(tester, 'hello');

      useCustomField.value = false;
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(TextField));
      expect(ChatView.getReplyMessage(context)?.message, 'hello');
      expect(
        defaultPreview(),
        findsOneWidget,
        reason: 'the built-in preview started empty',
      );

      ChatView.closeReplyMessageView(context);
      await tester.pumpAndSettle();
      expect(
        ChatView.getReplyMessage(context)?.message,
        isEmpty,
        reason: 'closed reply would still be sent',
      );
      expect(defaultPreview(), findsNothing);
    },
  );
}
