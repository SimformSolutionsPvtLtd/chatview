import 'dart:async';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatview/chatview.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// On the test host the plugin's dart:io Platform checks are false, so
// record() never reaches startRecording; these tests cover the widget's
// dispose and mounted checks, not the native stop and file delete.
const _channel = MethodChannel('simform_audio_waveforms_plugin/methods');

Future<void> _pumpChat(WidgetTester tester) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.android;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
  final controller = ChatController(
    initialMessageList: [],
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
  await tester.pumpAndSettle();
}

void main() {
  late Completer<bool> permission;
  late List<String> calls;

  setUp(() {
    permission = Completer<bool>();
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) {
          calls.add(call.method);
          if (call.method == 'checkPermission') return permission.future;
          return Future.value();
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  testWidgets('closing the chat while recording starts throws nothing', (
    tester,
  ) async {
    await _pumpChat(tester);
    await tester.tap(find.byIcon(Icons.mic));
    await tester.pump();
    expect(calls, contains('checkPermission'));

    await tester.pumpWidget(const SizedBox());
    permission.complete(true);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('closing the chat while recording throws nothing', (
    tester,
  ) async {
    permission.complete(true);
    await _pumpChat(tester);
    await tester.tap(find.byIcon(Icons.mic));
    // The mocked channel answers outside the fake clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.byType(AudioWaveforms), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
