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

import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/widgets.dart'
    show BorderRadius, EdgeInsetsGeometry, TextStyle, ValueSetter;
import 'package:flutter/services.dart';

import '../../../../values/enumeration.dart';
import '../../../../values/typedefs.dart';

class TextFieldConfig {
  const TextFieldConfig({
    this.enabled = true,
    this.hideLeadingActionsOnType = true,
    this.compositionThresholdTime = const Duration(seconds: 1),
    this.contentPadding,
    this.maxLines,
    this.borderRadius,
    this.hintText,
    this.hintStyle,
    this.textStyle,
    this.padding,
    this.margin,
    this.minLines,
    this.textInputType,
    this.onMessageTyping,
    this.inputFormatters,
    this.textCapitalization,
    this.height,
    this.hintMaxLines,
    this.trailingActions,
    this.leadingActions,
    this.leadingActionsAlignment = TextFieldActionsAlignment.center,
    this.trailingActionsAlignment = TextFieldActionsAlignment.center,
  });

  /// Used to give max lines in text field.
  ///
  /// **NOTE:** On web, Enter sends the message and Shift+Enter inserts a new
  /// line through the text field itself. With `maxLines: 1` the field cannot
  /// hold a new line, so Shift+Enter does nothing.
  final int? maxLines;

  /// Used to give min lines in text field.
  final int? minLines;

  /// Used to give padding in text field.
  final EdgeInsetsGeometry? padding;

  /// Used to give margin in text field.
  final EdgeInsetsGeometry? margin;

  /// Used to give hint text in text field.
  final String? hintText;

  /// Used to give text style of hint text in text field.
  final TextStyle? hintStyle;

  /// Used to give text style of actual text in text field.
  ///
  /// Default text colour is white on a dark
  /// `MessageInputConfig.backgroundColor` and black on a light one (the
  /// default fill is white).
  final TextStyle? textStyle;

  /// Used to give border radius in text field.
  ///
  /// While a reply, editing or image preview sits right above the text field,
  /// the top corners are square. A top [margin] keeps them rounded.
  final BorderRadius? borderRadius;

  /// Used to give content padding in text field.
  final EdgeInsetsGeometry? contentPadding;

  /// Used to give text input type of text field.
  final TextInputType? textInputType;

  /// Used to give list of input formatters for text field.
  final List<TextInputFormatter>? inputFormatters;

  /// Used to give textCapitalization enums to text field.
  final TextCapitalization? textCapitalization;

  /// Callback when a user starts/stops typing a message by [TypeWriterStatus]
  final ValueSetter<TypeWriterStatus>? onMessageTyping;

  /// After typing stopped, the threshold time after which the composing
  /// status to be changed to `TypeWriterStatus.composed`.
  /// Default is 1 second.
  final Duration compositionThresholdTime;

  /// Used for enable or disable the chat text field.
  /// `false` also will disable the buttons for send images, record audio or take picture.
  /// Default is `true`.
  final bool enabled;

  /// Used to give height of text field.
  final double? height;

  /// List of widgets to be shown as trailing action widget in text field.
  final TextFieldActionWidgetBuilder? trailingActions;

  /// List of widgets to be shown as leading action widget in text field.
  final TextFieldActionWidgetBuilder? leadingActions;

  /// The maximum number of lines the [hintText] can occupy.
  ///
  /// Default is `1`.
  final int? hintMaxLines;

  /// Whether to hide leading action buttons when user starts typing.
  /// - `true` to hide leading action buttons when user starts typing.
  /// - `false` to always show leading action buttons.
  ///
  /// Default is `true`.
  final bool hideLeadingActionsOnType;

  /// Where [leadingActions] sit when the text field grows to several lines.
  ///
  /// Example: [TextFieldActionsAlignment.bottom] keeps them beside the last
  /// line of text.
  ///
  /// Applies only to the built-in text field, not to a custom
  /// `sendMessageBuilder`.
  ///
  /// Default is [TextFieldActionsAlignment.center].
  final TextFieldActionsAlignment leadingActionsAlignment;

  /// Where the trailing actions (and the send button) sit when the text field
  /// grows to several lines.
  ///
  /// Example: [TextFieldActionsAlignment.bottom] keeps the send button beside
  /// the last line of text.
  ///
  /// Also aligns the voice recording row while a voice note is recorded, and
  /// the leading actions with the text field as one group when the trailing
  /// actions are taller than them, e.g. a 48px send button beside a one-line
  /// field.
  ///
  /// Applies only to the built-in text field, not to a custom
  /// `sendMessageBuilder`.
  ///
  /// Default is [TextFieldActionsAlignment.center].
  final TextFieldActionsAlignment trailingActionsAlignment;
}
