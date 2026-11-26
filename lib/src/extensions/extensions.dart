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

import 'dart:convert';

import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../inherited_widgets/chat_view_inherited_widget.dart';
import '../inherited_widgets/configurations_inherited_widgets.dart';
import '../inherited_widgets/suggestions_config_inherited_widget.dart';
import '../models/config_models/chat_list/list_type_indicator_config.dart';
import '../models/config_models/chat_view/chat_bubble_configuration.dart';
import '../models/config_models/chat_view/message/message_list_configuration.dart';
import '../models/config_models/chat_view/message_input/reply_suggestions_config.dart';
import '../utils/constants/constants.dart';
import '../utils/emoji_data.dart';
import '../utils/package_strings.dart';
import '../utils/timeago/timeago.dart' as timeago;
import '../values/enumeration.dart';
import '../widgets/common/profile_image_widget.dart';

/// The URLs found in each [Message], see [MessageUrls.urls].
///
/// An [Expando] holds its keys weakly, unlike a `Map`: when a message is no
/// longer used, it and its URLs are freed. A `Map` would keep them forever.
final Expando<List<String>> _urlsByMessage = Expando('urlsByMessage');

/// Extension for DateTime to get specific formats of dates and time.
extension TimeDifference on DateTime {
  String get applicationDateFormatter {
    if (DateTime.now().difference(this).inDays <= 3) {
      return timeago.format(this);
    } else {
      return _cachedDateFormat('dd MMM yyyy').format(toLocal());
    }
  }

  String getDay(String chatSeparatorDatePattern) {
    // A UTC timestamp must be judged on the user's local calendar day.
    final local = toLocal();
    final now = DateTime.now();

    /// Compares only the year, month, and day of the dates, ignoring the time.
    /// For example, `2024-12-09 22:00` and `2024-12-10 00:05` are on different
    /// calendar days but less than 24 hours apart. This ensures the difference
    /// is based on the date, not the total hours between the timestamps.
    ///
    /// Both dates are rebuilt as UTC so every day is exactly 24 hours: local
    /// midnights are 23 or 25 hours apart across a daylight-saving change,
    /// which would make `inDays` come out one short.
    final targetDate = DateTime.utc(local.year, local.month, local.day);
    final currentDate = DateTime.utc(now.year, now.month, now.day);

    final differenceInDays = currentDate.difference(targetDate).inDays;

    if (differenceInDays == 0) {
      return PackageStrings.currentLocale.today;
    } else if (differenceInDays == 1) {
      return PackageStrings.currentLocale.yesterday;
    } else {
      return TimeDifference._cachedDateFormat(chatSeparatorDatePattern)
          .format(local);
    }
  }

  /// Cached [DateFormat] instances keyed by the active locale and pattern.
  ///
  /// Constructing a [DateFormat] parses its pattern, which is relatively
  /// expensive. These getters are called for every (visible) chat bubble on
  /// every rebuild as well as for every message while building date
  /// separators, so reusing the formatter avoids redundant work and keeps
  /// scrolling smooth even with very large message lists.
  ///
  /// The cache key includes [Intl.getCurrentLocale] so that, exactly like the
  /// previous per-call `DateFormat(pattern)` construction, the output still
  /// reflects the active locale if the host app changes [Intl.defaultLocale]
  /// at runtime.
  static final Map<String, DateFormat> _dateFormatCache = {};

  static DateFormat _cachedDateFormat(String pattern) =>
      _dateFormatCache['${Intl.getCurrentLocale()}|$pattern'] ??=
          DateFormat(pattern);

  /// The date and time getters show local time, like the date separators.
  /// `toLocal` on a local date is a no-op.
  String get getDateFromDateTime =>
      _cachedDateFormat(dateFormat).format(toLocal());

  String get getTimeFromDateTime =>
      _cachedDateFormat('hh:mm a').format(toLocal());

  /// Reuse the cached formats
  String formatWith(String pattern) =>
      _cachedDateFormat(pattern).format(toLocal());

