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

/// The height of `ChatView`'s message input, which the message list keeps as
/// bottom padding so the last message stays above the message input.
///
/// Set during layout, in the frame the message input changed size: a fourth line
/// of text or a reply preview moves the list at once, not a frame later.
class MessageInputInset extends InheritedWidget {
  const MessageInputInset({
    required this.height,
    required super.child,
    super.key,
  });

  final double height;

  /// The message input's height, or `0` outside a `ChatView`.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MessageInputInset>()?.height ??
      0;

  @override
  bool updateShouldNotify(MessageInputInset oldWidget) =>
      oldWidget.height != height;
}
