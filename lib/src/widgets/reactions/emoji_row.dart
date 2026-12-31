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
import 'package:material_ui/material_ui.dart';

import '../../extensions/extensions.dart';
import '../../utils/constants/constants.dart';
import '../../utils/package_strings.dart';
import '../message_input/emoji_picker_widget.dart';

class EmojiRow extends StatelessWidget {
  const EmojiRow({required this.onEmojiTap, super.key});

  /// Provides callback when user taps on emoji in reaction pop-up.
  final ValueSetter<String> onEmojiTap;

  /// These are default emojis.
  static const List<String> _emojiUnicodes = [
    heart,
    faceWithTears,
    astonishedFace,
    disappointedFace,
    angryFace,
    thumbsUp,
  ];

  @override
  Widget build(BuildContext context) {
    final emojiConfig = context.chatListConfig.reactionPopupConfig?.emojiConfig;
    final emojiList = emojiConfig?.emojiList ?? _emojiUnicodes;
    final emojiTextSize = emojiConfig?.size ?? 28;
    return Row(
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final emoji in emojiList)
                GestureDetector(
                  onTap: () => onEmojiTap(emoji),
                  child: Text(emoji, style: TextStyle(fontSize: emojiTextSize)),
                ),
            ],
          ),
        ),
        IconButton(
          constraints: const BoxConstraints(),
          icon: Icon(
            Icons.add,
            semanticLabel: PackageStrings.currentLocale.moreReactions,
            color: Colors.grey.shade600,
            size: emojiTextSize,
          ),
          onPressed: () => _showBottomSheet(context),
        ),
      ],
    );
  }

  void _showBottomSheet(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    // Lets the sheet move above the keyboard.
    isScrollControlled: true,
    useSafeArea: true,
    builder: (newContext) => EmojiPickerWidget(
      emojiPickerSheetConfig: context.chatListConfig.emojiPickerSheetConfig,
      onSelected: (emoji) {
        Navigator.pop(newContext);
        onEmojiTap(emoji);
      },
    ),
  );
}
