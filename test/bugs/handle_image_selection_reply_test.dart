import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_provider.dart';
import 'package:chatview/src/widgets/message_input/message_editor_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Images picked with an app's own button in `trailingActions`: they keep the
/// active reply, and a chat closed while picking causes no error.
void main() {
  late List<(String, String)> sent; // (message, replied message)
  late List<String> edited;

  Future<void> mount(
    WidgetTester tester, {
    required bool withText,
    TextFieldActionWidgetBuilder? trailingActions,
  }) async {
    sent = [];
    edited = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: [],
              scrollController: ScrollController(),
              currentUser: ChatUser(id: '1', name: 'me'),
              otherUsers: [ChatUser(id: '2', name: 'other')],
            ),
            chatViewState: ChatViewState.noData,
            onSendTap: (message, reply, _) =>
                sent.add((message, reply.message)),
            onEditTap: (_, updated) => edited.add(updated.message),
            messageInputConfig: MessageInputConfig(
              shouldSendImageWithText: withText,
              selectedImagesConfig: SelectedImagesConfig(
                builder: (images, onRemove) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final image in images)
                      TextButton(
                        onPressed: () => onRemove(image),
                        child: Text('preview $image'),
                      ),
                    // Keeps the preview clear of the text field below it.
                    const SizedBox(height: 60),
                  ],
                ),
              ),
              textFieldConfig: TextFieldConfig(
                trailingActions:
                    trailingActions ??
                    (context, _) => [
                      IconButton(
                        icon: const Icon(Icons.photo),
                        onPressed: () =>
                            ChatView.handleImageSelection(context, 'a.png'),
                      ),
                    ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ChatViewProvider provider(WidgetTester tester) =>
      tester.widget<ChatViewProvider>(find.byType(ChatViewProvider));

  MessageEditorController editor(WidgetTester tester) =>
      provider(tester).editor;

  Message message(String text, {required String sentBy}) => Message(
    id: '0',
    message: text,
    createdAt: DateTime(2026),
    sentBy: sentBy,
  );

  Finder replyPreview() =>
      find.textContaining(PackageStrings.currentLocale.replyTo);

  Future<void> reply(WidgetTester tester) async {
    editor(tester).reply(
      message('hello', sentBy: '2'),
      provider(tester).chatController.currentUser,
    );
    await tester.pumpAndSettle();
  }

  Future<void> pickImage(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.photo));
    await tester.pumpAndSettle();
  }

  Future<void> sendText(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
  }

  testWidgets('does not throw when the chat closed while picking', (
    tester,
  ) async {
    await mount(tester, withText: true);
    final context = tester.element(find.byType(TextField));
    await tester.pumpWidget(const SizedBox());

    ChatView.handleImageSelection(context, 'a.png');

    expect(tester.takeException(), isNull);
    expect(sent, isEmpty);
  });

  testWidgets('sending an image right away closes the reply preview', (
    tester,
  ) async {
    await mount(tester, withText: false);
    await reply(tester);
    expect(replyPreview(), findsOneWidget);

    await pickImage(tester);

    expect(sent, [('a.png', 'hello')]);
    expect(replyPreview(), findsNothing);

    await sendText(tester, 'next');
    expect(sent.last, ('next', ''), reason: 'closed reply was still sent');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('images and their caption all keep the reply', (tester) async {
    await mount(tester, withText: true);
    await reply(tester);
    await pickImage(tester);
    await pickImage(tester);
    await sendText(tester, 'caption');

    expect(sent, [
      ('a.png', 'hello'),
      ('a.png', 'hello'),
      ('caption', 'hello'),
    ]);
    expect(replyPreview(), findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a removed image is not sent', (tester) async {
    await mount(tester, withText: true);
    await pickImage(tester);
    await tester.tap(find.text('preview a.png'));
    await tester.pumpAndSettle();
    await sendText(tester, 'caption');

    expect(sent, [('caption', '')]);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('an image picked while editing waits for the next message', (
    tester,
  ) async {
    await mount(tester, withText: true);
    editor(tester).edit(message('old', sentBy: '1'));
    await tester.pumpAndSettle();
    // Trailing actions only show while the text field is empty.
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await pickImage(tester);
    await sendText(tester, 'new');

    expect(edited, ['new']);
    expect(sent, isEmpty, reason: 'image was sent with the edit');
    expect(find.text('preview a.png'), findsOneWidget);

    await sendText(tester, 'caption');
    expect(sent, [('a.png', ''), ('caption', '')]);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a GalleryActionButton adds the picked image, and cancelling '
      'the picker adds nothing', (tester) async {
    const channel = MethodChannel('plugins.flutter.io/image_picker');
    String? picked;
    var pickerCalls = 0;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async {
      pickerCalls++;
      return picked;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await mount(
      tester,
      withText: true,
      trailingActions: (context, _) => [
        GalleryActionButton(
          icon: const Icon(Icons.photo),
          onPressed: (path, _) =>
              ChatView.handleImageSelection(context, path ?? ''),
        ),
      ],
    );

    await pickImage(tester);
    expect(pickerCalls, 1);
    expect(find.textContaining('preview'), findsNothing);

    picked = 'b.png';
    await pickImage(tester);
    expect(pickerCalls, 2);
    expect(find.text('preview b.png'), findsOneWidget);
    expect(sent, isEmpty);
  });
}
