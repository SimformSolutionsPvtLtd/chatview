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
import 'package:flutter/material.dart';

import '../../../models/config_models/chat_view/reactions/message_reaction_configuration.dart';
import '../../reactions/reaction_widget.dart';

class CustomMessageView extends StatelessWidget {
  const CustomMessageView({
    required this.customChild,
    required this.reaction,
    required this.showReactions,
    required this.isMessageBySender,
    this.messageReactionConfig,
    super.key,
  });

  final Reaction reaction;

  /// Provides configuration of reaction appearance in chat bubble.
  final MessageReactionConfiguration? messageReactionConfig;

  /// Represents current message is sent by current user.
  final bool isMessageBySender;

  final Widget customChild;

  final bool showReactions;

  @override
  Widget build(BuildContext context) {
    final reactionsNotEmpty = reaction.reactions.isNotEmpty;
    return showReactions
        ? Stack(
            // A chip wider than a narrow child must not be cut off.
            clipBehavior: Clip.none,
            children: [
              // Room for the chip to hang below the child, like the other
              // message types.
              Padding(
                padding: EdgeInsets.only(
                  bottom: reactionsNotEmpty ? 15 : 0,
                ),
                child: customChild,
              ),
              if (reactionsNotEmpty)
                ReactionWidget(
                  reaction: reaction,
                  isMessageBySender: isMessageBySender,
                  config: messageReactionConfig,
                ),
            ],
          )
        : customChild;
  }
}
