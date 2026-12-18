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

import '../../../extensions/extensions.dart';
import '../../../models/config_models/chat_view/bubble/chat_bubble_style.dart';
import '../../../models/config_models/chat_view/chat_view_features.dart';
import '../../../models/config_models/chat_view/message/image_message_config.dart';
import '../../../models/config_models/chat_view/reactions/message_reaction_config.dart';
import '../../../utils/constants/constants.dart';
import '../../chat_bubble/share_icon.dart';
import '../../message_status/in_bubble_time_and_receipt.dart';
import '../../reactions/reaction_widget.dart';
import 'adaptive_image.dart';

class ImageMessageView extends StatelessWidget {
  const ImageMessageView({
    required this.message,
    required this.isMessageBySender,
    super.key,
    this.imageMessageConfig,
    this.messageReactionConfig,
    this.incomingBubbleStyle,
    this.outgoingBubbleStyle,
    this.highlightImage = false,
    this.highlightScale = 1.2,
    this.features,
    this.isFirstInGroup = true,
    this.isLastInGroup = true,
  });

  /// Provides configuration of chat bubble appearance from other user of chat.
  final ChatBubbleStyle? incomingBubbleStyle;

  /// Provides configuration of chat bubble appearance from current user of chat.
  final ChatBubbleStyle? outgoingBubbleStyle;

  /// Provides message instance of chat.
  final Message message;

  /// Represents current message is sent by current user.
  final bool isMessageBySender;

  /// Provides configuration for image message appearance.
  final ImageMessageConfig? imageMessageConfig;

  /// Provides configuration of reaction appearance in chat bubble.
  final MessageReactionConfig? messageReactionConfig;

  /// Represents flag of highlighting image when user taps on replied image.
  final bool highlightImage;

  /// Provides scale of highlighted image when user taps on replied image.
  final double highlightScale;

  /// Provides configuration of active features in chat.
  final ChatViewFeatures? features;

  /// True when this is the oldest message in a consecutive same-sender group.
  final bool isFirstInGroup;

  /// True when this is the newest message in a consecutive same-sender group.
  final bool isLastInGroup;

  String get imageUrl => message.message;

  Widget get iconButton => ShareIcon(
    shareIconConfig: imageMessageConfig?.shareIconConfig,
    imageUrl: imageUrl,
  );

  BorderRadius _groupAwareBorderRadius(double? chainedCornerRadius) {
    if (imageMessageConfig?.borderRadius != null) {
      return imageMessageConfig!.borderRadius!;
    }
    const r = imageBubbleBorderRadius;
    final groupingEnabled = features?.enableMessageGrouping ?? true;
    final standalone = isFirstInGroup && isLastInGroup;
    if (!groupingEnabled || standalone) {
      return const BorderRadius.all(Radius.circular(r));
    }
    final small = (chainedCornerRadius ?? (r * messageGroupCornerRadiusFactor))
        .clamp(0.0, r);

    // Sender → reduce only right-side corners.
    // Receiver → reduce only left-side corners.
    // First (top): bottom corner = small (connects down to next msg).
    // Last (bottom): top corner = small (connects up to prev msg).
    if (isMessageBySender) {
      return BorderRadius.only(
        topLeft: const Radius.circular(r),
        topRight: Radius.circular(isFirstInGroup ? r : small),
        bottomLeft: const Radius.circular(r),
        bottomRight: Radius.circular(isLastInGroup ? r : small),
      );
    } else {
      return BorderRadius.only(
        topLeft: Radius.circular(isFirstInGroup ? r : small),
        topRight: const Radius.circular(r),
        bottomLeft: Radius.circular(isLastInGroup ? r : small),
        bottomRight: const Radius.circular(r),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = _groupAwareBorderRadius(
      context.chatBubbleConfig?.messageGroupingConfig?.chainedCornerRadius,
    );
    final showTime = features?.showTimeInChatBubble ?? false;
    final showReceipt = InBubbleTimeAndReceipt.shouldShowReceipt(
      isMessageBySender: isMessageBySender,
      outgoingBubbleStyle: outgoingBubbleStyle,
      features: features,
    );
    final backgroundColor = isMessageBySender
        ? outgoingBubbleStyle?.color ?? Colors.purple
        : incomingBubbleStyle?.color ?? Colors.grey.shade500;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: isMessageBySender
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (isMessageBySender && !(imageMessageConfig?.hideShareIcon ?? false))
          iconButton,
        Stack(
          children: [
            GestureDetector(
              // Null when unset, so the tap falls through to the bubble.
              onTap: imageMessageConfig?.onTap == null
                  ? null
                  : () => imageMessageConfig!.onTap!(message),
              child: Transform.scale(
                scale: highlightImage ? highlightScale : 1.0,
                alignment: isMessageBySender
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: borderRadius,
                    border: imageMessageConfig?.border,
                  ),
                  padding: imageMessageConfig?.padding ?? EdgeInsets.zero,
                  margin:
                      imageMessageConfig?.margin ??
                      EdgeInsets.only(
                        top: 6,
                        right: isMessageBySender ? 6 : 0,
                        left: isMessageBySender ? 0 : 6,
                        bottom: message.reaction.reactions.isNotEmpty ? 15 : 0,
                      ),
                  height: imageMessageConfig?.height ?? 200,
                  width: imageMessageConfig?.width ?? 150,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: borderRadius,
                        child: SizedBox.expand(
                          child: AdaptiveImage(
                            imageUrl: imageUrl,
                            fit: imageMessageConfig?.fit ?? BoxFit.cover,
                            errorBuilder: imageMessageConfig?.errorBuilder,
                          ),
                        ),
                      ),
                      if (showTime || showReceipt)
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            child: InBubbleTimeAndReceipt(
                              message: message,
                              showTime: showTime,
                              showReceipt: showReceipt,
                              outgoingBubbleStyle: outgoingBubbleStyle,
                              timeStyle:
                                  const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ).merge(
                                    isMessageBySender
                                        ? outgoingBubbleStyle
                                              ?.messageTimeTextStyle
                                        : incomingBubbleStyle
                                              ?.messageTimeTextStyle,
                                  ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (message.reaction.reactions.isNotEmpty)
              ReactionWidget(
                isMessageBySender: isMessageBySender,
                reaction: message.reaction,
                config: messageReactionConfig,
              ),
          ],
        ),
        if (!isMessageBySender && !(imageMessageConfig?.hideShareIcon ?? false))
          iconButton,
      ],
    );
  }
}
