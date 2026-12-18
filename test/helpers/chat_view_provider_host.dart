import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_provider.dart';
import 'package:chatview/src/widgets/message_input/message_editor_controller.dart';
import 'package:flutter/widgets.dart';

/// Puts [child] below a [ChatViewProvider], for widgets that must be built
/// inside a `ChatView` but are tested on their own.
class ChatViewProviderHost extends StatelessWidget {
  const ChatViewProviderHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ChatViewProvider(
    chatController: ChatController(
      initialMessageList: [],
      scrollController: ScrollController(),
      currentUser: const ChatUser(id: '1', name: 'me'),
      otherUsers: const [],
    ),
    featureActiveConfig: const FeatureActiveConfig(),
    editor: MessageEditorController(),
    locale: ChatViewLocale.en,
    showPopUp: ValueNotifier(false),
    reactionPopupKey: GlobalKey(),
    child: child,
  );
}
