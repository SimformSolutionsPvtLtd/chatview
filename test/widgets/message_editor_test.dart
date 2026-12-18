import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_provider.dart';
import 'package:chatview/src/widgets/message_input/chatui_textfield.dart';
import 'package:chatview/src/widgets/message_input/message_editor_controller.dart';
import 'package:chatview/src/widgets/message_list/chat_groupedlist_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _me = ChatUser(id: '1', name: 'me');
const _alice = ChatUser(id: '2', name: 'Alice');

final _mine = Message(
  id: '0',
  message: 'my message',
  createdAt: DateTime(2026, 10, 1, 12),
  sentBy: '1',
);
final _hers = Message(
  id: '1',
  message: 'her message',
  createdAt: DateTime(2026, 10, 1, 12, 1),
  sentBy: '2',
);

Future<void> _mount(
  WidgetTester tester, {
  EditMessageCallback? onEditTap,
  StringMessageCallBack? onSendTap,
}) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ChatView(
          chatController: ChatController(
            initialMessageList: [_mine, _hers],
            scrollController: ScrollController(),
            currentUser: _me,
            otherUsers: const [_alice],
          ),
          chatViewState: ChatViewState.hasMessages,
          onEditTap: onEditTap,
          onSendTap: onSendTap,
          featureActiveConfig: const FeatureActiveConfig(
            enableMessageEditing: true,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

BuildContext _below(WidgetTester tester) =>
    tester.element(find.byType(ChatGroupedListWidget));

MessageEditorController _editor(WidgetTester tester) =>
    ChatViewProvider.of(_below(tester)).editor;

String _text(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('Edit fills the text field and closing it clears the text', (
    tester,
  ) async {
    await _mount(tester, onEditTap: (_, _) {});
    await tester.longPress(find.text('my message'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Editing'), findsOneWidget);
    expect(_text(tester), 'my message');

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Editing'), findsNothing);
    expect(_text(tester), isEmpty);
  });

  testWidgets('sending an edit calls onEditTap with the new text', (
    tester,
  ) async {
    Message? original;
    Message? updated;
    await _mount(
      tester,
      onEditTap: (o, u) {
        original = o;
        updated = u;
      },
    );
    _editor(tester).edit(_mine);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'changed');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(original?.id, '0');
    expect(updated?.message, 'changed');
    expect(find.text('Editing'), findsNothing);
    expect(_text(tester), isEmpty);
  });

  testWidgets('a reply leaves edit mode and ChatView helpers read and close '
      'it', (tester) async {
    await _mount(tester, onEditTap: (_, _) {});
    _editor(tester)
      ..edit(_mine)
      ..reply(_hers, _me);
    await tester.pump();

    expect(find.text('Editing'), findsNothing);
    expect(_text(tester), isEmpty);
    expect(find.text('Replying to Alice'), findsOneWidget);
    expect(ChatView.getReplyMessage(_below(tester))?.messageId, '1');

    ChatView.closeReplyMessageView(_below(tester));
    await tester.pump();
    expect(find.text('Replying to Alice'), findsNothing);
    expect(ChatView.getReplyMessage(_below(tester))?.message, isEmpty);
    // Edit's text starts the typing debounce.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('sending an image without text closes the reply preview', (
    tester,
  ) async {
    final sent = <(String, ReplyMessage, MessageType)>[];
    await _mount(tester, onSendTap: (m, r, t) => sent.add((m, r, t)));
    _editor(tester).reply(_hers, _me);
    await tester.pump();
    expect(find.text('Replying to Alice'), findsOneWidget);

    tester
        .widget<ChatUITextField>(find.byType(ChatUITextField))
        .onImageSelected('image.png', '');
    await tester.pumpAndSettle();

    expect(sent.single.$1, 'image.png');
    expect(sent.single.$2.messageId, '1');
    expect(sent.single.$3, MessageType.image);
    expect(find.text('Replying to Alice'), findsNothing);
    // scrollToLastMessage leaves a short timer behind.
    await tester.pump(const Duration(seconds: 1));
  });
}
