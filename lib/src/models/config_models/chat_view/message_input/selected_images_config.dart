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

/// The images the user picked, shown above the text field before sending.
class SelectedImagesConfig {
  const SelectedImagesConfig({
    this.height,
    this.margin,
    this.borderRadius,
    this.removeIcon,
    this.removeIconColor,
    this.removeIconSize,
    this.builder,
  });

  /// Height of the row.
  final double? height;

  /// Margin around each image.
  final EdgeInsets? margin;

  /// Corner radius of each image.
  final double? borderRadius;

  /// Replaces the default remove icon.
  final Widget? removeIcon;

  /// Color of the default remove icon.
  final Color? removeIconColor;

  /// Size of the remove icon.
  final double? removeIconSize;

  /// Builds a custom view of the selected images in place of the default
  /// row.
  final SelectedImageViewBuilder? builder;
}
