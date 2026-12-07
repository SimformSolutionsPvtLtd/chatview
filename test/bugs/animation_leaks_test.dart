import 'package:chatview/src/widgets/chat_list/auto_animate_sliver_list.dart';
import 'package:chatview/src/widgets/chat_list/icon_scale_animation.dart';
import 'package:chatview/src/widgets/chat_list/last_message_view.dart';
import 'package:chatview/src/widgets/sending_animation/sending_label_text.dart';
import 'package:chatview/src/widgets/sending_animation/sending_text_label.dart';
import 'package:chatview/src/widgets/sending_animation/slide_out_indicator.dart';
import 'package:chatview/src/widgets/type_indicator/type_indicator_widget.dart';
import 'package:chatview/src/models/config_models/chat_view/type_indicator/type_indicator_configuration.dart';
import 'package:chatview/src/widgets/type_indicator/typing_dots_bubble.dart';
import 'package:chatview_utils/chatview_utils.dart';
import 'package:chatview/chatview.dart' show LastMessageStatusConfig;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

/// Sending indicators start no animation for a settled message, and a custom
/// typing indicator runs no dot tickers and scales out when hidden.
void main() {
  // Leaks are checked only in the tests that opt in with `leakTracked`.
  LeakTesting.settings = LeakTesting.settings.withIgnoredAll();
  LeakTesting.enable();

  Widget app(Widget child) =>
      MaterialApp(home: Scaffold(body: Center(child: child)));

  final labelFade = find.descendant(
    of: find.byType(SendingTextLabel),
    matching: find.byType(FadeTransition),
  );

  testWidgets('a label built already sent shows no text and no animation',
      (tester) async {
    await tester.pumpWidget(
      app(const SendingTextLabel(MessageStatus.read, color: Colors.grey)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SendingLabelText), findsNothing);
    expect(labelFade, findsNothing);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a pending label collapses once the message is sent',
      (tester) async {
    await tester.pumpWidget(
      app(const SendingTextLabel(MessageStatus.pending, color: Colors.grey)),
    );
    expect(find.byType(SendingLabelText), findsOneWidget);
    expect(labelFade, findsNothing);

    await tester.pumpWidget(
      app(const SendingTextLabel(MessageStatus.delivered, color: Colors.grey)),
    );
    await tester.pumpAndSettle();
    final align = tester.widget<Align>(
      find
          .ancestor(
            of: labelFade,
            matching: find.byType(Align),
          )
          .first,
    );
    expect(align.heightFactor, 0);
  });

  testWidgets('a dot built already sent schedules no frames', (tester) async {
    await tester.pumpWidget(
      app(const SlideOutIndicator(MessageStatus.read, color: Colors.grey)),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);

    // Sending again (retry) still animates.
    await tester.pumpWidget(
      app(const SlideOutIndicator(MessageStatus.pending, color: Colors.grey)),
    );
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('a custom typing indicator runs no dot tickers', (tester) async {
    const custom = Key('custom');
    Widget indicator({required bool show}) => app(
          TypingIndicator(
            showIndicator: show,
            typeIndicatorConfig: const TypeIndicatorConfiguration(
              customIndicator: SizedBox(key: custom, width: 20, height: 20),
            ),
          ),
        );

    await tester.pumpWidget(indicator(show: true));
    // Would time out if the repeating dot controllers were running.
    await tester.pumpAndSettle();
    expect(find.byKey(custom), findsOneWidget);
    expect(find.byType(TypingDotsBubble), findsNothing);

    // Hiding scales the custom indicator out; the dots never take its place.
    await tester.pumpWidget(indicator(show: false));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(custom), findsOneWidget);
    expect(find.byType(TypingDotsBubble), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byKey(custom), findsNothing);
  });

  // Fails on any undisposed CurvedAnimation, so a per-rebuild one is caught.
  final leakTracked = LeakTesting.settings.withTrackedAll();

  testWidgets('rebuilding IconScaleAnimation leaks nothing', (tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pumpWidget(
        app(IconScaleAnimation(tag: 't', enable: i.isEven, child: Text('$i'))),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }, experimentalLeakTesting: leakTracked);

  testWidgets('rebuilding AutoAnimateSliverList mid-move leaks nothing',
      (tester) async {
    final controller = AutoAnimateSliverListController<String>(
      items: ['a', 'b'],
      itemKeyExtractor: (item) => item,
    );
    Widget list(List<String> items) => MaterialApp(
          home: CustomScrollView(
            slivers: [
              AutoAnimateSliverList<String>(
                items: items,
                controller: controller,
                builder: (_, __, ___, item) => SizedBox(
                  height: 40,
                  child: Text(item),
                ),
              ),
            ],
          ),
        );

    await tester.pumpWidget(list(['a', 'b']));
    // Reorder, then rebuild a few times while the items move.
    await tester.pumpWidget(list(['b', 'a']));
    for (var i = 0; i < 5; i++) {
      await tester.pumpWidget(list(['b', 'a']));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.pumpAndSettle();
    expect(find.text('a'), findsOneWidget);

    // Unmount before disposing the controller the list still uses.
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  }, experimentalLeakTesting: leakTracked);

  testWidgets('a sent label shows again on retry', (tester) async {
    await tester.pumpWidget(
      app(const SendingTextLabel(MessageStatus.delivered, color: Colors.grey)),
    );
    await tester.pumpWidget(
      app(const SendingTextLabel(MessageStatus.pending, color: Colors.grey)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SendingLabelText), findsOneWidget);
    final align = tester.widget<Align>(
      find.ancestor(of: labelFade, matching: find.byType(Align)).first,
    );
    expect(align.heightFactor, 1);
  }, experimentalLeakTesting: leakTracked);

  group('default typing dots', () {
    Widget indicator({required bool show, Widget? custom}) => app(
          TypingIndicator(
            showIndicator: show,
            typeIndicatorConfig:
                TypeIndicatorConfiguration(customIndicator: custom),
          ),
        );

    testWidgets('stop ticking once hidden', (tester) async {
      await tester.pumpWidget(indicator(show: true));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isTrue);

      await tester.pumpWidget(indicator(show: false));
      // Would time out if the dot controllers kept repeating.
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('keep ticking after a quick hide then show', (tester) async {
      await tester.pumpWidget(indicator(show: true));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(indicator(show: false));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(indicator(show: true));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(TypingDotsBubble), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('follow a custom indicator added or removed while shown',
        (tester) async {
      const custom = SizedBox(width: 20, height: 20);
      await tester.pumpWidget(indicator(show: true, custom: custom));
      await tester.pumpAndSettle();

      // Custom removed: the default dots take over and animate.
      await tester.pumpWidget(indicator(show: true));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TypingDotsBubble), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isTrue);

      // Custom added back: the dot tickers stop.
      await tester.pumpWidget(indicator(show: true, custom: custom));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  testWidgets('an image preview keeps its key when the payload changes',
      (tester) async {
    Widget preview(String payload) => app(
          LastMessageView(
            unreadCount: 0,
            lastMessage: Message(
              id: '1',
              message: payload,
              createdAt: DateTime(2026),
              sentBy: '2',
              messageType: MessageType.image,
            ),
            lastMessageType: MessageType.image,
            showStatusIcon: false,
            statusConfig: const LastMessageStatusConfig(),
            iconColor: Colors.grey,
          ),
        );

    await tester.pumpWidget(preview('data:image/png;base64,AAAA'));
    await tester.pumpWidget(preview('data:image/png;base64,BBBB'));
    // Same key: AnimatedSwitcher keeps one child instead of cross-fading two.
    expect(find.byIcon(Icons.photo), findsOneWidget);
  });
}
