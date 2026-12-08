import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/suggestions/suggestion_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('suggestion items are unmounted after the list collapses', (
    tester,
  ) async {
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
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: controller,
            chatViewState: ChatViewState.hasMessages,
            replySuggestionsConfig: const ReplySuggestionsConfig(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    controller.addReplySuggestions([const SuggestionItemData(text: 'a')]);
    await tester.pumpAndSettle();
    expect(find.byType(SuggestionItem, skipOffstage: false), findsOneWidget);

    controller.removeReplySuggestions();
    await tester.pumpAndSettle();
    expect(find.byType(SuggestionItem, skipOffstage: false), findsNothing);
  });
}
