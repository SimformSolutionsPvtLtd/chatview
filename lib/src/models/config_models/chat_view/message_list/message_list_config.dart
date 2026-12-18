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

import '../../../../values/enumeration.dart';
import '../../../../values/typedefs.dart';
import 'group_separator_config.dart';
import 'message_time_config.dart';

/// Order, sorting, date separators and loading state of the message list.
class MessageListConfig {
  const MessageListConfig({
    this.order = GroupedListOrder.asc,
    this.enableSorting = false,
    this.messageSorter,
    this.loadingWidget,
    this.groupSeparatorBuilder,
    this.groupSeparatorConfig,
    this.messageTimeConfig,
  });

  /// Order of the messages and their date groups.
  final GroupedListOrder order;

  /// Whether the list sorts the messages with [messageSorter].
  final bool enableSorting;

  /// Compares two messages to sort the list. Used only when [enableSorting]
  /// is true. Newest first when null.
  ///
  /// A new sorter passed at runtime applies from the next change to the
  /// messages (a send, an update, a reaction), not to the list already shown.
  final MessageSorter? messageSorter;

  /// Shown while the first messages load. Defaults to an adaptive
  /// `CircularProgressIndicator`.
  final Widget? loadingWidget;

  /// Builds a custom date separator from the date of the group.
  final StringWithReturnWidget? groupSeparatorBuilder;

  /// Style of the built-in date separator, used when [groupSeparatorBuilder]
  /// is null.
  final GroupSeparatorConfig? groupSeparatorConfig;

  /// The time shown while the user swipes to see message times.
  final MessageTimeConfig? messageTimeConfig;
}
