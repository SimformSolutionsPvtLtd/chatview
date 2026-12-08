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

import '../../../../utils/constants/constants.dart';
import '../../../../values/enumeration.dart';
import '../../../../values/typedefs.dart';

class ChatBackgroundConfiguration {
  const ChatBackgroundConfiguration({
    this.defaultGroupSeparatorConfig,
    this.backgroundColor,
    this.backgroundImage,
    this.backgroundImageFit,
    this.backgroundImageRepeat,
    this.height,
    this.width,
    this.groupSeparatorBuilder,
    this.groupedListOrder = GroupedListOrder.asc,
    this.sortEnable = false,
    this.padding,
    this.margin,
    this.messageTimeTextStyle,
    this.messageTimeIconColor,
    this.loadingWidget,
    this.messageTimeAnimationCurve = Curves.decelerate,
    this.messageSorter,
  });

  /// Provides background color of chat view.
  final Color? backgroundColor;

  /// Provides background image of chat view.
  final String? backgroundImage;

  /// Provides how the background image should be inscribed into the container.
  /// Defaults to [BoxFit.fill].
  final BoxFit? backgroundImageFit;

  /// Provides how the background image should be repeated in the container.
  /// Defaults to [ImageRepeat.noRepeat].
  final ImageRepeat? backgroundImageRepeat;

  /// Provides padding of chat view.
  final EdgeInsetsGeometry? padding;

  /// Provides margin of chat view.
  final EdgeInsetsGeometry? margin;

  /// Provides height of chat view.
  final double? height;

  /// Provides width of chat view.
  final double? width;

  /// Provides configurations of chat separator widget.
  final StringWithReturnWidget? groupSeparatorBuilder;

  /// Used to define the order of a `GroupedListView` or `SliverGroupedListView`.
  final GroupedListOrder groupedListOrder;

  /// Used to enable sort in list view.
  final bool sortEnable;

  /// Used to give text style of message's time while user swipe to see time of
  /// message.
  ///
  /// Acts as a global fallback for the swipe-to-reveal timestamp.
  /// If `ChatBubble.messageTimeTextStyle` is set on the outgoing or incoming
  /// bubble config, it takes priority over this value for that specific bubble.
  final TextStyle? messageTimeTextStyle;

  /// Used to give colour of message's time while user swipe to see time of
  /// message.
  final Color? messageTimeIconColor;

  /// Used to give configuration of default chat separator widget.
  final DefaultGroupSeparatorConfiguration? defaultGroupSeparatorConfig;

  /// Used for giving widget while data is loading.
  final Widget? loadingWidget;

  /// Used to give curve of the animation which slides the message time back
  /// after the user lifts the finger from swiping to see the time of message.
  final Curve messageTimeAnimationCurve;

  /// Compares two messages to sort the list. Used only when [sortEnable] is
  /// true. Newest first when null.
  ///
  /// A new sorter passed at runtime applies from the next change to the
  /// messages (a send, an update, a reaction), not to the list already shown.
  final MessageSorter? messageSorter;
}

class DefaultGroupSeparatorConfiguration {
  const DefaultGroupSeparatorConfiguration({
    this.padding,
    this.textStyle,
    this.chatSeparatorDatePattern = defaultChatSeparatorDatePattern,
  });

  /// Used for giving padding of chat separator widget.
  final EdgeInsetsGeometry? padding;

  /// Used for giving text style of chat separator widget.
  final TextStyle? textStyle;

  /// Provides pattern to separate chat
  /// Defaults to `'MMM dd, yyyy'`.
  /// e.g. May 21, 2024
  final String chatSeparatorDatePattern;
}
