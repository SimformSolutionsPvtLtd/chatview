import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/chat_bubble/bubble_slide.dart';
import 'package:chatview/src/widgets/chat_bubble/fading_message_time.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Swipe-to-see-time: the messages follow the finger up to 120 px and the
/// time fades in with the same distance.
void main() {
  const revealDistance = 120.0;

  Future<void> pumpChat(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final base = DateTime(2026, 10, 1, 12);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: ChatController(
              initialMessageList: [
                for (var i = 0; i < 3; i++)
                  Message(
                    id: '$i',
                    message: 'message $i',
                    createdAt: base.add(Duration(hours: i)),
                    sentBy: i.isEven ? '1' : '2',
                  ),
              ],
              scrollController: ScrollController(),
              currentUser: ChatUser(id: '1', name: 'me'),
              otherUsers: [ChatUser(id: '2', name: 'other')],
            ),
            chatViewState: ChatViewState.hasMessages,
            featureActiveConfig: const FeatureActiveConfig(
              enableTextField: false,
            ),
          ),
        ),
      ),
    );
    // The chat scrolls to the last message on a 300ms timer at startup.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
  }

  /// How far the first bubble has slid, in logical pixels.
  double slideDx(WidgetTester tester) => tester
      .widget<Transform>(
        find
            .descendant(
              of: find.byType(BubbleSlide).first,
              matching: find.byType(Transform),
            )
            .first,
      )
      .transform
      .getTranslation()
      .x;

  /// Opacity of the first time label, or 0 while it is hidden.
  double labelOpacity(WidgetTester tester) {
    final label = find.byType(FadingMessageTime).first;
    final opacity = find.descendant(of: label, matching: find.byType(Opacity));
    return opacity.evaluate().isEmpty
        ? 0
        : tester.widget<Opacity>(opacity.first).opacity;
  }

  testWidgets('dragging far left stops at the reveal distance', (tester) async {
    await pumpChat(tester);

    final gesture = await tester.startGesture(const Offset(400, 800));
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-300, 0));
    await tester.pump();

    expect(slideDx(tester), -revealDistance);
    expect(labelOpacity(tester), 1);

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('dragging right at rest does not move the messages', (
    tester,
  ) async {
    await pumpChat(tester);

    final gesture = await tester.startGesture(const Offset(400, 800));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(200, 0));
    await tester.pump();

    expect(slideDx(tester), 0);
    expect(labelOpacity(tester), 0);

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the label opacity equals the slide over the distance', (
    tester,
  ) async {
    await pumpChat(tester);

    final gesture = await tester.startGesture(const Offset(400, 800));
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();

    final dx = slideDx(tester);
    expect(dx, inExclusiveRange(-revealDistance, 0));
    expect(labelOpacity(tester), closeTo(-dx / revealDistance, 1e-9));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(slideDx(tester), 0);
    expect(labelOpacity(tester), 0);
  });
}
