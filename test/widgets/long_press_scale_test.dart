import 'package:chatview/src/widgets/message/long_press_scale.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const childKey = Key('child');
  late int childBuilds;
  late List<(double, double)> longPresses;
  late int doubleTaps;
  late bool Function() isEnabled;
  late void Function(bool) setEnabled;

  Future<void> mount(WidgetTester tester, {required bool enable}) async {
    childBuilds = 0;
    longPresses = [];
    doubleTaps = 0;
    var enabled = enable;
    late StateSetter setHostState;
    isEnabled = () => enabled;
    setEnabled = (value) => setHostState(() => enabled = value);

    // The child is created once here, like the parent does in MessageView.
    final child = Builder(
      builder: (_) {
        childBuilds++;
        // A decorated box, so it takes part in hit testing like a bubble.
        return const DecoratedBox(
          key: childKey,
          decoration: BoxDecoration(color: Colors.red),
          child: SizedBox(width: 100, height: 100),
        );
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return LongPressScale(
                enable: enabled,
                onLongPress: (y, x) => longPresses.add((y, x)),
                onDoubleTap: () => doubleTaps++,
                child: child,
              );
            },
          ),
        ),
      ),
    );
  }

  double childWidth(WidgetTester tester) =>
      tester.getRect(find.byKey(childKey)).width;

  testWidgets('a long press shrinks the child, then calls onLongPress', (
    tester,
  ) async {
    await mount(tester, enable: true);
    final center = tester.getCenter(find.byKey(childKey));

    final gesture = await tester.startGesture(center);
    await tester.pump(const Duration(milliseconds: 600)); // recognised
    await tester.pump(const Duration(milliseconds: 100)); // shrinking
    final shrunk = childWidth(tester);
    expect(shrunk, lessThan(100));
    expect(shrunk, greaterThanOrEqualTo(90)); // at most 10% smaller

    await tester.pump(const Duration(milliseconds: 300)); // reached the end
    expect(longPresses, [(center.dy, center.dx)]);

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500)); // springs back
    expect(childWidth(tester), 100);
  });

  testWidgets('the child is not rebuilt while it animates', (tester) async {
    await mount(tester, enable: true);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(childKey)),
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));

    expect(childBuilds, 1);
  });

  testWidgets('disabled: no animation and no callback', (tester) async {
    await mount(tester, enable: false);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(childKey)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 100));

    expect(childWidth(tester), 100);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(longPresses, isEmpty);
  });

  testWidgets('a double tap calls onDoubleTap', (tester) async {
    await mount(tester, enable: true);
    await tester.tap(find.byKey(childKey));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(childKey));
    await tester.pump(const Duration(milliseconds: 500));

    expect(doubleTaps, 1);
  });

  testWidgets('turning it on after the first build works', (tester) async {
    await mount(tester, enable: false);
    setEnabled(true);
    await tester.pump();
    expect(isEnabled(), isTrue);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(childKey)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(longPresses, hasLength(1));
  });

  testWidgets('removed while the animation runs: no callback, no error', (
    tester,
  ) async {
    await mount(tester, enable: true);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(childKey)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await gesture.up();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(longPresses, isEmpty);
  });
}
