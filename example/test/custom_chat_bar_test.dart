import 'dart:io';

import 'package:chatview/chatview.dart';
import 'package:example/widgets/custom_chat_bar.dart';
import 'package:example/widgets/selected_images_preview.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const pickerChannel = MethodChannel('plugins.flutter.io/image_picker');
  final image = File('assets/images/simform.png').absolute.path;

  late ChatController controller;

  Future<void> pumpChat(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      pickerChannel,
      (_) async => image,
    );
    controller = ChatController(
      initialMessageList: [
        Message(
          id: '1',
          message: 'Are you free?',
          createdAt: DateTime(2026),
          sentBy: 'other',
        ),
      ],
      scrollController: ScrollController(),
      currentUser: const ChatUser(id: 'me', name: 'Me'),
      otherUsers: const [ChatUser(id: 'other', name: 'Other')],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            sendMessageBuilder: (reply) => CustomChatBar(
              chatController: controller,
              replyMessage: reply ?? const ReplyMessage(),
            ),
            replyMessageBuilder: (_, state) =>
                SizedBox(height: 56, child: Text('Reply: ${state.message}')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> replyWithImage(WidgetTester tester) async {
    await tester.drag(find.text('Are you free?'), const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(GalleryActionButton));
    await tester.pumpAndSettle();
  }

  // The bar records audio on phones only, which needs a plugin.
  final desktop = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('shows the reply, the image and the text together, and sends '
      'both as the reply', (tester) async {
    await pumpChat(tester, const Size(411, 914));
    await replyWithImage(tester);
    await tester.enterText(find.byType(TextField), 'One\nTwo\nThree');
    await tester.pumpAndSettle();

    final reply = tester.getRect(find.text('Reply: Are you free?'));
    final preview = tester.getRect(find.byType(SelectedImagesPreview));
    final field = tester.getRect(find.byType(TextField));
    expect(preview.height, SelectedImagesPreview.height);
    expect(reply.bottom, lessThanOrEqualTo(preview.top));
    expect(preview.bottom, lessThanOrEqualTo(field.top));

    tester.widget<TextField>(find.byType(TextField)).onSubmitted!('');
    await tester.pumpAndSettle();

    final sent = controller.initialMessageList.skip(1).toList();
    expect(sent.map((m) => m.messageType), [
      MessageType.image,
      MessageType.text,
    ]);
    expect(sent.map((m) => m.message), [image, 'One\nTwo\nThree']);
    expect(sent.map((m) => m.replyMessage.messageId), ['1', '1']);
    expect(sent.map((m) => m.id).toSet(), hasLength(2));
    expect(tester.getSize(find.byType(SelectedImagesPreview)).height, 0);
    expect(find.text('Reply: Are you free?'), findsNothing);
  }, variant: desktop);

  testWidgets('removes an image from the preview', (tester) async {
    await pumpChat(tester, const Size(411, 914));
    await replyWithImage(tester);
    await tester.tap(find.byIcon(Icons.cancel));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.cancel), findsNothing);
    expect(find.byType(CameraActionButton), findsOneWidget);
  }, variant: desktop);

  for (final height in [320.0, 200.0, 134.0, 72.0]) {
    testWidgets('keeps the text field usable in a chat $height px high', (
      tester,
    ) async {
      await pumpChat(tester, const Size(914, 914));
      await replyWithImage(tester);
      await tester.enterText(find.byType(TextField), 'One\nTwo\nThree\nFour');
      tester.view.physicalSize = Size(914, height);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // The image shows whole or not at all.
      expect(
        find.byType(SelectedImagesPreview),
        height >= 320 ? findsOneWidget : findsNothing,
      );
      expect(
        tester.getSize(find.byType(TextField)).height,
        greaterThanOrEqualTo(28),
      );
    }, variant: desktop);
  }
}
