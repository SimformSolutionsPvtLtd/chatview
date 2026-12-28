import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatview/chatview.dart';
import 'package:example/widgets/reply_message_content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpVoice(WidgetTester tester, Duration? duration) =>
      tester.pumpWidget(
        MaterialApp(
          home: ReplyMessageContent(
            replyMessage: ReplyMessage(
              message: 'voice.m4a',
              messageType: MessageType.voice,
              voiceMessageDuration: duration,
            ),
            style: const TextStyle(),
          ),
        ),
      );

  testWidgets('a voice reply shows its duration, or a label without one', (
    tester,
  ) async {
    await pumpVoice(tester, const Duration(seconds: 5));
    expect(find.text(const Duration(seconds: 5).toHHMMSS()), findsOneWidget);
    expect(find.text('Voice message'), findsNothing);

    await pumpVoice(tester, null);
    expect(find.text('Voice message'), findsOneWidget);
  });
}
