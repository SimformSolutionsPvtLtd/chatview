import 'dart:convert';
import 'dart:math';

import 'package:chatview/chatview.dart';
import 'package:chatview/src/extensions/extensions.dart';
import 'package:flutter/material.dart';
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
    // The URL regex needs over 2 seconds for 1 MB of base64 text, so mounting
    // this image bubble would take about 3 seconds if it ran, and under 1.5
    // seconds when it does not.
    final rnd = Random(1);
    final bytes = List<int>.generate(1024 * 1024, (_) => rnd.nextInt(256));
    final image = 'data:image/png;base64,${base64Encode(bytes)}';
    tester.view
      ..physicalSize = const Size(720, 2400)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final controller = ChatController(
      initialMessageList: [_message(image, type: MessageType.image)],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );
    final sw = Stopwatch()..start();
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

    expect(sw.elapsedMilliseconds, lessThan(1500));
  });
}
