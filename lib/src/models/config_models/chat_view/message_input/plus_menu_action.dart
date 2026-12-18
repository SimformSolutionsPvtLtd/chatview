import 'package:chatview_utils/chatview_utils.dart' show ReplyMessage;
import 'package:flutter/widgets.dart';

/// Represents a widget that can be used in the plus/attach modal sheet.
class PlusMenuAction {
  const PlusMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final ValueSetter<ReplyMessage?> onTap;
}
