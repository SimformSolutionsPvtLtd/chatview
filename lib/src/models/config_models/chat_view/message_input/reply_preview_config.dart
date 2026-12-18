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

/// The preview shown above the text field while the user replies to or edits
/// a message.
class ReplyPreviewConfig {
  const ReplyPreviewConfig({
    this.backgroundColor,
    this.titleColor,
    this.messageColor,
    this.closeIconColor,
    this.micIconColor,
  });

  /// Background of the replied message box.
  final Color? backgroundColor;

  /// Color of the "Reply to" and "Editing" titles.
  final Color? titleColor;

  /// Color of the replied message text and icons.
  final Color? messageColor;

  /// Color of the close icon.
  final Color? closeIconColor;

  /// Color of the mic icon when the replied message is a voice message.
  final Color? micIconColor;
}
