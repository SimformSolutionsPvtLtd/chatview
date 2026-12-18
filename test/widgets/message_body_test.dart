import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message/message_body.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/chat_view_provider_host.dart';

Message _message({Reaction? reaction}) => Message(
  id: '1',
  message: 'hello',
  createdAt: DateTime(2026, 11, 18),
  sentBy: '1',
  reaction: reaction,
);

Future<void> _mount(WidgetTester tester, MessageBody body) => tester.pumpWidget(
  ChatViewProviderHost(
    child: MaterialApp(home: Scaffold(body: body)),
  ),
);

EdgeInsets _bodyPadding(WidgetTester tester) =>
    tester
            .widget<Padding>(
              find
                  .descendant(
                    of: find.byType(MessageBody),
                    matching: find.byType(Padding),
                  )
                  .first,
            )
            .padding
        as EdgeInsets;

/// The message, what sits under it, and the room kept for its reactions.
void main() {
  testWidgets('shows the status below the bubble', (tester) async {
    await _mount(
      tester,
      MessageBody(
        message: _message(),
        isMessageBySender: true,
        isOutsideBubbleEmoji: false,
        highlightColor: Colors.grey,
        highlightScale: 1.2,
        isFirstInGroup: true,
        isLastInGroup: true,
        statusBelowBubble: const Text('sending'),
      ),
    );

    expect(find.text('hello'), findsOneWidget);
    expect(find.text('sending'), findsOneWidget);
  });

  testWidgets('has no status when none is given', (tester) async {
    await _mount(
      tester,
      MessageBody(
        message: _message(),
        isMessageBySender: false,
        isOutsideBubbleEmoji: false,
        highlightColor: Colors.grey,
        highlightScale: 1.2,
        isFirstInGroup: true,
        isLastInGroup: true,
      ),
    );

    expect(find.text('hello'), findsOneWidget);
    expect(find.text('sending'), findsNothing);
  });

  testWidgets('keeps room below the bubble only when it has reactions', (
    tester,
  ) async {
    await _mount(
      tester,
      MessageBody(
        message: _message(),
        isMessageBySender: false,
        isOutsideBubbleEmoji: false,
        highlightColor: Colors.grey,
        highlightScale: 1.2,
        isFirstInGroup: true,
        isLastInGroup: true,
      ),
    );
    expect(_bodyPadding(tester).bottom, 0);

    await _mount(
      tester,
      MessageBody(
        message: _message(
          reaction: Reaction(reactions: ['👍'], reactedUserIds: ['2']),
        ),
        isMessageBySender: false,
        isOutsideBubbleEmoji: false,
        highlightColor: Colors.grey,
        highlightScale: 1.2,
        isFirstInGroup: true,
        isLastInGroup: true,
      ),
    );
    expect(_bodyPadding(tester).bottom, 6);
  });
}
