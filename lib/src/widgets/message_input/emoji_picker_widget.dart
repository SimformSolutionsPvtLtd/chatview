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
import 'dart:math' as math;

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../../extensions/extensions.dart';

class EmojiPickerWidget extends StatefulWidget {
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
  State<EmojiPickerWidget> createState() => _EmojiPickerWidgetState();
}

class _EmojiPickerWidgetState extends State<EmojiPickerWidget> {
  /// Whether the search view is shown. The sheet then shrinks to fit it.
  final _isSearching = ValueNotifier(false);

  /// Height of the picker's search view: a row of results above the search
  /// field. With less room, as in landscape above the keyboard, it scrolls.
  static double _searchViewHeight(
    Config config,
    double width,
    TextScaler textScaler,
  ) {
    final fontSize = config.searchViewConfig.inputTextStyle?.fontSize ?? 16;
    // The field grows with the text once a line (1.5 × the font size) is
    // taller than its back button.
    final fieldHeight = math.max(
      kMinInteractiveDimension,
      textScaler.scale(fontSize) * 1.5,
    );
    return config.emojiViewConfig.getEmojiBoxSize(width) + 8 + fieldHeight;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final config =
        widget.emojiPickerSheetConfig ??
        Config(
          emojiViewConfig: EmojiViewConfig(
            columns: 7,
            // iOS emojis look smaller at the same font size, so scale them up.
            emojiSizeMax: 32 * (defaultTargetPlatform.isNativeIOS ? 1.30 : 1.0),
            backgroundColor: Colors.white,
          ),
          searchViewConfig: const SearchViewConfig(
            backgroundColor: Colors.white,
            buttonIconColor: Colors.black,
            // The search bar is light in every theme, so its text can't take the
            // app theme's colors.
            inputTextStyle: TextStyle(color: Colors.black),
            hintTextStyle: TextStyle(color: Color(0xFF616161)),
          ),
          categoryViewConfig: const CategoryViewConfig(
            recentTabBehavior: RecentTabBehavior.NONE,
          ),
          bottomActionBarConfig: const BottomActionBarConfig(
            backgroundColor: Colors.white,
            buttonIconColor: Colors.black,
            buttonColor: Colors.white,
          ),
        );
    return Padding(
      // Keeps the emoji search above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        padding: EdgeInsets.only(
          top: 10,
          left: 15,
          right: 15,
          // The navigation bar or home indicator. 0 while the keyboard is open.
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          color: config.emojiViewConfig.backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        constraints: BoxConstraints(
          maxHeight: widget.height ?? size.height * 0.6,
        ),
        width: size.width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxHeight = math.max(
                    constraints.maxHeight,
                    _searchViewHeight(
                      config,
                      constraints.maxWidth,
                      MediaQuery.textScalerOf(context),
                    ),
                  );
                  return SingleChildScrollView(
                    // Starts at the search field, which is below the results.
                    reverse: true,
                    child: ValueListenableBuilder(
                      valueListenable: _isSearching,
                      builder: (_, isSearching, child) => ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: isSearching ? 0 : maxHeight,
                          maxHeight: maxHeight,
                        ),
                        child: child,
                      ),
                      child: EmojiPicker(
                        onEmojiSelected: (category, emoji) =>
                            widget.onSelected(emoji.emoji),
                        config: config,
                        // Called only while the emojis are shown, so a call
                        // during a search means the user went back from it.
                        customWidget: (config, state, showSearchView) {
                          if (_isSearching.value) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) _isSearching.value = false;
                            });
                          }
                          void showSearch() {
                            _isSearching.value = true;
                            showSearchView();
                          }

                          return DefaultEmojiPickerView(
                            config,
                            // The category bar opens the search through the
                            // state, not through the callback below.
                            EmojiViewState(
                              state.categoryEmoji,
                              state.onEmojiSelected,
                              state.onBackspacePressed,
                              state.onBackspaceLongPressed,
                              showSearch,
                              state.onCategoryChanged,
                              currentCategory: state.currentCategory,
                            ),
                            showSearch,
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _isSearching.dispose();
    super.dispose();
  }
}
