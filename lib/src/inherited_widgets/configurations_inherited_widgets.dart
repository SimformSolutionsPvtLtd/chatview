import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/widgets.dart';

import '../models/models.dart';

class ConfigurationsInheritedWidget extends InheritedWidget {
  const ConfigurationsInheritedWidget({
    required super.child,
    required this.chatBackgroundConfig,
    super.key,
    this.messageListConfig = const MessageListConfig(),
    this.typingIndicatorConfig = const TypingIndicatorConfig(),
    this.reactionPopupConfig,
    this.messageConfig,
    this.chatBubbleConfig,
    this.avatarConfig,
    this.swipeToReplyConfig,
    this.repliedMessageConfig,
    this.messageActionsPopupConfig,
    this.emojiPickerSheetConfig,
    this.scrollToBottomButtonConfig,
  });

  /// Provides configuration for background of chat.
  final ChatBackgroundConfig chatBackgroundConfig;

  /// Provides configuration for the message list.
  final MessageListConfig messageListConfig;

  /// Provides configuration for reaction pop up appearance.
  final ReactionPopupConfig? reactionPopupConfig;

  /// Provides configuration for customisation of different types
  /// messages.
  final MessageConfig? messageConfig;

  /// Provides configuration of chat bubble's appearance.
  final ChatBubbleConfig? chatBubbleConfig;

  /// Provides configuration for profile circle avatar of user.
  final MessageAvatarConfig? avatarConfig;

  /// Provides configuration for when user swipe to chat bubble.
  final SwipeToReplyConfig? swipeToReplyConfig;

  /// Provides configuration for replied message view which is located upon chat
  /// bubble.
  final RepliedMessageConfig? repliedMessageConfig;

  /// Provides configuration of typing indicator's appearance.
  final TypingIndicatorConfig typingIndicatorConfig;

  /// Provides configuration for reply snack bar's appearance and options.
  final MessageActionsPopupConfig? messageActionsPopupConfig;

  /// Configuration for emoji picker sheet
  final Config? emojiPickerSheetConfig;

  /// Provides a configuration for scroll to bottom button config
  final ScrollToBottomButtonConfig? scrollToBottomButtonConfig;

  static ConfigurationsInheritedWidget? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ConfigurationsInheritedWidget>();

  // Identity, not `==`: the config models have no `==`, and a host that
  // rebuilds with the same instances must not wake every dependent.
  @override
  bool updateShouldNotify(covariant ConfigurationsInheritedWidget oldWidget) {
    return !identical(oldWidget.chatBackgroundConfig, chatBackgroundConfig) ||
        !identical(oldWidget.messageListConfig, messageListConfig) ||
        !identical(oldWidget.reactionPopupConfig, reactionPopupConfig) ||
        !identical(oldWidget.messageConfig, messageConfig) ||
        !identical(oldWidget.chatBubbleConfig, chatBubbleConfig) ||
        !identical(oldWidget.avatarConfig, avatarConfig) ||
        !identical(oldWidget.swipeToReplyConfig, swipeToReplyConfig) ||
        !identical(oldWidget.repliedMessageConfig, repliedMessageConfig) ||
        !identical(oldWidget.typingIndicatorConfig, typingIndicatorConfig) ||
        !identical(
          oldWidget.messageActionsPopupConfig,
          messageActionsPopupConfig,
        ) ||
        !identical(oldWidget.emojiPickerSheetConfig, emojiPickerSheetConfig) ||
        !identical(
          oldWidget.scrollToBottomButtonConfig,
          scrollToBottomButtonConfig,
        );
  }
}
