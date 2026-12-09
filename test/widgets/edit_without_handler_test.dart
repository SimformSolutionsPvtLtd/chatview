import 'package:chatview/chatview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = ChatUser(id: '1', name: 'me');
const _alice = ChatUser(id: '2', name: 'Alice');

Future<void> _longPressOwnMessage(
  WidgetTester tester, {
  EditMessageCallback? onEditTap,
  ValueSetter<Message>? onPopupEditTap,
  ValueSetter<Message>? onUnsendTap,
}) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = ChatController(
    initialMessageList: [
      Message(
        id: '0',
        message: 'my message',
        createdAt: DateTime(2026, 10, 1, 12),
        sentBy: '1',
      ),
    ],
    scrollController: ScrollController(),
    currentUser: _me,
    otherUsers: const [_alice],
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ChatView(
          chatController: controller,
          chatViewState: ChatViewState.hasMessages,
          onEditTap: onEditTap,
          replyPopupConfig: ReplyPopupConfiguration(
            onEditTap: onPopupEditTap,
            onUnsendTap: onUnsendTap,
          ),
          featureActiveConfig: const FeatureActiveConfig(
            enableMessageEditing: true,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.longPress(find.text('my message'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Edit is offered when onEditTap is set', (tester) async {
    await _longPressOwnMessage(tester, onEditTap: (_, _) {});
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('Edit is hidden without onEditTap', (tester) async {
    await _longPressOwnMessage(tester);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('Edit calls ReplyPopupConfiguration.onEditTap when it is the '
      'only handler', (tester) async {
    Message? edited;
    await _longPressOwnMessage(tester, onPopupEditTap: (m) => edited = m);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(edited?.id, '0');
  });

  testWidgets('Unsend is hidden without onUnsendTap', (tester) async {
    await _longPressOwnMessage(tester);
    expect(find.text('Unsend'), findsNothing);
  });

  testWidgets('Unsend is offered and called when onUnsendTap is set', (
    tester,
  ) async {
    Message? unsent;
    await _longPressOwnMessage(tester, onUnsendTap: (m) => unsent = m);
    await tester.tap(find.text('Unsend'));
    await tester.pumpAndSettle();
    expect(unsent?.id, '0');
  });
}
