import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_list/message_timeline_adapter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Cost of one `timelineFrom` call (what every message event pays) by list size.
/// Run: flutter test test/perf/timeline_cost_test.dart
void main() {
  for (final n in [1000, 5000, 20000]) {
    for (final sep in [false, true]) {
      test('timelineFrom, $n messages, separators: $sep', () {
        final messages = [
          for (var i = 0; i < n; i++)
            Message(
              id: 'm$i',
              message: 'message $i',
              // 20 messages per day.
              createdAt: DateTime(2026, 1, 1).add(Duration(hours: i * 1)),
              sentBy: '1',
            ),
        ];
        final adapter = MessageTimelineAdapter(
          controller: ChatController(
            initialMessageList: messages,
            scrollController: ScrollController(),
            currentUser: ChatUser(id: '1', name: 'me'),
            otherUsers: [],
          ),
          sortEnable: true,
          sorter: (a, b) => b.createdAt.compareTo(a.createdAt),
          order: GroupedListOrder.asc,
          enableSeparator: sep,
        );

        for (var i = 0; i < 5; i++) {
          adapter.timelineFrom(messages); // warm up the JIT
        }
        const runs = 30;
        final sw = Stopwatch()..start();
        for (var i = 0; i < runs; i++) {
          adapter.timelineFrom(messages);
        }
        sw.stop();
        // ignore: avoid_print
        print('n=$n sep=$sep: '
            '${(sw.elapsedMicroseconds / runs / 1000).toStringAsFixed(2)} ms/call');
      });
    }
  }
}
