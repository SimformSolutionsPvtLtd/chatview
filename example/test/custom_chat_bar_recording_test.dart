import 'dart:async';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatview/chatview.dart';
import 'package:example/values/icons.dart';
import 'package:example/widgets/custom_chat_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _channel = MethodChannel('simform_audio_waveforms_plugin/methods');

/// The plugin checks the host with dart:io, and records only on these.
final _canRecord = Platform.isMacOS;

Finder _icon(String asset) => find.byWidgetPredicate(
  (widget) =>
      widget is SvgPicture &&
      widget.bytesLoader is SvgAssetLoader &&
      (widget.bytesLoader as SvgAssetLoader).assetName == asset,
);

void main() {
  late Future<bool> permission;
  late List<String> calls;
  late File recording;
  late ChatController controller;

  setUp(() {
    permission = Future.value(true);
    calls = [];
    recording = File('${Directory.systemTemp.createTempSync().path}/voice.m4a')
      ..createSync();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call.method);
          return switch (call.method) {
            'checkPermission' => await permission,
            'initRecorder' || 'startRecording' => true,
            'stopRecording' => <String, Object?>{
              'resultFilePath': recording.path,
              'resultDuration': 1000,
            },
            _ => null,
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    if (recording.parent.existsSync()) {
      recording.parent.deleteSync(recursive: true);
    }
  });

  Future<void> settle(WidgetTester tester) async {
    // The mocked channel and file deletion answer outside the fake clock.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpChat(WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    controller = ChatController(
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
            sendMessageBuilder: (reply) => CustomChatBar(
              chatController: controller,
              replyMessage: reply ?? const ReplyMessage(),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> startRecording(WidgetTester tester) async {
    await pumpChat(tester);
    await tester.tap(_icon(AppIcons.mic));
    await settle(tester);
    expect(find.byType(AudioWaveforms), findsOneWidget);
  }

  testWidgets('a second tap while recording starts is ignored', (tester) async {
    final pending = Completer<bool>();
    permission = pending.future;
    await pumpChat(tester);
    await tester.tap(_icon(AppIcons.mic));
    await tester.tap(_icon(AppIcons.mic));
    pending.complete(true);
    await settle(tester);

    expect(calls.where((call) => call == 'startRecording'), hasLength(1));
    debugDefaultTargetPlatformOverride = null;
  }, skip: !_canRecord);

  testWidgets('sending a recording adds a voice message', (tester) async {
    await startRecording(tester);
    await tester.tap(_icon(AppIcons.send));
    await settle(tester);

    expect(controller.initialMessageList.single.message, recording.path);
    expect(controller.initialMessageList.single.messageType.isVoice, isTrue);
    expect(find.byType(AudioFileWaveforms), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  }, skip: !_canRecord);

  testWidgets('a second tap on send adds one voice message', (tester) async {
    await startRecording(tester);
    await tester.tap(_icon(AppIcons.send));
    await tester.tap(_icon(AppIcons.send));
    await settle(tester);

    expect(calls.where((call) => call == 'stopRecording'), hasLength(1));
    expect(controller.initialMessageList, hasLength(1));
    debugDefaultTargetPlatformOverride = null;
  }, skip: !_canRecord);

  testWidgets('a cancelled recording is not sent', (tester) async {
    await startRecording(tester);
    await tester.tap(find.byIcon(Icons.stop_circle_outlined));
    await tester.tap(_icon(AppIcons.send));
    await settle(tester);

    expect(calls.where((call) => call == 'stopRecording'), hasLength(1));
    expect(controller.initialMessageList, isEmpty);
    expect(recording.existsSync(), isFalse);
    debugDefaultTargetPlatformOverride = null;
  }, skip: !_canRecord);

  testWidgets('a denied microphone permission shows a message', (tester) async {
    permission = Future.value(false);
    await pumpChat(tester);
    await tester.tap(_icon(AppIcons.mic));
    await settle(tester);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(AudioWaveforms), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  }, skip: !_canRecord);

  testWidgets('leaving while recording stops it and deletes the file', (
    tester,
  ) async {
    await startRecording(tester);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);

    expect(calls, contains('stopRecording'));
    expect(recording.existsSync(), isFalse);
    expect(tester.takeException(), isNull);
    debugDefaultTargetPlatformOverride = null;
  }, skip: !_canRecord);
}
