import 'package:chatview/chatview.dart';
import 'package:chatview/src/extensions/extensions.dart';
import 'package:chatview/src/widgets/message_types/image/image_message_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Message _message(String text, {MessageType type = MessageType.text}) => Message(
  id: '1',
  message: text,
  createdAt: DateTime(2026, 11, 18),
  sentBy: '2',
  messageType: type,
);

/// `Message.urls` finds the URLs of a message once, and keeps them per
/// message object.
void main() {
  group('Message.urls', () {
    test('finds the URLs in the text', () {
      expect(_message('see https://example.com/a now').urls, [
        'https://example.com/a',
      ]);
      expect(_message('no link here').urls, isEmpty);
    });

    test('returns the same list for the same message', () {
      final message = _message('see https://example.com');

      expect(identical(message.urls, message.urls), isTrue);
    });

    test('an edited message gets its own URLs', () {
      final message = _message('see https://example.com');
      final edited = message.copyWith(message: 'no link');

      expect(message.urls, isNotEmpty);
      expect(edited.urls, isEmpty);
    });

    test('the shared list cannot be changed', () {
      final urls = _message('see https://example.com').urls;

      expect(() => urls.add('x'), throwsUnsupportedError);
    });
  });

  testWidgets('an image message does not run the URL regex', (tester) async {
    // The regex takes seconds on a large base64 image. Message.urls is the only
    // way a bubble runs it, and it leaves an entry in urlsByMessage.
    final message = _message(
      'data:image/png;base64,iVBORw0KGgo=',
      type: MessageType.image,
    );
    tester.view
      ..physicalSize = const Size(720, 2400)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final controller = ChatController(
      initialMessageList: [message],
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
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    final bubble = tester.widget<ImageMessageView>(
      find.byType(ImageMessageView),
    );
    expect(bubble.message, same(message));
    expect(urlsByMessage[message], isNull);

    // The entry does appear once the regex runs.
    expect(message.urls, isEmpty);
    expect(urlsByMessage[message], isNotNull);
  });
}
