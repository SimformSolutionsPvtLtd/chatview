import 'package:chatview/src/extensions/extensions.dart';
import 'package:chatview/src/utils/measure_size.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The previous implementation: schedules a callback on every build.
class _OldMeasureSize extends StatefulWidget {
  const _OldMeasureSize({required this.onSizeChange, required this.child});
  final Widget child;
  final ValueSetter<bool> onSizeChange;
  @override
  State<_OldMeasureSize> createState() => _OldState();
}

int oldCallbacks = 0;
int oldSkipped = 0;

class _OldState extends State<_OldMeasureSize> {
  final GlobalKey widgetKey = GlobalKey();
  Size? oldSize;
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(cb);
    return Container(key: widgetKey, child: widget.child);
  }

  void cb(Duration _) {
    oldCallbacks++;
    final c = widgetKey.currentContext;
    if (c == null) return;
    final s = c.size;
    if (oldSize == s) {
      oldSkipped++;
      return;
    }
    oldSize = s;
    final box = c.findRenderObject() as RenderBox?;
    final p = box!.localToGlobal(Offset.zero);
    widget.onSizeChange((p.dx + s!.width) >= context.widthFraction());
  }
}

void main() {
  Future<List<String>> run(
    WidgetTester tester, {
    required bool useNew,
    required void Function(String) log,
  }) async {
    final results = <String>[];
    final chipCount = ValueNotifier<int>(3);
    final tick = ValueNotifier<int>(0);
    final width = ValueNotifier<double>(32);
    oldCallbacks = 0;
    oldSkipped = 0;

    Widget chip(int i) {
      void onChange(bool o) => results.add('chip$i overflows=$o');
      final child = ValueListenableBuilder<double>(
        valueListenable: width,
        builder: (_, w, _) => SizedBox(width: w, height: 28),
      );
      return useNew
          ? MeasureSize(onSizeChange: onChange, child: child)
          : _OldMeasureSize(onSizeChange: onChange, child: child);
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: Listenable.merge([chipCount, tick]),
            builder: (_, _) => Row(
              children: [for (var i = 0; i < chipCount.value; i++) chip(i)],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    log('first show: onSizeChange calls=${results.length}');

    // 5 parent rebuilds, same sizes.
    final before = results.length;
    for (var i = 0; i < 5; i++) {
      tick.value++;
      await tester.pump();
      await tester.pump();
    }
    log('after 5 rebuilds: new onSizeChange calls=${results.length - before}');

    // One chip changes width.
    final b2 = results.length;
    width.value = 40;
    await tester.pump();
    await tester.pump();
    log(
      'width 32->40 (all chips): new onSizeChange calls=${results.length - b2}',
    );

    // 4th chip added.
    final b3 = results.length;
    chipCount.value = 4;
    await tester.pump();
    await tester.pump();
    log('4th chip added: new onSizeChange calls=${results.length - b3}');
    return results;
  }

  testWidgets('OLD: callbacks per rebuild', (tester) async {
    await run(tester, useNew: false, log: (s) => debugPrint('OLD  $s'));
    debugPrint(
      'OLD  total post-frame callbacks=$oldCallbacks '
      'wasted(skipped)=$oldSkipped',
    );
  });

  testWidgets('NEW: callbacks per rebuild', (tester) async {
    final lines = <String>[];
    final orig = debugPrint;
    debugPrint = (m, {wrapWidth}) {
      if (m?.startsWith('[MeasureSize]') ?? false) lines.add(m!);
      orig(m, wrapWidth: wrapWidth);
    };
    try {
      await run(tester, useNew: true, log: (s) => debugPrint('NEW  $s'));
    } finally {
      debugPrint = orig;
    }
    final skipped = lines.where((l) => l.contains('skipped')).length;
    final mounts = lines.where((l) => l.contains('mount')).length;
    final changed = lines.where((l) => l.contains('size changed')).length;
    debugPrint(
      'NEW  mount=$mounts sizeChanged=$changed wasted(skipped)=$skipped',
    );
  });
}
