import 'package:chatview/src/utils/measure_size.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mimics ReactionWidget: a chip in the bubble's Stack that is left-anchored,
/// or right-anchored (right: 0) when [MeasureSize] says it would overflow.
class _Chip extends StatefulWidget {
  const _Chip(this.extendLog);
  final List<bool> extendLog;
  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool extend = false;
  @override
  Widget build(BuildContext context) => Positioned(
    bottom: 0,
    right: extend ? 0 : null,
    child: MeasureSize(
      onSizeChange: (e) {
        widget.extendLog.add(e);
        setState(() => extend = e);
      },
      child: const SizedBox(width: 118, height: 20),
    ),
  );
}

void main() {
  testWidgets(
    'chip wider than its bubble stays right-anchored after rotating',
    (tester) async {
      final log = <bool>[];
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(384, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Padding(
            // Like the camera cutout in landscape: the chat is narrower than
            // the screen.
            padding: const EdgeInsets.only(right: 34),
            child: ListView(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const SizedBox(width: 89, height: 40), // the bubble
                      _Chip(log),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      expect(log.last, isTrue, reason: 'portrait: overflows -> right-anchored');

      tester.view.physicalSize = const Size(853, 384); // rotate
      for (var i = 0; i < 10; i++) {
        await tester.pump();
      }
      // Left-anchored: 730 + 118 = 848 < 853 screen, but > 819 list edge.
      expect(log.last, isTrue, reason: 'landscape: still overflows');
      expect(log.length, lessThan(6), reason: 'must not flip back and forth');
      debugPrint('log=$log');
    },
  );
}
