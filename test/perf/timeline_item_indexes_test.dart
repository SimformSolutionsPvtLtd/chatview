import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_list/message_timeline_adapter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// `itemIndexes` must give the list index of every message and date separator,
/// so the list can find an item again by key after an insert shifts the indices.
void main() {
  final messages = [
    for (var i = 0; i < 12; i++)
      Message(
        id: 'm$i',
        message: 'message $i',
        // 4 messages per day -> 3 days.
        createdAt: DateTime(2026, 10, 1 + i ~/ 4, 9, i),
        sentBy: '1',
      ),
  ];

  MessageTimelineAdapter adapter({
    required bool enableSeparator,
    List<Message>? list,
  }) =>
      MessageTimelineAdapter(
        controller: ChatController(
          initialMessageList: list ?? messages,
          scrollController: ScrollController(),
          currentUser: ChatUser(id: '1', name: 'me'),
          otherUsers: [],
        ),
        sortEnable: true,
        sorter: (a, b) => b.createdAt.compareTo(a.createdAt),
        order: GroupedListOrder.asc,
        enableSeparator: enableSeparator,
      );

  for (final enableSeparator in [false, true]) {
    test('itemIndexes match the list (separators: $enableSeparator)', () {
      final timeline = adapter(enableSeparator: enableSeparator).current;
      final itemCount = timeline.messages.length + timeline.separators.length;

      expect(timeline.itemIndexes.length, itemCount);
      for (var index = 0; index < itemCount; index++) {
        final separator = timeline.separators[index];
        final item = separator != null
            ? MessageTimelineAdapter.separatorKey(separator)
            : timeline
                .messages[index - (timeline.separatorCounts[index] ?? 0)].id;
        expect(timeline.itemIndexes[item], index, reason: 'item at $index');
      }
    });
  }

  test('separators are keyed by their calendar day', () {
    final timeline = adapter(enableSeparator: true).current;
    for (final MapEntry(key: index, value: date)
        in timeline.separators.entries) {
      expect(
        timeline.itemIndexes[DateTime(date.year, date.month, date.day)],
        index,
      );
    }
  });

  group('edge cases', () {
    test('no messages: nothing to show', () {
      for (final enableSeparator in [false, true]) {
        final timeline =
            adapter(enableSeparator: enableSeparator, list: []).current;
        expect(timeline.messages, isEmpty);
        expect(timeline.separators, isEmpty);
        expect(timeline.itemIndexes, isEmpty);
      }
    });

    test('one message: the message and its day separator', () {
      final timeline =
          adapter(enableSeparator: true, list: [messages.first]).current;
      expect(timeline.messages.map((m) => m.id), ['m0']);
      expect(timeline.separators, {1: messages.first.createdAt});
      expect(timeline.itemIndexes, {
        'm0': 0,
        DateTime(2026, 10, 1): 1,
      });
    });

    test('same time on the same day: both kept, one separator', () {
      final time = DateTime(2026, 10, 1, 9);
      final tied = [
        Message(id: 'x', message: 'x', createdAt: time, sentBy: '1'),
        Message(id: 'y', message: 'y', createdAt: time, sentBy: '1'),
      ];
      final timeline = adapter(enableSeparator: true, list: tied).current;
      expect(timeline.messages.map((m) => m.id), containsAll(['x', 'y']));
      expect(timeline.separators.length, 1);
      expect(timeline.itemIndexes.keys, containsAll(['x', 'y']));
    });
  });
}
