# Configuration classes

Defaults are what the app sees in chatview 4.x: the constructor default, or
the value the widget falls back to when the field is `null`. Plain `null`
means a built-in look. The examples use the imports from **Basic** in
`SKILL.md`.

## ChatViewFeatures (`features`)

| Field | Default | Notes |
|---|---|---|
| `enableTextField` | `true` | `false` hides the composer, including `sendMessageBuilder` |
| `enableSwipeToReply` | `true` | |
| `enableReplySnackBar` | `true` | Long-press popup (Reply, Unsend, Edit, Report, More) |
| `enableReactionPopup` | `true` | Long-press emoji row |
| `enableDoubleTapToLike` | `true` | Double-tap adds ❤ via `setReaction`. `false` also disables `ChatBubbleConfig.onDoubleTap` |
| `enableMessageEditing` | `false` | "Edit" in the popup for your own text messages |
| `enablePagination` | `false` | Needed for `loadMoreData` |
| `enableSwipeToSeeTime` | `true` | Ignored when `showTimeInChatBubble` is true |
| `showTimeInChatBubble` | `false` | Time inside bubbles |
| `enableCurrentUserProfileAvatar` | `false` | |
| `enableOtherUserProfileAvatar` | `true` | |
| `enableOtherUserName` | `true` | Sender name above incoming groups |
| `enableChatSeparator` | `true` | Date separators |
| `lastSeenAgoBuilderVisibility` | `true` | "Seen …" label (not localized) under the last message when it is yours and `read` |
| `receiptsBuilderVisibility` | `true` | Status indicator of outgoing messages |
| `enableScrollToBottomButton` | `false` | Built-in composer only (not shown with `sendMessageBuilder`) |
| `enableTextSelection` | `false` | Uses `ChatBubbleStyle.textSelectionConfig` |
| `enableMessageGrouping` | `true` | Consecutive messages from one sender. Tune it with `ChatBubbleConfig.messageGroupingConfig` |

## MessageInputConfig (`messageInputConfig`)

| Field | Default | Notes |
|---|---|---|
| `textFieldConfig` | `null` | |
| `backgroundColor` | `null` → white | Text field and previews |
| `allowRecordingVoice` | `true` | Mic button (Android, iOS and macOS only) |
| `voiceRecordingConfig` | `const VoiceRecordingConfig()` | |
| `shouldSendImageWithText` | `false` | Picked images wait above the field. Send (shown only once text is typed) sends them as separate image messages, then the text |
| `imagePickerIconsConfig` | `null` | Icons and colors of the default camera and gallery buttons |
| `imagePickerConfig` | `null` | Used by the default camera and gallery buttons. Your own buttons take their own `imagePickerConfig` |
| `sendButtonConfig` | `null` | `SendButtonConfig(color, icon, style)`: green `Icons.send` by default |
| `replyPreviewConfig` | `null` | `ReplyPreviewConfig(backgroundColor, titleColor, messageColor, closeIconColor, micIconColor)`: reply bar above the field |
| `selectedImagesConfig` | `null` | `SelectedImagesConfig(height, margin, borderRadius, removeIcon, removeIconColor, removeIconSize, builder)`, with `shouldSendImageWithText` |

The title of the edit bar is `ChatViewLocale.editing`.

### TextFieldConfig (`textFieldConfig`)

| Field | Default | Notes |
|---|---|---|
| `enabled` | `true` | `false` disables the field, send, mic and the default camera and gallery buttons |
| `hintText` | `null` → locale `message` | |
| `textStyle` | `null` → black or white, whichever suits `MessageInputConfig.backgroundColor` | |
| `hintStyle`, `hintMaxLines` | `null`, `1` | |
| `maxLines`, `minLines` | `5`, `1` | |
| `leadingActions`, `trailingActions` | `null` | `List<Widget> Function(BuildContext, TextEditingController)`. `trailingActions` replaces the default camera and gallery buttons |
| `hideLeadingActionsOnType` | `true` | |
| `leadingActionsAlignment`, `trailingActionsAlignment` | `TextFieldActionsAlignment.center` | `top`, `center` or `bottom`, for a field with several lines. The trailing one also places the send button |
| `onMessageTyping` | `null` | `ValueSetter<TypeWriterStatus>`: send typing events |
| `compositionThresholdTime` | `1 s` | Delay before `typed` |
| `padding`, `margin`, `contentPadding`, `borderRadius`, `textInputType`, `inputFormatters`, `textCapitalization` | `null` | Capitalization falls back to `sentences`, `borderRadius` to 27, `padding` and `contentPadding` to 6 horizontal |
| `height` | `null` | Declared but never read |

