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
import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../../extensions/extensions.dart';
import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/config_models/chat_view/message/message_configuration.dart';
import '../../models/config_models/chat_view/message_input/send_message_configuration.dart';
import '../../utils/constants/constants.dart';
import '../../values/typedefs.dart';
import '../message_list/scroll_to_bottom_button.dart';
import '../reply/reply_message_view.dart';
import 'chatui_textfield.dart';
import 'edit_message_view.dart';
import 'message_editor_controller.dart';
import 'selected_image_view_widget.dart';
import 'text_field_size_observer.dart';

class SendMessageWidget extends StatefulWidget {
  const SendMessageWidget({
    required this.onSendTap,
    required this.onImageSelected,
    required this.sendMessageConfig,
    this.onEditTap,
    this.sendMessageBuilder,
    this.messageConfig,
    this.replyMessageBuilder,
    super.key,
  });

  /// Provides call back when user tap on send button on text field.
  final StringMessageCallBack onSendTap;

  /// Called with the path of an image picked with the built-in camera or
  /// gallery button.
  final ValueSetter<String> onImageSelected;

  /// Provides configuration for text field appearance.
  final SendMessageConfiguration sendMessageConfig;

  /// Callback invoked when the user confirms an edit.
  /// Receives the original [Message] and the updated [Message] with new content.
  final EditMessageCallback? onEditTap;

  /// Allow user to set custom text field.
  final ReplyMessageWithReturnWidget? sendMessageBuilder;

  /// Provides configuration of all types of messages.
  final MessageConfiguration? messageConfig;

  /// Provides a callback for the view when replying to message
  final CustomViewForReplyMessage? replyMessageBuilder;

  @override
  State<SendMessageWidget> createState() => _SendMessageWidgetState();
}

class _SendMessageWidgetState extends State<SendMessageWidget> {
  late MessageEditorController _editor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _editor = ChatViewProvider.of(context).editor;
  }

  @override
  Widget build(BuildContext context) {
    final isCustomTextField = widget.sendMessageBuilder != null;
    final provider = ChatViewProvider.of(context);
    final scrollToBottomButtonConfig =
        chatListConfig.scrollToBottomButtonConfig;
    return Align(
      alignment: Alignment.bottomCenter,
      child: isCustomTextField
          ? TextFieldSizeObserver(
              child: Column(
                // Assign the key only when using a custom text field to measure its height,
                // to prevent overlap with the message list.
                key: provider.chatTextFieldViewKey,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The default preview is laid out to sit under
                  // ChatUITextField, so above a custom text field only a
                  // custom replyMessageBuilder is shown.
                  if (widget.replyMessageBuilder != null)
                    ReplyMessageView(
                      sendMessageConfig: widget.sendMessageConfig,
                      messageConfig: widget.messageConfig,
                      builder: widget.replyMessageBuilder,
                    ),
                  // Keeps a tall custom text field within the chat area.
                  Flexible(
                    child: ValueListenableBuilder<ReplyMessage>(
                      valueListenable: _editor.replyMessage,
                      builder: (_, replyMessage, _) =>
                          widget.sendMessageBuilder?.call(replyMessage) ??
                          const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            )
          : SizedBox(
              width: context.screenSize.width,
              child: Stack(
                children: [
                  // This has been added to prevent messages from being
                  // displayed below the text field
                  // when the user scrolls the message list.
                  Positioned(
                    right: 0,
                    left: 0,
                    bottom: 0,
                    child: Container(
                      height:
                          context.screenSize.height /
                          (defaultTargetPlatform.isNativeIOS ? 24 : 28),
                      color:
                          chatListConfig.chatBackgroundConfig.backgroundColor ??
                          Colors.white,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    left: 0,
                    bottom: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (provider
                            .featureActiveConfig
                            .enableScrollToBottomButton)
                          Align(
                            alignment:
                                scrollToBottomButtonConfig
                                    ?.alignment
                                    ?.alignment ??
                                Alignment.bottomCenter,
                            child: Padding(
                              padding:
                                  scrollToBottomButtonConfig?.padding ??
                                  EdgeInsets.zero,
                              child: const ScrollToBottomButton(),
                            ),
                          ),
                        TextFieldSizeObserver(
                          child: Padding(
                            key: provider.chatTextFieldViewKey,
                            padding: EdgeInsets.fromLTRB(
                              bottomPadding4,
                              bottomPadding4,
                              bottomPadding4,
                              _bottomPadding,
                            ),
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                ReplyMessageView(
                                  sendMessageConfig: widget.sendMessageConfig,
                                  messageConfig: widget.messageConfig,
                                  builder: widget.replyMessageBuilder,
                                ),
                                EditMessageView(
                                  sendMessageConfig: widget.sendMessageConfig,
                                ),
                                if (widget
                                    .sendMessageConfig
                                    .shouldSendImageWithText)
                                  SelectedImageViewWidget(
                                    sendMessageConfig: widget.sendMessageConfig,
                                  ),
                                ChatUITextField(
                                  focusNode: _editor.focusNode,
                                  textEditingController:
                                      _editor.textEditingController,
                                  onPressed: _onPressed,
                                  sendMessageConfig: widget.sendMessageConfig,
                                  onRecordingComplete: _onRecordingComplete,
                                  onImageSelected: (imagePath, _) =>
                                      widget.onImageSelected(imagePath),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _onRecordingComplete(String? path) {
    if (path != null) {
      widget.onSendTap.call(
        path,
        _editor.replyMessage.value,
        MessageType.voice,
      );
      _editor.close();
    }
  }

  void _onPressed() {
    final textController = _editor.textEditingController;
    final messageText = textController.text.trim();
    if (messageText.isEmpty) {
      textController.clear();
      return;
    }

    // If in edit mode, delegate to onEditTap instead of onSendTap.
    if (_editor.editingMessage.value case final editingMessage?) {
      // Only confirm the edit if a handler is registered; otherwise keep edit
      // mode active so the user's text is not silently discarded.
      if (widget.onEditTap == null) return;
      if (messageText != editingMessage.message) {
        widget.onEditTap!.call(
          editingMessage,
          editingMessage.copyWith(
            message: messageText,
            updatedAt: DateTime.now(),
          ),
        );
      }
      _editor.closeEdit();
      return;
    }
    textController.clear();

    final selectedImages = _editor.selectedImages.value;
    _editor.selectedImages.value = const [];
    // Every image and the caption keep the reply, which close() clears below.
    for (final image in selectedImages) {
      widget.onSendTap.call(
        image,
        _editor.replyMessage.value,
        MessageType.image,
      );
    }

    widget.onSendTap.call(
      messageText,
      _editor.replyMessage.value,
      MessageType.text,
    );
    _editor.close();
  }

  double get _bottomPadding => defaultTargetPlatform.isNativeIOS
      ? (_editor.focusNode.hasFocus
            ? bottomPadding1
            : View.of(context).viewPadding.bottom > 0
            ? bottomPadding2
            : bottomPadding3)
      : bottomPadding3;
}
