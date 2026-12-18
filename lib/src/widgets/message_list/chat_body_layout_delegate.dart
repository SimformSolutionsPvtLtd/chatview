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

import 'package:flutter/widgets.dart';

import '../../values/enumeration.dart';

/// Lays out the message input first, then the message list over the whole area,
/// so the list's bottom padding follows the message input's height in the same
/// frame, with no measuring afterwards.
///
/// The list still fills the whole area, so messages scroll behind the
/// message input. The message input's height reaches it as the gap between
/// the list's smallest and largest allowed height, which `MessagesSlot` turns
/// into a `MessageInputInset`.
class ChatBodyLayoutDelegate extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    var inputHeight = 0.0;
    if (hasChild(ChatBodySlot.messageInput)) {
      final input = layoutChild(
        ChatBodySlot.messageInput,
        BoxConstraints.loose(size),
      );
      inputHeight = input.height;
      positionChild(
        ChatBodySlot.messageInput,
        Offset((size.width - input.width) / 2, size.height - inputHeight),
      );
    }
    if (hasChild(ChatBodySlot.scrollToBottomButton)) {
      final button = layoutChild(
        ChatBodySlot.scrollToBottomButton,
        BoxConstraints(
          minWidth: size.width,
          maxWidth: size.width,
          maxHeight: size.height,
        ),
      );
      positionChild(
        ChatBodySlot.scrollToBottomButton,
        Offset(0, math.max(0, size.height - inputHeight - button.height)),
      );
    }
    // Keep maxHeight - minHeight equal to the input height: MessagesSlot reads
    // the list's bottom inset from it.
    layoutChild(
      ChatBodySlot.messages,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: math.max(0, size.height - inputHeight),
        maxHeight: size.height,
      ),
    );
    positionChild(ChatBodySlot.messages, Offset.zero);
  }

  @override
  bool shouldRelayout(ChatBodyLayoutDelegate oldDelegate) => false;
}
