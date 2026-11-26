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

import '../../inherited_widgets/message_highlight_inherited_widget.dart';

/// Rebuilds [builder] when the surrounding `MessageHighlightScope` says the
/// message is (un)highlighted. [child] is built once and reused.
///
/// [highlighted] is the value from the caller's own API, such as
/// `TextMessageView.highlightMessage`. It still works with no scope above, and
/// either source can turn the highlight on.
class HighlightAware extends StatelessWidget {
  const HighlightAware({
    required this.builder,
    this.highlighted = false,
    this.child,
    super.key,
  });

  final bool highlighted;
  final Widget? child;
  final Widget Function(BuildContext context, bool highlighted, Widget? child)
      builder;

  @override
  Widget build(BuildContext context) {
    final scope = MessageHighlightInheritedWidget.maybeOf(context);
    if (scope == null) return builder(context, highlighted, child);
    return ValueListenableBuilder<bool>(
      valueListenable: scope,
      child: child,
      builder: (context, isHighlighted, child) =>
          builder(context, highlighted || isHighlighted, child),
    );
  }
}
