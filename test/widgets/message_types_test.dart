import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_types/custom/custom_message_view.dart';
import 'package:chatview/src/widgets/message_types/emoji/emoji_message_view.dart';
import 'package:chatview/src/widgets/message_types/image/image_message_view.dart';
import 'package:chatview/src/widgets/message_types/text/text_message_view.dart';
import 'package:chatview/src/widgets/message_types/voice/voice_message_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 1x1 PNG, so the image message needs no network.
const _png = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFc'
    'SJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

Message _message(String id, String text, MessageType type) => Message(
      id: id,
      message: text,
      createdAt: DateTime(2026, 11, 18).add(Duration(minutes: int.parse(id))),
      sentBy: '2',
      messageType: type,
    );

Future<void> _mount(
  WidgetTester tester,
  List<Message> messages, {
  MessageConfiguration? messageConfig,
}) async {
  tester.view
    ..physicalSize = const Size(720, 4000)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final controller = ChatController(
    initialMessageList: messages,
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
          messageConfig: messageConfig,
          featureActiveConfig: const FeatureActiveConfig(
            enableTextField: false,
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

/// Each kind of message must be shown by its own view.
void main() {
  const channel = MethodChannel('simform_audio_waveforms_plugin/methods');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('every message type is shown by its own view', (tester) async {
    await _mount(
      tester,
      [
        _message('1', 'hello world', MessageType.text),
        _message('2', '😀', MessageType.text),
        _message('3', _png, MessageType.image),
        _message('4', 'voice.wav', MessageType.voice),
        _message('5', 'abc', MessageType.custom),
      ],
      messageConfig: MessageConfiguration(
        customMessageBuilder: (message) => Text('custom ${message.message}'),
      ),
    );

    expect(find.byType(TextMessageView), findsOneWidget);
    expect(find.text('hello world'), findsOneWidget);
    expect(find.byType(EmojiMessageView), findsOneWidget);
    expect(find.byType(ImageMessageView), findsOneWidget);
    expect(find.byType(VoiceMessageView), findsOneWidget);
    expect(find.byType(CustomMessageView), findsOneWidget);
    expect(find.text('custom abc'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a custom message without a builder shows nothing',
      (tester) async {
    await _mount(tester, [_message('1', 'abc', MessageType.custom)]);

    expect(find.byType(CustomMessageView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('too many emojis stay in a text bubble', (tester) async {
    await _mount(
      tester,
      [_message('1', '😀😀', MessageType.text)],
      messageConfig: const MessageConfiguration(
        emojiMessageConfig:
            EmojiMessageConfiguration(maxOutSideBubbleEmojis: 1),
      ),
    );

    expect(find.byType(TextMessageView), findsOneWidget);
    expect(find.byType(EmojiMessageView), findsNothing);
  });
}
