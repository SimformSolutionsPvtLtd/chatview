import 'package:chatview/chatview.dart';
import 'package:chatview/src/inherited_widgets/chat_view_provider.dart';
import 'package:chatview/src/widgets/message_input/message_editor_controller.dart';
import 'package:chatview/src/widgets/reactions/reaction_popup.dart';
import 'package:flutter/widgets.dart';

/// Puts [child] below a [ChatViewProvider], for widgets that must be built
/// inside a `ChatView` but are tested on their own.
///
/// The controller, keys and notifiers are created once and disposed with the
/// host, so a rebuild neither leaks them nor notifies the provider's
/// dependents.
class ChatViewProviderHost extends StatefulWidget {
  const ChatViewProviderHost({required this.child, super.key});

  final Widget child;

  @override
  State<ChatViewProviderHost> createState() => _ChatViewProviderHostState();
}

class _ChatViewProviderHostState extends State<ChatViewProviderHost> {
  final _scrollController = ScrollController();
  late final _chatController = ChatController(
    initialMessageList: [],
    scrollController: _scrollController,
    currentUser: const ChatUser(id: '1', name: 'me'),
    otherUsers: const [],
  );
  final _chatTextFieldViewKey = GlobalKey();
  final _editor = MessageEditorController();
  final _reactionPopupKey = GlobalKey<ReactionPopupState>();
  final _showPopUp = ValueNotifier(false);
  final _chatTextFieldHeight = ValueNotifier<double>(0);

  @override
  void dispose() {
    _chatController.dispose();
    _editor.dispose();
    _showPopUp.dispose();
    _chatTextFieldHeight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ChatViewProvider(
    chatController: _chatController,
    featureActiveConfig: const FeatureActiveConfig(),
    chatTextFieldViewKey: _chatTextFieldViewKey,
    editor: _editor,
    locale: ChatViewLocale.en,
    showPopUp: _showPopUp,
    chatTextFieldHeight: _chatTextFieldHeight,
    reactionPopupKey: _reactionPopupKey,
    child: widget.child,
  );
}
