import 'package:chatview/chatview.dart';
import 'package:chatview/src/widgets/message/highlight_aware.dart';
import 'package:chatview/src/widgets/message/message_content.dart';
import 'package:chatview/src/widgets/message/message_highlight_scope.dart';
import 'package:chatview/src/widgets/message_types/image/image_message_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/chat_view_provider_host.dart';

void main() {
  testWidgets('moving the highlight rebuilds only the two messages involved', (
    tester,
  ) async {
    final highlightedId = ValueNotifier<String?>(null);
    addTearDown(highlightedId.dispose);
    final builds = <String, int>{};
    final highlighted = <String, bool>{};
    var childBuilds = 0;

    Widget message(String id) => MessageHighlightScope(
      id: id,
      highlightedId: highlightedId,
      child: HighlightAware(
        child: Builder(
          builder: (_) {
            childBuilds++;
            return const SizedBox();
          },
        ),
        builder: (_, isHighlighted, child) {
          builds[id] = (builds[id] ?? 0) + 1;
          highlighted[id] = isHighlighted;
          return child!;
        },
      ),
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: [message('a'), message('b'), message('c')]),
      ),
    );
    expect(builds, {'a': 1, 'b': 1, 'c': 1});
    expect(childBuilds, 3);

    highlightedId.value = 'a';
    await tester.pump();
    expect(builds, {'a': 2, 'b': 1, 'c': 1});
    expect(highlighted, {'a': true, 'b': false, 'c': false});

    highlightedId.value = 'b';
    await tester.pump();
    expect(builds, {'a': 3, 'b': 2, 'c': 1});
    expect(highlighted, {'a': false, 'b': true, 'c': false});

    highlightedId.value = null;
    await tester.pump();
    expect(builds, {'a': 3, 'b': 3, 'c': 1});
    expect(highlighted, {'a': false, 'b': false, 'c': false});

    // The bubble content passed as `child` is never rebuilt by a highlight.
    expect(childBuilds, 3);
  });

  testWidgets('the caller highlight still works without a scope', (
    tester,
  ) async {
    bool? seen;
    await tester.pumpWidget(
      HighlightAware(
        highlighted: true,
        builder: (_, isHighlighted, _) {
          seen = isHighlighted;
          return const SizedBox();
        },
      ),
    );
    expect(seen, isTrue);
  });

  testWidgets('a new id or notifier is followed, and the old one is dropped', (
    tester,
  ) async {
    final first = _Notifier('a');
    final second = _Notifier(null);
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    bool? seen;

    Widget scope(String id, _Notifier notifier) => MessageHighlightScope(
      id: id,
      highlightedId: notifier,
      child: HighlightAware(
        builder: (_, isHighlighted, _) {
          seen = isHighlighted;
          return const SizedBox();
        },
      ),
    );

    await tester.pumpWidget(scope('a', first));
    expect(seen, isTrue);

    // Same notifier, new id: the flag is checked again.
    await tester.pumpWidget(scope('b', first));
    expect(seen, isFalse);

    // New notifier: it is listened to, and the old one is not.
    await tester.pumpWidget(scope('b', second));
    second.value = 'b';
    await tester.pump();
    expect(seen, isTrue);
    expect(first.isListened, isFalse);

    // Once unmounted, a change to the notifier must not throw.
    await tester.pumpWidget(const SizedBox());
    expect(second.isListened, isFalse);
    second.value = null;
    first.value = 'b';
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('either the caller flag or the scope turns the highlight on', (
    tester,
  ) async {
    final highlightedId = ValueNotifier<String?>(null);
    addTearDown(highlightedId.dispose);
    bool? seen;

    Widget scope({required bool highlighted}) => MessageHighlightScope(
      id: 'a',
      highlightedId: highlightedId,
      child: HighlightAware(
        highlighted: highlighted,
        builder: (_, isHighlighted, _) {
          seen = isHighlighted;
          return const SizedBox();
        },
      ),
    );

    await tester.pumpWidget(scope(highlighted: false));
    expect(seen, isFalse);

    await tester.pumpWidget(scope(highlighted: true));
    expect(seen, isTrue);

    highlightedId.value = 'a';
    await tester.pumpWidget(scope(highlighted: false));
    expect(seen, isTrue);

    highlightedId.value = null;
    await tester.pump();
    expect(seen, isFalse);
  });

  group('message views highlight through the scope', () {
    const highlightColor = Color(0xFF00FF00);
    final highlightedId = ValueNotifier<String?>(null);
    tearDownAll(highlightedId.dispose);
    setUp(() => highlightedId.value = null);

    Future<void> mount(WidgetTester tester, Message message) =>
        tester.pumpWidget(
          ChatViewProviderHost(
            child: MaterialApp(
              home: Scaffold(
                body: MessageHighlightScope(
                  id: message.id,
                  highlightedId: highlightedId,
                  child: MessageContent(
                    message: message,
                    isMessageBySender: false,
                    isOutsideBubbleEmoji: false,
                    highlightColor: highlightColor,
                    highlightScale: 1.5,
                    isFirstInGroup: true,
                    isLastInGroup: true,
                  ),
                ),
              ),
            ),
          ),
        );

    Message message(String text, MessageType type) => Message(
      id: '1',
      message: text,
      createdAt: DateTime(2026, 12, 7),
      sentBy: '2',
      messageType: type,
    );

    testWidgets('text bubble takes the highlight color', (tester) async {
      bool hasHighlightColor() => tester
          .widgetList<Container>(find.byType(Container))
          .any(
            (c) => (c.decoration as BoxDecoration?)?.color == highlightColor,
          );

      await mount(tester, message('hello', MessageType.text));
      expect(hasHighlightColor(), isFalse);

      highlightedId.value = '1';
      await tester.pump();
      expect(hasHighlightColor(), isTrue);

      highlightedId.value = null;
      await tester.pump();
      expect(hasHighlightColor(), isFalse);
    });

    testWidgets('image is scaled up', (tester) async {
      const png =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFc'
          'SJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
      bool highlighted() => tester
          .widget<ImageMessageView>(find.byType(ImageMessageView))
          .highlightImage;

      await mount(tester, message(png, MessageType.image));
      expect(highlighted(), isFalse);

      highlightedId.value = '1';
      await tester.pump();
      expect(highlighted(), isTrue);
    });
  });
}

/// Exposes whether anything still listens, to catch a leaked listener.
class _Notifier extends ValueNotifier<String?> {
  _Notifier(super.value);

  bool get isListened => hasListeners;
}
