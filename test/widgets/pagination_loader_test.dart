import 'package:chatview/src/widgets/message_list/pagination_loader.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// PaginationLoader must not require a Scaffold ancestor, and must shrink-wrap
/// to its loader when there is no app bar height to borrow.
void main() {
  Widget loader({Widget? child}) => PaginationLoader(
    listenable: ValueNotifier(true),
    loader: child ?? const SizedBox(height: 40, width: 40),
  );

  testWidgets('no Scaffold in Column: no throw, height == loader height', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(mainAxisSize: MainAxisSize.min, children: [loader()]),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PaginationLoader)).height, 40);
  });

  testWidgets('no Scaffold in SliverList: no throw, height == loader height', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: CustomScrollView(
          slivers: [
            SliverList.list(children: [loader()]),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PaginationLoader)).height, 40);
  });

  testWidgets('Scaffold without appBar: height == loader height', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(mainAxisSize: MainAxisSize.min, children: [loader()]),
        ),
      ),
    );
    expect(tester.getSize(find.byType(PaginationLoader)).height, 40);
  });

  testWidgets('Scaffold with appBar: height == app bar height', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(),
          body: Column(mainAxisSize: MainAxisSize.min, children: [loader()]),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(PaginationLoader)).height,
      tester.getSize(find.byType(AppBar)).height,
    );
  });
}
