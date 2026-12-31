/*
 * Copyright (c) 2022 Simform Solutions
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../chatview.dart';
import '../extensions/extensions.dart';
import '../inherited_widgets/chat_view_provider.dart';
import '../inherited_widgets/configurations_inherited_widgets.dart';
import '../inherited_widgets/suggestions_config_inherited_widget.dart';
import '../utils/timeago/timeago.dart';
import '../values/custom_time_messages.dart';
import '../values/enumeration.dart';
import 'common/chatview_state_widget.dart';
import 'message_input/message_editor_controller.dart';
import 'message_input/send_message_widget.dart';
import 'message_list/chat_body_layout_delegate.dart';
import 'message_list/chat_list_widget.dart';
import 'message_list/messages_slot.dart';
import 'message_list/scroll_to_bottom_button.dart';
import 'reactions/reaction_popup.dart';

class ChatView extends StatefulWidget {
  const ChatView({
    required this.chatController,
    required this.chatViewState,
    super.key,
    this.typingIndicatorConfig = const TypingIndicatorConfig(),
    this.onSendTap,
    this.onEditTap,
    this.avatarConfig,
    this.chatBubbleConfig,
    this.repliedMessageConfig,
    this.swipeToReplyConfig,
    this.messageActionsPopupConfig,
    this.reactionPopupConfig,
    this.loadMoreData,
    this.loadingWidget,
    this.messageConfig,
    this.isLastPage,
    this.appBar,
    ChatBackgroundConfig? chatBackgroundConfig,
    this.messageListConfig = const MessageListConfig(),
    this.sendMessageBuilder,
    this.onChatListTap,
    ChatViewStateConfig? chatViewStateConfig,
    this.features = const ChatViewFeatures(),
    this.messageInputConfig = const MessageInputConfig(),
    this.emojiPickerSheetConfig,
    this.replyMessageBuilder,
    this.replySuggestionsConfig,
    this.scrollToBottomButtonConfig,
  }) : chatBackgroundConfig =
           chatBackgroundConfig ?? const ChatBackgroundConfig(),
       chatViewStateConfig = chatViewStateConfig ?? const ChatViewStateConfig();

  /// Provides configuration related to user profile circle avatar.
  final MessageAvatarConfig? avatarConfig;

  /// Provides configurations related to chat bubble such as padding, margin, max
  /// width etc.
  final ChatBubbleConfig? chatBubbleConfig;

  /// Allow user to giving customisation different types
  /// messages.
  final MessageConfig? messageConfig;

  /// Provides configuration for replied message view which is located upon chat
  /// bubble.
  final RepliedMessageConfig? repliedMessageConfig;

  /// Provides configurations related to swipe chat bubble which triggers
  /// when user swipe chat bubble.
  final SwipeToReplyConfig? swipeToReplyConfig;

  /// Provides configuration for reply snack bar's appearance and options.
  final MessageActionsPopupConfig? messageActionsPopupConfig;

  /// Provides configuration for reaction pop up appearance.
  final ReactionPopupConfig? reactionPopupConfig;

  /// Allow user to give customisation to background of chat
  final ChatBackgroundConfig chatBackgroundConfig;

  /// Order, sorting, date separators and loading state of the message list,
  /// and the time shown while swiping to see message times.
  final MessageListConfig messageListConfig;

  /// Provides callback when user actions reaches to top and needs to load more
  /// chat
  final PaginationCallback? loadMoreData;

  /// Provides widget for loading view while pagination is enabled.
  final Widget? loadingWidget;

  /// Provides flag if there is no more next data left in list.
  final ValueGetter<bool>? isLastPage;

  /// Provides call back when user tap on send button in text field. It returns
  /// message, reply message and message type.
  final StringMessageCallBack? onSendTap;

  /// Callback invoked when the user confirms an edit on a message.
  /// Receives the original [Message] and the updated text.
  final EditMessageCallback? onEditTap;

  /// Provides builder which helps you to make custom text field and functionality.
  final ReplyMessageWithReturnWidget? sendMessageBuilder;

  /// Allow user to giving customisation typing indicator.
  final TypingIndicatorConfig typingIndicatorConfig;

  /// Provides controller for accessing few function for running chat.
  final ChatController chatController;

  /// Provides configuration of default text field in chat.
  final MessageInputConfig messageInputConfig;

  /// Provides current state of chat.
  final ChatViewState chatViewState;

  /// Provides configuration for chat view state appearance and functionality.
  final ChatViewStateConfig chatViewStateConfig;

  /// Provides configuration for turn on/off specific features.
  final ChatViewFeatures features;

  /// Provides parameter so user can assign ChatViewAppbar.
  final Widget? appBar;

  /// Provides callback when user tap on chat list.
  final VoidCallback? onChatListTap;

  /// Configuration for emoji picker sheet
  final Config? emojiPickerSheetConfig;

  /// Suggestion Item Config
  final ReplySuggestionsConfig? replySuggestionsConfig;

  /// Provides a callback for the view when replying to message
  final CustomViewForReplyMessage? replyMessageBuilder;

  /// Provides a configuration for scroll to bottom button config
  final ScrollToBottomButtonConfig? scrollToBottomButtonConfig;

  /// Closes the reply and edit previews of the message input of the
  /// [ChatView] above [context].
  static void closeReplyMessageView(BuildContext context) =>
      _editorOf(context)?.close();

  /// The message the message input of the [ChatView] above [context] replies
  /// to.
  static ReplyMessage? getReplyMessage(BuildContext context) =>
      _editorOf(context)?.replyMessage.value;

  static MessageEditorController? _editorOf(BuildContext context) {
    final provider = context.getInheritedWidgetOfExactType<ChatViewProvider>();
    assert(
      provider != null,
      'ChatView not found. Make sure to use a context below the ChatView',
    );
    return provider?.editor;
  }

  /// Adds [imagePath] to the image preview above the text field, to be sent
  /// with the next text message, when
  /// [MessageInputConfig.shouldSendImageWithText] is true. Otherwise the
  /// image is sent right away through [onSendTap], with the current reply.
  ///
  /// Does nothing with a custom text field ([sendMessageBuilder]), which has
  /// no preview and sends its own messages.
  ///
  /// Call it from your own action buttons, such as a [GalleryActionButton] or
  /// [CameraActionButton] in [TextFieldConfig.trailingActions]. The
  /// built-in camera and gallery buttons already do this.
  ///
  /// [context] must be below [ChatView], such as the context passed to
  /// `leadingActions` or `trailingActions`. An empty [imagePath] is ignored.
  static void handleImageSelection(BuildContext context, String imagePath) {
    // The chat can close while the image picker is open.
    if (!context.mounted) return;

    final state = context.findAncestorStateOfType<_ChatViewState>();

    assert(
      state != null,
      'ChatView not found. Make sure to use a context below the ChatView',
    );

    state?._handleImageSelection(imagePath);
  }

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with WidgetsBindingObserver {
  ChatController get chatController => widget.chatController;

  ChatBackgroundConfig get chatBackgroundConfig => widget.chatBackgroundConfig;

  ChatViewState get chatViewState => widget.chatViewState;

  ChatViewStateConfig get chatViewStateConfig => widget.chatViewStateConfig;

  ChatViewFeatures get features => widget.features;

  // Created once here, not in ChatViewProvider, which is rebuilt (and
  // would reset them) every time the host rebuilds ChatView.
  final _editor = MessageEditorController();
  final ValueNotifier<bool> _showPopUp = ValueNotifier(false);
  final GlobalKey<ReactionPopupState> _reactionPopupKey = GlobalKey();
  Size? _viewSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    setLocaleMessages('en', ReceiptsCustomMessages());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Before the children build, so they read the strings of the app's
    // locale.
    PackageStrings.followAppLocale(Localizations.maybeLocaleOf(context));
    _viewSize ??= View.of(context).physicalSize;
  }

  // Closes the reaction pop-up and reply bar on rotation, as the pop-up would
  // stay at the message's old position. The keyboard does not change the size.
  @override
  void didChangeMetrics() {
    final size = View.of(context).physicalSize;
    if (size == _viewSize) return;
    _viewSize = size;
    if (!_showPopUp.value) return;
    _showPopUp.value = false;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  @override
  void didUpdateWidget(covariant ChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The notifier outlives host rebuilds, so a feature switched off must
    // clear what it left behind: its scroll lock.
    final old = oldWidget.features;
    if (old.enableReactionPopup && !features.enableReactionPopup) {
      _showPopUp.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = chatBackgroundConfig.backgroundImage;
    final useDefaultSendMessage = widget.sendMessageBuilder == null;
    return ChatViewProvider(
      chatController: chatController,
      features: features,
      avatarConfig: widget.avatarConfig,
      editor: _editor,
      locale: PackageStrings.currentLocale,
      showPopUp: _showPopUp,
      reactionPopupKey: _reactionPopupKey,
      child: SuggestionsConfigIW(
        suggestionsConfig: widget.replySuggestionsConfig,
        child: ConfigurationsInheritedWidget(
          chatBackgroundConfig: widget.chatBackgroundConfig,
          messageListConfig: widget.messageListConfig,
          reactionPopupConfig: widget.reactionPopupConfig,
          typingIndicatorConfig: widget.typingIndicatorConfig,
          chatBubbleConfig: widget.chatBubbleConfig,
          messageActionsPopupConfig: widget.messageActionsPopupConfig,
          messageConfig: widget.messageConfig,
          avatarConfig: widget.avatarConfig,
          repliedMessageConfig: widget.repliedMessageConfig,
          swipeToReplyConfig: widget.swipeToReplyConfig,
          emojiPickerSheetConfig: widget.emojiPickerSheetConfig,
          scrollToBottomButtonConfig: widget.scrollToBottomButtonConfig,
          child: Builder(
            builder: (context) => Stack(
              children: [
                Container(
                  height:
                      chatBackgroundConfig.height ?? context.screenSize.height,
                  width: chatBackgroundConfig.width ?? context.screenSize.width,
                  decoration: BoxDecoration(
                    color: chatBackgroundConfig.backgroundColor ?? Colors.white,
                    image: imageUrl == null
                        ? null
                        : DecorationImage(
                            fit:
                                chatBackgroundConfig.backgroundImageFit ??
                                BoxFit.fill,
                            repeat:
                                chatBackgroundConfig.backgroundImageRepeat ??
                                ImageRepeat.noRepeat,
                            image: imageUrl.isUrl
                                ? NetworkImage(imageUrl)
                                : imageUrl.toMemoryImage() ??
                                      AssetImage(imageUrl),
                          ),
                  ),
                  padding: chatBackgroundConfig.padding,
                  margin: chatBackgroundConfig.margin,
                  child: Column(
                    children: [
                      if (widget.appBar != null) widget.appBar!,
                      Expanded(
                        child: CustomMultiChildLayout(
                          delegate: ChatBodyLayoutDelegate(),
                          children: [
                            LayoutId(
                              id: ChatBodySlot.messages,
                              child: MessagesSlot(
                                child: switch (chatViewState) {
                                  ChatViewState.loading => ChatViewStateWidget(
                                    type: ChatViewStateType.chatView,
                                    config:
                                        chatViewStateConfig.loadingWidgetConfig,
                                    chatViewState: chatViewState,
                                  ),
                                  ChatViewState.noData => ChatViewStateWidget(
                                    type: ChatViewStateType.chatView,
                                    config: chatViewStateConfig
                                        .noMessageWidgetConfig,
                                    chatViewState: chatViewState,
                                    onReloadButtonTap:
                                        chatViewStateConfig.onReloadButtonTap,
                                  ),
                                  ChatViewState.error => ChatViewStateWidget(
                                    type: ChatViewStateType.chatView,
                                    config:
                                        chatViewStateConfig.errorWidgetConfig,
                                    chatViewState: chatViewState,
                                    onReloadButtonTap:
                                        chatViewStateConfig.onReloadButtonTap,
                                  ),
                                  ChatViewState.hasMessages => GestureDetector(
                                    onTap: () => FocusManager
                                        .instance
                                        .primaryFocus
                                        ?.unfocus(),
                                    behavior: HitTestBehavior.opaque,
                                    child: ChatListWidget(
                                      chatController: widget.chatController,
                                      loadMoreData: widget.loadMoreData,
                                      isLastPage: widget.isLastPage,
                                      loadingWidget: widget.loadingWidget,
                                      onChatListTap: widget.onChatListTap,
                                      assignReplyMessage: (message) =>
                                          _editor.reply(
                                            message,
                                            chatController.currentUser,
                                          ),
                                      // Only wire assignEditMessage when the
                                      // built-in SendMessageWidget is active.
                                      // With a custom sendMessageBuilder, the
                                      // caller handles edit via
                                      // MessageActionsPopupConfig.onEditTap.
                                      assignEditMessage:
                                          useDefaultSendMessage &&
                                              widget.onEditTap != null
                                          ? _editor.edit
                                          : null,
                                    ),
                                  ),
                                },
                              ),
                            ),
                            if (features.enableTextField &&
                                useDefaultSendMessage &&
                                features.enableScrollToBottomButton)
                              LayoutId(
                                id: ChatBodySlot.scrollToBottomButton,
                                child: Align(
                                  heightFactor: 1,
                                  alignment:
                                      widget
                                          .scrollToBottomButtonConfig
                                          ?.alignment
                                          ?.alignment ??
                                      Alignment.bottomCenter,
                                  child: Padding(
                                    padding:
                                        widget
                                            .scrollToBottomButtonConfig
                                            ?.padding ??
                                        EdgeInsets.zero,
                                    child: const ScrollToBottomButton(),
                                  ),
                                ),
                              ),
                            if (features.enableTextField)
                              LayoutId(
                                id: ChatBodySlot.messageInput,
                                child: SendMessageWidget(
                                  sendMessageBuilder: widget.sendMessageBuilder,
                                  messageInputConfig: widget.messageInputConfig,
                                  onSendTap: _onSendTap,
                                  onImageSelected: _handleImageSelection,
                                  onEditTap: widget.onEditTap,
                                  messageConfig: widget.messageConfig,
                                  replyMessageBuilder:
                                      widget.replyMessageBuilder,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (features.enableReactionPopup)
                  ValueListenableBuilder<bool>(
                    valueListenable: _showPopUp,
                    builder: (_, showPopupValue, child) {
                      return ReactionPopup(
                        key: _reactionPopupKey,
                        onTap: () => _onChatListTap(context),
                        showPopUp: showPopupValue,
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onChatListTap(BuildContext context) {
    widget.onChatListTap?.call();
    if (defaultTargetPlatform.isNativeMobile) {
      // Not FocusScope.of(context): that subscribes ChatView to focus
      // changes, so every text field focus would rebuild the whole chat.
      FocusManager.instance.primaryFocus?.unfocus();
    }
    _showPopUp.value = false;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  void _onSendTap(
    String message,
    ReplyMessage replyMessage,
    MessageType messageType,
  ) {
    if (widget.replySuggestionsConfig?.autoDismissOnSelection ?? true) {
      chatController.removeReplySuggestions();
    }
    if (widget.sendMessageBuilder == null) {
      widget.onSendTap?.call(message, replyMessage, messageType);
    }
    chatController.scrollToLastMessage();
  }

  /// Adds a picked image to the preview above the text field, or sends it right
  /// away when [MessageInputConfig.shouldSendImageWithText] is false.
  void _handleImageSelection(String imagePath) {
    // Only the built-in text field shows the preview and sends images.
    if (imagePath.isEmpty ||
        !features.enableTextField ||
        widget.sendMessageBuilder != null) {
      return;
    }
    if (widget.messageInputConfig.shouldSendImageWithText) {
      _editor
        ..addImage(imagePath)
        ..focusNode.requestFocus();
      return;
    }
    _onSendTap(imagePath, _editor.replyMessage.value, MessageType.image);
    // Clears the reply and hides its preview.
    _editor.replyMessage.value = const ReplyMessage();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _editor.dispose();
    _showPopUp.dispose();
    super.dispose();
  }
}
