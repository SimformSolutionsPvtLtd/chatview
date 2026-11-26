import 'dart:math';

import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message_list/message_timeline_adapter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// `timelineFrom` must order messages exactly like a plain `sort` + order flip,
/// whatever the input looks like (sorted, reversed, shuffled, ties, ...).
void main() {
  // Total order (time, then id) so the reference has one right answer.
  int newestFirst(Message a, Message b) {
    final c = b.createdAt.compareTo(a.createdAt);
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  int oldestFirst(Message a, Message b) => newestFirst(b, a);

  Message msg(int i, DateTime t) =>
      Message(id: 'm$i', message: 'x', createdAt: t, sentBy: '1');

  List<Message> byHours(Iterable<int> hours) => [
        for (final (i, h) in hours.indexed)
          msg(i, DateTime(2026).add(Duration(hours: h))),
      ];

  MessageTimelineAdapter adapter({
    required MessageSorter sorter,
    required GroupedListOrder order,
    bool sortEnable = true,
    bool enableSeparator = false,
  }) =>
      MessageTimelineAdapter(
        controller: ChatController(
          initialMessageList: [],
          scrollController: ScrollController(),
          currentUser: const ChatUser(id: '1', name: 'me'),
          otherUsers: [],
        ),
        sortEnable: sortEnable,
        sorter: sorter,
        order: order,
        enableSeparator: enableSeparator,
      );

  List<String> reference(
    List<Message> input,
    MessageSorter sorter,
    GroupedListOrder order,
  ) {
    final sorted = input.toList()..sort(sorter);
    return (order.isAsc ? sorted : sorted.reversed.toList())
        .map((m) => m.id)
        .toList();
  }

  final rng = Random(42);
  final inputs = <String, List<Message>>{
    'empty': [],
    'one': byHours([0]),
    'two sorted': byHours([0, 1]),
    'two reversed': byHours([1, 0]),
    'chronological': byHours(List.generate(50, (i) => i)),
    'reverse chronological': byHours(List.generate(50, (i) => 50 - i)),
    'shuffled': byHours(List.generate(50, (i) => i)..shuffle(rng)),
    'one swapped pair': byHours([...List.generate(50, (i) => i)]..swap(10, 11)),
    'late message at the end (older than rest)':
        byHours([...List.generate(50, (i) => i + 10), 3]),
    'late message at the start (newer than rest)':
        byHours([99, ...List.generate(50, (i) => i)]),
    'all same time': byHours(List.filled(20, 5)),
    'ties inside a sorted run': byHours([0, 1, 1, 1, 2, 3, 3, 4]),
    'ties inside a reversed run': byHours([4, 3, 3, 2, 1, 1, 1, 0]),
    'sorted then reversed (valley)': byHours([1, 2, 3, 4, 3, 2, 1]),
    'reversed then sorted (hill)': byHours([4, 3, 2, 1, 2, 3, 4]),
  };

  for (final order in GroupedListOrder.values) {
    for (final sorter
        in {'newestFirst': newestFirst, 'oldestFirst': oldestFirst}.entries) {
      for (final input in inputs.entries) {
        for (final sep in [false, true]) {
          test('${input.key} | ${sorter.key} | $order | separators: $sep', () {
            final data = input.value;
            final snapshot = data.map((m) => m.id).toList();
            final timeline = adapter(
              sorter: sorter.value,
              order: order,
              enableSeparator: sep,
            ).timelineFrom(data);

            expect(
              timeline.messages.map((m) => m.id).toList(),
              reference(data, sorter.value, order),
            );
            // The caller's list is left untouched, and is not handed back.
            expect(data.map((m) => m.id).toList(), snapshot);
            expect(identical(timeline.messages, data), isFalse);
            timeline.messages.clear();
            expect(data.length, snapshot.length);
          });
        }
      }
    }
  }

  test('fuzz: 500 random lists with many ties match a plain sort', () {
    for (var run = 0; run < 500; run++) {
      final n = rng.nextInt(40);
      final mode = rng.nextInt(4);
      var hours = List.generate(n, (_) => rng.nextInt(8)); // lots of ties
      if (mode == 1) hours.sort();
      if (mode == 2) hours = (hours..sort()).reversed.toList();
      if (mode == 3 && n > 1) {
        hours.sort();
        hours[rng.nextInt(n)] = rng.nextInt(8); // sorted with one outlier
      }
      final data = byHours(hours);
      for (final order in GroupedListOrder.values) {
        final timeline =
            adapter(sorter: newestFirst, order: order).timelineFrom(data);
        expect(
          timeline.messages.map((m) => m.id).toList(),
          reference(data, newestFirst, order),
          reason: 'run $run hours=$hours order=$order',
        );
      }
    }
  });

  test('ties with a time-only sorter keep a valid order (stability not needed)',
      () {
    int byTimeOnly(Message a, Message b) => b.createdAt.compareTo(a.createdAt);
    final data = byHours([0, 1, 1, 1, 2, 3, 3, 4]);
    final ids = adapter(sorter: byTimeOnly, order: GroupedListOrder.asc)
        .timelineFrom(data)
        .messages;
    expect(ids.length, data.length);
    expect({for (final m in ids) m.id}, {for (final m in data) m.id});
    for (var i = 1; i < ids.length; i++) {
      expect(byTimeOnly(ids[i - 1], ids[i]) <= 0, isTrue);
    }
  });

  test('messages with the same time keep their arrival order on screen', () {
    int byTimeOnly(Message a, Message b) => b.createdAt.compareTo(a.createdAt);
    List<String> ids(List<int> hours) =>
        adapter(sorter: byTimeOnly, order: GroupedListOrder.asc)
            .timelineFrom(byHours(hours))
            .messages
            .map((m) => m.id)
            .toList();

    // Index 0 is drawn at the bottom, so m1 (sent first) shows above m2.
    // Already in time order:
    expect(ids([0, 1, 1, 2]), ['m3', 'm2', 'm1', 'm0']);
    // Out of order, so the list is sorted:
    expect(ids([0, 1, 1, -1]), ['m2', 'm1', 'm0', 'm3']);
  });

  test('sortEnable: false only reverses, no sorting', () {
    final data = byHours([3, 1, 2]);
    final out = adapter(
      sorter: newestFirst,
      order: GroupedListOrder.asc,
      sortEnable: false,
    ).timelineFrom(data).messages.map((m) => m.id).toList();
    expect(out, ['m2', 'm1', 'm0']);
  });
}

extension on List<int> {
  void swap(int a, int b) {
    final t = this[a];
    this[a] = this[b];
    this[b] = t;
  }
}