  /// Returns `true` if [other] occurs on the same calendar day as
  /// this [DateTime].
  ///
  /// This comparison checks only the year, month, and day components,
  /// and **ignores the time** (hour, minute, second, etc.).
  ///
  /// Both dates are compared on the local calendar, so a UTC timestamp and a
  /// local one agree with what [getDay] shows. `toLocal` on a local date is a
  /// no-op.
  bool isSameCalendarDay(DateTime other) {
    final a = toLocal();
    final b = other.toLocal();
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Whole local calendar days from this date to [other], ignoring the time
  /// of day and DST, so a 23 or 25 hour day still counts as one.
  ///
  /// Example: 8 Mar 2026 12:00 to 15 Mar 2026 00:30 is 7, even where clocks
  /// go forward on 8 Mar.
  int calendarDaysUntil(DateTime other) {
    final a = toLocal();
    final b = other.toLocal();
    return DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;
  }
}

/// Extension on String which implements different types string validations.
extension ValidateString on String {
  /// Cached regular expression for matching image URLs.
  ///
  /// Building a [RegExp] compiles the pattern, so it is created once and
  /// reused instead of being recompiled on every call.
  static final RegExp _imageUrlRegExp = RegExp(imageUrlRegExpression);

  bool get isImageUrl {
    return _imageUrlRegExp.hasMatch(this) || startsWith('data:image');
  }

  bool get fromMemory => startsWith('data:image');

  MemoryImage? toMemoryImage() {
    if (!fromMemory) return null;

    Uint8List? bytes;
    try {
      // Extract only the base64 part after `base64,`
      final startIndex = indexOf('base64,');
      if (startIndex == -1) return null;
      final base64String = substring(startIndex + 7);
      bytes = base64Decode(base64String);
    } catch (_) {}

    return bytes == null ? null : MemoryImage(bytes);
  }

  /// Whether every character of this text is an emoji. Empty text is not.
  ///
  /// It stops at the first non-emoji, so the cost does not depend on the
  /// length of normal text.
  bool get isAllEmoji => isNotEmpty && characters.every(EmojiData.isKnown);

  /// Whether this text is shown as bare emojis outside a chat bubble, i.e. it
  /// is all emoji and within [maxOutSideBubbleEmojis] (no limit when null).
  bool isOutsideBubbleEmoji(int? maxOutSideBubbleEmojis) =>
      // [isAllEmoji] first: it stops early, counting every character does not.
      isAllEmoji &&
      (maxOutSideBubbleEmojis == null ||
          characters.length <= maxOutSideBubbleEmojis);

  bool get isUrl {
    // A base64 image can be megabytes: skip parsing it.
    if (startsWith('data:')) return false;
    final uri = Uri.tryParse(this);
    return uri != null &&
        uri.isAbsolute &&
        (uri.scheme == httpScheme || uri.scheme == httpsScheme);
  }

  /// Regular expression pattern to match URLs.
  static final _urlRegex = RegExp(urlRegex, caseSensitive: false);

  /// Extracts all URLs from the string and returns them as a list.
  List<String> get extractedUrls {
    final regex = _urlRegex.allMatches(this);
    final urls = <String>[];
    for (final match in regex) {
      if (match.group(0) case final url? when url.isUrl) {
        urls.add(url);
      }
    }
    return urls;
  }

  Widget getUserProfilePicture({
    required ChatUser? Function(String) getChatUser,
    double? profileCircleRadius,
    EdgeInsets? profileCirclePadding,
  }) {
    final user = getChatUser(this);
    return Padding(
      padding: profileCirclePadding ?? const EdgeInsets.only(left: 4),
      child: ProfileImageWidget(
        imageUrl: user?.profilePhoto,
        imageType: user?.imageType,
        defaultAvatarImage: user?.defaultAvatarImage ?? Constants.profileImage,
        circleRadius: profileCircleRadius ?? 8,
        assetImageErrorBuilder: user?.assetImageErrorBuilder,
        networkImageErrorBuilder: user?.networkImageErrorBuilder,
        networkImageProgressIndicatorBuilder:
            user?.networkImageProgressIndicatorBuilder,
      ),
    );
  }
}

/// Extension on MessageType for checking specific message type
extension MessageTypes on MessageType {
  bool get isImage => this == MessageType.image;

  bool get isText => this == MessageType.text;

  bool get isVoice => this == MessageType.voice;

  bool get isCustom => this == MessageType.custom;
}

/// Extension on ConnectionState for checking specific connection.
extension ConnectionStates on ConnectionState {
  bool get isWaiting => this == ConnectionState.waiting;

