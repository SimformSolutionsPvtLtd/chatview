import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/config_models/chat_view/type_indicator/type_indicator_configuration.dart';

class AnimatedDotBuilder extends StatelessWidget {
  const AnimatedDotBuilder({
    required this.jumpAnimation,
    required this.dotInterval,
    required this.repeatAnimationController,
    required this.typeIndicatorConfig,
    required this.listenable,
    super.key,
  });

  final Animation<double> jumpAnimation;
  final Interval dotInterval;
  final AnimationController repeatAnimationController;
  final TypeIndicatorConfiguration typeIndicatorConfig;

  /// Ticks when either the jump or the color changes.
  final Listenable listenable;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: listenable,
      child: SizedBox.square(dimension: typeIndicatorConfig.indicatorSize),
      builder: (context, child) {
        final circleFlashPercent = dotInterval.transform(
          repeatAnimationController.value,
        );
        final circleColorPercent = sin(pi * circleFlashPercent);
        return Transform.translate(
          offset: Offset(0, jumpAnimation.value),
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: typeIndicatorConfig.indicatorSpacing,
            ),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(
                typeIndicatorConfig.flashingCircleDarkColor,
                typeIndicatorConfig.flashingCircleBrightColor,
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
