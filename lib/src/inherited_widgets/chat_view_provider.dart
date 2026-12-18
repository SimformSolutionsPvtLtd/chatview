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
import 'package:flutter/widgets.dart';

import '../models/config_models/chat_view/feature_active_config.dart';
import '../models/config_models/chat_view/profile_circle_configuration.dart';
import '../utils/chat_view_locale.dart';
import '../widgets/message_input/message_editor_controller.dart';
import '../widgets/reactions/reaction_popup.dart';

/// Shares what `ChatView` owns with the widgets below it: the controller, the
/// feature switches, the message editor, the text field height and the
/// reaction pop-up state.
///
/// The notifiers and keys are created once by `ChatView`'s state, so they
/// outlive host rebuilds of `ChatView`.
class ChatViewProvider extends InheritedWidget {
  const ChatViewProvider({
    required super.child,
    required this.featureActiveConfig,
    required this.chatController,
    required this.chatTextFieldViewKey,
    required this.editor,
    required this.locale,
    required this.showPopUp,
    required this.chatTextFieldHeight,
    required this.reactionPopupKey,
    super.key,
    this.profileCircleConfiguration,
  });

  final FeatureActiveConfig featureActiveConfig;
  final ProfileCircleConfiguration? profileCircleConfiguration;
  final ChatController chatController;
  final GlobalKey chatTextFieldViewKey;

  /// The reply, edit, selected images, text and focus of the message input.
  final MessageEditorController editor;

  /// The strings in use. A new locale wakes the dependents, also the message
  /// bubbles that otherwise skip rebuilds.
  final ChatViewLocale locale;

  final ValueNotifier<bool> showPopUp;
  final ValueNotifier<double> chatTextFieldHeight;
  final GlobalKey<ReactionPopupState> reactionPopupKey;

  /// The closest [ChatViewProvider]. The widgets that use it are only built
  /// inside a `ChatView`.
  static ChatViewProvider of(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<ChatViewProvider>();
    assert(
      provider != null,
      'No ChatViewProvider found: use this inside a ChatView',
    );
    return provider!;
  }

  @override
  bool updateShouldNotify(covariant ChatViewProvider oldWidget) =>
      oldWidget.featureActiveConfig != featureActiveConfig ||
      // Widgets cache the controller in `didChangeDependencies`, so a
      // controller swapped in place must wake them.
      !identical(oldWidget.chatController, chatController) ||
      oldWidget.profileCircleConfiguration != profileCircleConfiguration ||
      !identical(oldWidget.locale, locale);
}
