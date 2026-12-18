import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../models/config_models/chat_view/typing_indicator/typing_indicator_config.dart';

class AnimatedDotBuilder extends StatelessWidget {
  const AnimatedDotBuilder({
    required this.jumpAnimation,
    required this.dotInterval,
    required this.repeatAnimationController,
    required this.typingIndicatorConfig,
    required this.listenable,
    super.key,
  });

  final Animation<double> jumpAnimation;
  final Interval dotInterval;
  final AnimationController repeatAnimationController;
  final TypingIndicatorConfig typingIndicatorConfig;

  /// Ticks when either the jump or the color changes.
  final Listenable listenable;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: listenable,
      child: SizedBox.square(dimension: typingIndicatorConfig.indicatorSize),
      builder: (context, child) {
        final circleFlashPercent = dotInterval.transform(
          repeatAnimationController.value,
        );
        final circleColorPercent = sin(pi * circleFlashPercent);
        return Transform.translate(
          offset: Offset(0, jumpAnimation.value),
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: typingIndicatorConfig.indicatorSpacing,
            ),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(
                typingIndicatorConfig.flashingCircleDarkColor,
                typingIndicatorConfig.flashingCircleBrightColor,
                circleColorPercent,
              ),
            ),
            child: child,
          ),
        );
      },
    );
  }
}
