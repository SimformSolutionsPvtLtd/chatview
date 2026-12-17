import 'dart:async';

import 'package:chatview/chatview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Where the loader's height is visible: the next-page loader sits under the
/// newest message, so when it appears the messages above shift up by its
/// height. That shift is the only place the app-bar-sized height matters.
void main() {
  Future<double> shiftWhenLoaderShows(
    WidgetTester tester, {
    required bool withAppBar,
  }) async {
    final pending = Completer<void>();
    final controller = ChatController(
      initialMessageList: [
        for (var i = 0; i < 30; i++)
          Message(
            id: 'm$i',
            message: 'Message $i',
            createdAt: DateTime.now().subtract(Duration(minutes: 30 - i)),
            sentBy: i.isEven ? '1' : '2',
          ),
      ],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'me'),
      otherUsers: [ChatUser(id: '2', name: 'other')],
    );

    final chat = ChatView(
      chatController: controller,
      chatViewState: ChatViewState.hasMessages,
      onSendTap: (_, _, _) {},
      isLastPage: () => false,
      featureActiveConfig: const FeatureActiveConfig(enablePagination: true),
      loadMoreData: (_, _) => pending.future,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: withAppBar
            ? Scaffold(appBar: AppBar(), body: chat)
            : Material(child: chat),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final last = find.text('Message 29');
    final before = tester.getBottomLeft(last).dy;
    final loaderShown = find.byType(CircularProgressIndicator);
    expect(loaderShown, findsNothing);

    // Scroll away from the newest message and back to trigger next-page load.
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, 100),
    );
    await tester.pump();
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -100),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(loaderShown, findsOneWidget);

    final after = tester.getBottomLeft(last).dy;
    pending.complete();
    await tester.pumpAndSettle();
    return before - after;
  }

  testWidgets('without an app bar, messages shift by the spinner height', (
    tester,
  ) async {
    final shift = await shiftWhenLoaderShows(tester, withAppBar: false);
    expect(shift, 36); // CircularProgressIndicator.adaptive
  });

  testWidgets('with an app bar, messages shift by the app bar height', (
    tester,
  ) async {
    final shift = await shiftWhenLoaderShows(tester, withAppBar: true);
    expect(shift, kToolbarHeight);
  });
}
