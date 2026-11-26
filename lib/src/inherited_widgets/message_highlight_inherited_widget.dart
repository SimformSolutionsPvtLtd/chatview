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

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Gives the widgets below a message whether that message is highlighted.
///
/// It is created by `MessageHighlightScope` and read by `HighlightAware`.
class MessageHighlightInheritedWidget extends InheritedWidget {
  const MessageHighlightInheritedWidget({
    required this.isHighlighted,
    required super.child,
    super.key,
  });

  /// Whether the message is highlighted. It only notifies when that changes.
  final ValueListenable<bool> isHighlighted;

  /// The flag of the closest scope above [context], or null if there is none.
  ///
  /// Reading it does not make [context] depend on this widget, so listen to the
  /// returned notifier instead.
  static ValueListenable<bool>? maybeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<MessageHighlightInheritedWidget>()
      ?.isHighlighted;

  // The notifier never changes for a given scope, so nothing depends on it.
  @override
  bool updateShouldNotify(MessageHighlightInheritedWidget oldWidget) => false;
}
