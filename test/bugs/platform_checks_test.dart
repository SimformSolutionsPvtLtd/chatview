import 'package:chatview/chatview.dart';
import 'package:chatview/src/extensions/extensions.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Platform checks use `defaultTargetPlatform`, action buttons without a
/// handler are disabled, and the default camera and gallery buttons are
/// enabled when no `textFieldConfig` is given, like send and mic.
void main() {
  test('platform getters follow the target platform', () {
    expect(TargetPlatform.iOS.isIOS, isTrue);
    expect(TargetPlatform.iOS.isNativeIOS, isTrue); // tests do not run on web
    expect(TargetPlatform.iOS.isNativeMobile, isTrue);
    expect(TargetPlatform.android.isAndroid, isTrue);
    expect(TargetPlatform.android.isAndroidOrIOS, isTrue);
    expect(TargetPlatform.android.isNativeIOS, isFalse);
    expect(TargetPlatform.macOS.isAndroidOrIOS, isFalse);
    expect(TargetPlatform.macOS.isNativeMobile, isFalse);
  });

  // kIsWeb is a compile-time constant, so the web case cannot run on the VM.
  test('supportsVoiceMessages is true on Android, iOS and macOS only', () {
    for (final platform in TargetPlatform.values) {
      expect(
        platform.supportsVoiceMessages,
        {
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        }.contains(platform),
        reason: '$platform',
      );
    }
  });

  testWidgets('an action button without onPressed is disabled', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: TextFieldActionButton(icon: Icon(Icons.add))),
      ),
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
  });

  ChatController controller() => ChatController(
    initialMessageList: [],
    scrollController: ScrollController(),
    currentUser: ChatUser(id: '1', name: 'me'),
    otherUsers: [ChatUser(id: '2', name: 'other')],
  );

  Widget app(ChatController chatController, {bool? enabled}) => MaterialApp(
    home: Scaffold(
      body: ChatView(
        chatController: chatController,
        chatViewState: ChatViewState.noData,
        sendMessageConfig: SendMessageConfiguration(
          textFieldConfig: enabled == null
              ? null
              : TextFieldConfiguration(enabled: enabled),
        ),
      ),
    ),
  );

  IconButton buttonWith(WidgetTester tester, IconData icon) =>
      tester.widget<IconButton>(
        find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton)),
      );

  for (final (enabled, expectEnabled) in [
    (null, true),
    (true, true),
    (false, false),
  ]) {
    testWidgets(
      'camera and gallery are ${expectEnabled ? 'enabled' : 'disabled'} '
      'when ${enabled == null ? 'no textFieldConfig is given' : 'enabled is $enabled'}',
      (tester) async {
        final chatController = controller();
        addTearDown(chatController.dispose);
        await tester.pumpWidget(app(chatController, enabled: enabled));
        await tester.pumpAndSettle();

        for (final icon in [Icons.camera_alt_outlined, Icons.image]) {
          expect(
            buttonWith(tester, icon).onPressed != null,
            expectEnabled,
            reason: '$icon',
          );
        }
      },
    );
  }

  testWidgets('tapping the message list on mobile unfocuses the text field', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final chatController = controller();
    addTearDown(chatController.dispose);
    chatController.addMessage(
      Message(
        id: '1',
        message: 'hello',
        createdAt: DateTime(2026, 12),
        sentBy: '2',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatView(
            chatController: chatController,
            chatViewState: ChatViewState.hasMessages,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.pump();
    FocusNode fieldFocus() =>
        tester.widget<EditableText>(find.byType(EditableText)).focusNode;
    expect(fieldFocus().hasFocus, isTrue);

    // Empty space at the top of the message list.
    await tester.tapAt(const Offset(400, 100));
    await tester.pumpAndSettle();
    expect(fieldFocus().hasFocus, isFalse);
  });

  testWidgets(
    'the app bar back icon follows the target platform',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ChatViewAppBar(chatTitle: 'chat')),
        ),
      );
      expect(
        find.byIcon(
          defaultTargetPlatform == TargetPlatform.iOS
              ? Icons.arrow_back_ios
              : Icons.arrow_back,
        ),
        findsOneWidget,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}
