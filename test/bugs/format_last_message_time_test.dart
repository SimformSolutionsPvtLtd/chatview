import 'package:chatview/src/extensions/extensions.dart';
import 'package:chatview/src/utils/helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

/// The chat list shows the time for today, the weekday for the previous six
/// days and the date before that.
void main() {
  const pattern = 'dd/MM/yyyy';
  final now = DateTime.now();

  DateTime daysAgo(int days) =>
      DateTime(now.year, now.month, now.day - days, 12);

  test('today shows the time', () {
    final today = DateTime(now.year, now.month, now.day);
    expect(
      formatLastMessageTime(today, pattern),
      DateFormat('hh:mm a').format(today),
    );
  });

  test('yesterday to six days ago show the weekday', () {
    for (var days = 1; days <= 6; days++) {
      final date = daysAgo(days);
      expect(
        formatLastMessageTime(date, pattern),
        DateFormat('EEEE').format(date),
        reason: '$days days ago',
      );
    }
  });

  test('seven days ago shows the date', () {
    final date = daysAgo(7);
    expect(
      formatLastMessageTime(date, pattern),
      DateFormat(pattern).format(date),
    );
  });

  test('a UTC timestamp is judged on the local day', () {
    for (final days in [6, 7]) {
      final date = daysAgo(days);
      expect(
        formatLastMessageTime(date.toUtc(), pattern),
        formatLastMessageTime(date, pattern),
      );
    }
  });

  group('calendarDaysUntil', () {
    test('ignores the time of day', () {
      expect(
        DateTime(
          2026,
          11,
          18,
          23,
          59,
        ).calendarDaysUntil(DateTime(2026, 11, 19, 0, 1)),
        1,
      );
    });

    test('a DST week is still seven calendar days', () {
      // US clocks go forward on Sunday 8 Mar 2026, so that week is an hour
      // short.
      final afterDst = DateTime(2026, 3, 15, 0, 30);
      expect(DateTime(2026, 3, 8, 12).calendarDaysUntil(afterDst), 7);
      expect(DateTime(2026, 3, 9, 12).calendarDaysUntil(afterDst), 6);
    });
  });
}
