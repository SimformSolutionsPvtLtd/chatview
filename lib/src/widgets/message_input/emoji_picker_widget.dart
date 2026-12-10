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
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
// TODO: Remove once emoji_picker_flutter releases its material_ui migration
// (https://github.com/Fintasys/emoji_picker_flutter/pull/278, unreleased).
// ignore: deprecated_member_use
import 'package:flutter/material.dart'
    as framework
    show DefaultMaterialLocalizations, MaterialLocalizations;
import 'package:material_ui/material_ui.dart';

import '../../extensions/extensions.dart';

class EmojiPickerWidget extends StatelessWidget {
  const EmojiPickerWidget({
    required this.onSelected,
    this.emojiPickerSheetConfig,
    this.height,
    super.key,
  });

  /// Provides callback when user selects emoji.
  final ValueSetter<String> onSelected;

  /// Configuration for emoji picker sheet
  final Config? emojiPickerSheetConfig;

  /// Height of the emoji picker sheet.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Container(
      padding: const EdgeInsets.only(top: 10, left: 15, right: 15),
      decoration: BoxDecoration(
        color:
            emojiPickerSheetConfig?.emojiViewConfig.backgroundColor ??
            Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      height: height ?? size.height * 0.6,
      width: size.width,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 15),
            width: 35,
            height: 4,
            decoration: const BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.all(Radius.circular(30)),
            ),
          ),
          Expanded(
            // emoji_picker_flutter 4.5.4 builds framework Material widgets,
            // which need the framework's MaterialLocalizations. A material_ui
            // MaterialApp only provides its own, so add the framework default
            // when it is missing, without shadowing an app's own translations.
            child: Localizations.override(
              context: context,
              delegates:
                  Localizations.of<framework.MaterialLocalizations>(
                        context,
                        framework.MaterialLocalizations,
                      ) ==
                      null
                  ? const [framework.DefaultMaterialLocalizations.delegate]
                  : null,
              child: EmojiPicker(
                onEmojiSelected: (category, emoji) => onSelected(emoji.emoji),
                config:
                    emojiPickerSheetConfig ??
                    Config(
                      emojiViewConfig: EmojiViewConfig(
                        columns: 7,
                        emojiSizeMax:
                            32 *
                            (defaultTargetPlatform.isNativeIOS ? 1.30 : 1.0),
                        backgroundColor: Colors.white,
                      ),
                      searchViewConfig: const SearchViewConfig(
                        buttonIconColor: Colors.black,
                      ),
                      categoryViewConfig: const CategoryViewConfig(
                        recentTabBehavior: RecentTabBehavior.NONE,
                      ),
                      bottomActionBarConfig: const BottomActionBarConfig(
                        backgroundColor: Colors.white,
                        buttonIconColor: Colors.black,
                        buttonColor: Colors.white,
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
