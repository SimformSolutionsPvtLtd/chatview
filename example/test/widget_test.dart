import 'package:chatview/chatview.dart';
import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Example app opens on the chat list', (tester) async {
    await tester.pumpWidget(const Example());
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ChatList), findsOneWidget);
    expect(find.text('ChatList'), findsOneWidget);
  });
}
