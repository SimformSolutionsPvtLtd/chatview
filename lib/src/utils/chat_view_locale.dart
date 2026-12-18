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

/// Class representing all localizable strings for ChatView package.
final class ChatViewLocale {
  const ChatViewLocale({
    required this.today,
    required this.yesterday,
    required this.repliedToYou,
    required this.repliedBy,
    required this.more,
    required this.unsend,
    required this.reply,
    required this.replyTo,
    required this.message,
    required this.reactionPopupTitle,
    required this.photo,
    required this.send,
    required this.you,
    required this.report,
    required this.noMessage,
    required this.somethingWentWrong,
    required this.reload,
    required this.search,
    required this.now,
    required this.minAgo,
    required this.voice,
    required this.typing,
    required this.isVerb,
    required this.areVerb,
    required this.other,
    required this.others,
    required this.mute,
    required this.unmute,
    required this.pin,
    required this.unpin,
    required this.deleteChat,
    required this.noChats,
    required this.noSearchResults,
    this.edit = 'Edit',
    this.edited = 'Edited',
    this.editing = 'Editing',
    this.sending = 'Sending...',
    this.sent = 'Sent',
    this.read = 'Read',
    this.notDelivered = 'Not delivered',
    this.moreReactions = 'More reactions',
    this.couldNotLoadImage = "Couldn't load image",
  });

  /// Create from `Map<String, String>`
  factory ChatViewLocale.fromMap(Map<String, String> map) {
    return ChatViewLocale(
      today: map['today']?.toString() ?? '',
      yesterday: map['yesterday']?.toString() ?? '',
      repliedToYou: map['repliedToYou']?.toString() ?? '',
      repliedBy: map['repliedBy']?.toString() ?? '',
      more: map['more']?.toString() ?? '',
      unsend: map['unsend']?.toString() ?? '',
      reply: map['reply']?.toString() ?? '',
      replyTo: map['replyTo']?.toString() ?? '',
      message: map['message']?.toString() ?? '',
      reactionPopupTitle: map['reactionPopupTitle']?.toString() ?? '',
      photo: map['photo']?.toString() ?? '',
      send: map['send']?.toString() ?? '',
      you: map['you']?.toString() ?? '',
      report: map['report']?.toString() ?? '',
      noMessage: map['noMessage']?.toString() ?? '',
      somethingWentWrong: map['somethingWentWrong']?.toString() ?? '',
      reload: map['reload']?.toString() ?? '',
      search: map['search']?.toString() ?? '',
      now: map['now']?.toString() ?? '',
      minAgo: map['minAgo']?.toString() ?? '',
      voice: map['voice']?.toString() ?? '',
      typing: map['typing']?.toString() ?? '',
      isVerb: map['isVerb']?.toString() ?? '',
      areVerb: map['areVerb']?.toString() ?? '',
      other: map['other']?.toString() ?? '',
      others: map['others']?.toString() ?? '',
      mute: map['mute']?.toString() ?? '',
      unmute: map['unmute']?.toString() ?? '',
      pin: map['pin']?.toString() ?? '',
      unpin: map['unpin']?.toString() ?? '',
      deleteChat: map['deleteChat']?.toString() ?? '',
      noChats: map['noChats']?.toString() ?? '',
      noSearchResults: map['noSearchResults']?.toString() ?? '',
      edit: map['edit']?.toString() ?? 'Edit',
      edited: map['edited']?.toString() ?? 'Edited',
      editing: map['editing']?.toString() ?? 'Editing',
      sending: map['sending']?.toString() ?? 'Sending...',
      sent: map['sent']?.toString() ?? 'Sent',
      read: map['read']?.toString() ?? 'Read',
      notDelivered: map['notDelivered']?.toString() ?? 'Not delivered',
      moreReactions: map['moreReactions']?.toString() ?? 'More reactions',
      couldNotLoadImage:
          map['couldNotLoadImage']?.toString() ?? "Couldn't load image",
    );
  }

  final String today;
  final String yesterday;
  final String repliedToYou;
  final String repliedBy;
  final String more;
  final String unsend;
  final String reply;
  final String replyTo;
  final String message;
  final String reactionPopupTitle;
  final String photo;
  final String send;
  final String you;
  final String report;
  final String noMessage;
  final String somethingWentWrong;
  final String reload;
  final String search;
  final String now;
  final String minAgo;
  final String voice;
  final String typing;
  final String isVerb;
  final String areVerb;
  final String other;
  final String others;
  final String mute;
  final String unmute;
  final String pin;
  final String unpin;
  final String deleteChat;
  final String noChats;
  final String noSearchResults;

  /// Label for the edit action button in the reply popup.
  final String edit;

  /// Label shown next to an edited message.
  final String edited;

  /// Label shown in the text field header when editing a message.
  final String editing;

  /// Label shown (and announced) while an outgoing message is pending.
  final String sending;

  /// Announced for a sent / delivered outgoing message.
  final String sent;

  /// Announced for an outgoing message that has been read.
  final String read;

  /// Announced for an outgoing message that could not be delivered.
  final String notDelivered;

  /// Accessibility label for the "+" button in the reaction pop-up.
  final String moreReactions;

  /// Shown in place of an image message that failed to load.
  final String couldNotLoadImage;

  /// English defaults
  static const en = ChatViewLocale(
    today: 'Today',
    yesterday: 'Yesterday',
    repliedToYou: 'Replied to you',
    repliedBy: 'Replied by',
    more: 'More',
    unsend: 'Unsend',
    reply: 'Reply',
    replyTo: 'Replying to',
    message: 'Message',
    reactionPopupTitle: 'Tap and hold to multiply your reaction',
    photo: 'Photo',
    send: 'Send',
    you: 'You',
    report: 'Report',
    noMessage: 'No message',
    somethingWentWrong: 'Something went wrong !!',
    reload: 'Reload',
    search: 'Search',
    now: 'Now',
    minAgo: 'min ago',
    voice: 'Voice',
    typing: 'typing',
    areVerb: 'are',
    isVerb: 'is',
    other: 'other',
    others: 'others',
    mute: 'Mute',
    unmute: 'Unmute',
    pin: 'Pin',
    unpin: 'Unpin',
    deleteChat: 'Delete Chat',
    noChats: 'No Chats',
    noSearchResults: 'No search results',
  );
}
