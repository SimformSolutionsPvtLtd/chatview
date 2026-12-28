import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatview/chatview.dart';
import 'package:material_ui/material_ui.dart';

/// Content of the message being replied to: its text, or an icon with a label
/// for a photo or a voice message, whose text is only a file path or URL.
class ReplyMessageContent extends StatelessWidget {
  const ReplyMessageContent({
    required this.replyMessage,
    required this.style,
    this.maxLines,
    super.key,
  });

  final ReplyMessage replyMessage;
  final TextStyle style;

  /// Limits the lines of a text message. Shows all of them when null.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return switch (replyMessage.messageType) {
      MessageType.voice => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.mic),
          const SizedBox(width: 4),
          Text(
            replyMessage.voiceMessageDuration?.toHHMMSS() ?? 'Voice message',
            style: style,
          ),
        ],
      ),
      MessageType.image => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo, size: 20, color: Colors.grey.shade700),
          Text(PackageStrings.currentLocale.photo, style: style),
        ],
      ),
      MessageType.custom || MessageType.text => Text(
        replyMessage.message,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: style,
      ),
    };
  }
}
