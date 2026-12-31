import 'dart:async';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatview/chatview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// On hosts where the plugin's dart:io Platform checks are true, record()
// reaches the channel; the mock answers like a native recorder.
// These tests cover the widget's dispose and mounted checks, not the
// native stop and file delete.
const _channel = MethodChannel('simform_audio_waveforms_plugin/methods');

/// The plugin checks the host with dart:io, and records only on these.
final _canRecord = Platform.isMacOS;

Future<void> _pumpChat(
  WidgetTester tester, {
  PlayerMode playerMode = PlayerMode.multi,
  VoiceRecordingConfig voiceRecordingConfig = const VoiceRecordingConfig(),
  ValueChanged<String>? onVoiceMessage,
}) async {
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
          onSendTap: (message, _, type) {
            if (type.isVoice) onVoiceMessage?.call(message);
          },
          messageInputConfig: MessageInputConfig(
            voiceRecordingConfig: voiceRecordingConfig,
          ),
          messageConfig: MessageConfig(
            voiceMessageConfig: VoiceMessageConfig(playerMode: playerMode),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late Completer<bool> permission;
  late Future<bool> pausePlayers;
  late List<String> calls;
  late Future<Map<String, Object?>> stopResult;

  setUp(() {
    permission = Completer<bool>();
    pausePlayers = Future.value(true);
    calls = [];
    stopResult = Future.value({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) {
          calls.add(call.method);
          return switch (call.method) {
            'checkPermission' => permission.future,
            'pauseAllPlayers' => pausePlayers,
            'initRecorder' || 'startRecording' => Future.value(true),
            'stopRecording' => stopResult,
            _ => Future.value(),
          };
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
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'closing the chat while recording throws nothing',
    (tester) async {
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
    },
    skip: !_canRecord,
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('a denied microphone permission does not show the recorder', (
    tester,
  ) async {
    permission.complete(false);
    var denied = 0;
    await _pumpChat(
      tester,
      voiceRecordingConfig: VoiceRecordingConfig(
        onPermissionDenied: () => denied++,
      ),
    );
    await tester.tap(find.byIcon(Icons.mic));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.byType(AudioWaveforms), findsNothing);
    expect(find.byIcon(Icons.mic), findsOneWidget);
    expect(calls, isNot(contains('startRecording')));
    expect(denied, 1);

    // The next tap asks again instead of stopping a recording that never began.
    permission = Completer<bool>()..complete(true);
    await tester.tap(find.byIcon(Icons.mic));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.byType(AudioWaveforms), findsOneWidget);
    expect(denied, 1);
  }, skip: !_canRecord);

  for (final (name, first, second, sent, cancelled) in [
    ('stop twice', Icons.stop, Icons.stop, 1, 0),
    ('stop, then cancel', Icons.stop, Icons.cancel_outlined, 1, 0),
    ('cancel, then stop', Icons.cancel_outlined, Icons.stop, 0, 1),
    ('cancel twice', Icons.cancel_outlined, Icons.cancel_outlined, 0, 1),
  ]) {
    testWidgets('only the first tap counts: $name', (tester) async {
      final stopping = Completer<Map<String, Object?>>();
      stopResult = stopping.future;
      permission.complete(true);
      final messages = <String>[];
      var cancels = 0;
      await _pumpChat(
        tester,
        voiceRecordingConfig: VoiceRecordingConfig(
          cancelRecordConfig: CancelRecordConfig(onCancel: () => cancels++),
        ),
        onVoiceMessage: messages.add,
      );
      await tester.tap(find.byIcon(Icons.mic));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(first));
      await tester.pump();
      await tester.tap(find.byIcon(second));
      stopping.complete({
        'resultFilePath': '/no_such_dir/voice.m4a',
        'resultDuration': 1000,
      });
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(calls.where((call) => call == 'stopRecording'), hasLength(1));
      expect(messages, hasLength(sent));
      expect(cancels, cancelled);
      expect(find.byIcon(Icons.mic), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, skip: !_canRecord);
  }

  testWidgets('a second tap while recording starts is ignored', (tester) async {
    final pausing = Completer<bool>();
    pausePlayers = pausing.future;
    await _pumpChat(tester, playerMode: PlayerMode.single);
    await tester.tap(find.byIcon(Icons.mic));
    await tester.tap(find.byIcon(Icons.mic));
    pausing.complete(true);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.tap(find.byIcon(Icons.mic));
    permission.complete(true);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(calls.where((call) => call == 'startRecording'), hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(calls.where((call) => call == 'stopRecording'), hasLength(1));
    expect(tester.takeException(), isNull);
  }, skip: !_canRecord);

  testWidgets('closing the chat while other players pause does not record', (
    tester,
  ) async {
    final pausing = Completer<bool>();
    pausePlayers = pausing.future;
    await _pumpChat(tester, playerMode: PlayerMode.single);
    await tester.tap(find.byIcon(Icons.mic));
    await tester.pumpWidget(const SizedBox());
    pausing.complete(true);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(calls, isNot(contains('checkPermission')));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
