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

import '../../../../values/typedefs.dart';
import '../../../models.dart';

class MessageConfig {
  const MessageConfig({
    this.showReactionsOnCustomMessages = true,
    this.imageMessageConfig,
    this.messageReactionConfig,
    this.emojiMessageConfig,
    this.customMessageBuilder,
    this.voiceMessageConfig,
    this.customMessageReplyViewBuilder,
    this.isMessageEdited,
  });

  /// Provides configuration of image message appearance.
  final ImageMessageConfig? imageMessageConfig;

  /// Provides configuration of image message appearance.
  final MessageReactionConfig? messageReactionConfig;

  /// Provides configuration of emoji messages appearance.
  final EmojiMessageConfig? emojiMessageConfig;

  /// Provides builder to create view for custom messages.
  final CustomMessageBuilder? customMessageBuilder;

  /// Configurations for voice message bubble
  final VoiceMessageConfig? voiceMessageConfig;

  /// To customize reply view for custom message type
  final CustomMessageReplyViewBuilder? customMessageReplyViewBuilder;

  /// To show or hide reactions on custom message types
  ///
  /// Default is `true`.
  final bool showReactionsOnCustomMessages;

  /// Whether a text message shows the "Edited" label.
  ///
  /// Use it when your database marks edited messages in its own way. When null,
  /// a message is edited if its [Message.editedAt] is set.
  ///
  /// A message that shows the label also starts a new message group.
  ///
  /// Called while the message list builds, so keep it fast and decide only from
  /// the given message.
  final IsMessageEditedCallback? isMessageEdited;
}
