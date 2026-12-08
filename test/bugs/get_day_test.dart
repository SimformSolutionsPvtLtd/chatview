import 'package:chatview/src/extensions/extensions.dart';
import 'package:chatview/src/utils/package_strings.dart';
import 'package:flutter_test/flutter_test.dart';

/// `getDay` labels a date by the user's local calendar day: today, yesterday,
/// otherwise a formatted date. Run with `TZ=America/Los_Angeles` and
/// `TZ=Asia/Kolkata` as well: the UTC cases only differ from the old code
/// outside UTC.
void main() {
  const pattern = 'dd MMM yyyy';
  final strings = PackageStrings.currentLocale;

  // One clock read, so the days cannot straddle midnight between calls.
  final n = DateTime.now();
  DateTime localDay(int daysAgo, {int hour = 12}) {
    return DateTime(n.year, n.month, n.day - daysAgo, hour);
  }

  test('today and yesterday', () {
    expect(localDay(0).getDay(pattern), strings.today);
    expect(localDay(1).getDay(pattern), strings.yesterday);
  });

  test('two days ago is a date, not Yesterday', () {
    expect(localDay(2).getDay(pattern), isNot(strings.yesterday));
  });

  test('tomorrow is not labelled Yesterday or Today', () {
    final label = localDay(-1).getDay(pattern);
    expect(label, isNot(strings.yesterday));
    expect(label, isNot(strings.today));
  });

  test('UTC timestamps are judged on the local day', () {
    expect(localDay(0).toUtc().getDay(pattern), strings.today);
    expect(localDay(1).toUtc().getDay(pattern), strings.yesterday);
    expect(localDay(1, hour: 0).toUtc().getDay(pattern), strings.yesterday);
    expect(localDay(0, hour: 23).toUtc().getDay(pattern), strings.today);
  });
}
