import 'package:material_ui/material_ui.dart';

import '../../models/config_models/chat_view/bubble/chat_bubble_style.dart';
import '../../models/config_models/chat_view/typing_indicator/typing_indicator_config.dart';
import '../../utils/constants/constants.dart';
import 'animated_dot_builder.dart';

class TypingDotsBubble extends StatelessWidget {
  const TypingDotsBubble({
    required this.typingIndicatorConfig,
    required this.jumpAnimations,
    required this.dotIntervals,
    required this.repeatAnimationController,
    required this.dotsListenable,
    this.chatBubbleConfig,
    super.key,
  });

  final ChatBubbleStyle? chatBubbleConfig;
  final List<Interval> dotIntervals;
  final List<Animation<double>> jumpAnimations;
  final AnimationController repeatAnimationController;
  final Listenable dotsListenable;
  final TypingIndicatorConfig typingIndicatorConfig;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          chatBubbleConfig?.padding ??
          const EdgeInsets.fromLTRB(
            leftPadding3,
            0,
            leftPadding3,
            leftPadding3,
          ),
      margin: chatBubbleConfig?.margin ?? const EdgeInsets.fromLTRB(5, 0, 6, 2),
      decoration: BoxDecoration(
        borderRadius:
            chatBubbleConfig?.borderRadius ??
            BorderRadius.circular(replyBorderRadius2),
        color: chatBubbleConfig?.color ?? Colors.grey.shade500,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            AnimatedDotBuilder(
              dotInterval: dotIntervals[0],
              jumpAnimation: jumpAnimations[2],
              typingIndicatorConfig: typingIndicatorConfig,
              repeatAnimationController: repeatAnimationController,
              listenable: dotsListenable,
            ),
            AnimatedDotBuilder(
              dotInterval: dotIntervals[1],
              jumpAnimation: jumpAnimations[1],
              typingIndicatorConfig: typingIndicatorConfig,
              repeatAnimationController: repeatAnimationController,
              listenable: dotsListenable,
            ),
            AnimatedDotBuilder(
              dotInterval: dotIntervals[2],
              jumpAnimation: jumpAnimations[0],
              typingIndicatorConfig: typingIndicatorConfig,
              repeatAnimationController: repeatAnimationController,
              listenable: dotsListenable,
            ),
          ],
        ),
      ),
    );
  }
}