### Action buttons (for `leadingActions` / `trailingActions`)

- `CameraActionButton({required icon, required onPressed, imagePickerConfig, color, style})`
  and `GalleryActionButton(...)`: `onPressed(String? path, ReplyMessage? reply)`.
  `path` is `null` when the pick is cancelled or fails.
- `EmojiPickerActionButton({required icon, required onPressed, required context, emojiPickerSheetConfig, height})`:
  `onPressed(String? emoji, ReplyMessage? reply)`.
- `OverlayActionButton({required icon, required actions, isLeading = false,
  menuBackgroundColor = Colors.white, onPressed, color, style})`: setting
  `onPressed` replaces the overlay, so
  leave it unset to show the `actions`. Each action is an
  `PlusMenuAction({required icon, required label, required onTap})`,
  where `onTap(ReplyMessage? reply)`.
- `TextFieldActionButton({required icon, onPressed, color, style})`: a
  generic button, `onPressed(BuildContext)`.
- A button without `onPressed` is disabled.
- None of them sends anything. For a picked image, call
  `ChatView.handleImageSelection(context, path)`. For anything else, call
  `addMessage` and `ChatView.closeReplyMessageView(context)`.

### ImagePickerConfig

`maxWidth`, `maxHeight`, `imageQuality`, `preferredCameraDevice` (default
rear), and `onImagePicked`: `Future<String?> Function(String? path)`, which
can return a new path (for example after cropping; `null` keeps the
original).

### VoiceRecordingConfig

`recorderSettings` (default `const RecorderSettings()`; holds `bitRate`,
`sampleRate`, `androidEncoderSettings`, `iosEncoderSettings`),
`cancelRecordConfig` (`CancelRecordConfig(icon, iconColor, onCancel)`: shows
a cancel button while recording; `null` hides it), `waveStyle`,
`padding`, `margin`, `decoration`, `backgroundColor`, `micIcon`, `stopIcon`,
`recorderIconColor`.

## ChatBubbleConfig (`chatBubbleConfig`)

| Field | Default | Notes |
|---|---|---|
| `outgoingBubbleStyle`, `incomingBubbleStyle` | `null` | `ChatBubbleStyle` per side |
| `onDoubleTap` | `null` | `ValueSetter<Message>`. Replaces the default ❤ reaction |
| `maxWidth` | `null` → 75 % of screen width | Applies to text and emoji-only messages only, not to image, voice or custom bubbles |
| `padding`, `margin`, `longPressAnimationDuration` | `null` | Fall back to 5 left padding, 10 bottom margin (`MessageGroupingConfig.spacing` inside a group) and 250 ms |
| `disableLinkPreview` | `false` | |
| `messageGroupingConfig` | `null` | `MessageGroupingConfig`: `threshold` (default 1 minute: messages closer than this are grouped), `spacing` (default 2, ignored when `margin` is set), `chainedCornerRadius` (default 30 % of the bubble radius, not applied when the bubble sets its own `borderRadius`) |

`ChatBubbleStyle`: `color`, `borderRadius`, `border`, `boxShadow`, `textStyle`,
`messageTimeTextStyle`, `padding`, `margin`, `senderNameTextStyle`,
`linkPreviewConfig` (`LinkPreviewConfig`),
`textSelectionConfig`, `receiptsConfig` (only read on the outgoing
config), and `onMessageRead` (`ValueSetter<Message>`, called when an
incoming bubble that is not `read` is built; only used on the incoming
config).

