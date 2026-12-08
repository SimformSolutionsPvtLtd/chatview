import 'package:any_link_preview/any_link_preview.dart';
import 'package:chatview/chatview.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as framework show Material;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // any_link_preview builds its loaded card with a framework InkWell, which
  // throws "No Material widget found" without a framework Material above it.
  // The card needs fetched metadata, which a test cannot load, so check the
  // ancestor the InkWell looks up instead.
  testWidgets('a link preview has a framework Material under material_ui', (
    tester,
  ) async {
    final controller = ChatController(
      initialMessageList: [
        Message(
          id: '1',
          message: 'https://example.com',
          createdAt: DateTime(2026),
          sentBy: '2',
        ),
      ],
      scrollController: ScrollController(),
      currentUser: const ChatUser(id: '1', name: 'me'),
      otherUsers: const [ChatUser(id: '2', name: 'Alice')],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.ancestor(
        of: find.byType(AnyLinkPreview),
        matching: find.byType(framework.Material),
      ),
      findsOneWidget,
    );

    // Let the chat's pending timers run out before the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
