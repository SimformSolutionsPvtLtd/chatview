import 'package:chatview/chatview.dart';
import 'package:chatview/src/extensions/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counts how often a widget inside `ChatView` is told its configs changed
/// (`didChangeDependencies`). It is the same instance every host rebuild, so
/// only the inherited widget's notification can wake it.
class _Probe extends StatefulWidget {
  const _Probe(this.counter);
  final List<int> counter;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.chatListConfig; // registers the dependency
    widget.counter[0]++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  const sharedBubble = ChatBubbleConfiguration();

  Future<List<int>> pumpHost(
    WidgetTester tester, {
    required ChatBubbleConfiguration Function() bubble,
  }) async {
    final counter = [0];
    final probe = _Probe(counter);
    final controller = ChatController(
      initialMessageList: [
        Message(id: '1', message: 'hi', createdAt: DateTime(2026), sentBy: '1'),
      ],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );
    late StateSetter hostSetState;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            hostSetState = setState;
            return Scaffold(
              body: ChatView(
                appBar: probe,
                chatController: controller,
                chatViewState: ChatViewState.hasMessages,
                chatBubbleConfig: bubble(),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    counter[0] = 0;
    _setState = hostSetState;
    return counter;
  }

  testWidgets('host rebuild with the same configs does not notify',
      (tester) async {
    final counter = await pumpHost(
      tester,
      bubble: () => sharedBubble,
    );
    _setState(() {});
    await tester.pump();
    expect(counter[0], 0);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('host rebuild with a changed config does notify', (tester) async {
    final counter = await pumpHost(
      tester,
      bubble: ChatBubbleConfiguration.new,
    );
    _setState(() {});
    await tester.pump();
    expect(counter[0], 1);
    await tester.pump(const Duration(seconds: 10));
  });
}

late StateSetter _setState;
