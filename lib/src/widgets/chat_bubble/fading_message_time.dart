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

import '../../utils/constants/constants.dart';
import '../message_status/message_time_widget.dart';
import 'reveal_progress.dart';

/// The message time shown behind a bubble while it is swiped aside.
///
/// It fades in as the messages slide: invisible at rest, fully visible once
/// they have slid [timeRevealDistance]. Nothing rebuilds on a swipe frame,
/// only the time is repainted.
///
/// Example: with a [timeRevealDistance] of 120, a slide of `Offset(-60, 0)`
/// shows the time at 50% opacity.
///
/// Must be a child of a [Stack], it fills the bubble's area.
class FadingMessageTime extends StatelessWidget {
  const FadingMessageTime({
    required this.slideAnimation,
    required this.messageTime,
    required this.isCurrentUser,
    super.key,
  });

  /// How far the messages have slide, see `BubbleSlide`.
  final Animation<Offset> slideAnimation;

  /// Time of the message to show.
  final DateTime messageTime;

  /// Whether the message was sent by the current user.
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    // Repaints on each swipe frame, it never rebuilds. Fully faded out, it
    // paints nothing and leaves the semantics tree. It never takes taps meant
    // for the bubble it sits on.
    child: IgnorePointer(
      child: FadeTransition(
        opacity: RevealProgress(slideAnimation),
        child: Align(
          alignment: Alignment.centerRight,
          child: MessageTimeWidget(
            messageTime: messageTime,
            isCurrentUser: isCurrentUser,
          ),
        ),
      ),
    ),
  );
}
