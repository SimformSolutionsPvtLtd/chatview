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
import 'package:material_ui/material_ui.dart';

import '../../extensions/extensions.dart';
import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/config_models/chat_view/message_list/scroll_to_bottom_button_config.dart';

class ScrollToBottomButton extends StatefulWidget {
  const ScrollToBottomButton({super.key});

  @override
  ScrollToBottomButtonState createState() => ScrollToBottomButtonState();
}

class ScrollToBottomButtonState extends State<ScrollToBottomButton> {
  bool isButtonVisible = false;

  /// The controller our scroll listener is on. Kept because the provider
  /// cannot be read in [dispose], and the controller can change (a chat
  /// switch).
  ScrollController? _scrollController;

  late ChatController _chatController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chatController = ChatViewProvider.of(context).chatController;
    final scrollController = _chatController.scrollController;
    // Same controller: the listener is already added.
    if (scrollController == _scrollController) return;
    // The ChatView got another controller (a chat switch): leave the old one,
    // then listen to the new one.
    _scrollController?.removeListener(_updateScrollButtonVisibility);
    _scrollController = scrollController
      ..addListener(_updateScrollButtonVisibility);
  }

  @override
  Widget build(BuildContext context) {
    final scrollToBottomButtonConfig =
        chatListConfig.scrollToBottomButtonConfig;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: isButtonVisible ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      builder: (context, scale, child) {
        // Scaled to 0 is invisible and untappable, but it would still be in
        // the semantics tree and a screen reader could focus it.
        return ExcludeSemantics(
          excluding: !isButtonVisible,
          child: Transform.scale(
            scale: scale,
            child: InkWell(
              onTap: () => _onScrollTap(
                config: scrollToBottomButtonConfig,
                chatController: _chatController,
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius:
                      scrollToBottomButtonConfig?.borderRadius ??
                      const BorderRadius.all(Radius.circular(50)),
                  border:
                      scrollToBottomButtonConfig?.border ??
                      const Border.fromBorderSide(
                        BorderSide(color: Colors.grey),
                      ),
                  color:
                      scrollToBottomButtonConfig?.backgroundColor ??
                      Colors.white,
                  boxShadow: scrollToBottomButtonConfig?.boxShadow,
                ),
                padding:
                    scrollToBottomButtonConfig?.iconPadding ??
                    const EdgeInsets.all(4),
                child:
                    scrollToBottomButtonConfig?.icon ??
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.grey,
                      weight: 10,
                      size: 30,
                    ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController?.removeListener(_updateScrollButtonVisibility);
    super.dispose();
  }

  void _updateScrollButtonVisibility() {
    if (!mounted) return;

    final currentOffset = _scrollController?.offset ?? 0;
    final buttonDisplayOffset =
        chatListConfig.scrollToBottomButtonConfig?.buttonDisplayOffset ?? 300;

    if (currentOffset > buttonDisplayOffset) {
      if (!isButtonVisible) setState(() => isButtonVisible = true);
    } else if (isButtonVisible) {
      setState(() => isButtonVisible = false);
    }
  }

  void _onScrollTap({
    required ChatController? chatController,
    required ScrollToBottomButtonConfig? config,
  }) {
    config?.onClick?.call();
    final scrollDuration =
        config?.scrollAnimationDuration ?? Constants.scrollToAnimateDuration;
    chatController?.scrollToLastMessage(
      waitFor: Duration.zero,
      scrollFor: scrollDuration,
    );
    // Need to manually update for the cases when the list view's state is
    // reset which would not cause scroll listener to be triggered.
    Future.delayed(scrollDuration, () {
      if (!mounted || !isButtonVisible) return;
      setState(() => isButtonVisible = false);
    });
  }
}
