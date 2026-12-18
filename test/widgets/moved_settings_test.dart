import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_provider.dart';
import 'package:chatview/src/widgets/chat_list/chat_list_item_tile.dart';
import 'package:chatview/src/widgets/message_input/message_editor_controller.dart';
import 'package:chatview/src/widgets/message_input/selected_image_view_widget.dart';
import 'package:chatview/src/widgets/message_list/chat_groupedlist_widget.dart';
import 'package:chatview/src/widgets/message_list/swipe_to_see_time.dart';
import 'package:chatview/src/widgets/message_status/message_time_widget.dart';
import 'package:chatview/src/widgets/reply/reply_message_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The values of the message list, message input and chat list icon configs
/// reach the widgets they style.
void main() {
  const red = Color(0xFFAA0000);
  const green = Color(0xFF00AA00);
  const blue = Color(0xFF0000AA);
  const pink = Color(0xFFAA00AA);

  Future<MessageEditorController> mount(
    WidgetTester tester, {
    MessageInputConfig messageInputConfig = const MessageInputConfig(),
    MessageListConfig messageListConfig = const MessageListConfig(),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: [
                Message(
                  id: 'a',
                  message: 'hello',
                  createdAt: DateTime(2026, 10, 1, 12),
                  sentBy: '2',
                ),
              ],
              scrollController: ScrollController(),
              currentUser: const ChatUser(id: '1', name: 'me'),
              otherUsers: const [ChatUser(id: '2', name: 'other')],
            ),
            chatViewState: ChatViewState.hasMessages,
            messageInputConfig: messageInputConfig,
            messageListConfig: messageListConfig,
          ),
        ),
      ),
    );
    // scrollToLastMessage leaves a short timer behind.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    return ChatViewProvider.of(
      tester.element(find.byType(ChatGroupedListWidget)),
    ).editor;
  }

  testWidgets('SendButtonConfig styles the send button', (tester) async {
    final style = IconButton.styleFrom(backgroundColor: green);
    await mount(
      tester,
      messageInputConfig: MessageInputConfig(
        sendButtonConfig: SendButtonConfig(
          color: red,
          icon: const Text('send it'),
          style: style,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'hi');
    await tester.pumpAndSettle(const Duration(seconds: 1));

    final button = tester.widget<IconButton>(
      find.widgetWithText(IconButton, 'send it'),
    );
    expect(button.color, red);
    expect(button.style, style);
  });

  testWidgets('ReplyPreviewConfig colours the reply preview', (tester) async {
    final editor = await mount(
      tester,
      messageInputConfig: const MessageInputConfig(
        replyPreviewConfig: ReplyPreviewConfig(
          backgroundColor: pink,
          titleColor: red,
          messageColor: green,
          closeIconColor: blue,
          micIconColor: red,
        ),
      ),
    );
    Finder inPreview(Finder finder) =>
        find.descendant(of: find.byType(ReplyMessageView), matching: finder);

    editor.replyMessage.value = const ReplyMessage(
      message: 'quoted',
      replyTo: '2',
      replyBy: '1',
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('Replying to other')).style?.color,
      red,
    );
    expect(tester.widget<Text>(find.text('quoted')).style?.color, green);
    expect(
      tester.widget<Icon>(inPreview(find.byIcon(Icons.close))).color,
      blue,
    );
    expect(
      inPreview(
        find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration! as BoxDecoration).color == pink,
        ),
      ),
      findsOneWidget,
    );

    editor.replyMessage.value = const ReplyMessage(
      message: 'voice.m4a',
      replyTo: '2',
      replyBy: '1',
      messageType: MessageType.voice,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Icon>(inPreview(find.byIcon(Icons.mic))).color, red);
  });

  testWidgets('SelectedImagesConfig styles the picked images', (tester) async {
    final editor = await mount(
      tester,
      messageInputConfig: const MessageInputConfig(
        shouldSendImageWithText: true,
        selectedImagesConfig: SelectedImagesConfig(
          height: 77,
          margin: EdgeInsets.all(3),
          borderRadius: 5,
          removeIconColor: red,
          removeIconSize: 21,
        ),
      ),
    );
    editor.selectedImages.value = ['a.png'];
    await tester.pump();

    Finder inImages(Finder finder) => find.descendant(
      of: find.byType(SelectedImageViewWidget),
      matching: finder,
    );
    expect(
      inImages(find.byWidgetPredicate((w) => w is SizedBox && w.height == 77)),
      findsOneWidget,
    );
    expect(
      inImages(
        find.byWidgetPredicate(
          (w) => w is Container && w.margin == const EdgeInsets.all(3),
        ),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<ClipRRect>(inImages(find.byType(ClipRRect))).borderRadius,
      const BorderRadius.all(Radius.circular(5)),
    );
    expect(tester.widget<Icon>(inImages(find.byIcon(Icons.cancel))).color, red);
    expect(
      tester.widget<IconButton>(inImages(find.byType(IconButton))).iconSize,
      21,
    );
  });

  testWidgets('MessageTimeConfig styles the swipe-to-see time', (tester) async {
    const textStyle = TextStyle(fontSize: 19, color: green);
    await mount(
      tester,
      messageListConfig: const MessageListConfig(
        messageTimeConfig: MessageTimeConfig(
          textStyle: textStyle,
          iconColor: red,
          animationCurve: Curves.bounceIn,
        ),
      ),
    );
    Finder inTime(Type type) => find.descendant(
      of: find.byType(MessageTimeWidget, skipOffstage: false),
      matching: find.byType(type, skipOffstage: false),
      skipOffstage: false,
    );
    expect(tester.widget<Text>(inTime(Text)).style, textStyle);
    expect(tester.widget<Icon>(inTime(Icon)).color, red);
    expect(
      tester.widget<SwipeToSeeTime>(find.byType(SwipeToSeeTime)).snapBackCurve,
      Curves.bounceIn,
    );
  });

  group('StatusIconConfig', () {
    Future<void> mountTile(WidgetTester tester, ChatTileConfig config) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChatListItemTile(
              chat: const ChatListItem(
                id: 'c',
                name: 'chat',
                settings: ChatSettings(
                  pinStatus: PinStatus.pinned,
                  muteStatus: MuteStatus.muted,
                ),
              ),
              config: config,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('sizes and colours the pin and mute icons', (tester) async {
      await mountTile(
        tester,
        const ChatTileConfig(
          pinIconConfig: StatusIconConfig(size: 31, color: red),
          muteIconConfig: StatusIconConfig(size: 32, color: blue),
        ),
      );
      final pin = tester.widget<Icon>(find.byIcon(Icons.push_pin));
      final mute = tester.widget<Icon>(find.byIcon(Icons.notifications_off));
      expect((pin.size, pin.color), (31, red));
      expect((mute.size, mute.color), (32, blue));
    });

    testWidgets('replaces the pin and mute icons', (tester) async {
      await mountTile(
        tester,
        const ChatTileConfig(
          pinIconConfig: StatusIconConfig(icon: Text('pin')),
          muteIconConfig: StatusIconConfig(icon: Text('mute')),
        ),
      );
      expect(find.text('pin'), findsOneWidget);
      expect(find.text('mute'), findsOneWidget);
      expect(find.byIcon(Icons.push_pin), findsNothing);
      expect(find.byIcon(Icons.notifications_off), findsNothing);
    });
  });
}
