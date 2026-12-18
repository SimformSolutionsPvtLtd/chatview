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
import 'package:flutter/widgets.dart';

/// The state of `ChatView`'s message editor: the text, focus, the message
/// being replied to or edited, and the images picked to send with the text.
///
/// Owned by `ChatView`'s state and shared through `ChatViewProvider`, so the
/// message list and the message input widgets change it without reaching into
/// each other's state.
class MessageEditorController {
  final textEditingController = TextEditingController();
  final focusNode = FocusNode(debugLabel: 'ChatView message input');

  /// The message being replied to. Empty when not replying.
  final replyMessage = ValueNotifier<ReplyMessage>(const ReplyMessage());

  /// The message being edited, or `null` when not editing.
  final editingMessage = ValueNotifier<Message?>(null);

  /// Images picked to send together with the text.
  final selectedImages = ValueNotifier<List<String>>(const []);

  bool get isEditing => editingMessage.value != null;

  /// Replies to [message] as [currentUser], leaving edit mode first.
  void reply(Message message, ChatUser currentUser) {
    closeEdit();
    replyMessage.value = ReplyMessage(
      message: message.message,
      replyBy: currentUser.id,
      replyTo: message.sentBy,
      messageType: message.messageType,
      messageId: message.id,
      voiceMessageDuration: message.voiceMessageDuration,
    );
    focusNode.requestFocus();
  }

  /// Edits [message]: drops any reply and fills the text field with its text,
  /// cursor at the end.
  void edit(Message message) {
    replyMessage.value = const ReplyMessage();
    editingMessage.value = message;
    textEditingController.value = TextEditingValue(
      text: message.message,
      selection: TextSelection.collapsed(offset: message.message.length),
    );
    focusNode.requestFocus();
  }

  /// Leaves edit mode and clears the text it filled in.
  void closeEdit() {
    if (!isEditing) return;
    textEditingController.clear();
    editingMessage.value = null;
  }

  /// Drops the reply and leaves edit mode.
  void close() {
    replyMessage.value = const ReplyMessage();
    closeEdit();
  }

  void addImage(String path) =>
      selectedImages.value = [...selectedImages.value, path];

  void removeImage(String path) =>
      selectedImages.value = List.of(selectedImages.value)..remove(path);

  void dispose() {
    textEditingController.dispose();
    focusNode.dispose();
    replyMessage.dispose();
    editingMessage.dispose();
    selectedImages.dispose();
  }
}
