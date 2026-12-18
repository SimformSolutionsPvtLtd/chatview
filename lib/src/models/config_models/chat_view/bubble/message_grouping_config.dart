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

/// How consecutive messages from the same sender are grouped. Used when
/// `ChatViewFeatures.enableMessageGrouping` is true.
class MessageGroupingConfig {
  const MessageGroupingConfig({
    this.threshold = const Duration(minutes: 1),
    this.spacing,
    this.chainedCornerRadius,
  });

  /// Two messages of the same sender share a group when they are less than this
  /// apart. [Duration.zero] or a negative value never groups; to turn grouping
  /// off, set `ChatViewFeatures.enableMessageGrouping` to `false` instead.
  final Duration threshold;

  /// Vertical gap between messages of one group. Defaults to `2`.
  final double? spacing;

  /// Radius of the bubble corners that face the next or previous message of
  /// the group. Defaults to 30% of the bubble's radius.
  final double? chainedCornerRadius;
}
