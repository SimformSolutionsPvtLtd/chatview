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
import 'package:flutter/material.dart';

import '../../utils/constants/constants.dart';

/// Animates the text field's leading or trailing actions as they change: the
/// bar resizes while the old actions fade and slide out and the new ones in.
class ActionSwitcher extends StatelessWidget {
  const ActionSwitcher({
    required this.isLeading,
    required this.child,
    super.key,
  });

  /// Whether the actions sit before the text field (left) or after it (right).
  final bool isLeading;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final alignment = isLeading ? Alignment.centerLeft : Alignment.centerRight;
    return AnimatedSize(
      duration: textFieldActionAnimationDuration,
      curve: Curves.easeOutCubic,
      alignment: alignment,
      child: AnimatedSwitcher(
        duration: textFieldActionAnimationDuration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        // Aligned to the text field's side, with the incoming child on top, so
        // the bar never expands to the union of both children.
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: alignment,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        ),
        transitionBuilder: (child, animation) => ClipRect(
          child: FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(isLeading ? -0.35 : 0.35, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
