import 'package:chatview/src/widgets/reply/swipe_to_reply.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/chat_view_provider_host.dart';

/// Swiping a bubble towards the reply side moves it up to 50px, fires
/// `onSwipe` once at the limit and eases it back on release.
void main() {
  const limit = 50.0;
  const bubble = Key('bubble');

  Future<void> mount(
    WidgetTester tester, {
    required VoidCallback onSwipe,
    bool isMessageByCurrentUser = true,
  }) => tester.pumpWidget(
    ChatViewProviderHost(
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SwipeToReply(
              onSwipe: onSwipe,
              isMessageByCurrentUser: isMessageByCurrentUser,
              // Coloured so it takes part in hit testing, like a real bubble.
              child: const SizedBox(
                key: bubble,
                width: 200,
                height: 40,
                child: ColoredBox(color: Colors.blue),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  double offsetX(WidgetTester tester) => tester
      .widget<Transform>(
        find.ancestor(of: find.byKey(bubble), matching: find.byType(Transform)),
      )
      .transform
      .getTranslation()
      .x;

  testWidgets('own message: moves left, stops at the limit, fires once', (
    tester,
  ) async {
    var swipes = 0;
    await mount(tester, onSwipe: () => swipes++);

    final gesture = await tester.startGesture(const Offset(400, 300));
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    expect(offsetX(tester), -limit);
    expect(swipes, 1);

    // Dragging further, or back and past the limit again, does not fire again.
    await gesture.moveBy(const Offset(-100, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(80, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-80, 0));
    await tester.pump();
    expect(offsetX(tester), -limit);
    expect(swipes, 1);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(offsetX(tester), 0);
  });

  testWidgets('a new drag can fire again after release', (tester) async {
    var swipes = 0;
    await mount(tester, onSwipe: () => swipes++);

    for (var i = 0; i < 2; i++) {
      await tester.drag(find.byKey(bubble), const Offset(-120, 0));
      await tester.pumpAndSettle();
    }
    expect(swipes, 2);
    expect(offsetX(tester), 0);
  });

  testWidgets('received message: moves right, the other way does nothing', (
    tester,
  ) async {
    var swipes = 0;
    await mount(tester, onSwipe: () => swipes++, isMessageByCurrentUser: false);

    final gesture = await tester.startGesture(const Offset(400, 300));
    await gesture.moveBy(const Offset(-120, 0));
    await tester.pump();
    expect(offsetX(tester), 0);
    expect(swipes, 0);

    await gesture.moveBy(const Offset(240, 0));
    await tester.pump();
    expect(offsetX(tester), limit);
    expect(swipes, 1);

    await gesture.up();
    await tester.pumpAndSettle();
  });
}
