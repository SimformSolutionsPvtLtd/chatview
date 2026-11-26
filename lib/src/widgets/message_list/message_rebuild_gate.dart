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
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Builds [builder] once and hands the same widget instance back on later
/// rebuilds, until the [MessageSignature] changes.
///
/// The message list gets a new delegate on every stream event (a send, a
/// reaction), and Flutter rebuilds every mounted item for a new delegate. An
/// item that returns the identical widget instance is skipped by the framework,
/// so unchanged bubbles do no work. Anything the bubble depends on through an
/// `InheritedWidget` still rebuilds it on its own.
class MessageRebuildGate extends StatefulWidget {
  const MessageRebuildGate({
    required this.signature,
    required this.builder,
    super.key,
  });

  /// What the built bubble shows. A different value rebuilds it.
  final MessageSignature signature;

  /// Called only when [signature] changed. It must not read anything that
  /// changes without changing [signature].
  final Widget Function() builder;

  @override
  State<MessageRebuildGate> createState() => _MessageRebuildGateState();
}

class _MessageRebuildGateState extends State<MessageRebuildGate> {
  MessageSignature? _signature;
  Widget? _child;

  @override
  Widget build(BuildContext context) {
    if (_child == null || _signature != widget.signature) {
      _signature = widget.signature;
      _child = widget.builder();
    }
    return _child!;
  }
}

/// The parts of a bubble's inputs that can change.
///
/// [Message] is compared by identity, not by value: the controller replaces a
/// message with a new instance (with its own status notifier) when it changes,
/// and the old bubble must not keep listening to the old one. Reactions and
/// the voice duration are changed in place on the same instance, so their
/// current values are copied here.
///
/// The [sender] is compared by identity too: `ChatController.updateOtherUser`
/// replaces a user with a new instance, and the bubble shows the user's name
/// and photo.
@immutable
class MessageSignature {
  MessageSignature({
    required this.message,
    required this.slideAnimation,
    required this.isFirstInGroup,
    required this.isLastInGroup,
    required this.enableScrollToRepliedMsg,
    required this.isLastMessage,
    this.sender,
  })  : reactions = List.of(message.reaction.reactions),
        reactedUserIds = List.of(message.reaction.reactedUserIds),
        voiceMessageDuration = message.voiceMessageDuration,
        status = message.status;

  final Message message;
  final Object? slideAnimation;
  final bool isFirstInGroup;
  final bool isLastInGroup;
  final bool enableScrollToRepliedMsg;

  /// Whether this is the controller's last message. The receipt tick and the
  /// "Seen" label show only on it, so a bubble that stops being last must
  /// rebuild, even when it keeps its place in the list.
  final bool isLastMessage;
  final ChatUser? sender;
  final List<String> reactions;
  final List<String> reactedUserIds;
  final Duration? voiceMessageDuration;
  final MessageStatus status;

  @override
  bool operator ==(Object other) =>
      other is MessageSignature &&
      identical(other.message, message) &&
      identical(other.slideAnimation, slideAnimation) &&
      identical(other.sender, sender) &&
      other.isFirstInGroup == isFirstInGroup &&
      other.isLastInGroup == isLastInGroup &&
      other.enableScrollToRepliedMsg == enableScrollToRepliedMsg &&
      other.isLastMessage == isLastMessage &&
      other.voiceMessageDuration == voiceMessageDuration &&
      other.status == status &&
      listEquals(other.reactions, reactions) &&
      listEquals(other.reactedUserIds, reactedUserIds);

  // Hashes a subset of the fields compared in `==`. Equal signatures still
  // hash the same, which is all a hash needs; the rest only cost time.
  @override
  int get hashCode => Object.hash(
        identityHashCode(message),
        isFirstInGroup,
        isLastInGroup,
        isLastMessage,
        status,
        reactions.length,
      );
}