`ReceiptsConfig`: `showReceiptsIn` (default
`ShowReceiptsIn.lastMessage`; ignored for text, image and voice bubbles when
`sendingAnimationType` is `clockToTick`), `sendingAnimationType` (default
`SendingMessageAnimationType.slideOut`), `sendingIndicatorColor`,
`receiptsBuilder` (`Widget Function(MessageStatus)`), `lastSeenAgoBuilder`
(`Widget Function(Message, String formattedDate)`).

## ChatBackgroundConfig (`chatBackgroundConfig`)

`backgroundColor` (default white), `backgroundImage` (URL, asset path or
`data:image` base64), `backgroundImageFit` (default `BoxFit.fill`),
`backgroundImageRepeat` (default `noRepeat`), `padding`, `margin`, `height`,
`width`.

## MessageListConfig (`messageListConfig`)

| Field | Default | Notes |
|---|---|---|
| `enableSorting` | `false` | Sorts by `messageSorter` |
| `messageSorter` | `null` → newest first by `createdAt` | Only with `enableSorting` |
| `order` | `GroupedListOrder.asc` | Only with `enableSorting`. `desc` reverses the sorted list |
| `loadingWidget` | `null` → spinner | Until the first messages arrive |
| `groupSeparatorBuilder` | `null` | `Widget Function(String separator)`, where the string is a `DateTime.toString()` |
| `groupSeparatorConfig` | `null` | `GroupSeparatorConfig(padding, textStyle, datePattern)` |
| `messageTimeConfig` | `null` | Swipe-to-see-time label: `MessageTimeConfig(textStyle, iconColor, animationCurve)` |

## MessageConfig (`messageConfig`)

