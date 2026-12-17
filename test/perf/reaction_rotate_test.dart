import 'package:chatview/chatview.dart';
import 'package:chatview/src/utils/measure_size.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('reaction chip stays on screen after rotating', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    final controller = ChatController(
      initialMessageList: [
        Message(
          id: '1',
          message: 'Hiiii',
          createdAt: DateTime(2026, 11, 18),
          sentBy: '1',
          reaction: Reaction(
            reactions: ['👍', '😂', '😮', '🥹', '❤️'],
            reactedUserIds: ['2', '2', '2', '2', '2'],
          ),
        ),
      ],
      scrollController: ScrollController(),
      currentUser: const ChatUser(id: '1', name: 'me'),
      otherUsers: const [ChatUser(id: '2', name: 'other')],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            featureActiveConfig: const FeatureActiveConfig(
              enableTextField: false,
            ),
          ),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    String report(String tag) {
      final chip = tester.getRect(find.byType(MeasureSize));
      final bubble = tester.getRect(find.text('Hiiii'));
      return '$tag screenW=${tester.view.physicalSize.width} '
          'bubbleRight~${bubble.right.toStringAsFixed(0)} '
          'chip=${chip.left.toStringAsFixed(0)}..${chip.right.toStringAsFixed(0)}';
    }

    await settle();
    debugPrint(report('portrait '));
    tester.view.physicalSize = const Size(800, 360);
    await settle();
    debugPrint(report('landscape'));
    final chip = tester.getRect(find.byType(MeasureSize));
    expect(chip.right, lessThanOrEqualTo(800.5));
    tester.view.physicalSize = const Size(360, 800);
    await settle();
    debugPrint(report('portrait2'));
    expect(
      tester.getRect(find.byType(MeasureSize)).right,
      lessThanOrEqualTo(360.5),
    );
  });
}
