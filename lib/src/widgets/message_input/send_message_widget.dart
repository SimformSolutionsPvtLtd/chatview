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
import 'dart:math' as math;

import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../../extensions/extensions.dart';
import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/config_models/chat_view/message/message_config.dart';
import '../../models/config_models/chat_view/message_input/message_input_config.dart';
import '../../utils/constants/constants.dart';
import '../../values/typedefs.dart';
import '../reply/reply_message_view.dart';
import 'chatui_textfield.dart';
import 'message_editor_controller.dart';
import 'message_input_previews.dart';

class SendMessageWidget extends StatefulWidget {
  const SendMessageWidget({
    required this.onSendTap,
    required this.onImageSelected,
    required this.messageInputConfig,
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
  final MessageInputConfig messageInputConfig;

  /// Callback invoked when the user confirms an edit.
  /// Receives the original [Message] and the updated [Message] with new content.
  final EditMessageCallback? onEditTap;

  /// Allow user to set custom text field.
  final ReplyMessageWithReturnWidget? sendMessageBuilder;

  /// Provides configuration of all types of messages.
  final MessageConfig? messageConfig;

  /// Provides a callback for the view when replying to message
  final CustomViewForReplyMessage? replyMessageBuilder;

  @override
  State<SendMessageWidget> createState() => _SendMessageWidgetState();
}

class _SendMessageWidgetState extends State<SendMessageWidget> {
  late MessageEditorController _editor;

  /// Whether there is something to preview, but the previews take up no height,
  /// such as when a custom builder returns an empty widget.
  final _isPreviewEmpty = ValueNotifier(false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _editor = ChatViewProvider.of(context).editor;
  }

  @override
  void dispose() {
    _isPreviewEmpty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The text field and the previews are created outside the LayoutBuilders,
    // so they don't rebuild on every frame of the keyboard animation.
    if (widget.sendMessageBuilder case final builder?) {
      final customTextField = ValueListenableBuilder<ReplyMessage>(
        valueListenable: _editor.replyMessage,
        builder: (_, replyMessage, _) => builder(replyMessage),
      );
      // The default preview is styled to join ChatUITextField, so above a
      // custom text field only a custom replyMessageBuilder is shown.
      final replyPreview = widget.replyMessageBuilder == null
          ? null
          : ReplyMessageView(
              messageInputConfig: widget.messageInputConfig,
              messageConfig: widget.messageConfig,
              builder: widget.replyMessageBuilder,
            );
      return LayoutBuilder(
        builder: (_, area) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (replyPreview != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: _customFieldPreviewMaxHeight(area.maxHeight),
                ),
                child: SingleChildScrollView(
                  primary: false,
                  child: replyPreview,
                ),
              ),
            // Keeps a tall custom text field within the chat area.
            Flexible(child: customTextField),
          ],
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Keeps messages from showing below the text field when the user
          // scrolls the message list.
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
          Padding(
            padding: EdgeInsets.fromLTRB(
              bottomPadding4,
              bottomPadding4,
              bottomPadding4,
              _bottomPadding,
            ),
            child: ListenableBuilder(
              listenable: Listenable.merge([
                _editor.replyMessage,
                _editor.editingMessage,
                _editor.selectedImages,
                _isPreviewEmpty,
              ]),
              child: MessageInputPreviews(
                editor: _editor,
                messageInputConfig: widget.messageInputConfig,
                messageConfig: widget.messageConfig,
                replyMessageBuilder: widget.replyMessageBuilder,
                onLayout: (isEmpty) =>
                    _isPreviewEmpty.value = isEmpty && _hasPreviewContent,
              ),
              builder: (_, previews) {
                final textField = ChatUITextField(
                  focusNode: _editor.focusNode,
                  textEditingController: _editor.textEditingController,
                  onPressed: _onPressed,
                  messageInputConfig: widget.messageInputConfig,
                  joinsPreviewAbove: _joinsPreview,
                  onRecordingComplete: _onRecordingComplete,
                  onImageSelected: (imagePath, _) =>
                      widget.onImageSelected(imagePath),
                );
                return LayoutBuilder(
                  builder: (_, area) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // The text field takes its height first. The previews get
                      // the rest and scroll when they need more.
                      Flexible(child: previews!),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: _textFieldMaxHeight(area.maxHeight),
                        ),
                        child: textField,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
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

  bool get _isPreviewShown => _hasPreviewContent && !_isPreviewEmpty.value;

  /// Whether there is a reply, an edit or a selected image to preview.
  bool get _hasPreviewContent =>
      _editor.isEditing ||
      _editor.replyMessage.value.message.isNotEmpty ||
      (widget.messageInputConfig.shouldSendImageWithText &&
          _editor.selectedImages.value.isNotEmpty);

  /// The custom margin around the text field, if any.
  EdgeInsets get _textFieldMargin =>
      widget.messageInputConfig.textFieldConfig?.margin?.resolve(
        Directionality.of(context),
      ) ??
      EdgeInsets.zero;

  /// The custom padding inside the text field, if any.
  EdgeInsets get _textFieldPadding =>
      widget.messageInputConfig.textFieldConfig?.padding?.resolve(
        Directionality.of(context),
      ) ??
      EdgeInsets.zero;

  /// A top margin separates the text field from the preview, so it then keeps
  /// its rounded corners.
  bool get _joinsPreview => _isPreviewShown && _textFieldMargin.top == 0;

  /// The most height the text field may take out of [available].
  ///
  /// While a preview is shown, a third is left for it, unless that would make
  /// the text field too short to use.
  double _textFieldMaxHeight(double available) {
    if (!_isPreviewShown) return available;
    return math.min(
      available,
      math.max(
        available * 2 / 3,
        minTextFieldHeight +
            _textFieldMargin.vertical +
            _textFieldPadding.vertical,
      ),
    );
  }

  /// The most height the reply preview may take out of [available] above a
  /// custom text field: half, or less on a short screen, so the text field
  /// stays usable. The preview scrolls when it needs more.
  double _customFieldPreviewMaxHeight(double available) => math.max(
    0,
    math.min(available / 2, available - minCustomTextFieldHeight),
  );

  double get _bottomPadding => defaultTargetPlatform.isNativeIOS
      ? (_editor.focusNode.hasFocus
            ? bottomPadding1
            : View.of(context).viewPadding.bottom > 0
            ? bottomPadding2
            : bottomPadding3)
      : bottomPadding3;
}
