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

import '../../../../values/typedefs.dart';

class ReactionsBottomSheetConfig {
  const ReactionsBottomSheetConfig({
    this.bottomSheetPadding,
    this.backgroundColor,
    this.reactionWidgetDecoration,
    this.reactionWidgetPadding,
    this.reactionWidgetMargin,
    this.reactedUserTextStyle,
    this.profileCircleRadius,
    this.reactionSize,
    this.reactedUserCallback,
  });

  /// Used for giving padding of bottom sheet.
  final EdgeInsetsGeometry? bottomSheetPadding;

  /// Used for giving padding of reaction widget in bottom sheet.
  final EdgeInsetsGeometry? reactionWidgetPadding;

  /// Used for giving margin of bottom sheet.
  final EdgeInsetsGeometry? reactionWidgetMargin;

  /// Used for giving background color of bottom sheet.
  final Color? backgroundColor;

  /// Used for giving decoration reaction widget in bottom sheet.
  final BoxDecoration? reactionWidgetDecoration;

  /// Used for giving text style to reacted user name.
  final TextStyle? reactedUserTextStyle;

  /// Used for giving profile circle radius.
  final double? profileCircleRadius;

  /// Used for giving size of reaction in bottom sheet.
  final double? reactionSize;

  /// Called when user tap on reacted user from reaction list
  final ReactedUserCallback? reactedUserCallback;
}
