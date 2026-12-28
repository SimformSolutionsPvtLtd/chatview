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

import 'package:material_ui/material_ui.dart';

import '../../models/config_models/chat_view/message/message_config.dart';
import '../../models/config_models/chat_view/message_input/message_input_config.dart';
import '../../utils/constants/constants.dart';
import '../../values/typedefs.dart';
import '../reply/reply_message_view.dart';
import 'edit_message_view.dart';
import 'message_editor_controller.dart';
import 'selected_image_view_widget.dart';

/// The reply, editing and selected images previews above the built-in text
/// field. They scroll together when they are taller than the space given.
class MessageInputPreviews extends StatefulWidget {
  const MessageInputPreviews({
    required this.editor,
    required this.messageInputConfig,
    required this.onLayout,
    this.messageConfig,
    this.replyMessageBuilder,
    super.key,
  });

  final MessageEditorController editor;

  final MessageInputConfig messageInputConfig;

  /// Called after a frame that changed the previews, with whether they take up
  /// no height, such as when a custom builder returns an empty widget.
  final ValueSetter<bool> onLayout;

  final MessageConfig? messageConfig;

  /// Builds a custom reply preview in place of the default one.
  final CustomViewForReplyMessage? replyMessageBuilder;

  @override
  State<MessageInputPreviews> createState() => _MessageInputPreviewsState();
}

class _MessageInputPreviewsState extends State<MessageInputPreviews> {
  final _scrollController = ScrollController();
  final _contentKey = GlobalKey();
  final _replyKey = GlobalKey();

  /// Whether there is a reply, but its preview takes up no height.
  bool _isReplyEmpty = false;

  late Listenable _editorChanges;
  late int _imageCount;

  @override
  void initState() {
    super.initState();
    _listenToEditor();
  }

  @override
  void didUpdateWidget(covariant MessageInputPreviews oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editor != widget.editor) {
      _editorChanges.removeListener(_onEditorChanged);
      _listenToEditor();
    }
  }

  @override
  void dispose() {
    _editorChanges.removeListener(_onEditorChanged);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messageInputConfig = widget.messageInputConfig;
    final hasCustomReply = widget.replyMessageBuilder != null;
    final hasCustomImages =
        messageInputConfig.selectedImagesConfig?.builder != null;

    // Created outside the LayoutBuilder, so they don't rebuild on every frame
    // of the keyboard animation.
    final replyPreview = ReplyMessageView(
      messageInputConfig: messageInputConfig,
      messageConfig: widget.messageConfig,
      builder: widget.replyMessageBuilder,
    );
    final editPreview = EditMessageView(messageInputConfig: messageInputConfig);
    final imagesPreview = messageInputConfig.shouldSendImageWithText
        ? SelectedImageViewWidget(
            messageInputConfig: messageInputConfig,
            isPreviewAboveEmpty: _isReplyEmpty,
          )
        : null;

    return ValueListenableBuilder<List<String>>(
      valueListenable: widget.editor.selectedImages,
      builder: (_, images, _) => LayoutBuilder(
        builder: (_, space) {
          final hasImages = imagesPreview != null && images.isNotEmpty;
          // Leaves room for the images, since dragging a list in the reply
          // preview scrolls that list and not the previews.
          final replySpace = hasImages ? space.maxHeight / 2 : space.maxHeight;
          return SingleChildScrollView(
            controller: _scrollController,
            primary: false,
            child: NotificationListener<SizeChangedLayoutNotification>(
              onNotification: (_) {
                _reportLayoutAfterFrame();
                return true;
              },
              child: SizeChangedLayoutNotifier(
                child: Column(
                  key: _contentKey,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      key: _replyKey,
                      constraints: hasCustomReply && hasImages
                          ? BoxConstraints(maxHeight: replySpace)
                          : const BoxConstraints(),
                      child: SingleChildScrollView(
                        primary: false,
                        child: ConstrainedBox(
                          constraints: _previewConstraints(
                            replySpace,
                            isCustom: hasCustomReply,
                          ),
                          child: replyPreview,
                        ),
                      ),
                    ),
                    editPreview,
                    if (imagesPreview != null)
                      ConstrainedBox(
                        constraints: _previewConstraints(
                          space.maxHeight,
                          isCustom: hasCustomImages,
                        ),
                        child: imagesPreview,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Custom previews get a bounded height, so a list inside one scrolls on its
  /// own. On a short screen they may be taller than [space], and the scroll
  /// view around them scrolls them.
  BoxConstraints _previewConstraints(double space, {required bool isCustom}) =>
      isCustom
      ? BoxConstraints(maxHeight: math.max(space, minCustomPreviewMaxHeight))
      : const BoxConstraints();

  void _listenToEditor() {
    final editor = widget.editor;
    _imageCount = editor.selectedImages.value.length;
    _editorChanges = Listenable.merge([
      editor.replyMessage,
      editor.editingMessage,
      editor.selectedImages,
    ])..addListener(_onEditorChanged);
  }

  void _onEditorChanged() {
    final imageCount = widget.editor.selectedImages.value.length;
    final isImageAdded = imageCount > _imageCount;
    _imageCount = imageCount;
    _reportLayoutAfterFrame(showImages: isImageAdded);
  }

  /// Reports the new layout and, with [showImages], scrolls to the images,
  /// which are the last preview.
  void _reportLayoutAfterFrame({bool showImages = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (showImages && _scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
      if (_contentKey.currentContext?.size case final size?) {
        widget.onLayout(size.height == 0);
      }
      final isReplyEmpty =
          widget.editor.replyMessage.value.message.isNotEmpty &&
          _replyKey.currentContext?.size?.height == 0;
      if (isReplyEmpty != _isReplyEmpty) {
        setState(() => _isReplyEmpty = isReplyEmpty);
      }
    });
  }
}
