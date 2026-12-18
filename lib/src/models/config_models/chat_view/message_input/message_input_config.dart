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

import 'package:flutter/widgets.dart';

import 'image_picker_config.dart';
import 'image_picker_icons_config.dart';
import 'reply_preview_config.dart';
import 'selected_images_config.dart';
import 'send_button_config.dart';
import 'text_field_config.dart';
import 'voice_recording_config.dart';

/// The message input at the bottom of the `ChatView`: the text field, its
/// buttons and the previews above it.
class MessageInputConfig {
  const MessageInputConfig({
    this.backgroundColor,
    this.textFieldConfig,
    this.sendButtonConfig,
    this.replyPreviewConfig,
    this.selectedImagesConfig,
    this.imagePickerConfig,
    this.imagePickerIconsConfig,
    this.voiceRecordingConfig = const VoiceRecordingConfig(),
    this.allowRecordingVoice = true,
    this.shouldSendImageWithText = false,
  });

  /// Background of the text field and of the reply and edit previews above
  /// it.
  final Color? backgroundColor;

  /// The text field.
  final TextFieldConfig? textFieldConfig;

  /// The send button.
  final SendButtonConfig? sendButtonConfig;

  /// The reply and edit previews above the text field.
  final ReplyPreviewConfig? replyPreviewConfig;

  /// The images picked before sending.
  final SelectedImagesConfig? selectedImagesConfig;

  /// Options passed to the image picker plugin.
  final ImagePickerConfig? imagePickerConfig;

  /// The camera and gallery buttons.
  final ImagePickerIconsConfig? imagePickerIconsConfig;

  /// The voice recorder, its quality and its cancel button.
  final VoiceRecordingConfig voiceRecordingConfig;

  /// Whether the user can record voice messages.
  final bool allowRecordingVoice;

  /// Whether a picked image waits to be sent with the text instead of being
  /// sent at once.
  final bool shouldSendImageWithText;
}
