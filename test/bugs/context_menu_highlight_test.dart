import 'package:chatview/src/widgets/chat_list/chat_list_tile_context_menu_web.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The chat tile's MenuAnchor on desktop: it opens at the pointer, closes on
/// Escape or a tap in a custom action, and highlights the tile whose menu is
/// open.
void main() {
  late ValueNotifier<String?> highlight;
  setUp(() => highlight = ValueNotifier<String?>(null));
  tearDown(() => highlight.dispose());

  Widget tile(String chatId, {List<Widget> actions = const [Text('Delete')]}) {
    return ChatListTileContextMenuWeb(
      chatId: chatId,
      actions: actions,
      errorColor: Colors.red,
      highlightColor: Colors.grey,
      highlightNotifier: highlight,
      child: SizedBox(width: 200, height: 60, child: Text(chatId)),
    );
  }

  Future<void> mount(WidgetTester tester, Widget body) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(alignment: Alignment.topLeft, child: body),
        ),
      ),
    );
  }

  Future<void> rightClick(WidgetTester tester, Offset position) async {
    await tester.tapAt(position, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
  }

  testWidgets('removing a tile with its menu open clears the highlight', (
    tester,
  ) async {
    final showTile = ValueNotifier(true);
    addTearDown(showTile.dispose);
    await mount(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: showTile,
        builder: (_, show, _) => show ? tile('alice') : const SizedBox.shrink(),
      ),
    );

    await tester.tap(find.text('alice'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(highlight.value, 'alice');

    showTile.value = false;
    await tester.pumpAndSettle();
    expect(highlight.value, isNull);
  });

  testWidgets('opens at the pointer', (tester) async {
    await mount(tester, tile('alice'));
    const pointer = Offset(150, 40);

    await rightClick(tester, pointer);

    final menuItem = tester.getRect(find.byType(MenuItemButton));
    expect(menuItem.left, inInclusiveRange(pointer.dx, pointer.dx + 16));
    expect(menuItem.top, inInclusiveRange(pointer.dy, pointer.dy + 16));
  });

  testWidgets('Escape closes the menu and clears the highlight', (
    tester,
  ) async {
    await mount(tester, tile('alice'));
    await rightClick(tester, tester.getCenter(find.text('alice')));
    expect(find.text('Delete'), findsOneWidget);
    expect(highlight.value, 'alice');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Delete'), findsNothing);
    expect(highlight.value, isNull);
  });

  testWidgets('opening another tile menu moves the highlight to that tile', (
    tester,
  ) async {
    await mount(tester, Column(children: [tile('alice'), tile('bob')]));

    // Open alice's menu at its left edge and click bob at its right edge,
    // so the open menu does not cover the click.
    await rightClick(
      tester,
      tester.getTopLeft(find.text('alice')) + const Offset(4, 4),
    );
    expect(highlight.value, 'alice');

    await rightClick(
      tester,
      tester.getBottomRight(find.text('bob')) - const Offset(4, 4),
    );
    expect(highlight.value, 'bob');
  });

  testWidgets('a custom action with its own tap handler closes the menu', (
    tester,
  ) async {
    var muted = 0;
    await mount(
      tester,
      tile(
        'alice',
        actions: [
          GestureDetector(onTap: () => muted++, child: const Text('Mute')),
        ],
      ),
    );
    await rightClick(tester, tester.getCenter(find.text('alice')));

    await tester.tap(find.text('Mute'));
    await tester.pumpAndSettle();

    expect(muted, 1);
    expect(find.text('Mute'), findsNothing);
    expect(highlight.value, isNull);
  });
}
