## 4.0.0

**Upgrading from 3.x?** Follow the [4.0.0 migration guide](https://github.com/SimformSolutionsPvtLtd/chatview/blob/main/doc/documentation.md#migration-guide-for-chatview-400).

### Breaking changes

* Needs Flutter 3.47 and Dart 3.13, which means Android SDK 24, iOS 15 and macOS 12 or newer. ([487](https://github.com/SimformSolutionsPvtLtd/chatview/pull/487))
* `ChatView` and `ChatList` now use `material_ui`. Use its `MaterialApp` and `Scaffold` around them instead of the `flutter/material.dart` ones, or follow the migration guide to keep your current `MaterialApp`. ([490](https://github.com/SimformSolutionsPvtLtd/chatview/pull/490))
* Configuration classes are renamed from `…Configuration` to `…Config`, and some `ChatView` parameters are renamed, such as `sendMessageConfig` to `messageInputConfig`. ([506](https://github.com/SimformSolutionsPvtLtd/chatview/pull/506))
* Message list, message input and message grouping settings move into their own configurations. ([507](https://github.com/SimformSolutionsPvtLtd/chatview/pull/507))
* `popupMenuTheme` no longer styles the chat list menu on web and desktop. Use `menuTheme` and `menuButtonTheme`. ([501](https://github.com/SimformSolutionsPvtLtd/chatview/pull/501))
* `EditMessageView` is no longer exported, and `ChatView.getReplyMessage` returns an empty reply instead of `null` when the text field is off. ([504](https://github.com/SimformSolutionsPvtLtd/chatview/pull/504))

### Behaviour changes to check

* **Unsend and Edit:** Unsend shows only when `onUnsendTap` is set, and Edit only when `onEditTap` is set. ([481](https://github.com/SimformSolutionsPvtLtd/chatview/pull/481))
* **Edited label:** it shows only when `Message.editedAt` is set, and no longer for `updatedAt`, which also changes for other updates, such as reactions. If you create edited messages yourself, set `editedAt` on them, or use `MessageConfig.isMessageEdited`. Only messages that show the label start a new message group now, so other messages with `updatedAt` set stay in their group. ([516](https://github.com/SimformSolutionsPvtLtd/chatview/pull/516))
* **`updatedAt` on edit:** the updated message passed to `onEditTap` has `editedAt` set, and its `updatedAt` no longer changes. Set `updatedAt` yourself if you use it. ([516](https://github.com/SimformSolutionsPvtLtd/chatview/pull/516))
* **Locale:** a locale you added is now used when it matches the app's locale, such as `pt` or `pt-BR`. Call `PackageStrings.setLocale` to choose one yourself. ([502](https://github.com/SimformSolutionsPvtLtd/chatview/pull/502))
* **Reply preview:** `replyMessageBuilder` now also shows above a custom text field. ([428](https://github.com/SimformSolutionsPvtLtd/chatview/pull/428))
* **Preview spacing:** reply and image previews now sit above the built-in text field instead of partly behind it. Remove any bottom margin, padding or extra `SelectedImagesConfig.height` you added to clear it, or an empty gap shows. ([515](https://github.com/SimformSolutionsPvtLtd/chatview/pull/515))
* **Selected images:** the image row uses `MessageInputConfig.backgroundColor`, and shows together with the reply preview. ([515](https://github.com/SimformSolutionsPvtLtd/chatview/pull/515))
* **Avatars:** users without a photo show `defaultAvatarImage`. In `ChatViewAppBar`, pass `null` to hide the avatar. ([482](https://github.com/SimformSolutionsPvtLtd/chatview/pull/482))
* **Dates:** message times and date separators use the device's local time. ([482](https://github.com/SimformSolutionsPvtLtd/chatview/pull/482))
* **Action buttons:** `TextFieldActionButton` is disabled when `onPressed` is not set. ([480](https://github.com/SimformSolutionsPvtLtd/chatview/pull/480))
* **Voice messages:** waveforms on Android are about 1.4× taller. ([488](https://github.com/SimformSolutionsPvtLtd/chatview/pull/488))
* **Microphone on macOS:** the microphone button now shows on macOS, which needs a microphone permission. Set `MessageInputConfig.allowRecordingVoice` to `false` to hide it. ([495](https://github.com/SimformSolutionsPvtLtd/chatview/pull/495))
* **Images:** image messages now fill the bubble and are cropped to fit. Set `ImageMessageConfig.fit` to change it. ([454](https://github.com/SimformSolutionsPvtLtd/chatview/pull/454))
* **Emoji search:** the emoji picker searches in English by default, also when `Config.locale` is another language. Pass `emojiSet: getEmojiSetFromAllLocales` to search in that language. ([512](https://github.com/SimformSolutionsPvtLtd/chatview/pull/512))
* **Emoji picker height:** the sheet takes up to 60% of the screen height, and `EmojiPickerActionButton.height` is no longer limited to 9/16 of the screen. ([514](https://github.com/SimformSolutionsPvtLtd/chatview/pull/514))
* **Chat list menu:** on web and desktop, the menu closes itself. Remove `Navigator.pop` from your custom actions there, or it closes the screen. ([501](https://github.com/SimformSolutionsPvtLtd/chatview/pull/501))
* **Swipe to see time:** the messages follow your finger, and `MessageTimeConfig.animationCurve` applies only when they snap back. ([467](https://github.com/SimformSolutionsPvtLtd/chatview/pull/467))
* **Scroll notifications:** scrolling the messages now also notifies a `NotificationListener` above `ChatView`. ([477](https://github.com/SimformSolutionsPvtLtd/chatview/pull/477))
* **Reply suggestions:** they now update when `replySuggestionsConfig` changes. Keep the config in a field, or the suggestion items rebuild each time your widget does. ([479](https://github.com/SimformSolutionsPvtLtd/chatview/pull/479))

### Added

* Voice messages on macOS. ([495](https://github.com/SimformSolutionsPvtLtd/chatview/pull/495))
* `MessageConfig.isMessageEdited` to decide which messages show the *Edited* label, for databases that mark edits in their own way. ([516](https://github.com/SimformSolutionsPvtLtd/chatview/pull/516))
* `ReceiptsConfig.sendingAnimationType` and `sendingIndicatorColor` to choose how a message changes from sending to sent. ([455](https://github.com/SimformSolutionsPvtLtd/chatview/pull/455))
* `ImageMessageConfig.fit` and `errorBuilder`. ([454](https://github.com/SimformSolutionsPvtLtd/chatview/pull/454), [457](https://github.com/SimformSolutionsPvtLtd/chatview/pull/457))
* `ChatView.handleImageSelection` to add images from your own camera or gallery button. Use it instead of your own send call, or the image is sent twice. ([430](https://github.com/SimformSolutionsPvtLtd/chatview/pull/430))
* `RepliedMessageConfig.onReplyTargetNotFound`, called when a replied message can't be found. Without it, a missing reply target is logged and no longer throws. ([468](https://github.com/SimformSolutionsPvtLtd/chatview/pull/468))
* `leadingActionsAlignment` and `trailingActionsAlignment` in `TextFieldConfig`. ([473](https://github.com/SimformSolutionsPvtLtd/chatview/pull/473))
* `VoiceRecordingConfig.onPermissionDenied`, called when the user taps the microphone but the permission is denied. ([514](https://github.com/SimformSolutionsPvtLtd/chatview/pull/514))
* `OverlayActionButton.menuBackgroundColor`. ([500](https://github.com/SimformSolutionsPvtLtd/chatview/pull/500))
* New `ChatViewLocale` texts: `sending`, `sent`, `read`, `notDelivered`, `moreReactions` and `couldNotLoadImage`. ([455](https://github.com/SimformSolutionsPvtLtd/chatview/pull/455), [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475), [502](https://github.com/SimformSolutionsPvtLtd/chatview/pull/502))
* Wasm builds. ([499](https://github.com/SimformSolutionsPvtLtd/chatview/pull/499))

### Fixed

* **Text field:** typed text is no longer white on white, and Enter no longer sends while confirming Chinese or Japanese text on web. ([469](https://github.com/SimformSolutionsPvtLtd/chatview/pull/469), [481](https://github.com/SimformSolutionsPvtLtd/chatview/pull/481))
* **"+" menu:** it stays in place when the keyboard opens or the screen rotates. ([481](https://github.com/SimformSolutionsPvtLtd/chatview/pull/481))
* **Replies:** the title no longer reads "Replied by null", and sending an image closes the reply preview. ([475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475), [430](https://github.com/SimformSolutionsPvtLtd/chatview/pull/430))
* **Long text and previews:** the reply preview and the editing header stay visible when the text field grows to several lines. On a short screen, or when a custom preview above a custom text field is tall, the previews scroll. ([515](https://github.com/SimformSolutionsPvtLtd/chatview/pull/515))
* **Emojis:** `❤️`, flags and keycaps show without a bubble, like other emojis. ([474](https://github.com/SimformSolutionsPvtLtd/chatview/pull/474))
* **Emoji search:** the search text is readable in dark-themed apps. ([512](https://github.com/SimformSolutionsPvtLtd/chatview/pull/512))
* **Emoji picker:** while searching, the sheet shrinks to fit and moves above the keyboard, which no longer covers the search field. ([514](https://github.com/SimformSolutionsPvtLtd/chatview/pull/514))
* **Links:** link text follows the system font size, and can be selected when text selection is on. ([476](https://github.com/SimformSolutionsPvtLtd/chatview/pull/476))
* **Reactions:** the pop-up stays open when the parent rebuilds, follows `maxWidth`, and closes with the reply bar when the screen rotates. ([469](https://github.com/SimformSolutionsPvtLtd/chatview/pull/469), [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475), [514](https://github.com/SimformSolutionsPvtLtd/chatview/pull/514))
* **Message list:** the loader no longer needs a `Scaffold`, and the Android back swipe no longer reveals message times. ([477](https://github.com/SimformSolutionsPvtLtd/chatview/pull/477))
* **Voice recording:** closing the chat stops the recording and deletes it, and denying the microphone permission no longer shows the recorder. Tapping the microphone twice no longer starts two recordings, tapping stop twice no longer sends the message twice, and a cancelled recording is never sent. ([481](https://github.com/SimformSolutionsPvtLtd/chatview/pull/481), [514](https://github.com/SimformSolutionsPvtLtd/chatview/pull/514))
* Errors after closing the chat screen. ([468](https://github.com/SimformSolutionsPvtLtd/chatview/pull/468), [472](https://github.com/SimformSolutionsPvtLtd/chatview/pull/472))

### Performance

* Smoother scrolling, typing, swiping and reactions, with far fewer rebuilds. ([467](https://github.com/SimformSolutionsPvtLtd/chatview/pull/467), [468](https://github.com/SimformSolutionsPvtLtd/chatview/pull/468), [474](https://github.com/SimformSolutionsPvtLtd/chatview/pull/474), [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475), [476](https://github.com/SimformSolutionsPvtLtd/chatview/pull/476), [477](https://github.com/SimformSolutionsPvtLtd/chatview/pull/477), [478](https://github.com/SimformSolutionsPvtLtd/chatview/pull/478), [479](https://github.com/SimformSolutionsPvtLtd/chatview/pull/479), [500](https://github.com/SimformSolutionsPvtLtd/chatview/pull/500), [505](https://github.com/SimformSolutionsPvtLtd/chatview/pull/505))

### Dependencies

* `audio_waveforms` 3.x, `cached_network_image` 4.x, `chatview_utils` 4.x and `emoji_picker_flutter` 5.x. Newer compatible versions are now allowed. ([488](https://github.com/SimformSolutionsPvtLtd/chatview/pull/488), [489](https://github.com/SimformSolutionsPvtLtd/chatview/pull/489), [492](https://github.com/SimformSolutionsPvtLtd/chatview/pull/492), [511](https://github.com/SimformSolutionsPvtLtd/chatview/pull/511), [512](https://github.com/SimformSolutionsPvtLtd/chatview/pull/512))

## 3.1.0

* **Fix**: [423](https://github.com/SimformSolutionsPvtLtd/chatview/pull/423)
  Rendering issue in attached image preview when sending message on web.
* **Feat**: [420](https://github.com/SimformSolutionsPvtLtd/chatview/pull/420) Added support for
  `playerMode` in `VoiceMessageConfiguration` with `single` and `multi`.
* **Feat**: [434](https://github.com/SimformSolutionsPvtLtd/chatview/pull/434) Add optional
  `boxShadow` to `ChatBubble` and apply it in `TextMessageView` when set.
* **Feat**: ✨Added backgroundImageFit and backgroundImageRepeat to
    ChatBackgroundConfiguration for controllable chat wallpaper layout.
* **Feat**: [336](https://github.com/SimformSolutionsPvtLtd/chatview/issues/336) Add edit message support.
* **Feat**: [115](https://github.com/SimformSolutionsPvtLtd/chatview/issues/115) Add customizable timestamp styling for chat bubbles and improve timestamp rendering logic.
* **Fix**: [426](https://github.com/SimformSolutionsPvtLtd/chatview/issues/426) Add auto-detection and display of voice message duration
* **Feat**: [128](https://github.com/SimformSolutionsPvtLtd/chatview/issues/128)  Add message grouping feature to chat bubbles for improved UI
* **Perf**: Avoid an unnecessary message list copy in `sortMessage` for the
  ascending case (the sorted list is already a fresh copy).
* **Fix**: Prevent the chat `ListView` item count from inflating during
  pagination. The previous-page loader slot was added with a mutating
  `++itemCount`, so rebuilds triggered while a load was in flight (e.g. when the
  text field height changed) could push the count past the real item count and
  cause out-of-range errors.
* **Perf**: Use `CachedNetworkImage` for network image messages so images are
  cached to disk and served from cache instead of being re-downloaded when
  scrolling back through long, image-heavy conversations.
* **Perf**: Reuse cached `DateFormat`, `EmojiParser`, and `RegExp` instances on the
  chat render hot path instead of rebuilding them for every chat bubble, keeping
  scrolling smooth with large message lists.

## [3.0.0]

* **Fix**: [415](https://github.com/SimformSolutionsPvtLtd/chatview/pull/415)
  Adjust emoji display logic to handle multiple emojis display width and added
  `maxOutSideBubbleEmojis` parameter in `EmojiMessageConfig`.
* **Fix**: [358](https://github.com/SimformSolutionsPvtLtd/chatview/issues/358) Fix issue of Image
  selected from the locally is unable to display in message (windows).
* **Feat**: [414](https://github.com/SimformSolutionsPvtLtd/chatview/pull/414)
  Enhance link preview to support multiple URLs extraction and clickable links.
* **Feat**: [374](https://github.com/SimformSolutionsPvtLtd/chatview/issues/374)
  Add support for displaying and selecting text and links in a single message view.
* **Breaking**: [411](https://github.com/SimformSolutionsPvtLtd/chatview/pull/411) Update the
  example iOS deployment target to 13, as the example depends on `audiowaveform`, which requires iOS
  13 or later.
* **Feat**: [401](https://github.com/SimformSolutionsPvtLtd/chatview/pull/401)
  Added text selection and copy functionality to chat bubbles. Introduced the `onTextSelection`
  parameter in `FeatureActiveConfig` (default: false). When enabled, users can select and copy text
  with a long press.
* **Breaking**: [318](https://github.com/SimformSolutionsPvtLtd/chatview/issues/318)
  Provide support for action item widgets on the chat text field with position options
  `leadingActions` and `trailingActions` in `TextFieldConfiguration`. Also, provide a way to add
  plus/attach button to open the overlay for action items.
* **Breaking**: [340](https://github.com/SimformSolutionsPvtLtd/chatview/pull/340) Added
  `hintMaxLines` and `hideLeadingActionsOnType` params to `TextFieldConfiguration`.
* **Breaking**: [330](https://github.com/SimformSolutionsPvtLtd/chatview/issues/330)
  Optimized memory usage in chat message handling for smoother performance.
* **Feat**: [386](https://github.com/SimformSolutionsPvtLtd/chatview/pull/386) Introduced
  `ChatList` to provide a support for listing chats with options like search, pagination, online
  status, unread message count, typing indicator, long press menu and more.
* **Feat**: [356](https://github.com/SimformSolutionsPvtLtd/chatview/pull/356) Add
  `loadOldReplyMessage` property to `RepliedMessageConfiguration` callback to load the original
  message being replied to when it is not present in the current message list.
* **Feat**: [356](https://github.com/SimformSolutionsPvtLtd/chatview/pull/356) Add `alignment`
  property to `RepliedMsgAutoScrollConfig` to set the alignment of the replied message when auto
  scrolled to it.
* **Feat**: [350](https://github.com/SimformSolutionsPvtLtd/chatview/pull/350) ChatView loading
  states now displays platform-wise progress indicator.
* **Fix**: [380](https://github.com/SimformSolutionsPvtLtd/chatview/pull/380) Fix issue of
  `ChatViewStateWidgetConfiguration` accepting null values and causing exceptions.
* **Breaking**: [356](https://github.com/SimformSolutionsPvtLtd/chatview/pull/356) Add two way
  pagination support in ChatView & `loadMoreData` callback now provides `direction` and `message`
  parameters to indicate the direction of pagination and the message from which to load more
  messages.
* **Feat**: [301](https://github.com/SimformSolutionsPvtLtd/chatview/issues/301) Add
  `CameraActionButton`, `GalleryActionButton` and `OverlayActionButton` ready to use widgets for
  action items in chat text field.
* **Feat**: [222](https://github.com/SimformSolutionsPvtLtd/chatview/issues/222) Add
  `EmojiPickerActionButton` ready to use widgets for action items in chat text field.
* **Breaking**: [340](https://github.com/SimformSolutionsPvtLtd/chatview/issues/340) Removed
  `enableGalleryImagePicker` and `enableCameraImagePicker` from `SendMessageConfiguration`.
* **Fix**: [340](https://github.com/SimformSolutionsPvtLtd/chatview/pull/340) Fix issue of
  selected image not being displayed above text field in web platform.
* **Feat**: [18](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/18) Add
  `updateMessage` method in `ChatController` to update an existing message in the chat.
* **Breaking**: [19](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/19) Removed `key`
  param from `Message` model to avoid rebuild when same object with same values provided.
* **Fix**: [382](https://github.com/SimformSolutionsPvtLtd/chatview/issues/382) Fix
  `sendMessageBuilder` overlaps last message.
* **Feat**: [387](https://github.com/SimformSolutionsPvtLtd/chatview/pull/387) Added support for
  `Asset` and `Memory` type images in `backgroundImage` in `ChatBackgroundConfiguration` and
  `customIndicator` in `TypeIndicatorConfiguration`.
* **Feat**: [390](https://github.com/SimformSolutionsPvtLtd/chatview/pull/390) Added support for
  customizing send message button style and introduced `outgoingPlayerWaveStyle`,
  `inComingPlayerWaveStyle` in `VoiceMessageConfiguration` to customize the audio wave style for
  outgoing and incoming messages separately.
* **Breaking**: [390](https://github.com/SimformSolutionsPvtLtd/chatview/pull/390) Reacted emojis
  are now shown in custom messages as well.
* **Breaking**: [390](https://github.com/SimformSolutionsPvtLtd/chatview/pull/390) `playIcon` and
  `pauseIcon` Now accepts a callback that provides different icons based on whether the message is
  by the sender or not. accept `Widget`.
* **Feat**: [390](https://github.com/SimformSolutionsPvtLtd/chatview/pull/406) Updated
  audio_waveforms version to `2.0.0`
* **Breaking**: [390](https://github.com/SimformSolutionsPvtLtd/chatview/pull/406) Moved recording
  audio settings from `VoiceRecordingConfiguration` to `RecorderSettings`. Check out the migration
  guide [here](https://simform-flutter-packages.web.app/chatView/migration-guide).

## [2.5.0]

* **Feat**: [275](https://github.com/SimformSolutionsPvtLtd/chatview/issues/275)
  Sending image with text message
* **Fix**: [294](https://github.com/SimformSolutionsPvtLtd/chatview/issues/294)
  Ensure onMessageRead is called correctly
* **Fix**: [332](https://github.com/SimformSolutionsPvtLtd/chatview/issues/332)
  Hide keyboard when tapping outside of the text field and add height field for the text field
* **Fix**: [266](https://github.com/SimformSolutionsPvtLtd/chatview/issues/266)
  Fix the keyboard overlapping the text field
* **Feat**: [296](https://github.com/SimformSolutionsPvtLtd/chatview/issues/296)
  Added support of internationalization for strings that are used in chat view
* **Fix**: [303](https://github.com/SimformSolutionsPvtLtd/chatview/issues/303)
  Hit ENTER button on PC keyboard, then send out message immediately
* **Fix**: [289](https://github.com/SimformSolutionsPvtLtd/chatview/issues/289)
  ScrollController is disposed when parent widget state changes

## [2.4.1]

* **Important**: Updated minimum SDK version to `3.4.0`
* **Refactor**: Use `chatview_utils` for data models & utils
* **Fix**: [317](https://github.com/SimformSolutionsPvtLtd/chatview/issues/317) Link Preview
  is attempted even after adding disableLinkPreview: true

## [2.4.0]

* **Feat**: [251](https://github.com/SimformSolutionsPvtLtd/chatview/issues/251) Add
  support to provide a type of suggestions item(Scrollable or Multi Line).
* **Fix**: [281](https://github.com/SimformSolutionsPvtLtd/chatview/issues/281) Fix date
  and time divider in between messages
* **Fix**: [282](https://github.com/SimformSolutionsPvtLtd/chatview/pull/282) Upgrade
  version of audio wave forms 1.2.0
* **Fix**: [276](https://github.com/SimformSolutionsPvtLtd/chatview/issues/276) link preview
  custom error message
* **Feat**: [280](https://github.com/SimformSolutionsPvtLtd/chatview/issues/280) ability to
  disable link preview
* **Fix**: [253](https://github.com/SimformSolutionsPvtLtd/chatview/issues/253)
  chatTextFieldViewKey key gets re-initialized every widget render

## [2.3.0]

* **Breaking**: [257](https://github.com/SimformSolutionsPvtLtd/chatview/issues/257) update
  onTap callback in ImageMessageConfiguration to use message object instead of image URL
* **Fix**: [254](https://github.com/SimformSolutionsPvtLtd/chatview/issues/254) Outgoing
  Message Alignment
* **Fix**: [266](https://github.com/SimformSolutionsPvtLtd/chatview/pull/266) Update
  dependencies
* **Fix**: [264](https://github.com/SimformSolutionsPvtLtd/chatview/issues/264) missing
  voice_message_configuration.dart export in models.dart
* **Fix**: [261](https://github.com/SimformSolutionsPvtLtd/chatview/issues/261)
  userReactionCallback not working
* **Fix**: [240](https://github.com/SimformSolutionsPvtLtd/chatview/issues/240)
  ScrollController Exception in ChatController.scrollToLastMessage

## [2.2.0]

* **Feat**: [246](https://github.com/SimformSolutionsPvtLtd/chatview/pull/246) add
  functionality to scroll to bottom button
* **Fix**: [247](https://github.com/SimformSolutionsPvtLtd/chatview/issues/247) fix mobile
  browser grey screen issue

## [2.1.1]

* **Fix**: [238](https://github.com/SimformSolutionsPvtLtd/chatview/issues/238) Clear
  initial message list - Exception Widget's Ancestor is unsafe

## [2.1.0]

* **Fix**: [226](https://github.com/SimformSolutionsPvtLtd/chatview/issues/226) Fixed
  the icons for starting and stopping recording were reversed
* **Fix**: [217](https://github.com/SimformSolutionsPvtLtd/chatview/pull/217) Fixed y
  position of reaction popup
* **Fix**: [233](https://github.com/SimformSolutionsPvtLtd/chatview/pull/233) swipe to reply
  gesture interaction update
* **Feat** [223](https://github.com/SimformSolutionsPvtLtd/chatview/issues/223) Ability to
  hide share icon in image view
* **Fix**: [232](https://github.com/SimformSolutionsPvtLtd/chatview/issues/232) The audio
  record cancelIcon is overflowed pixel
* **Feat** [228](https://github.com/SimformSolutionsPvtLtd/chatview/issues/228) Ability to
  completely override userReactionCallback
* **Fix**: [218](https://github.com/SimformSolutionsPvtLtd/chatview/pull/218) fix: handle
  snackBar queue while reacting on message

## [2.0.0]

* **Breaking**: [203](https://github.com/SimformSolutionsPvtLtd/chatview/pull/203) Dart
  Minimum Version 3.2.0.
* **Breaking**: [202](https://github.com/SimformSolutionsPvtLtd/chatview/pull/202)
  Message copyWith id value fix.
* **Breaking**: [173](https://github.com/SimformSolutionsPvtLtd/chatview/pull/173) Added
  callback to sort message in chat.
* **Breaking**: [178](https://github.com/SimformSolutionsPvtLtd/chatview/pull/178) Fixed
  json serializable of models and added copyWith method (Message, Reaction and Reply Message).
* **Breaking**: [181](https://github.com/SimformSolutionsPvtLtd/chatview/pull/181) Removed
  deprecated field `showTypingIndicator` from ChatView.
* **Breaking**: [188](https://github.com/SimformSolutionsPvtLtd/chatview/pull/188) update
  sendBy parameter name of Message class to sentBy
* **Breaking**: [190](https://github.com/SimformSolutionsPvtLtd/chatview/pull/190) Move
  currentUser into ChatController from ChatView widget and rename chatUsers to otherUsers
* **Feat**: [184](https://github.com/SimformSolutionsPvtLtd/chatview/pull/184) Added reply
  suggestions functionality
* **Feat**: [157](https://github.com/SimformSolutionsPvtLtd/chatview/pull/157) Added onTap
  of reacted user from reacted user list.
* **Feat**: [156](https://github.com/SimformSolutionsPvtLtd/chatview/pull/156) Added
  default avatar, error builder for asset, network and base64 profile image and
  cached_network_image for network images.
* **Feat**: [121](https://github.com/SimformSolutionsPvtLtd/chatview/pull/121) Added support
  for configuring the audio recording quality.
* **Feat**: [93](https://github.com/SimformSolutionsPvtLtd/chatview/issues/93) Added support
  that provide date pattern to change chat separation.
* **Fix**: [200](https://github.com/SimformSolutionsPvtLtd/chatview/pull/200) ChatView
  iOS Padding Issue Fix
* **Fix**: [139](https://github.com/SimformSolutionsPvtLtd/chatview/issues/139) Added
  support to customize view for the reply of any message.
* **Fix**: [174](https://github.com/SimformSolutionsPvtLtd/chatview/issues/174) Fix wrong
  username shown while replying to any messages.
* **Fix**: [134](https://github.com/SimformSolutionsPvtLtd/chatview/issues/134) Added a
  reply message view for custom message type.
* **Fix**: [137](https://github.com/SimformSolutionsPvtLtd/chatview/issues/137) Added
  support for cancel voice recording and field to provide cancel record icon.
* **Fix**: [142](https://github.com/SimformSolutionsPvtLtd/chatview/issues/142) Added field
  to provide base64 string data for profile picture.
* **Fix**: [161](https://github.com/SimformSolutionsPvtLtd/chatview/pull/161) Added field
  to set top padding of chat text field.
* **Fix**: [165](https://github.com/SimformSolutionsPvtLtd/chatview/issues/165) Fix issue of
  user reaction callback provides incorrect message object when user react on any message with
  double or from reaction sheet.
* **Fix**: [164](https://github.com/SimformSolutionsPvtLtd/chatview/issues/164) Add flag to
  enable/disable chat text field.
* **Fix**: [131](https://github.com/SimformSolutionsPvtLtd/chatview/issues/131) Fix
  unsupported operation while running on the web.
* **Fix**: [160](https://github.com/SimformSolutionsPvtLtd/chatview/pull/160) Added
  configuration for emoji picker sheet.
* **Fix**: [130](https://github.com/SimformSolutionsPvtLtd/chatview/issues/130) Added report
  button for receiver message and update onMoreTap, onReportTap callback.
* **Fix**: [126](https://github.com/SimformSolutionsPvtLtd/chatview/issues/126) Added flag
  to hide user name in chat.
* **Fix**: [182](https://github.com/SimformSolutionsPvtLtd/chatview/issues/182) Fix
  send message not working when user start texting after newLine.
* **Fix**: [191](https://github.com/SimformSolutionsPvtLtd/chatview/pull/191) Fix
  error when using `BuildContext` or `State` extensions when not mounted.
* **Fix**: [192](https://github.com/SimformSolutionsPvtLtd/chatview/pull/192) Fix
  send to closed socket or animate on `ScrollController` without clients.
* **Fix**: [194](https://github.com/SimformSolutionsPvtLtd/chatview/pull/194) Dispose
  all `ValueNotifier`s and `ScrollController`s in `ChatController`.
* **chore**: [168](https://github.com/SimformSolutionsPvtLtd/chatview/pull/168) Update
  intl to version 0.19.0.

## [1.3.1]

* **Feat**: [105](https://github.com/SimformSolutionsPvtLtd/chatview/pull/105) Allow user
  to get callback when image is picked so user can perform operation like crop. Allow user to pass
  configuration like height, width, image quality and preferredCameraDevice.
* **Fix**: [95](https://github.com/SimformSolutionsPvtLtd/chatview/issues/95) Fix issue of
  chat is added to bottom while `loadMoreData` callback.
* **Fix**: [109](https://github.com/SimformSolutionsPvtLtd/chatview/issues/109) Added
  support for the hiding/Un-hiding gallery and camera buttons

## [1.3.0]

* **Feat**: [71](https://github.com/SimformSolutionsPvtLtd/chatview/pull/71) Added Callback
  when a user starts/stops composing typing a message.
* **Fix**: [78](https://github.com/SimformSolutionsPvtLtd/chatview/pull/78) Fix issue of
  unmodifiable list.
* **Feat**: [76](https://github.com/SimformSolutionsPvtLtd/chatview/pull/76) Message
  Receipts.
* **Fix**: [81](https://github.com/SimformSolutionsPvtLtd/chatview/pull/81) Fix issue of
  TypingIndicator Rebuilding ChatView.
* **Fix**: [94](https://github.com/SimformSolutionsPvtLtd/chatview/pull/94) Fixed deprecated
  `showRecentsTab` property with new `recentTabBehavior`.
* Support for latest flutter version `3.10.5`.
* Update dependencies `http` to version `1.1.0` and `image_picker` to version
  range `'>=0.8.9 <2.0.0'`.

## [1.2.1]

* **Fix**: [60](https://github.com/SimformSolutionsPvtLtd/chatview/issues/60) Fix image from
  file is not loaded.
* **Fix**: [61](https://github.com/SimformSolutionsPvtLtd/chatview/issues/61) Fix issue of
  audio message is not working.
* **Feat**: [65](https://github.com/SimformSolutionsPvtLtd/chatview/issues/65) Add callback
  when user react on message.

## [1.2.0+1]

* **Feat**: [42](https://github.com/SimformSolutionsPvtLtd/chatview/issues/42) Ability to
  get callback on tap of profile circle avatar.
* **Breaking**: Add `messageType` in `onSendTap` callback for encountering messages.
* **Breaking**: Remove `onRecordingComplete` and you can get Recorded audio in `onSendTap` callback
  with `messageType`.
* **Breaking**: Remove `onImageSelected` from `ImagePickerIconsConfiguration` and can get selected
  image in `onSendTap` callback with `messageType`.
* **Feat**: [49](https://github.com/SimformSolutionsPvtLtd/chatview/issues/49)
  Add `onUrlDetect`
  callback for opening urls.
* **Feat**: [51](https://github.com/SimformSolutionsPvtLtd/chatview/issues/51) Ability to
  get callback on long press of profile circle avatar.

## [1.1.0]

* **Feat**: [37](https://github.com/SimformSolutionsPvtLtd/chatview/issues/37) Ability to
  enable or disable specific features.
* **Feat**: [34](https://github.com/SimformSolutionsPvtLtd/chatview/issues/34) Ability to
  add voice message.
* **Breaking**: Remove `onEmojiTap` from `ReactionPopupConfiguration`, it can be handled internally.
* **Breaking**: Remove `horizontalDragToShowMessageTime` from `ChatBackgroundConfiguration` and
  add `enableSwipeToSeeTime` parameter with same feature in `FeatureActiveConfig`.
* **Breaking**: Remove `showReceiverProfileCircle` and add `enableOtherUserProfileAvatar` parameter
  with same feature in `FeatureActiveConfig`.
*
    * **Breaking**: Move `enablePagination` parameter from `ChatView` to `FeatureActiveConfig`.

## [1.0.1]

* **Fix**: [32](https://github.com/SimformSolutionsPvtLtd/chatview/issues/32) Fix issue of
  while replying to image it highlights the link instead of the image.
* **Fix**: [35](https://github.com/SimformSolutionsPvtLtd/chatview/issues/35) Fix issue of
  removing reaction which is reacted accidentally.

## [1.0.0+1]

* **Breaking**: Remove `sender` and `receiver` from `ChatView`.
* **Breaking**: Add `currentUser` to chat view, which represent the sender.
* **Breaking**: Replace `title` and `titleTextStyle` with `chatTitle` and `chatTitleTextStyle`
  respectively in `ChatViewAppBar`
* **Breaking**: Add `profilePhoto` in `ChatUser` to show profile picture of sender.
* **Breaking**: Add `chatUsers` in `ChatController`.
* **Breaking**: Add `chatViewState` in `ChatView`.
* **Breaking**: Change type of `reaction` to `Reaction` in `Message`.
* [#8](https://github.com/SimformSolutionsPvtLtd/chatview/issues/8) Implement loading, error
  and no message UIs.
* [#13](https://github.com/SimformSolutionsPvtLtd/chatview/issues/13) Implement group chat
  and multiple reaction support.
* [#22](https://github.com/SimformSolutionsPvtLtd/chatview/issues/22) Add `TextInputType`
  for `TextField`.
* [#24](https://github.com/SimformSolutionsPvtLtd/chatview/issues/24)
  Add `MessageType.custom` for custom messages.
* **FEAT**: Auto scroll to replied message.

## [0.0.3]

* [#7](https://github.com/SimformSolutionsPvtLtd/chatview/issues/7) Add
  image-picker.

## [0.0.2]

* Fixed [#10](https://github.com/SimformSolutionsPvtLtd/chatview/issues/10) - emoji and
  text.

## [0.0.1]

* Initial release.


