import 'package:chatview/chatview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a new replySuggestionsConfig reaches already-built items',
      (tester) async {
    final controller = ChatController(
      initialMessageList: [
        Message(
          id: '0',
          message: 'hello',
          createdAt: DateTime(2026, 10, 1, 12),
          sentBy: '2',
        ),
      ],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );
    final taps = <String>[];

    Widget host(String label) => MaterialApp(
          home: Scaffold(
            body: ChatView(
              chatController: controller,
              chatViewState: ChatViewState.hasMessages,
              replySuggestionsConfig: ReplySuggestionsConfig(
                autoDismissOnSelection: false,
                onTap: (_) => taps.add(label),
              ),
            ),
          ),
        );

    await tester.pumpWidget(host('A'));
    await tester.pumpAndSettle();
    controller.addReplySuggestions([const SuggestionItemData(text: 'hi')]);
    await tester.pumpAndSettle();

    // Host swaps the config (same ChatView, new instance).
    await tester.pumpWidget(host('B'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('hi'));
    expect(taps, ['B']);
  });
}
