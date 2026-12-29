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

import 'dart:async';

import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/widgets.dart';

typedef StringMessageCallBack = void Function(
  String message,
  ReplyMessage replyMessage,
  MessageType messageType,
);
typedef ReplyMessageWithReturnWidget = Widget Function(
  ReplyMessage? replyMessage,
);
typedef DoubleCallBack = void Function(double yPosition, double xPosition);
typedef StringsCallBack = void Function(String emoji, String messageId);
typedef StringWithReturnWidget = Widget Function(String separator);
typedef DragUpdateDetailsCallback = void Function(DragUpdateDetails);
typedef MoreTapCallBack = void Function(
  Message message,
  bool sentByCurrentUser,
);
typedef ReactionCallback = void Function(Message message, String emoji);
typedef ReactedUserCallback = void Function(
  ChatUser reactedUser,
  String reaction,
);

/// customMessageType view for a reply of custom message type
typedef CustomMessageReplyViewBuilder = Widget Function(ReplyMessage state);
typedef MessageSorter = int Function(Message message1, Message message2);

/// customView for replying to any message
typedef CustomViewForReplyMessage = Widget Function(
  BuildContext context,
  ReplyMessage state,
);
@Deprecated(
  'No longer used: the message list works out its separators itself. '
  'It will be removed in a future release.',
)
typedef GetMessageSeparatorWithCounts = (
  Map<int, DateTime> separators,
  DateTime lastMatchedDate,
  Map<int, int> separatorCounts,
);

/// The sorted messages and their date separators, computed once per stream
/// event so that rebuilds only read it.
typedef MessageTimeline = ({
  List<Message> messages,
  Map<int, DateTime> separators,
  Map<int, int> separatorCounts,

  /// List index of each item, by message id (`String`) and by separator day
  /// (`DateTime`). Lets the list find an item again by key after an insert
  /// shifts the indices.
  Map<Object, int> itemIndexes,
});

/// Builds the message list under `SwipeToSeeTime`. [slideAnimation] is null
/// when swipe-to-see-time is turned off.
typedef SwipeToSeeTimeBuilder = Widget Function(
  BuildContext context,
  Animation<Offset>? slideAnimation,
);
typedef SelectedImageViewBuilder = Widget Function(
  List<String> images,
  ValueSetter<String> onImageRemove,
);
typedef CustomMessageBuilder = Widget Function(Message message);
typedef ReceiptBuilder = Widget Function(MessageStatus status);
typedef LastSeenAgoBuilder = Widget Function(
  Message message,
  String formattedDate,
);
typedef ReplyPopupBuilder = Widget Function(
  Message message,
  bool sentByCurrentUser,
);
typedef ImagePickedCallback = Future<String?> Function(String? path);
typedef OnMessageSwipeCallback = void Function(String message, String sentBy);
typedef ChatBubbleLongPressCallback = void Function(
  double yCordinate,
  double xCordinate,
  Message message,
);

/// Callback invoked when the user confirms an edit.
/// [message] is the original message before editing.
/// [updatedMessage] is a copy with the new content and `editedAt` set. Its
/// `updatedAt` is not changed.
typedef EditMessageCallback = void Function(
  Message message,
  Message updatedMessage,
);
@Deprecated('Use `ValueWidgetBuilder` instead.')
typedef ChatTextFieldViewBuilderCallback<T> = ValueWidgetBuilder<T>;
typedef TextFieldActionWidgetBuilder = List<Widget> Function(
  BuildContext context,
  TextEditingController controller,
);
typedef BackgroundImageLoadError = void Function(
  Object exception,
  StackTrace? stackTrace,
)?;
typedef SearchUserCallback = FutureOr<List<ChatListItem>?> Function(
  String value,
);
typedef ChatListLastMessageTileBuilder = Widget Function(
  // Using chat item instead of message allows for greater customization
  // based on additional chat item properties if required
  ChatListItem chat,
);
typedef ChatListTextBuilder = String? Function(ChatListItem chat);
typedef ChatListWidgetBuilder = Widget? Function(ChatListItem chat);
typedef UnreadCountWidgetBuilder = Widget Function(int count);
typedef ChatStatusCallback<T> = void Function(
  ({ChatListItem chat, T status}) result,
);
typedef DeleteChatCallback = void Function(ChatListItem chat);
typedef StatusTrailingIcon<T> = IconData Function(T status);
typedef LastMessageTimeBuilder = Widget Function(DateTime time);
typedef ChatListTileBuilder = Widget Function(
  BuildContext context,
  ChatListItem chat,
);
typedef UserAvatarBuilder = Widget Function(ChatListItem chat);
typedef UserNameBuilder = Widget Function(ChatListItem chat);
typedef TrailingBuilder = Widget Function(ChatListItem chat);
typedef MenuWidgetCallback = Widget Function(ChatListItem chat);
typedef MenuBuilderCallback = Widget Function(
  BuildContext context,
  ChatListItem chat,
  Widget child,
);
typedef MenuActionBuilder = List<Widget> Function(ChatListItem chat);
typedef AutoAnimateItemBuilder<T> = Widget Function(
  BuildContext context,
  int index,
  bool isLastItem,
  T item,
);
typedef AutoAnimateSeparatorBuilder = Widget Function(
  BuildContext context,
  int index,
);
typedef ChatPinnedCallback<T> = bool Function(T chat);
typedef ShowUserActiveIndicatorCallback = bool Function(
  UserActiveStatus status,
);
typedef ActiveStatusIndicatorColorResolver = Color Function(
  UserActiveStatus status,
);
typedef PaginationCallback = Future<void> Function(
  ChatPaginationDirection direction,
  Message message,
);
typedef OldReplyMessageFetchCallback = Future<void> Function(String messageId);
typedef PaginationScrollUpdateResult = ({
  ChatPaginationDirection? direction,
  Message? message,
});
typedef IsMessageEditedCallback = bool Function(Message message);
typedef MessageStatusIconEnableCallback = bool Function(Message message);
typedef MessageStatusColorResolver = Color Function(MessageStatus status);
typedef MessageStatusIconResolver = IconData Function(MessageStatus status);
typedef MessageStatusBuilder = Widget Function(MessageStatus status);
typedef CustomVoiceActionIconCallback = Icon Function(bool isMessageBySender);
typedef DurationTextStyleBuilder = TextStyle Function(bool isMessageBySender);
typedef CameraActionCallback = void Function(
  String? path,
  ReplyMessage? replyMessage,
);
typedef EmojiPickerActionCallback = void Function(
  String? emoji,
  ReplyMessage? replyMessage,
);

/// Builds the widget shown when an image message fails to load.
///
/// [imageUrl] is the image source (network url, file path, or data uri) and
/// [error] is the object thrown while loading it.
typedef ImageMessageErrorWidgetBuilder = Widget Function(
  BuildContext context,
  String imageUrl,
  Object error,
);
