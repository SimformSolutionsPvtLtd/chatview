import 'package:chatview/src/utils/measure_size.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// MeasureSize listens for size changes of its child, but must let the
/// notification bubble on to ancestors that track sizes too.
void main() {
  testWidgets('a size change still reaches an ancestor listener', (
    tester,
  ) async {
    var ancestorNotifications = 0;
    var width = 100.0;
    late StateSetter setWidth;

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationListener<SizeChangedLayoutNotification>(
          onNotification: (_) {
            ancestorNotifications++;
            return false;
          },
          child: Stack(
            children: [
              MeasureSize(
                onSizeChange: (_) {},
                child: StatefulBuilder(
                  builder: (_, setState) {
                    setWidth = setState;
                    return SizedBox(width: width, height: 20);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final before = ancestorNotifications;

    setWidth(() => width = 200);
    await tester.pump();
    await tester.pump();

    expect(ancestorNotifications, greaterThan(before));
  });
}
