## 4.0.0

* **Feat**: [470](https://github.com/SimformSolutionsPvtLtd/chatview/pull/470) :sparkles: Add AI coding-agent skills `chatview-chat-screen`, `chatview-chat-list` and `chatview-migration` in `skills/`. Install them in your app with [`dart run skills@ get`](https://dart.dev/tools/pub/package-skills).
* **Feat**: [454](https://github.com/SimformSolutionsPvtLtd/chatview/pull/454) :sparkles: Add configurable image fit option for AdaptiveImage widget
* **Feat**: [457](https://github.com/SimformSolutionsPvtLtd/chatview/pull/457) :sparkles: Add `errorBuilder` to `ImageMessageConfig`
* **Fix**: [458](https://github.com/SimformSolutionsPvtLtd/chatview/pull/458) Enhance text field action animations for improved UX
* **Refactor**: [455](https://github.com/SimformSolutionsPvtLtd/chatview/pull/455) Rework sending receipt animation with different transition
* **Fix**: [463](https://github.com/SimformSolutionsPvtLtd/chatview/pull/463) Implement "Seen" receipt reveal animation with fade, slide, and expand effects
* **Fix**: [472](https://github.com/SimformSolutionsPvtLtd/chatview/pull/472) Stop the reply-tap scroll and highlight from running after the chat screen is closed
* **Perf**: [467](https://github.com/SimformSolutionsPvtLtd/chatview/pull/467) :zap: Swipe-to-see-time now follows the finger and the message time fades in with the swipe. The reveal distance is now a fixed 120 px (was 0.2 × bubble width), and `MessageTimeConfig.animationCurve` now applies only to the snap-back. Only the bubbles rebuild on swipe frames, not the whole message list.
* **Fix**: [468](https://github.com/SimformSolutionsPvtLtd/chatview/pull/468) :bug: Fix use-after-dispose errors and listener leaks: the reply jump is async-safe, the text field registers its listener once, follows a swapped controller and no longer reports typing when only the cursor moves, the scroll-to-bottom button and voice messages clean up on dispose, and typing no longer scrolls the list to the bottom on every rebuild.
* **Feat**: [468](https://github.com/SimformSolutionsPvtLtd/chatview/pull/468) :sparkles: Add `onReplyTargetNotFound` to `RepliedMessageConfig`, called with the message id when a tapped reply's original message cannot be found after `loadOldReplyMessage` completes. Without it, a reply target that cannot be found is now only logged in debug builds instead of thrown.
* **Perf**: [468](https://github.com/SimformSolutionsPvtLtd/chatview/pull/468) :zap: Read the screen size with `MediaQuery.sizeOf` (via `context.screenSize`) so widgets rebuild only when the size changes, not on every `MediaQuery` change.
* **Fix**: [469](https://github.com/SimformSolutionsPvtLtd/chatview/pull/469) :bug: The reaction pop-up and the list padding now survive host rebuilds, and the padding follows the text field while typing. The config inherited widgets only notify dependents when a config instance changes, and `ChatView` still notifies them when its controller is swapped.
* **Fix**: [469](https://github.com/SimformSolutionsPvtLtd/chatview/pull/469) :bug: The text field's default text colour is now chosen from its background, so typed text is no longer white on a white field.
* **Feat**: [473](https://github.com/SimformSolutionsPvtLtd/chatview/pull/473) :sparkles: Add `leadingActionsAlignment` and `trailingActionsAlignment` to `TextFieldConfig` to choose where text field actions sit when the field grows to several lines.
* **Perf**: [474](https://github.com/SimformSolutionsPvtLtd/chatview/pull/474) :zap: Emoji detection now checks a constant set instead of decoding a JSON dataset, and stops at the first non-emoji character. A message's URLs are found once, and the last message time reuses cached date formats.
* **Fix**: [474](https://github.com/SimformSolutionsPvtLtd/chatview/pull/474) :bug: A message that is only an emoji with a variation selector (such as `❤️`), a flag or a keycap is now shown as a bare emoji outside the bubble, like other emojis. Empty text is no longer treated as an emoji. Only emojis in the bundled set count, so skin-tone variants and newer emojis still show inside the bubble.
* **Perf**: [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475) :zap: The reaction pop-up, reaction chips, swipe-to-reply and the reply preview rebuild far less per frame. The pop-up background is built once, the reply bar is drawn with a border, and received reaction chips skip size measuring.
* **Fix**: [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475) :bug: The reply title no longer reads "Replied by null" for an unknown user, and the reply preview above the text field shows the name of the user you are replying to instead of the previous one.
* **Fix**: [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475) :bug: The reaction chip is re-measured on rotation.
* **Fix**: [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475) :bug: Both reaction pop-up styles (glass and plain) follow `ReactionPopupConfig.maxWidth`, and the glass border now follows the glass box exactly. The reactions bottom sheet has a lighter shadow, and the reply preview image is cached on disk.
* **Feat**: [475](https://github.com/SimformSolutionsPvtLtd/chatview/pull/475) :sparkles: Add `moreReactions` to `ChatViewLocale`, the accessibility label of the reaction pop-up's "+" button.
* **Fix**: [476](https://github.com/SimformSolutionsPvtLtd/chatview/pull/476) :bug: An image message without `onTap` now lets the tap reach the message list like a text message, and the reaction chip on a custom message hangs below it without being clipped.
* **Fix**: [476](https://github.com/SimformSolutionsPvtLtd/chatview/pull/476) :bug: Link text now follows the system font size and can be selected when text selection is enabled, like other text. A custom message whose text is only emoji now uses `customMessageBuilder` instead of being shown as a bare emoji. A double-tap recognizer is only added when `onDoubleTap` is set, so taps are no longer delayed by about 300 ms.
* **Perf**: [476](https://github.com/SimformSolutionsPvtLtd/chatview/pull/476) :zap: The message view and chat bubble are split into smaller widgets. The long-press scale animation reuses its child instead of rebuilding the bubble on every frame, text and link messages cache their parsed URLs and link spans, and the seen label's transition builder is created once.
* **Fix**: [477](https://github.com/SimformSolutionsPvtLtd/chatview/pull/477) :bug: Fix the message list: scroll notifications bubble up to the host, the pagination loader no longer needs a `Scaffold`, the footer stays mounted when the newest message is deleted, an Android back swipe no longer reveals the message time, and an error thrown by `messageSorter` is reported instead of leaving the loader up.
* **Perf**: [477](https://github.com/SimformSolutionsPvtLtd/chatview/pull/477) :zap: The message list sorts messages and finds date separators once per stream event, keys items by message id, shows messages on the first frame, and opening the reaction pop-up or typing no longer rebuilds the list. Swipe-to-see-time moves into its own `SwipeToSeeTime` widget. Messages with equal timestamps keep their order, a new `messageSorter` passed on a host rebuild no longer remounts the list, and a bubble updates when its sender is replaced with `updateOtherUser`.
* **Perf**: [478](https://github.com/SimformSolutionsPvtLtd/chatview/pull/478) :zap: Highlighting a replied message now rebuilds only the message gaining the highlight and the one losing it, instead of every visible bubble.
* **Perf**: [479](https://github.com/SimformSolutionsPvtLtd/chatview/pull/479) :zap: The typing indicator repaints only its dots and starts no tickers for a custom indicator, and the suggestion list builds its items once instead of on every animation frame.
* **Fix**: [479](https://github.com/SimformSolutionsPvtLtd/chatview/pull/479) :bug: Fix animation listener leaks in the chat list and the sending indicator and make the reply suggestion list react when `replySuggestionsConfig` changes (a config built inline in the host's `build` now rebuilds the suggestion items on every host rebuild; keep it in a field to avoid that). A custom typing indicator now shrinks away when it hides; before, the default dots briefly showed in its place. Switching between a custom typing indicator and the default dots while the indicator is showing no longer leaves the dots frozen or animating in the background.
* **Refactor**: [480](https://github.com/SimformSolutionsPvtLtd/chatview/pull/480) :recycle: Use `defaultTargetPlatform` instead of `dart:io`'s `Platform` for platform checks, and `MediaQuery.paddingOf` in the app bar, so these widgets work on web and rebuild less.
* **Fix**: [480](https://github.com/SimformSolutionsPvtLtd/chatview/pull/480) :bug: `TextFieldActionButton` is now disabled when it has no `onPressed`, instead of being an enabled button that does nothing. The default camera and gallery buttons are enabled when no `textFieldConfig` is given or its `enabled` is not set, like the send and microphone buttons; before, they did nothing. Tapping the message list on mobile now unfocuses whatever has primary focus, not only fields in the chat's own focus scope.
* **Fix**: [481](https://github.com/SimformSolutionsPvtLtd/chatview/pull/481) :bug: The Edit option shows only when `ChatView.onEditTap` or `MessageActionsPopupConfig.onEditTap` is set, and the Unsend option only when `MessageActionsPopupConfig.onUnsendTap` is set. **Note:** Unsend used to show on every sent message; set `onUnsendTap` to keep it. If an edit can't be saved, the typed text is kept. Closing the chat while a voice message is recording, or about to start recording, stops it and deletes the recording. On web, pressing Enter to confirm text typed with a language keyboard (such as Chinese or Japanese) no longer sends the message.
* **Fix**: [481](https://github.com/SimformSolutionsPvtLtd/chatview/pull/481) :bug: The "+" menu stays in place when the keyboard or orientation changes, shows every option, opens and closes smoothly and no longer leaves an overlay behind when the screen closes.
* **Fix**: [482](https://github.com/SimformSolutionsPvtLtd/chatview/pull/482) :bug: A user without a profile photo, or with an empty one, now shows the default avatar instead of an empty box. Its type is read from `defaultAvatarImage`: an http(s) URL loads from the network, a `data:image` URI from memory, anything else as an asset, so every user without a photo loads `defaultAvatarImage`, by default a remote URL. A base64 profile photo may also be a `data:image` URI. In `ChatViewAppBar`, pass `null` to hide the avatar; an empty `profilePicture` shows the default avatar.
* **Fix**: [482](https://github.com/SimformSolutionsPvtLtd/chatview/pull/482) :bug: Date separators are judged on the local calendar day, also across daylight-saving changes, and only the previous day reads "Yesterday" (a future date used to as well). Message times and the "Seen" label are shown in local time too, so a bubble agrees with its separator.
* **Breaking**: [487](https://github.com/SimformSolutionsPvtLtd/chatview/pull/487) :arrow_up: The minimum Dart SDK is now 3.13 and the minimum Flutter is 3.47 (was Dart 3.4). Apps on an older Flutter must upgrade before updating chatview.
* **Chore**: [488](https://github.com/SimformSolutionsPvtLtd/chatview/pull/488) :arrow_up: Update `audio_waveforms` to 3.0.1. Voice recording and playback need iOS 13 or newer and macOS 10.15 or newer. Android voice message waveforms are drawn about 1.4× taller, so lower `scaleFactor` in `PlayerWaveStyle` if you raised it to compensate.
* **Chore**: [489](https://github.com/SimformSolutionsPvtLtd/chatview/pull/489) :arrow_up: Update `cached_network_image` to 4.x, `emoji_picker_flutter` to 4.5.4, `image_picker` to 1.2.4, `intl` to 0.20.3 and `url_launcher` to 6.3.3.
* **Breaking**: [490](https://github.com/SimformSolutionsPvtLtd/chatview/pull/490) :recycle: Use the `material_ui` and `cupertino_ui` packages instead of the `flutter/material.dart` and `flutter/cupertino.dart` imports deprecated in Flutter 3.47. chatview now depends on `material_ui` ^1.0.0 and `cupertino_ui` ^1.0.0, and the Material types in its API, such as `InputDecoration`, `ButtonStyle` and `TextSelectionThemeData`, come from `material_ui`. Apps that pass these types to chatview must import `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`.
* **Fix**: [494](https://github.com/SimformSolutionsPvtLtd/chatview/pull/494) :bug: The emoji picker sheet no longer throws "No MaterialLocalizations found" in an app that uses the `material_ui` `MaterialApp`, and a link preview no longer throws "No Material widget found" under a `material_ui` `Scaffold`.
* **Chore**: [492](https://github.com/SimformSolutionsPvtLtd/chatview/pull/492) :arrow_up: Update `chatview_utils` to 4.0.0.
* **Feat**: [495](https://github.com/SimformSolutionsPvtLtd/chatview/pull/495) :sparkles: Voice messages can be recorded and played on macOS. Add `NSMicrophoneUsageDescription` to `Info.plist` and the `com.apple.security.device.audio-input` entitlement to the app.
* **Chore**: [496](https://github.com/SimformSolutionsPvtLtd/chatview/pull/496) :arrow_up: The example app's Android project now uses Gradle 9.5.0, Android Gradle plugin 9.3.1, Kotlin 2.4.20 declared in `settings.gradle`, and compile SDK 36, so it builds with Flutter 3.47 and newer.
* **Fix**: [428](https://github.com/SimformSolutionsPvtLtd/chatview/pull/428) :bug: `replyMessageBuilder` now also shows above a custom text field (`sendMessageBuilder`); before, it was ignored there. Without `replyMessageBuilder`, no preview is drawn above a custom text field. **Note:** if you set both, the preview now appears. Remove any reply banner your text field draws itself, and any bottom margin or padding added to fit the built-in text field.
* **Feat**: [430](https://github.com/SimformSolutionsPvtLtd/chatview/pull/430) :sparkles: Add `ChatView.handleImageSelection(context, imagePath)`, so your own camera or gallery buttons can add a picked image to the preview when `shouldSendImageWithText` is true. The image is sent with the next text message. If your button already sends the image itself, remove that code or the image is sent twice. Without the flag it sends the image right away through `onSendTap`, and with `sendMessageBuilder` it does nothing.
* **Fix**: [430](https://github.com/SimformSolutionsPvtLtd/chatview/pull/430) :bug: Sending an image while replying now closes the reply preview. With `shouldSendImageWithText`, every image and the caption keep the reply, not only the first image.
* **Refactor**: [499](https://github.com/SimformSolutionsPvtLtd/chatview/pull/499) :recycle: `dart:io` is no longer imported, so the package builds for Wasm. Local images and files go through a conditional import, and a locally stored image on web is loaded as a network image.
* **Perf**: [500](https://github.com/SimformSolutionsPvtLtd/chatview/pull/500) :zap: The "+" menu uses `OverlayPortal`, and the message time fades with `FadeTransition` instead of `Opacity`.
* **Feat**: [500](https://github.com/SimformSolutionsPvtLtd/chatview/pull/500) :sparkles: Add `menuBackgroundColor` to `OverlayActionButton` to set the "+" menu's background. It stays white by default.
* **Breaking**: [501](https://github.com/SimformSolutionsPvtLtd/chatview/pull/501) :recycle: The chat list's context menu on web and desktop uses `MenuAnchor`, so it can be used with the arrow keys and Escape, and it closes when you click outside it or tap a custom action. `popupMenuTheme` no longer styles it and it is a little more compact by default; style it with `menuTheme` and `menuButtonTheme` instead.
* **Feat**: [502](https://github.com/SimformSolutionsPvtLtd/chatview/pull/502) :sparkles: Add `couldNotLoadImage` to `ChatViewLocale`, shown in place of an image that failed to load.
* **Feat**: [502](https://github.com/SimformSolutionsPvtLtd/chatview/pull/502) :sparkles: `ChatView` and `ChatList` use the added locale (`PackageStrings.addLocaleObject`) that matches the app's locale, or English when none matches, until `PackageStrings.setLocale` is called. **Note:** an app that adds a locale without calling `setLocale` now switches to it on devices in that locale. The locale is shared by the whole app, so chats under different locales overwrite each other.
* **Refactor**: [503](https://github.com/SimformSolutionsPvtLtd/chatview/pull/503) :recycle: `ChatView` shares its state with its widgets through one internal provider that also carries the current `ChatViewLocale`, so messages, reactions and status labels update when the app's locale changes.
* **Breaking**: [504](https://github.com/SimformSolutionsPvtLtd/chatview/pull/504) :recycle: `EditMessageView` and `EditMessageViewState` are no longer exported. The built-in message input still shows the editing header; a custom `sendMessageBuilder` shows its own. `ChatView.getReplyMessage` returns an empty `ReplyMessage` instead of `null` when the text field is off.
* **Perf**: [505](https://github.com/SimformSolutionsPvtLtd/chatview/pull/505) :zap: `ChatView` lays out the message list and the text field with `CustomMultiChildLayout`, so the list's bottom padding follows the text field's height in the same frame instead of one frame later.
* **Breaking**: [506](https://github.com/SimformSolutionsPvtLtd/chatview/pull/506) :recycle: Rename the configuration classes and move them into feature folders, one class per file. The `…Configuration` classes now end in `…Config`, `FeatureActiveConfig` is now `ChatViewFeatures`, `ReplyPopupConfiguration` is now `MessageActionsPopupConfig`, `SendMessageConfiguration` is now `MessageInputConfig`, `ProfileCircleConfiguration` is now `MessageAvatarConfig`, `ChatBubble` is now `ChatBubbleStyle`, `OverlayActionWidget` is now `PlusMenuAction`, and `ListTileConfig` and `ListStateConfig` are now `ChatTileConfig` and `ChatListStateConfig`. `ChatView.featureActiveConfig`, `sendMessageConfig`, `profileCircleConfig`, `typeIndicatorConfig` and `replyPopupConfig` are now `features`, `messageInputConfig`, `avatarConfig`, `typingIndicatorConfig` and `messageActionsPopupConfig`, and fields such as `inComingChatBubbleConfig`, `repliedMsgAutoScrollConfig` and the reaction configs' `profileCircleRadius` and `profileCirclePadding` are renamed too. See the 4.0.0 migration guide in the documentation.
* **Breaking**: [507](https://github.com/SimformSolutionsPvtLtd/chatview/pull/507) :recycle: Group the message list and message input settings into their own configurations. The order, sorting, date separators, loading widget and swipe-to-see time move from `ChatBackgroundConfig` to the new `ChatView.messageListConfig` (`MessageListConfig` with `MessageTimeConfig`). `MessageInputConfig` groups its flat fields into `SendButtonConfig`, `ReplyPreviewConfig` and `SelectedImagesConfig`, renames `textFieldBackgroundColor` to `backgroundColor`, moves `cancelRecordConfig` into `VoiceRecordingConfig` and drops `editLabel` in favour of `ChatViewLocale.editing`. The grouping threshold, spacing and corner radius move from `ChatViewFeatures` to `ChatBubbleConfig.messageGroupingConfig` (`MessageGroupingConfig`), with the threshold now a `Duration`. `StatusIconConfig` replaces `MuteIconConfig` and `PinIconConfig`, with `icon` in place of `widget`. See the 4.0.0 migration guide in the documentation.
* **Fix**: [515](https://github.com/SimformSolutionsPvtLtd/chatview/pull/515) :bug: The reply preview and the editing header stay visible when the built-in text field grows to several lines. The reply preview and the selected images now show together, and the image row uses `MessageInputConfig.backgroundColor`. On a short screen the previews scroll above the text field. Above a custom text field, a `replyMessageBuilder` preview takes up to half of the chat area and scrolls when it is taller. **Note:** remove any bottom margin or padding a custom `replyMessageBuilder` or `SelectedImagesConfig.builder` added to clear the built-in text field, and any extra `SelectedImagesConfig.height` added for the same reason, or an empty gap shows. See the 4.0.0 migration guide in the documentation.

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