| Field | Notes |
|---|---|
| `customMessageBuilder` | `Widget Function(Message)`. Required to show `MessageType.custom` |
| `customMessageReplyViewBuilder` | `Widget Function(ReplyMessage)`: preview of a custom message in the reply bar above the composer |
| `showReactionsOnCustomMessages` | Default `true` |
| `imageMessageConfig` | `ImageMessageConfig`: `onTap`, `height` (200), `width` (150), `fit` (default `BoxFit.cover`), `borderRadius`, `border`, `padding`, `margin`, `errorBuilder`, `hideShareIcon` (default `false`; the share icon does nothing until `shareIconConfig.onPressed` is set), `shareIconConfig` (`onPressed` gets the image string) |
| `voiceMessageConfig` | `VoiceMessageConfig`: `playerMode` (default `PlayerMode.multi`; `single` = one at a time), `showDuration` (default `true` once a `VoiceMessageConfig` is passed; without one the duration shows only when `Message.voiceMessageDuration` is set, and `showDuration: false` doesn't hide it in that case either), `durationFormat`, `outgoingPlayerWaveStyle`, `incomingPlayerWaveStyle` (the older `playerWaveStyle` is deprecated), `playIcon`, `pauseIcon` (`Icon Function(bool isMessageBySender)`), `enableSeekGesture` (default `true`), `durationTextStyle`, `durationTextStyleBuilder`, `decoration`, `padding` (default 8 horizontal), `margin`, `waveformPadding`, `waveformMargin`, `animationCurve` (default `Curves.easeIn`), `animationDuration` (default 500 ms) |
| `emojiMessageConfig` | `EmojiMessageConfig`: emoji-only messages are drawn large without a bubble. `maxOutSideBubbleEmojis` (`null` = no limit), `textStyle`, `padding` |
| `messageReactionConfig` | `MessageReactionConfig`: reaction chip and its bottom sheet (`reactionsBottomSheetConfig.reactedUserCallback`) |

## Popups, replies and suggestions

- `ReactionPopupConfig`: `userReactionCallback(Message, String emoji)`,
  `overrideUserReactionCallback` (default `false`), `emojiConfig`
  (`ReactionEmojiConfig(emojiList: [...], size: ...)`),
  `showGlassmorphismEffect` (default `false`), `glassmorphismConfig`,
  `backgroundColor`, `shadow`, `animationDuration`, `padding`, `margin`,
  `maxWidth`.
- `MessageActionsPopupConfig`: `onReplyTap`, `onEditTap`, `onUnsendTap`,
  `onReportTap` (all `ValueSetter<Message>`), `onMoreTap(Message, bool
  sentByCurrentUser)`, `replyPopupBuilder`, `backgroundColor`,
  `buttonTextStyle`, `topBorderColor`. "Unsend" shows for your own messages
  once `onUnsendTap` is set, "Report" for others'.
- `RepliedMessageConfig`: `loadOldReplyMessage` (required,
  `Future<void> Function(String messageId)`: load the replied message into
  the list when it isn't loaded), `onReplyTargetNotFound` (called with the
  message id when it is still missing afterwards), `repliedMessageScrollConfig`
  (`enableScrollToRepliedMessage` and `enableHighlightRepliedMessage` default
  `true`), `repliedMessageWidgetBuilder`, colors and sizes. Without a
  `RepliedMessageConfig`, tapping a reply does not scroll.
- `SwipeToReplyConfig`: `onLeftSwipe` (your messages),
  `onRightSwipe` (others') (`(String message, String sentBy)`), icon
  colors. The reply bar opens either way.
- `ReplySuggestionsConfig`: `onTap(SuggestionItemData)` (does not send by
  itself), `autoDismissOnSelection` (default `true`; also clears the
  suggestions when the composer sends), `suggestionItemType` (default
  `scrollable`, but `multiline` when no `ReplySuggestionsConfig` is passed),
  `itemConfig`, `spaceBetweenSuggestionItemRow` (default 10, used by the
  `multiline` layout), `listConfig` (`SuggestionListConfig`: `axisAlignment`
  default `right`, `decoration`, `padding`, `margin`, `itemSeparatorWidth`
  default 8).
- `TypingIndicatorConfig`: `customIndicator`, `flashingCircleDarkColor`,
  `flashingCircleBrightColor`, `indicatorSize` (10), `indicatorSpacing` (4),
  `padding`.
- `ScrollToBottomButtonConfig`: `icon`, `alignment`
  (`ScrollButtonAlignment`, default `center`), `onClick`,
  `buttonDisplayOffset` (default 300: scroll distance before it shows),
  `scrollAnimationDuration`, `backgroundColor`, `border`, `borderRadius`,
  `boxShadow`, `padding`, `iconPadding`.
- `MessageAvatarConfig` (`avatarConfig`): `onAvatarTap`, `onAvatarLongPress`
  (`ValueSetter<ChatUser>`), `circleRadius` (default 16), `padding`,
  `bottomPadding`. Bubble avatars use `ChatUser.profilePhoto`, or
  `ChatUser.defaultAvatarImage` without one. `profileImageUrl`, `imageType`,
  `defaultAvatarImage` and the three image builders
  (`assetImageErrorBuilder`, `networkImageErrorBuilder`,
  `networkImageProgressIndicatorBuilder`) only affect the typing indicator's
  avatar.

## States (`chatViewStateConfig`)

`ChatViewStateConfig({noMessageWidgetConfig, errorWidgetConfig,
loadingWidgetConfig, onReloadButtonTap})`. Each is a
`StateWidgetConfig`: `title` (default: locale `noMessage` /
`somethingWentWrong`), `subTitle`, `titleTextStyle` (default font size 22),
`subTitleTextStyle`, `imageWidget`, `widget` (replaces everything),
`loadingWidget`, `loadingIndicatorColor`, `loadingIndicatorSize` (36),
`reloadButton`, `showDefaultReloadButton` (default `true`; shown in `noData`
and `error`), `reloadButtonColor` (default `0xffEE5366`).

## ChatViewAppBar (`appBar`)

`ChatViewAppBar({required chatTitle, userStatus, profilePicture, imageType
(default network), defaultAvatarImage, actions, leading, showLeading = true,
onBackPress (default Navigator.pop), backGroundColor (default white),
backArrowColor, chatTitleTextStyle, userStatusTextStyle, elevation (default
1), padding, assetImageErrorBuilder, networkImageErrorBuilder,
networkImageProgressIndicatorBuilder})`. Without `padding` it adds the top
safe-area padding itself; a custom `padding` replaces it. A `null`
`profilePicture` hides the avatar; an empty one shows `defaultAvatarImage`.

## Theming example

```dart
ChatView themedChat(ChatController c, ChatViewState state, VoidCallback retry) {
  return ChatView(
    chatController: c,
    chatViewState: state,
    appBar: const ChatViewAppBar(
      chatTitle: 'Team',
      userStatus: '3 members',
      backGroundColor: Colors.indigo,
      backArrowColor: Colors.white,
      chatTitleTextStyle: TextStyle(color: Colors.white, fontSize: 18),
    ),
    chatBackgroundConfig:
        const ChatBackgroundConfig(backgroundColor: Color(0xFFF4F4F8)),
    chatBubbleConfig: const ChatBubbleConfig(
      outgoingBubbleStyle: ChatBubbleStyle(
        color: Colors.indigo,
        textStyle: TextStyle(color: Colors.white),
        receiptsConfig: ReceiptsConfig(
          sendingAnimationType: SendingMessageAnimationType.clockToTick,
        ),
      ),
      incomingBubbleStyle: ChatBubbleStyle(
        color: Colors.white,
        textStyle: TextStyle(color: Colors.black87),
      ),
    ),
    chatViewStateConfig: ChatViewStateConfig(
      onReloadButtonTap: retry,
      noMessageWidgetConfig:
          const StateWidgetConfig(title: 'Say hi 👋'),
    ),
    typingIndicatorConfig: const TypingIndicatorConfig(
      flashingCircleDarkColor: Colors.grey,
    ),
    messageInputConfig: const MessageInputConfig(
      backgroundColor: Colors.white,
      sendButtonConfig: SendButtonConfig(color: Colors.indigo),
    ),
  );
}
```

## Localization (ChatViewLocale)

`PackageStrings` is global. Register each translation with
`addLocaleObject(code, locale)` before the chat builds. `ChatView` and
`ChatList` then use the one that matches the app's locale (`pt-BR`, then
`pt`), or English when none matches. `PackageStrings.setLocale(code)` fixes
the language instead and stops following the app (it asserts that the locale
was added). `ChatViewLocale` has 33 required strings and no `copyWith`.
`ChatViewLocale.fromMap` turns missing required keys into empty strings.

```dart
void registerSpanish() {
  PackageStrings.addLocaleObject(
    'es',
    const ChatViewLocale(
      today: 'Hoy',
      yesterday: 'Ayer',
      repliedToYou: 'Te respondió',
      repliedBy: 'Respondido por',
      more: 'Más',
      unsend: 'Anular envío',
      reply: 'Responder',
      replyTo: 'Respondiendo a',
      message: 'Mensaje',
      reactionPopupTitle: 'Mantén pulsado para reaccionar',
      photo: 'Foto',
      send: 'Enviar',
      you: 'Tú',
      report: 'Reportar',
      noMessage: 'Sin mensajes',
      somethingWentWrong: 'Algo salió mal',
      reload: 'Recargar',
      search: 'Buscar',
      now: 'Ahora',
      minAgo: 'min',
      voice: 'Voz',
      typing: 'escribiendo',
      isVerb: 'está',
      areVerb: 'están',
      other: 'otro',
      others: 'otros',
      mute: 'Silenciar',
      unmute: 'Activar sonido',
      pin: 'Fijar',
      unpin: 'Desfijar',
      deleteChat: 'Eliminar chat',
      noChats: 'Sin chats',
      noSearchResults: 'Sin resultados',
      // Optional, default to English:
      edit: 'Editar',
      edited: 'Editado',
      editing: 'Editando',
      sending: 'Enviando...',
      sent: 'Enviado',
      read: 'Leído',
      notDelivered: 'No entregado',
      moreReactions: 'Más reacciones',
      couldNotLoadImage: 'No se pudo cargar la imagen',
    ),
  );
}
```
