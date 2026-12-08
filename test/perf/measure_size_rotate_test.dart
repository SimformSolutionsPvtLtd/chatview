import 'package:chatview/src/utils/measure_size.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('re-measures when only the screen width changes', (tester) async {
    final results = <bool>[];
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          // Fixed position and size: only the screen width changes.
          child: Padding(
            padding: const EdgeInsets.only(left: 300),
            // OverflowBox: the chip is 120 wide in both orientations.
            child: OverflowBox(
              alignment: Alignment.topLeft,
              maxWidth: double.infinity,
              child: MeasureSize(
                onSizeChange: results.add,
                child: const SizedBox(width: 120, height: 28),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(results, [true]); // 300 + 120 >= 400

    tester.view.physicalSize = const Size(800, 400); // rotate
    await tester.pump();
    await tester.pump();
    expect(results, [true, false]); // 420 < 800

    tester.view.physicalSize = const Size(400, 800); // rotate back
    await tester.pump();
    await tester.pump();
    expect(results, [true, false, true]);
  });
}