  bool get isActive => this == ConnectionState.active;
}

/// Extension on nullable sting to return specific state string.
extension ChatViewStateTitleExtension on String? {
  String getChatViewStateTitle(ChatViewState state) {
    switch (state) {
      case ChatViewState.hasMessages:
        return this ?? '';
      case ChatViewState.noData:
        return this ?? PackageStrings.currentLocale.noMessage;
      case ChatViewState.loading:
        return this ?? '';
      case ChatViewState.error:
        return this ?? PackageStrings.currentLocale.somethingWentWrong;
    }
  }

  String getChatListStateTitle(ChatViewState state) {
    return this ??
        switch (state) {
          ChatViewState.noData => PackageStrings.currentLocale.noChats,
          ChatViewState.hasMessages || ChatViewState.loading => '',
          ChatViewState.error =>
            PackageStrings.currentLocale.somethingWentWrong,
        };
  }
}

extension type const TypingStatusConfigExtension(TypingStatusConfig config) {
  String toTypingStatus(List<ChatUser> users) {
    final prefix = config.prefix ?? '';
    final suffix = config.suffix ?? '';
    final showUserNames = config.showUserNames;
    final locale = PackageStrings.currentLocale;
    final text = '$prefix${locale.typing}$suffix';
    if (users.isEmpty) return text;

    final count = users.length;

    final firstName = users[0].name;

    if (count == 1) {
      return '$firstName ${locale.isVerb} $text';
    } else if (count == 2) {
      final newText = showUserNames
          ? '$firstName & ${users[1].name} ${locale.areVerb}'
          : '$firstName & 1 ${locale.other} ${locale.isVerb}';
      return '$newText $text';
    } else if (showUserNames && count == 3) {
      return '$firstName, ${users[1].name} & ${users[2].name} '
          '${locale.areVerb} $text';
    } else {
      final newText = showUserNames
          ? '$firstName, ${users[1].name} & ${count - 2}'
          : '$firstName & ${count - 1}';
      return '$newText ${locale.others} ${locale.areVerb} $text';
    }
  }
}

/// Extension on State for accessing inherited widget.
extension StatefulWidgetExtension on State {
  ChatViewInheritedWidget? get chatViewIW =>
      context.mounted ? ChatViewInheritedWidget.of(context) : null;

  ReplySuggestionsConfig? get suggestionsConfig => context.mounted
      ? SuggestionsConfigIW.of(context)?.suggestionsConfig
      : null;

  ConfigurationsInheritedWidget get chatListConfig =>
      (context.mounted ? ConfigurationsInheritedWidget.of(context) : null) ??
      const ConfigurationsInheritedWidget(
        chatBackgroundConfig: ChatBackgroundConfiguration(),
        child: SizedBox.shrink(),
      );
}

/// Extension on State for accessing inherited widget.
extension BuildContextExtension on BuildContext {
  /// The size of the screen. Rebuilds only when the size changes.
  Size get screenSize => MediaQuery.sizeOf(this);

  /// A [sizeFraction] of the screen height, where `1` is the full height.
  double heightFraction({double sizeFraction = 1}) =>
      screenSize.height * sizeFraction;

  /// A [sizeFraction] of the screen width, where `1` is the full width.
  double widthFraction({double sizeFraction = 1}) =>
      screenSize.width * sizeFraction;

  /// This method calculates and updates the height of the chat text field.
  /// It retrieves the height from the current context and updates the
  /// `chatTextFieldHeight` in the `ChatViewInheritedWidget`.
  void calculateAndUpdateTextFieldHeight() {
    if (!mounted) return;
    // Update the chat text field height based on the current context size.
    chatViewIW?.chatTextFieldHeight.value = textFieldHeight;
  }

  /// This getter will provide the height of the text field from the
  /// current context if available, otherwise it will return the
  /// default height of the text field.
  ///
  /// **Note**: Make sure the `chatTextFieldViewKey` is assigned to retrieve
  /// actual height of text field.
  double get textFieldHeight =>
      chatViewIW?.chatTextFieldViewKey.currentContext?.size?.height ??
      defaultChatTextFieldHeight;

