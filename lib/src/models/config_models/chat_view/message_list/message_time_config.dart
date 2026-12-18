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

/// The time shown next to a message while the user swipes the message list
/// to see message times.
class MessageTimeConfig {
  const MessageTimeConfig({
    this.textStyle,
    this.iconColor,
    this.animationCurve = Curves.decelerate,
  });

  /// Text style of the time.
  ///
  /// `ChatBubbleStyle.messageTimeTextStyle` of the incoming or outgoing bubble
  /// takes priority over this for that bubble.
  final TextStyle? textStyle;

  /// Color of the arrow icon next to the time.
  final Color? iconColor;

  /// Curve of the animation that slides the time back after the user lifts
  /// the finger.
  final Curve animationCurve;
}
