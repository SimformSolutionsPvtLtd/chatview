import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_input/chatui_textfield.dart';
import 'package:chatview/src/widgets/message_input/selected_image_view_widget.dart';
import 'package:chatview/src/widgets/message_input/send_message_widget.dart';
import 'package:chatview/src/widgets/reply/reply_message_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The preview above the built-in text field must stay visible when the typed
/// text wraps to several lines, instead of being covered by the growing field.
void main() {
  const multiline = 'one\ntwo\nthree\nfour';

  const sixLines = 'one\ntwo\nthree\nfour\nfive\nsix';
  const withImages = MessageInputConfig(
    shouldSendImageWithText: true,
    selectedImagesConfig: SelectedImagesConfig(height: 80),
  );
  late List<(String, MessageType)> sent;

  Future<void> mount(
    WidgetTester tester, {
    CustomViewForReplyMessage? replyMessageBuilder,
    MessageInputConfig messageInputConfig = const MessageInputConfig(),
  }) async {
    sent = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: [
                Message(
                  id: '0',
                  message: 'hello',
                  createdAt: DateTime(2026, 10, 1, 12),
                  sentBy: '1',
                ),
              ],
              scrollController: ScrollController(),
              currentUser: ChatUser(id: '1', name: 'me'),
              otherUsers: [ChatUser(id: '2', name: 'other')],
            ),
            chatViewState: ChatViewState.hasMessages,
            onSendTap: (message, _, type) => sent.add((message, type)),
            onEditTap: (_, _) {},
            replyMessageBuilder: replyMessageBuilder,
            messageInputConfig: messageInputConfig,
            features: const ChatViewFeatures(enableMessageEditing: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String action) async {
    await tester.longPress(find.text('hello'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  Future<void> pickImage(WidgetTester tester) async {
    ChatView.handleImageSelection(
      tester.element(find.byType(TextField)),
      'a.png',
    );
    await tester.pumpAndSettle();
  }

  Future<void> resize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();
  }

  /// The painted box of the widget found by [of], without its margin.
  Finder boxOf(Finder of) =>
      find.descendant(of: of, matching: find.byType(DecoratedBox)).first;

  BorderRadius? radiusOf(WidgetTester tester, Type type) {
    final box = tester.widget<DecoratedBox>(boxOf(find.byType(type)));
    return (box.decoration as BoxDecoration).borderRadius as BorderRadius?;
  }

  BorderRadius fieldRadius(WidgetTester tester) =>
      radiusOf(tester, ChatUITextField)!;

  double fieldTop(WidgetTester tester) =>
      tester.getTopLeft(find.byType(ChatUITextField)).dy;

  Finder repliedText() => find.descendant(
    of: find.byType(ReplyMessageView),
    matching: find.textContaining('hello', findRichText: true),
  );

  testWidgets('the reply preview stays above a multi-line text field', (
    tester,
  ) async {
    await mount(tester);
    await choose(tester, 'Reply');
    double gap() =>
        fieldTop(tester) - tester.getBottomLeft(repliedText().first).dy;
    final singleLineGap = gap();
    expect(singleLineGap, greaterThanOrEqualTo(0));

    await tester.enterText(find.byType(TextField), multiline);
    // One frame: the preview must not lag the field by a frame.
    await tester.pump();
    expect(gap(), singleLineGap, reason: 'the field covers the preview');
    await tester.pumpAndSettle();

    // Still reachable once the field has grown.
    await tester.tap(
      find.descendant(
        of: find.byType(ReplyMessageView),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();
    expect(repliedText(), findsNothing);
    expect(find.text(multiline), findsOneWidget, reason: 'the text is kept');
  });

  testWidgets('the editing header stays above a multi-line text field', (
    tester,
  ) async {
    await mount(tester);
    await choose(tester, 'Edit');
    final header = find.text(PackageStrings.currentLocale.editing);

    await tester.enterText(find.byType(TextField), multiline);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(header).dy,
      lessThanOrEqualTo(fieldTop(tester)),
    );
  });

  // The heights left in landscape with the keyboard open.
  for (final height in [150.0, 134.0, 117.0]) {
    for (final withImage in [false, true]) {
      testWidgets(
        'a ${height.toInt()} px chat area keeps the text field usable with a '
        'reply${withImage ? ' and an image' : ''}',
        (tester) async {
          await mount(tester, messageInputConfig: withImages);
          await choose(tester, 'Reply');
          if (withImage) await pickImage(tester);
          await tester.enterText(find.byType(TextField), sixLines);
          await resize(tester, Size(800, height));

          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(ChatUITextField)).height,
            greaterThanOrEqualTo(48),
          );
          expect(
            tester.getSize(find.byType(SendMessageWidget)).height,
            lessThanOrEqualTo(height),
          );

          // The preview scrolls, so its close button is still reachable.
          final close = find.descendant(
            of: find.byType(ReplyMessageView),
            matching: find.byIcon(Icons.close),
          );
          await tester.ensureVisible(close);
          await tester.pumpAndSettle();
          expect(close.hitTestable(), findsOneWidget);

          await tester.tap(find.byIcon(Icons.send));
          await tester.pumpAndSettle(const Duration(seconds: 1));
          expect(sent, [
            if (withImage) ('a.png', MessageType.image),
            (sixLines, MessageType.text),
          ]);
        },
      );
    }
  }

  testWidgets('the reply and the selected images show together', (
    tester,
  ) async {
    await mount(tester, messageInputConfig: withImages);
    await choose(tester, 'Reply');
    await pickImage(tester);
    await tester.enterText(find.byType(TextField), multiline);
    await tester.pumpAndSettle();

    final images = tester.getRect(find.byType(SelectedImageViewWidget));
    expect(images.height, greaterThanOrEqualTo(80));
    expect(
      tester.getRect(find.byType(ReplyMessageView)).bottom,
      lessThanOrEqualTo(images.top),
    );
    expect(repliedText().hitTestable(), findsWidgets);
    expect(images.bottom, lessThanOrEqualTo(fieldTop(tester)));
  });

  testWidgets('selected images without a reply join the field', (tester) async {
    const fill = Color(0xFFABCDEF);
    await mount(
      tester,
      messageInputConfig: const MessageInputConfig(
        shouldSendImageWithText: true,
        backgroundColor: fill,
      ),
    );
    await pickImage(tester);

    final box = tester.widget<DecoratedBox>(
      boxOf(find.byType(SelectedImageViewWidget)),
    );
    expect((box.decoration as BoxDecoration).color, fill);

    expect(
      tester.getBottomLeft(boxOf(find.byType(SelectedImageViewWidget))).dy,
      fieldTop(tester),
    );
    expect(fieldRadius(tester).topLeft, Radius.zero);
  });

  for (final shrinkWrap in [false, true]) {
    testWidgets('a long list in replyMessageBuilder scrolls above the field '
        '(shrinkWrap: $shrinkWrap)', (tester) async {
      await mount(
        tester,
        replyMessageBuilder: (_, _) => ListView(
          key: const Key('list'),
          shrinkWrap: shrinkWrap,
          children: [
            for (var i = 0; i < 50; i++)
              SizedBox(height: 30, child: Text('row $i')),
          ],
        ),
      );
      await choose(tester, 'Reply');

      expect(tester.takeException(), isNull);
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      expect(
        tester.getSize(find.byType(ChatUITextField)).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getBottomLeft(find.byKey(const Key('list'))).dy,
        lessThanOrEqualTo(fieldTop(tester)),
      );

      await tester.drag(find.byKey(const Key('list')), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(find.text('row 49').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('the field has square top corners only below a preview', (
    tester,
  ) async {
    await mount(
      tester,
      replyMessageBuilder: (context, _) => SizedBox(
        height: 40,
        child: TextButton(
          onPressed: () => ChatView.closeReplyMessageView(context),
          child: const Text('close'),
        ),
      ),
    );
    final rounded = fieldRadius(tester);
    expect(rounded.topLeft, isNot(Radius.zero));

    await choose(tester, 'Reply');
    expect(fieldRadius(tester).topLeft, Radius.zero);
    expect(fieldRadius(tester).topRight, Radius.zero);
    expect(fieldRadius(tester).bottomLeft, rounded.bottomLeft);

    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(fieldRadius(tester), rounded);
  });

  testWidgets('the area in TextFieldConfig.margin is not filled', (
    tester,
  ) async {
    const fill = Color(0xFFABCDEF);
    await mount(
      tester,
      messageInputConfig: const MessageInputConfig(
        backgroundColor: fill,
        textFieldConfig: TextFieldConfig(margin: EdgeInsets.all(8)),
      ),
    );
    final rounded = fieldRadius(tester);
    await choose(tester, 'Reply');

    expect(
      find.ancestor(
        of: find.byType(ChatUITextField),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color == fill,
        ),
      ),
      findsNothing,
    );
    // The margin separates the field from the preview, so it stays rounded.
    expect(fieldRadius(tester), rounded);
  });

  Widget longList(BuildContext _, ReplyMessage _) => ListView(
    children: [
      for (var i = 0; i < 50; i++) SizedBox(height: 30, child: Text('row $i')),
    ],
  );

  testWidgets('a long custom reply preview leaves room for the images', (
    tester,
  ) async {
    await mount(
      tester,
      messageInputConfig: withImages,
      replyMessageBuilder: longList,
    );
    await choose(tester, 'Reply');
    await pickImage(tester);

    expect(tester.takeException(), isNull);
    final images = tester.getRect(find.byType(SelectedImageViewWidget));
    expect(images.height, greaterThanOrEqualTo(80));
    expect(images.bottom, lessThanOrEqualTo(fieldTop(tester)));
  });

  testWidgets('a picked image scrolls into view on a short screen', (
    tester,
  ) async {
    await mount(tester, messageInputConfig: withImages);
    await choose(tester, 'Reply');
    await resize(tester, const Size(800, 200));
    await pickImage(tester);

    expect(
      tester.getRect(find.byType(SelectedImageViewWidget)).bottom,
      moreOrLessEquals(fieldTop(tester)),
    );
  });

  testWidgets('the field stays rounded below an empty custom preview', (
    tester,
  ) async {
    final height = ValueNotifier<double>(0);
    addTearDown(height.dispose);
    await mount(
      tester,
      replyMessageBuilder: (_, _) => ValueListenableBuilder(
        valueListenable: height,
        builder: (_, value, _) => SizedBox(height: value),
      ),
    );
    final rounded = fieldRadius(tester);
    await choose(tester, 'Reply');
    expect(fieldRadius(tester), rounded);

    // Follows a preview that gets its content later.
    height.value = 40;
    await tester.pumpAndSettle();
    expect(fieldRadius(tester).topLeft, Radius.zero);
    height.value = 0;
    await tester.pumpAndSettle();
    expect(fieldRadius(tester), rounded);
  });

  testWidgets('the images stay rounded below an empty custom preview', (
    tester,
  ) async {
    final height = ValueNotifier<double>(0);
    addTearDown(height.dispose);
    await mount(
      tester,
      messageInputConfig: withImages,
      replyMessageBuilder: (_, _) => ValueListenableBuilder(
        valueListenable: height,
        builder: (_, value, _) => SizedBox(height: value),
      ),
    );
    await choose(tester, 'Reply');
    await pickImage(tester);
    expect(
      radiusOf(tester, SelectedImageViewWidget)?.topLeft,
      isNot(anyOf(isNull, Radius.zero)),
    );
    expect(fieldRadius(tester).topLeft, Radius.zero);

    height.value = 40;
    await tester.pumpAndSettle();
    expect(radiusOf(tester, SelectedImageViewWidget), isNull);
  });

  testWidgets('the minimum field height leaves out its padding', (
    tester,
  ) async {
    await mount(
      tester,
      messageInputConfig: const MessageInputConfig(
        textFieldConfig: TextFieldConfig(
          padding: EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
    await choose(tester, 'Reply');
    await tester.enterText(find.byType(TextField), sixLines);
    await resize(tester, const Size(800, 117));

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(TextField)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('the keyboard animation does not rebuild the input', (
    tester,
  ) async {
    var previewBuilds = 0;
    var fieldBuilds = 0;
    await mount(
      tester,
      replyMessageBuilder: (_, _) {
        previewBuilds++;
        return const SizedBox(height: 40);
      },
      messageInputConfig: MessageInputConfig(
        textFieldConfig: TextFieldConfig(
          trailingActions: (_, _) {
            fieldBuilds++;
            return const [];
          },
        ),
      ),
    );
    await choose(tester, 'Reply');
    previewBuilds = fieldBuilds = 0;
    final top = fieldTop(tester);

    addTearDown(tester.view.resetViewInsets);
    for (var frame = 1; frame <= 20; frame++) {
      tester.view.viewInsets = FakeViewPadding(bottom: frame * 30);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(fieldTop(tester), lessThan(top), reason: 'the area did not shrink');
    expect(previewBuilds, 0);
    expect(fieldBuilds, 0);
  });
}