  ChatViewInheritedWidget? get chatViewIW =>
      mounted ? ChatViewInheritedWidget.of(this) : null;

  ReplySuggestionsConfig? get suggestionsConfig =>
      mounted ? SuggestionsConfigIW.of(this)?.suggestionsConfig : null;

  ConfigurationsInheritedWidget get chatListConfig =>
      (mounted ? ConfigurationsInheritedWidget.of(this) : null) ??
      const ConfigurationsInheritedWidget(
        chatBackgroundConfig: ChatBackgroundConfiguration(),
        child: SizedBox.shrink(),
      );

  ChatBubbleConfiguration? get chatBubbleConfig =>
      chatListConfig.chatBubbleConfig;
}

/// Extension for [MuteStatus] providing utilities
/// for displaying mute status in menus and icons.
extension MuteStatusExtension on MuteStatus {
  /// Toggles the mute status.
  /// If the current status is muted, it returns unmute.
  /// If the current status is unmute, it returns muted.
  MuteStatus get toggle {
    return switch (this) {
      MuteStatus.muted => MuteStatus.unmuted,
      MuteStatus.unmuted => MuteStatus.muted,
    };
  }

  /// {@template chatview.extensions.MuteStatus.menuName}
  /// - `MuteStatus.muted` -> `PackageStrings.currentLocale.mute`
  /// - `MuteStatus.unmuted` -> `PackageStrings.currentLocale.unmute`
  /// {@endtemplate}
  String get menuName => switch (this) {
        MuteStatus.muted => PackageStrings.currentLocale.mute,
        MuteStatus.unmuted => PackageStrings.currentLocale.unmute,
      };

  /// {@template chatview.extensions.MuteStatus.iconData}
  /// - `MuteStatus.muted` -> `Icons.notifications_off_outlined`
  /// - `MuteStatus.unmuted` -> `Icons.notifications_outlined`
  /// {@endtemplate}
  IconData get iconData => switch (this) {
        MuteStatus.muted => Icons.notifications_off_outlined,
        MuteStatus.unmuted => Icons.notifications_outlined,
      };
}

/// Extension for [PinStatus] providing utilities
/// for displaying pin status in menus and icons.
extension PinStatusExtension on PinStatus {
  /// Toggles the pin status.
  /// If the current status is pinned, it returns unpinned.
  /// If the current status is unpinned, it returns pinned.
  PinStatus get toggle {
    return switch (this) {
      PinStatus.pinned => PinStatus.unpinned,
      PinStatus.unpinned => PinStatus.pinned,
    };
  }

  /// {@template chatview.extensions.PinStatus.menuName}
  /// - `PinStatus.pinned` -> `PackageStrings.currentLocale.pin`
  /// - `PinStatus.unpinned` -> `PackageStrings.currentLocale.unpin`
  /// {@endtemplate}
  String get menuName => switch (this) {
        PinStatus.pinned => PackageStrings.currentLocale.pin,
        PinStatus.unpinned => PackageStrings.currentLocale.unpin,
      };

  /// {@template chatview.extensions.PinStatus.iconData}
  /// - `PinStatus.pinned` -> `Icons.push_pin`
  /// - `PinStatus.unpinned` -> `Icons.push_pin_outlined`
  /// {@endtemplate}
  IconData get iconData => switch (this) {
        PinStatus.pinned => Icons.push_pin,
        PinStatus.unpinned => Icons.push_pin_outlined,
      };
}

/// Extension for [UserActiveStatus] providing utilities
/// for displaying user active/inactive status colors.
extension UserActiveStatusExtension on UserActiveStatus {
  /// {@template chatview.extensions.UserActiveStatus.indicatorColor}
  /// - `UserActiveStatus.online` -> `Colors.green`
  /// - `UserActiveStatus.offline` -> `Colors.grey`
  /// {@endtemplate}
  Color get indicatorColor => switch (this) {
        UserActiveStatus.online => Colors.green,
        UserActiveStatus.offline => Colors.grey,
      };
}

extension UserActiveStatusAlignmentExtension on UserActiveStatusAlignment {
  double? get right => switch (this) {
        UserActiveStatusAlignment.bottomRight ||
        UserActiveStatusAlignment.topRight =>
          0,
        _ => null,
      };

