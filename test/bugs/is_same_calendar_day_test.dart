import 'package:chatview/src/extensions/extensions.dart';
import 'package:flutter_test/flutter_test.dart';

/// `isSameCalendarDay` decides which messages share a date separator, so it
/// must agree with `getDay`: compare local days, whatever the DateTime's zone.
/// Run with `TZ=America/Los_Angeles` too: the old code only differs outside UTC.
void main() {
  // One clock read, so the days cannot straddle midnight between calls.
  final n = DateTime.now();
  DateTime localDay(int daysAgo, {required int hour}) {
    return DateTime(n.year, n.month, n.day - daysAgo, hour);
  }

  test('same local day is the same day, UTC or local', () {
    final a = localDay(0, hour: 1);
    final b = localDay(0, hour: 22);
    expect(a.isSameCalendarDay(b), isTrue);
    expect(a.toUtc().isSameCalendarDay(b), isTrue);
    expect(a.isSameCalendarDay(b.toUtc()), isTrue);
  });

  test('different local days differ, even when their UTC dates match', () {
    final yesterdayLate = localDay(1, hour: 23);
    final todayEarly = localDay(0, hour: 1);
    expect(yesterdayLate.isSameCalendarDay(todayEarly), isFalse);
    expect(yesterdayLate.toUtc().isSameCalendarDay(todayEarly), isFalse);
    expect(yesterdayLate.isSameCalendarDay(todayEarly.toUtc()), isFalse);
  });
}
