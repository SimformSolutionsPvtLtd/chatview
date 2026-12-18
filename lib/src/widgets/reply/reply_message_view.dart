import 'package:chatview_utils/chatview_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/models.dart';
import '../../utils/constants/constants.dart';
import '../../utils/package_strings.dart';
import '../../values/typedefs.dart';
import 'reply_message_type_view.dart';

class ReplyMessageView extends StatelessWidget {
  const ReplyMessageView({
    required this.messageInputConfig,
    required this.messageConfig,
    required this.builder,
    super.key,
  });

  /// Provides configuration for sending message.
  final MessageInputConfig? messageInputConfig;

  /// Provides configuration for message view.
  final MessageConfig? messageConfig;

  /// Provides a callback for the view when replying to message
  final CustomViewForReplyMessage? builder;

  @override
  Widget build(BuildContext context) {
    final provider = ChatViewProvider.of(context);
    final chatController = provider.chatController;
    final replyMessage = provider.editor.replyMessage;
    return ValueListenableBuilder<ReplyMessage>(
      valueListenable: replyMessage,
      builder: (_, state, child) {
        if (state.message.isEmpty) {
          return const SizedBox.shrink();
        }

        // Computed here so it follows each new reply, not just parent rebuilds.
        final replyTo = state.replyTo == chatController.currentUser.id
            ? PackageStrings.currentLocale.you
            : state.replyTo.isEmpty
            ? ''
            : chatController.getUserFromId(state.replyTo).name;
        final replyTitle = '${PackageStrings.currentLocale.replyTo} $replyTo';
        final replyPreviewConfig = messageInputConfig?.replyPreviewConfig;

        return builder?.call(context, state) ??
            Container(
              decoration: BoxDecoration(
                color: messageInputConfig?.backgroundColor ?? Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
              ),
              margin: const EdgeInsets.only(bottom: 17, right: 0.4, left: 0.4),
              padding: const EdgeInsets.fromLTRB(
                leftPadding,
                leftPadding,
                leftPadding,
                30,
              ),
              child: Container(
                margin: const EdgeInsets.only(bottom: 2),
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                decoration: BoxDecoration(
                  color:
                      replyPreviewConfig?.backgroundColor ??
                      Colors.grey.shade200,
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            replyTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color:
                                  replyPreviewConfig?.titleColor ??
                                  Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.25,
                            ),
                          ),
                        ),
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.close,
                            color:
                                replyPreviewConfig?.closeIconColor ??
                                Colors.black,
                            size: 16,
                          ),
                          onPressed: () =>
                              replyMessage.value = const ReplyMessage(),
                        ),
                      ],
                    ),
                    ReplyMessageTypeView(
                      message: state,
                      customMessageReplyViewBuilder:
                          messageConfig?.customMessageReplyViewBuilder,
                      replyPreviewConfig: replyPreviewConfig,
                    ),
                  ],
                ),
              ),
            );
      },
    );
  }
}
