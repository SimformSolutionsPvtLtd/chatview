import 'package:chatview/src/widgets/message_list/message_rebuild_gate.dart';
import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rebuilds a bubble only when its signature changes', (
    tester,
  ) async {
    final message = Message(
      id: '1',
      message: 'hi',
      createdAt: DateTime(2026),
      sentBy: 'a',
    );
    var builds = 0;

    Future<void> pump({bool lastInGroup = true, bool lastMessage = true}) =>
        tester.pumpWidget(
          MessageRebuildGate(
            signature: MessageSignature(
              message: message,
              slideAnimation: null,
              isFirstInGroup: true,
              isLastInGroup: lastInGroup,
              enableScrollToRepliedMessage: false,
              isLastMessage: lastMessage,
            ),
            builder: () {
              builds++;
              return const SizedBox();
            },
          ),
        );

    await pump();
    await pump();
    expect(builds, 1, reason: 'same inputs: reuse the built widget');

    // The controller changes reactions in place on the same instance.
    message.reaction.reactions.add('👍');
    message.reaction.reactedUserIds.add('a');
    await pump();
    expect(builds, 2, reason: 'in-place reaction change');

    await pump(lastInGroup: false);
    expect(builds, 3, reason: 'grouping flag changed');

    // A newer message arrived: this one keeps its place but is no longer last.
    await pump(lastInGroup: false, lastMessage: false);
    expect(builds, 4, reason: 'stopped being the last message');
    await pump(lastInGroup: false);

    // A replaced instance (even with equal data) must rebuild.
    final copy = message.copyWith();
    await tester.pumpWidget(
      MessageRebuildGate(
        signature: MessageSignature(
          message: copy,
          slideAnimation: null,
          isFirstInGroup: true,
          isLastInGroup: false,
          enableScrollToRepliedMessage: false,
          isLastMessage: true,
        ),
        builder: () {
          builds++;
          return const SizedBox();
        },
      ),
    );
    expect(builds, 6, reason: 'new Message instance');
  });
}
