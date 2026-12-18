import 'package:chatview/chatview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// `ChatView.handleImageSelection` lets an app's own camera or gallery button
/// add a picked image to the preview, like the built-in buttons do.
void main() {
  late List<(String, MessageType)> sent;

  Future<void> mount(
    WidgetTester tester, {
    required bool shouldSendImageWithText,
    ReplyMessageWithReturnWidget? sendMessageBuilder,
  }) async {
    sent = [];
    final controller = ChatController(
      initialMessageList: [],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.noData,
            features: const ChatViewFeatures(),
            onSendTap: (message, _, type) => sent.add((message, type)),
            sendMessageBuilder: sendMessageBuilder,
            messageInputConfig: MessageInputConfig(
              shouldSendImageWithText: shouldSendImageWithText,
              // Shows the paths, so no image file has to exist.
              selectedImagesConfig: SelectedImagesConfig(
                builder: (images, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final image in images) Text('preview $image'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A context below ChatView, like the one given to `trailingActions`.
  BuildContext actionContext(WidgetTester tester) =>
      tester.element(find.byType(TextField));

  testWidgets(
    'with shouldSendImageWithText, the image waits in the preview and is '
    'sent with the text',
    (tester) async {
      await mount(tester, shouldSendImageWithText: true);

      ChatView.handleImageSelection(actionContext(tester), 'a.png');
      ChatView.handleImageSelection(actionContext(tester), 'b.png');
      await tester.pumpAndSettle();

      expect(find.text('preview a.png'), findsOneWidget);
      expect(find.text('preview b.png'), findsOneWidget);
      expect(sent, isEmpty, reason: 'image was sent before the text');

      await tester.enterText(find.byType(TextField), 'caption');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(sent, [
        ('a.png', MessageType.image),
        ('b.png', MessageType.image),
        ('caption', MessageType.text),
      ]);
      expect(find.textContaining('preview'), findsNothing);
    },
  );

  testWidgets('without shouldSendImageWithText, the image is sent right away', (
    tester,
  ) async {
    await mount(tester, shouldSendImageWithText: false);

    ChatView.handleImageSelection(actionContext(tester), 'a.png');
    await tester.pumpAndSettle();

    expect(sent, [('a.png', MessageType.image)]);
    expect(find.textContaining('preview'), findsNothing);
    // Let the scroll to the sent message finish before the test ends.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('an empty path is ignored', (tester) async {
    await mount(tester, shouldSendImageWithText: true);

    ChatView.handleImageSelection(actionContext(tester), '');
    await tester.pumpAndSettle();

    expect(sent, isEmpty);
    expect(find.textContaining('preview'), findsNothing);
  });

  testWidgets('with a custom text field it does nothing', (tester) async {
    await mount(
      tester,
      shouldSendImageWithText: true,
      sendMessageBuilder: (_) => const Material(child: TextField()),
    );

    ChatView.handleImageSelection(actionContext(tester), 'a.png');
    await tester.pumpAndSettle();

    expect(sent, isEmpty);
    expect(find.textContaining('preview'), findsNothing);
  });
}