  double? get left => switch (this) {
        UserActiveStatusAlignment.bottomLeft ||
        UserActiveStatusAlignment.topLeft =>
          0,
        _ => null,
      };

  double? get top => switch (this) {
        UserActiveStatusAlignment.topLeft ||
        UserActiveStatusAlignment.topRight =>
          0,
        _ => null,
      };

  double? get bottom => switch (this) {
        UserActiveStatusAlignment.bottomLeft ||
        UserActiveStatusAlignment.bottomRight =>
          0,
        _ => null,
      };
}

extension AsyncSnapshotExtension<T> on AsyncSnapshot<List<T>> {
  ChatViewState get chatViewState {
    if (hasError) {
      return ChatViewState.error;
    } else if (data?.isNotEmpty ?? false) {
      return ChatViewState.hasMessages;
    } else if (connectionState.isWaiting) {
      return ChatViewState.loading;
    } else {
      return ChatViewState.noData;
    }
  }
}

extension PlatformExtension on TargetPlatform {
  /// A native Android or iOS app. False on web, even in a phone's browser.
  bool get isNativeMobile => !kIsWeb && isAndroidOrIOS;

  /// A native iOS app. False on web, even in an iPhone's browser.
  bool get isNativeIOS => !kIsWeb && isIOS;

  bool get isIOS => this == TargetPlatform.iOS;

  bool get isAndroid => this == TargetPlatform.android;

  /// The platform is Android or iOS. True in a phone's web browser too, use
  /// [isNativeMobile] when web must be excluded.
  bool get isAndroidOrIOS => isAndroid || isIOS;
}

extension CupertinoContextMenuActionExtension on CupertinoContextMenuAction {
  PopupMenuItem<T> toPopUpMenuItem<T>({T? value, Color? errorColor}) =>
      PopupMenuItem<T>(
        value: value,
        onTap: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailingIcon case final icon?) ...[
              Icon(
                icon,
                size: 18,
                color: isDestructiveAction ? errorColor : null,
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: DefaultTextStyle.merge(
                child: child,
                style:
                    isDestructiveAction ? TextStyle(color: errorColor) : null,
              ),
            ),
          ],
        ),
      );
}

extension MessageStatusExtension on MessageStatus {
  /// {@template chatview.extensions.MessageStatus.icon}
  /// - `MessageStatus.read` -> `Icons.done_all`
  /// - `MessageStatus.delivered` -> `Icons.done_all`
  /// - `MessageStatus.pending` -> `Icons.schedule`
  /// - `MessageStatus.undelivered` -> `Icons.error_outline`
  /// {@endtemplate}
  IconData get icon => switch (this) {
        MessageStatus.read => Icons.done_all,
        MessageStatus.delivered => Icons.done_all,
        MessageStatus.pending => Icons.schedule,
        MessageStatus.undelivered => Icons.error_outline,
      };

  /// {@template chatview.extensions.MessageStatus.iconColor}
  /// - `MessageStatus.read` -> `Colors.green`
  /// - `MessageStatus.delivered` -> `Colors.grey`
  /// - `MessageStatus.pending` -> `Colors.grey`
  /// - `MessageStatus.undelivered` -> `Colors.red`
  /// {@endtemplate}
  Color get iconColor => switch (this) {
        MessageStatus.read => Colors.green,
        MessageStatus.undelivered => Colors.red,
        MessageStatus.delivered || MessageStatus.pending => Colors.grey,
      };
}

extension MessageUrls on Message {
  /// The URLs in [message], found once per [Message] object.
  ///
  /// The result is kept in an [Expando] keyed by this message, because:
  /// - A [Message] is immutable ([Message.copyWith] makes a new one), so an
  ///   entry can't go stale and an edited message gets its own.
  /// - It is reused when a bubble scrolls out and back in. A widget's State
  ///   is lost then, an [Expando] is not.
  /// - Its keys are weak, so an entry goes away with its message.
  ///
  /// ```dart
  /// final message = Message(message: 'see https://a.com', ...);
  /// message.urls; // runs the URL regex
  /// message.urls; // the same list, no regex
  /// message.copyWith(message: 'no link').urls; // a new message: [], runs again
  /// ```
  List<String> get urls =>
      _urlsByMessage[this] ??= List.unmodifiable(message.extractedUrls);
}
