import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_provider.dart';
import 'package:chatview/src/widgets/message_input/emoji_picker_widget.dart';
import 'package:chatview/src/widgets/message_list/chat_groupedlist_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = ChatUser(id: '1', name: 'me');
const _alice = ChatUser(id: '2', name: 'Alice');
const _bob = ChatUser(id: '3', name: 'Bob');

Future<ChatController> _mount(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(400, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = ChatController(
    initialMessageList: [
      for (var i = 0; i < 4; i++)
        Message(
          id: '$i',
          message: 'message $i',
          createdAt: DateTime(2026, 10, 1, 12, i),
          sentBy: i.isEven ? '2' : '3',
        ),
    ],
    scrollController: ScrollController(),
    currentUser: _me,
    otherUsers: const [_alice, _bob],
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ChatView(
          chatController: controller,
          chatViewState: ChatViewState.hasMessages,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('reply title follows each new reply', (tester) async {
    await _mount(tester);
    final replyMessage = ChatViewProvider.of(
      tester.element(find.byType(ChatGroupedListWidget)),
    ).editor.replyMessage;

    replyMessage.value = const ReplyMessage(
      message: 'hello',
      replyTo: '2',
      replyBy: '1',
    );
    await tester.pump();
    expect(find.text('Replying to Alice'), findsOneWidget);

    replyMessage.value = const ReplyMessage(
      message: 'hi again',
      replyTo: '3',
      replyBy: '1',
    );
    await tester.pump();
    expect(find.text('Replying to Bob'), findsOneWidget);
    expect(find.text('Replying to Alice'), findsNothing);

    // Let the text field's own timers finish before the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('popup reaction goes to the message that was long-pressed', (
    tester,
  ) async {
    final controller = await _mount(tester);

    Future<void> longPress(String text) async {
      final g = await tester.startGesture(tester.getCenter(find.text(text)));
      for (var i = 0; i < 70; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await longPress('message 0');
    await tester.tap(find.text('👍'));
    await tester.pumpAndSettle();
    await longPress('message 2');
    await tester.tap(find.text('😂'));
    await tester.pumpAndSettle();

    Reaction? reactionOf(String id) =>
        controller.initialMessageList.firstWhere((m) => m.id == id).reaction;
    expect(reactionOf('0')?.reactions, ['👍']);
    expect(reactionOf('2')?.reactions, ['😂']);
  });

  testWidgets('popup forgets the pressed message after it hides', (
    tester,
  ) async {
    final controller = await _mount(tester);

    final g = await tester.startGesture(
      tester.getCenter(find.text('message 0')),
    );
    for (var i = 0; i < 70; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('👍'), findsOneWidget);

    // Hide, then show again without a new long-press, so no message is set.
    final showPopUp = ChatViewProvider.of(
      tester.element(find.byType(ChatGroupedListWidget)),
    ).showPopUp;
    showPopUp.value = false;
    await tester.pump();
    showPopUp.value = true;
    await tester.pump(); // build, which starts the scale animation
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('👍'));
    await tester.pumpAndSettle();

    final reaction = controller.initialMessageList
        .firstWhere((m) => m.id == '0')
        .reaction;
    expect(reaction.reactions, isEmpty);
  });

  testWidgets('rotating closes the popup and the reply bar', (tester) async {
    await _mount(tester);
    await tester.longPress(find.text('message 3'));
    await tester.pumpAndSettle();
    expect(find.text('👍'), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);

    // A keyboard change keeps the screen size, so both stay open.
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(find.text('👍'), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);
    tester.view.resetViewInsets();

    tester.view.physicalSize = const Size(800, 400);
    await tester.pumpAndSettle();
    expect(find.text('👍'), findsNothing);
    expect(find.text('Reply'), findsNothing);

    await tester.longPress(find.text('message 3'));
    await tester.pumpAndSettle();
    expect(find.text('👍').hitTestable(), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);
  });

  testWidgets('rotating with the emoji sheet open keeps the reaction', (
    tester,
  ) async {
    final controller = await _mount(tester);
    await tester.longPress(find.text('message 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).last);
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(800, 400);
    await tester.pumpAndSettle();
    tester
        .widget<EmojiPickerWidget>(find.byType(EmojiPickerWidget))
        .onSelected('😀');
    await tester.pumpAndSettle();

    expect(controller.initialMessageList.last.reaction.reactions, ['😀']);
    expect(find.byType(EmojiPickerWidget), findsNothing);
    expect(find.text('Reply'), findsNothing);
  });

  testWidgets('rotating keeps a snack bar of the app', (tester) async {
    await _mount(tester);
    ScaffoldMessenger.of(tester.element(find.byType(ChatView)))
        .showSnackBar(const SnackBar(content: Text('Saved')));
    await tester.pump(const Duration(milliseconds: 500));

    tester.view.physicalSize = const Size(800, 400);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Saved'), findsOneWidget);
  });
}
