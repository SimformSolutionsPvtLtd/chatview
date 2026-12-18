import 'package:chatview/chatview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The plus overlay slides out for 250 ms before it is removed. A second tap
/// in that time used to remove the entry twice, and closing the screen left it
/// on the root overlay.
void main() {
  var taps = 0;

  Future<void> mount(
    WidgetTester tester, {
    int optionCount = 1,
    Color menuBackgroundColor = Colors.white,
  }) async {
    taps = 0;
    final controller = ChatController(
      initialMessageList: const [],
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
            featureActiveConfig: const FeatureActiveConfig(),
            sendMessageConfig: SendMessageConfiguration(
              textFieldConfig: TextFieldConfiguration(
                leadingActions: (_, _) => [
                  OverlayActionButton(
                    icon: const Icon(Icons.add),
                    menuBackgroundColor: menuBackgroundColor,
                    actions: [
                      for (var i = 0; i < optionCount; i++)
                        OverlayActionWidget(
                          icon: Icon(
                            Icons.photo,
                            key: i == 0 ? const Key('option') : null,
                          ),
                          label: 'Photo $i',
                          onTap: (_) => taps++,
                        ),
                    ],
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

  testWidgets('dismissing twice while it slides out removes it once', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('option')), findsOneWidget);

    await tester.tap(find.byKey(const Key('option')));
    await tester.pump(const Duration(milliseconds: 50));
    // Second dismiss in the middle of the slide-out.
    await tester.tap(find.byKey(const Key('option')), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('option')), findsNothing);
    expect(taps, greaterThanOrEqualTo(1));
  });

  testWidgets('closing the screen removes an open overlay', (tester) async {
    await mount(tester);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('option')), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('option')), findsNothing);
  });

  /// The overlay is positioned once from the button's position when it opens,
  /// so after the button moves it would float where the button used to be.
  testWidgets('rotating the screen closes an open overlay', (tester) async {
    await mount(tester);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('option')), findsOneWidget);

    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = tester.view.physicalSize.flipped;
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('option')), findsNothing);
  });

  testWidgets('the keyboard closing or opening closes an open overlay', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('option')), findsOneWidget);

    addTearDown(tester.view.resetViewInsets);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('option')), findsNothing);
  });

  /// The menu lives in the root overlay, outside the Scaffold that removes the
  /// safe-area insets, so its horizontal list padded itself by them. In
  /// landscape that pushed the options off the left of the menu and made it
  /// scroll with room to spare.
  testWidgets('ignores the safe-area insets of the screen', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.padding = const FakeViewPadding(right: 40);
    await mount(tester, optionCount: 2);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final menu = find.byWidgetPredicate(
      (w) => w is ListView && w.scrollDirection == Axis.horizontal,
    );
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: menu, matching: find.byType(Scrollable)),
    );
    expect(scrollable.position.maxScrollExtent, 0);
  });

  /// The menu is opaque and slides over the input bar, so without a fade it
  /// popped in and out on top of the + and mic buttons.
  testWidgets('fades in and out instead of popping', (tester) async {
    await mount(tester);
    final fade = find.ancestor(
      of: find.byKey(const Key('option')),
      matching: find.byType(FadeTransition),
    );

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final opening = tester.widget<FadeTransition>(fade.first).opacity.value;
    expect(opening, inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final closing = tester.widget<FadeTransition>(fade.first).opacity.value;
    expect(closing, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('option')), findsNothing);
  });

  Future<Color?> openMenuColor(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    final box = tester.widget<Container>(
      find
          .ancestor(
            of: find.byKey(const Key('option')),
            matching: find.byType(Container),
          )
          .first,
    );
    return (box.decoration! as BoxDecoration).color;
  }

  testWidgets('the menu is white by default', (tester) async {
    await mount(tester);
    expect(await openMenuColor(tester), Colors.white);
  });

  testWidgets('the menu uses menuBackgroundColor', (tester) async {
    await mount(tester, menuBackgroundColor: Colors.black);
    expect(await openMenuColor(tester), Colors.black);
  });
}
