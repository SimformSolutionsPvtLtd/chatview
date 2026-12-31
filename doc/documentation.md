# Overview

ChatView is a Flutter package that allows you to integrate a highly customizable chat UI in your
Flutter applications with [Flexible Backend Integration](https://pub.dev/packages/chatview_connect).

## Preview

| ChatList                                                                                                         | ChatView                                                                                                         |
|------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------|
| ![ChatList_Preview](https://raw.githubusercontent.com/SimformSolutionsPvtLtd/chatview/main/preview/chatlist.gif) | ![ChatView Preview](https://raw.githubusercontent.com/SimformSolutionsPvtLtd/chatview/main/preview/chatview.gif) |

## Features

### ChatList:

- Smooth animations for adding, removing, and pinning chats
- Pagination support for large chat histories
- Search functionality by name or other criteria
- Long press menu with options like pin and mute
- User online status indicators
- Typing indicators for active users
- Unread message count badges
- Header and Footer support for additional widgets
- Highly customizable UI components with Internationalization support
- Plug-and-play backend support using [chatview_connect](https://pub.dev/packages/chatview_connect)

### ChatView:

- One-on-one and group chat support
- Message reactions with emoji
- Reply to messages functionality
- Link preview
- Voice messages
- Image sharing
- Message styling
- Typing indicators
- Reply suggestions
- Two-way pagination with lazy loading
- Message grouping for consecutive messages from the same sender
- Connect ChatView to any backend
  using [chatview_connect](https://pub.dev/packages/chatview_connect)
- And a wide range of configuration options to customize your chat.
- Internationalization support

For a live web demo, visit [Chat View Example](https://simformsolutionspvtltd.github.io/chatview/).

## Compatibility with [chatview_connect](https://pub.dev/packages/chatview_connect)

| chatview version | [chatview_connect](https://pub.dev/packages/chatview_connect) version |
|------------------|-----------------------------------------------------------------------|
| `>=2.4.1 <3.0.0` | `0.0.1`                                                               |
| `3.0.0`          | `3.0.0`                                                               |
| `>=3.1.0 <4.0.0` | Not supported                                                         |
| `>=4.0.0 <5.0.0` | `4.0.0`                                                               |

## Compatible Message Types

|  Message Types  | Android | iOS | MacOS | Web | Linux | Windows |
|:---------------:|:-------:|:---:|:-----:|:---:|:-----:|:-------:|
|  Text messages  |   ✔️    | ✔️  |  ✔️   | ✔️  |  ✔️   |   ✔️    |
| Image messages  |   ✔️    | ✔️  |  ✔️   | ✔️  |  ✔️   |   ✔️    |
| Voice messages  |   ✔️    | ✔️  |  ✔️   |  ❌  |   ❌   |    ❌    |
| Custom messages |   ✔️    | ✔️  |  ✔️   | ✔️  |  ✔️   |   ✔️    |


# Installation

## Adding the dependency

1. Add the package dependency to your `pubspec.yaml` file:

```yaml
dependencies:
  chatview: <latest-version>
```

You can find the latest version on [pub.dev](https://pub.dev/packages/chatview) under the 'Installing' tab.

2. Import the package in your Dart code:

```dart
import 'package:chatview/chatview.dart';
```

## Platform-specific configurations

### For Image Picker

#### iOS
Add the following keys to your _Info.plist_ file, located in `<project root>/ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Used to demonstrate image picker plugin</string>
<key>NSMicrophoneUsageDescription</key>
<string>Used to capture audio for image picker plugin</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Used to demonstrate image picker plugin</string>
```

### For Voice Messages

#### iOS
* Add this row in `ios/Runner/Info.plist`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app requires Mic permission.</string>
```

* This plugin requires iOS 15.0 or higher. Add this line in `Podfile`:
```ruby
platform :ios, '15.0'
```

#### Android
* Change the minimum Android SDK version to 24 (or higher) in your `android/app/build.gradle` file:
```gradle
minSdkVersion 24
```

* Add RECORD_AUDIO permission in `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
```

#### macOS
* Add this row in `macos/Runner/Info.plist`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app requires Mic permission.</string>
```

* Add the microphone entitlement in `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements`:
```xml
<key>com.apple.security.device.audio-input</key>
<true/>
```

* This plugin requires macOS 12.0 or higher. Add this line in `Podfile`:
```ruby
platform :osx, '12.0'
```

# ChatList - Basic Usage

Here's how to integrate ChatList into your Flutter application with minimal setup:

## Step 1: Create a ChatList Controller

```dart
ChatListController chatListController = ChatListController(
  initialChatList: chatList,
  scrollController: ScrollController(),
);
```

## Step 2: Add the ChatList Widget

```dart
ChatList(
  controller: chatListController,
  appbar: const ChatListAppBar(
    titleText: 'ChatList Demo',
  ),
  menuConfig: ChatMenuConfig(
    deleteCallback: (chat) => chatListController.removeChat(chat.id),
    muteStatusCallback: (result) => chatListController.updateChat(
      result.chat.id,
      (previousChat) => previousChat.copyWith(
        settings: previousChat.settings.copyWith(
          muteStatus: result.status,
        ),
      ),
    ),
    pinStatusCallback: (result) => chatListController.updateChat(
      result.chat.id,
      (previousChat) => previousChat.copyWith(
        settings: previousChat.settings.copyWith(
          pinStatus: result.status,
        ),
      ),
    ),
  ),
  tileConfig: ChatTileConfig(
    onTap: (chat) {
      // Handle chat tile tap
    },
  ),
)
```

## Step 3: Define Chat List

Define your initial chat list:

```dart

List<ChatListItem> chatList = [
  ChatListItem(
    id: '2',
    name: 'Simform',
    unreadCount: 2,
    lastMessage: Message(
      id: '12',
      sentBy: '2',
      message: "🤩🤩",
      createdAt: DateTime.now(),
      status: MessageStatus.delivered,
    ),
    settings: ChatSettings(
      pinTime: DateTime.now(),
      pinStatus: PinStatus.pinned,
    ),
  ),
  ChatListItem(
    id: '1',
    name: 'Flutter',
    userActiveStatus: UserActiveStatus.online,
    typingUsers: {const ChatUser(id: '1', name: 'Simform')},
  ),
];
```

# ChatList - Advanced Usage

ChatList offers extensive customization options to tailor the chat list UI to your specific needs.

## Adding Custom Appbar

```dart
ChatList(
  // ...
  appbar: ChatListAppBar(
    titleText: 'ChatList Demo',
    centerTitle: false,
    actions: [
      IconButton(
        icon: const Icon(Icons.search),
        onPressed: () {
          // Handle search action
        },
      ),
    ],
  ),
  // ...
)
```

## Adding Search Functionality

```dart
ChatList(
  // ...
  searchConfig: SearchConfig(
     textEditingController: TextEditingController(),
     debounceDuration: const Duration(milliseconds: 300),
     onSearch: (value) async {
       if (value.isEmpty) {
         return null;
       }
       final list = chatListController?.chatListMap.values
           .where((chat) =>
               chat.name.toLowerCase().contains(value.toLowerCase()))
           .toList();
       return list;
     },
     border: const OutlineInputBorder(
       borderRadius: BorderRadius.all(Radius.circular(10)),
     )
  ),
  // ...
)
```

## Adding Custom Header

```dart
ChatList(
  /// ...
  header: SizedBox(
   height: 60,
   child: ListView(
     padding: const EdgeInsetsGeometry.all(12),
     scrollDirection: Axis.horizontal,
     children: [
       FilterChip.elevated(
         backgroundColor: Colors.grey.shade200,
         label: Text(
             'All Chats (${chatListController.chatListMap.length})'),
         onSelected: (bool value) => chatListController.clearSearch(),
       ),
       const SizedBox(width: 12),
       FilterChip.elevated(
         backgroundColor: Colors.grey.shade200,
         label: const Text('Pinned Chats'),
         onSelected: (bool value) {
           chatListController.setSearchChats(
             chatListController.chatListMap.values
                     .where((e) => e.settings.pinStatus.isPinned)
                     .toList(),
           );
         },
       ),
       const SizedBox(width: 12),
       FilterChip.elevated(
         backgroundColor: Colors.grey.shade200,
         label: const Text('Unread Chats'),
         onSelected: (bool value) {
           chatListController.setSearchChats(
             chatListController.chatListMap.values
                     .where((e) => (e.unreadCount ?? 0) > 0)
                     .toList(),
           );
         },
       ),
     ],
   ),
  ),
  // ...
)
```

## Adding Custom Actions in Menu

On Android and iOS, close the menu with `Navigator.pop`. On web and desktop the menu closes itself, so
calling `Navigator.pop` there closes the screen instead. `kIsWeb` and `defaultTargetPlatform` come from
`package:flutter/foundation.dart`.

```dart
ChatList(
  // ...
  menuConfig: ChatMenuConfig(
    actions: (chat) => [
      CupertinoContextMenuAction(
        trailingIcon: Icons.favorite_outline_rounded,
        child: const Text(
          'Add to Favorite',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onPressed: () {
          Future.delayed(
            const Duration(milliseconds: 800),
            () {
              // YOUR CODE HERE
            },
          );
          final isMobile = defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS;
          if (!kIsWeb && isMobile) Navigator.pop(context);
        },
      ),
    ],
    deleteCallback: (chat) => chatListController.removeChat(chat.id),
    muteStatusCallback: (result) => chatListController.updateChat(
      result.chat.id,
      (previousChat) => previousChat.copyWith(
        settings: previousChat.settings.copyWith(
          muteStatus: result.status,
        ),
      ),
    ),
    pinStatusCallback: (result) => chatListController.updateChat(
      result.chat.id,
      (previousChat) => previousChat.copyWith(
        settings: previousChat.settings.copyWith(
          pinStatus: result.status,
        ),
      ),
    ),
    // ...
  ),
  // ...
)
```

## Chat Tile Configuration

```dart
ChatList(
  // ...
  tileConfig: ChatTileConfig(
    // ...
    onTap: (chat) {
      // Handle chat tile tap
    },
    // Custom padding for chat tile
    padding: const EdgeInsets.all(12),
    middleWidgetPadding: const EdgeInsets.symmetric(horizontal: 12),
    // Custom text styles for chat tile
    lastMessageTextStyle: const TextStyle(color: Colors.red),
    userNameTextStyle: const TextStyle(fontWeight: FontWeight.bold),
    // Custom builders for various parts of the chat tile
    trailingBuilder: (chat) => const Placeholder(fallbackWidth: 40, fallbackHeight: 40),
    userNameBuilder: (chat) => const Placeholder(fallbackHeight: 20),
    lastMessageTileBuilder: (message) => const Placeholder(fallbackHeight: 20),
    // ...
  ),
  // ...
)
```

## Typing Indicator Configuration

```dart
ChatList(
  // ...
  tileConfig: ChatTileConfig(
    // ...
    typingStatusConfig: TypingStatusConfig(
      // ...
      suffix: '.....',
      showUserNames: true,
      textBuilder: (chat) => 'typing...',
      widgetBuilder: (chat) => Placeholder(fallbackHeight: 12),
    ),
    // ...
  ),
  // ...
)
```

## Last Message Time Configuration

```dart
ChatList(
  // ...
  tileConfig: ChatTileConfig(
    // ...
    timeConfig: LastMessageTimeConfig(
      // Specify to format dates older than yesterday
      dateFormatPattern: 'MMM dd, yyyy',
      spaceBetweenTimeAndUnreadCount: 8,
      timeBuilder: (time) => Placeholder(fallbackHeight: 20, fallbackWidth: 20),
    ),
    // ...
  ),
  // ...
)
```

## Last Message Status Configuration

```dart
ChatList(
  // ...
  tileConfig: ChatTileConfig(
    // ...
    lastMessageStatusConfig: LastMessageStatusConfig(
      showStatusFor: (message) => message.sentBy == '2',
      color: (status) => switch (status) {
        MessageStatus.read => Colors.blue,
        MessageStatus.delivered ||
        MessageStatus.undelivered ||
        MessageStatus.pending =>
          Colors.grey,
      },
      icon: (status) => switch (status) {
        MessageStatus.read => Icons.done_all_rounded,
        MessageStatus.delivered => Icons.done_rounded,
        MessageStatus.undelivered => Icons.error_outline_rounded,
        MessageStatus.pending => Icons.schedule_rounded,
      },
    ),
    // ...
  ),
  // ...
)
```

## Unread Count Configuration

```dart
ChatList(
  // ...
  tileConfig: ChatTileConfig(
    // ...
    unreadCountConfig: const UnreadCountConfig(
      backgroundColor: Colors.green,
      style: UnreadCountStyle.ninetyNinePlus,
    ),
    // ...
  ),
  // ...
)
```

## User Active Status Configuration

```dart
ChatList(
  // ...
  tileConfig: ChatTileConfig(
    // ...
    userActiveStatusConfig: UserActiveStatusConfig(
      shape: BoxShape.rectangle,
      color: (status) => switch (status) {
        UserActiveStatus.online => Colors.green,
        UserActiveStatus.offline => Colors.red,
      },
      alignment: UserActiveStatusAlignment.topRight,
      showIndicatorFor: (status) => status.isOnline,
    ),
    // ...
  ),
  // ...
)
```

## User Avatar Configuration

```dart
ChatList(
  // ...
  tileConfig: ChatTileConfig(
    // ...
    userAvatarConfig: UserAvatarConfig(
      backgroundColor: Colors.blue,
      radius: 20,
      onProfileTap: (value) {
        // Your code here
      },
    ),
    // ...
  ),
  // ...
)
```

## ChatList States Configuration 

```dart
ChatList(
  // ...
  stateConfig: const ChatListStateConfig(
    noChatsWidgetConfig: StateWidgetConfig(
      title: 'No Chats',
      subTitle: 'Start a new chat now!',
      showDefaultReloadButton: false,
    ),
    noSearchChatsWidgetConfig: StateWidgetConfig(
      title: 'No Chats Found',
      subTitle: 'Try searching with different keywords.',
      showDefaultReloadButton: false,
    ),
    // ...
  ),
  // ...
)
```

## Load More Chats Configuration

```dart
ChatList(
  // ...
  loadMoreConfig: LoadMoreConfig(
    size: 30,
    color: Colors.blue,
  ),
  // ...
)
```

# ChatView - Basic Usage

Here's how to integrate ChatView into your Flutter application with minimal setup:

## Step 1: Create a Chat Controller

The `ChatController` manages the state of your chat view:

```dart
final chatController = ChatController(
  initialMessageList: messageList,
  scrollController: ScrollController(),
  currentUser: ChatUser(id: '1', name: 'Flutter'),
  otherUsers: [ChatUser(id: '2', name: 'Simform')],
);
```

Give every `Message` a unique `id`: the message list uses it to find each bubble again when messages are added, sorted or updated.

## Step 2: Add the ChatView Widget

```dart
ChatView(
  chatController: chatController,
  onSendTap: onSendTap,
  chatViewState: ChatViewState.hasMessages, // Add this state once data is available
)
```

## Step 3: Define Message List

Define your initial message list:

```dart
List<Message> messageList = [
  Message(
    id: '1',
    message: "Hi",
    createdAt: DateTime.now(),
    sentBy: userId,
  ),
  Message(
    id: '2',
    message: "Hello",
    createdAt: DateTime.now(),
    sentBy: userId,
  ),
];
```

## Step 4: Implement onSendTap Callback

Handle the send message event:

```dart
void onSendTap(String message, ReplyMessage replyMessage, MessageType messageType) {
  // Create a new message
  final newMessage = Message(
    id: '3',
    message: message,
    createdAt: DateTime.now(),
    sentBy: currentUser.id,
    replyMessage: replyMessage,
    messageType: messageType,
  );
  
  // Add message to chat controller
  chatController.addMessage(newMessage);
}
```

> Note: You can evaluate message type from the 'messageType' parameter and perform operations accordingly.

# ChatView - Advanced Usage

ChatView offers extensive customization options to tailor the chat UI to your specific needs.

## Adding Custom Appbar

```dart
ChatView(
  // ...
  appBar: ChatViewAppBar(
    profilePicture: profileImage,
    chatTitle: "Simform",
    userStatus: "online",
    actions: [
      Icon(Icons.more_vert),
    ],
    defaultAvatarImage: defaultAvatar,
    imageType: ImageType.network,
    networkImageErrorBuilder: (context, url, error) {
      return Center(
        child: Text('Error $error'),
      );
    },
  ),
  // ...
)
```

## Adding Message Reactions

```dart
ChatView(
  // ...
  reactionPopupConfig: ReactionPopupConfig(
    backgroundColor: Colors.white,
    userReactionCallback: (message, emoji) {
      // Your code here
    },
    padding: EdgeInsets.all(12),
    shadow: BoxShadow(
      color: Colors.black54,
      blurRadius: 20,
    ),
  ),
  // ...
)
```

## Reply Message Configuration

```dart
ChatView(
  // ...
  repliedMessageConfig: RepliedMessageConfig(
    loadOldReplyMessage: (messageId) async {
      // Load older messages that contain the replied message
      await _loadMessagesAround(messageId);
    },
    backgroundColor: Colors.blue,
    verticalBarColor: Colors.black,
    repliedMessageScrollConfig: RepliedMessageScrollConfig(
      enableHighlightRepliedMessage: true,
      highlightColor: Colors.grey,
      highlightScale: 1.1,
    ),
  ),
  // ...
)
```

### Loading Old Reply Messages

The `loadOldReplyMessage` callback is essential for handling replies to messages that aren't 
currently loaded in the chat view. When a user taps on a replied message, ChatView automatically 
searches for the original message in the current message list. If the original message isn't 
found (typically because it's an older message), this callback is triggered to load the 
necessary historical messages.

It is recommended to fetch messages such that the target message would fall in the middle of the 
loaded messages, i.e., if the target message id is 25 and page size is 20, then load messages 
with ids from 15 to 35.

#### Example:

```dart
repliedMessageConfig: RepliedMessageConfig(
  loadOldReplyMessage: (messageId) async {
    try {
      // 1. Fetch historical messages containing the target message
      // Ensure to handle loading UI state till messages are fetched
      final historicalMessages = await _apiService.getMessagesAroundId(
        messageId: messageId,
        limit: 20, // Load messages around the target
      );

      // 2. Update the message list with historical data
      _chatController.replaceMessageList(historicalMessages);
    } catch (error) {
      // Handle errors gracefully
      debugPrint('Failed to load old reply message: $error');
      // Optionally show user-friendly error message
    }
  },
  // Other configuration options...
),
```

## Chat Bubble Customization

```dart
ChatView(
  // ...
  chatBubbleConfig: ChatBubbleConfig(
    onDoubleTap: (message) {
      // Your code here
    },
    outgoingBubbleStyle: ChatBubbleStyle(
      color: Colors.blue,
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(12),
        topLeft: Radius.circular(12),
        bottomLeft: Radius.circular(12),
      ),
      // Style for the timestamp text.
      // Applies to both in-bubble timestamps (showTimeInChatBubble: true)
      // and the swipe-to-reveal timestamp (enableSwipeToSeeTime: true).
      messageTimeTextStyle: const TextStyle(
        color: Colors.white70,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
      receiptsConfig: ReceiptsConfig(
        // Animation style for the pending → sent transition:
        // SendingMessageAnimationType.slideOut (default), .textLabel or
        // .clockToTick (WhatsApp-style, inline inside text bubbles).
        // Ignored when a custom receiptsBuilder is provided.
        sendingAnimationType: SendingMessageAnimationType.clockToTick,
        // Color of the sending indicator.
        sendingIndicatorColor: Colors.white70,
      ),
    ),
    // Takes the same options as outgoingBubbleStyle.
    incomingBubbleStyle: const ChatBubbleStyle(),
  ),
  // ...
)
```

Timestamps rendered in bubbles use 12-hour format with AM/PM (for example, `04:32 PM`).
You can control timestamp typography per bubble side using `ChatBubbleStyle.messageTimeTextStyle`.

`ChatBubbleStyle.messageTimeTextStyle` applies to **both** timestamp display modes:
- **In-bubble** (`ChatViewFeatures.showTimeInChatBubble: true`) — text style inside the bubble.
- **Swipe-to-reveal** (`ChatViewFeatures.enableSwipeToSeeTime: true`) — per-bubble style for the swipe-out timestamp. When set, this takes priority over the global `MessageTimeConfig.textStyle` fallback set in `MessageListConfig.messageTimeConfig`.

## Swipe to Reply Configuration

```dart
ChatView(
  // ...
  swipeToReplyConfig: SwipeToReplyConfig(
    onLeftSwipe: (message, sentBy) {
      // Your code here
    },
    onRightSwipe: (message, sentBy) {
      // Your code here
    },
  ),
  // ...
)
```

## Voice Message Configuration

```dart
ChatView(
  // ...
  messageInputConfig: MessageInputConfig(
    voiceRecordingConfig: VoiceRecordingConfig(
      recorderSettings: const RecorderSettings(
        // macOS uses the iOS encoder settings.
        iosEncoderSettings: IosEncoderSetting(
          iosEncoder: IosEncoder.kAudioFormatMPEG4AAC,
        ),
        androidEncoderSettings: AndroidEncoderSettings(
          androidEncoder: AndroidEncoder.aacLc,
        ),
        bitRate: 128000,
        sampleRate: 44100,
      ),
      waveStyle: WaveStyle(
        showMiddleLine: false,
        waveColor: Colors.white,
        extendWaveform: true,
      ),
      cancelRecordConfig: CancelRecordConfig(
        icon: const Icon(
          Icons.cancel_outlined,
        ),
        onCancel: () {
          debugPrint('Voice recording cancelled');
        },
        iconColor: Colors.black,
      ),
      // Called when the user taps the microphone but the permission is denied.
      // The system may not ask again, so point the user to the app's settings.
      onPermissionDenied: () {
        debugPrint('Microphone permission denied');
      },
    ),
  ),
  messageConfig: const MessageConfig(
    voiceMessageConfig: VoiceMessageConfig(
      // Determines whether single or multi player mode is enabled for audio playback.
      // Note: Defaults to multi-player mode.
      //
      // PlayerMode.single:
      //   - Only one audio can be played at a time.
      //   - Starting recording will stop any currently playing audio.
      //
      // PlayerMode.multi:
      //   - Multiple audios can be played simultaneously.
      //   - Starting recording will not affect any currently playing audio.
      playerMode: PlayerMode.single,
    ),
  ),
  // ...
)
```

## Reply Suggestions

```dart
// Add reply suggestions
_chatController.addReplySuggestions([
  SuggestionItemData(text: 'Thanks.'),
  SuggestionItemData(text: 'Thank you very much.'),
  SuggestionItemData(text: 'Great.')
]);

// Remove reply suggestions
_chatController.removeReplySuggestions();

// Reply suggestions configuration
ChatView(
  // ...
  replySuggestionsConfig: ReplySuggestionsConfig(
    itemConfig: SuggestionItemConfig(
      decoration: BoxDecoration(),
      textStyle: TextStyle(),
      padding: EdgeInsets.all(8),
    ),
    listConfig: SuggestionListConfig(
      decoration: BoxDecoration(),
      padding: EdgeInsets.all(8),
      itemSeparatorWidth: 8,
      axisAlignment: SuggestionListAlignment.left
    ),
    onTap: (item) => _onSendTap(item.text, const ReplyMessage(), MessageType.text),
    autoDismissOnSelection: true,
    suggestionItemType: SuggestionItemsType.multiline,
  ),
  // ...
)
```

## Enabling/Disabling Features

```dart
ChatView(
  // ...
  features: ChatViewFeatures(
    enableSwipeToReply: true,         // Enable swipe to reply (default: true)
    enableSwipeToSeeTime: false,      // Enable swipe to see message time (default: true)
    enablePagination: true,           // Enable pagination (default: false)
    enableOtherUserName: false,       // Show other user's name above bubble (default: true)
    lastSeenAgoBuilderVisibility: false, // Show last seen ago label (default: true)
    receiptsBuilderVisibility: false, // Show message receipts (default: true)
    enableTextSelection: true,        // Enable text selection in bubbles (default: false)
    enableMessageEditing: true,       // Enable the edit message feature (default: false)

    enableMessageGrouping: true,      // Group consecutive messages of one sender (default: true)
  ),
  chatBubbleConfig: ChatBubbleConfig(
    messageGroupingConfig: MessageGroupingConfig(
      threshold: Duration(minutes: 5), // Max gap to stay in the same group (default: 1 minute)
      chainedCornerRadius: 4.0,        // Connecting corner radius; null → 30% of base radius
      spacing: 2.0,                    // Vertical gap between grouped messages (default: 2)
    ),
  ),
  // ...
)
```

## Edit Message Feature

ChatView supports editing previously sent text messages, similar to WhatsApp and Telegram.

### How It Works

1. Long-press a message bubble sent by the current user.
2. Tap **Edit** in the reply pop-up.
3. The original text is pre-filled into the input field with an *Editing* indicator above it.
4. Modify the text and press Send.
5. Your `onEditTap` callback is called with the **original `Message`** (`oldMessage`) and the **updated `Message`** (`newMessage`).
6. Messages with `Message.editedAt` set display a subtle _Edited_ label above the bubble. The updated message already has it set, so save it with the message to keep the label. Its `updatedAt` is not changed.

### Basic Integration

```dart
ChatView(
  // ...
  // updatedMessage is a copy of oldMessage with the new text already applied.
  // You have access to both objects so you can do further transformations —
  // for example, update the timestamp, change the message type, or sync with a backend.
  onEditTap: (message, updatedMessage) => 
    _chatController.updateMessage(messageId: message.id, newMessage: updatedMessage),
  // ...
)
```


### Custom Edited Check

By default, a text message shows the _Edited_ label when `Message.editedAt` is set. If your database
marks edited messages in its own way, decide it yourself with `MessageConfig.isMessageEdited`:

```dart
ChatView(
  // ...
  messageConfig: MessageConfig(
    // For example, when your backend sets updatedAt only for edits. ChatView
    // sets editedAt when the user edits a message.
    isMessageEdited: (message) =>
        message.editedAt != null || message.updatedAt != null,
  ),
)
```

Return `false` for every message to hide the label. Edited messages then also stay in their group.

## Text Selection Config

```dart
String? selectedText;

ChatView(
  // ...
  chatBubbleConfig: ChatBubbleConfig(
    // Also available on incomingBubbleStyle.
    outgoingBubbleStyle: ChatBubbleStyle(
      textSelectionConfig: TextSelectionConfig(
        // Use platform-specific text selection controls (default is null for platform default)
        selectionControls: null,

        // Focus node for managing text selection focus
        focusNode: FocusNode(),

        // Callback triggered when text selection changes
        onSelectionChanged: (content) {
          selectedText = content?.plainText;
        },

        // Customize the context menu shown during text selection
        contextMenuBuilder: (context, selectableRegionState) {
          return AdaptiveTextSelectionToolbar(
            anchors: selectableRegionState.contextMenuAnchors,
            children: [
              // Add custom actions to the selection toolbar
              TextSelectionToolbarTextButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  // Handle custom action (e.g., translate, search, etc.)
                  debugPrint('Custom action on: $selectedText');
                },
                child: const Text('Custom Action'),
              ),
              // Add more custom buttons as needed
            ],
          );
        },

        // Configure the magnifier shown during text selection
        magnifierConfiguration: const TextMagnifierConfiguration(),

        // Customize text selection theme (colors, handle size, etc.)
        themeData: const TextSelectionThemeData(
          cursorColor: Colors.blue,
          selectionColor: Colors.blue,
          selectionHandleColor: Colors.blue,
        ),
      ),
    ),
  ),
  // ...
)
```

## Two-Way Pagination

ChatView supports two-way pagination for efficiently loading messages in both directions - 
loading older messages when scrolling to the top and newer messages when scrolling to the bottom.
This feature enables lazy loading and memory optimization for large chat histories.

### Example

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    body: ChatView(
      chatController: _chatController,
      // Enable pagination
      features: ChatViewFeatures(
        enablePagination: true,
      ),

      // Prevent further pagination when no more data is available.
      isLastPage: () => _messageCount >= _totalMessageCount,

      // Customize the loading indicator shown during pagination.
      loadingWidget: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 8),
          Text('Loading messages...'),
        ],
      ),

      // Handle loading more data for pagination.
      loadMoreData: (ChatPaginationDirection direction, Message referenceMessage) async {
        // Call your API service to load messages based on the direction and reference message
        final newMessages = switch (direction) {
          // Load older messages (when user scrolls to top)
          // referenceMessage is the first message in the current list
          ChatPaginationDirection.previous => await _apiService.getOlderMessages(
            beforeMessageId: referenceMessage.id,
            limit: 20,
          ),
          // Load newer messages (when user scrolls to bottom)
          // referenceMessage is the last message in the current list
          ChatPaginationDirection.next => await _apiService.getNewerMessages(
            afterMessageId: referenceMessage.id,
            limit: 20,
          ),
        };
        
        // Add the loaded messages to the chat controller
        _chatController.loadMoreData(
          newMessages,
          direction: direction,
        );
      },
    ),
  );
}
```

### Best Practices

1. **Batch Size**: Load messages in reasonable batches (e.g., 20-50 messages per request)
2. **Error Handling**: Always handle API errors gracefully in your `loadMoreData` callback
3. **Loading States**: Use the built-in loading indicators or customize them for better UX
4. **Pagination State**: Properly manage `isLastPage` to prevent unnecessary API calls
5. **Reference Messages**: Use the provided reference message for cursor-based pagination for 
   better performance

## Link Preview Configuration

```dart
ChatView(
  // ...
  chatBubbleConfig: ChatBubbleConfig(
    // Also available on incomingBubbleStyle.
    outgoingBubbleStyle: ChatBubbleStyle(
      linkPreviewConfig: LinkPreviewConfig(
        linkStyle: const TextStyle(
          color: Colors.white,
          decoration: TextDecoration.underline,
        ),
        backgroundColor: Colors.grey,
        bodyStyle: TextStyle(
          color: Colors.grey.shade200,
          fontSize: 16,
        ),
        titleStyle: const TextStyle(
          color: Colors.black,
          fontSize: 20,
        ),
        errorBody: 'Error encountered while parsing the link for preview',
      ),
    ),
  ),
  // ...
)
```

## Typing Indicator Configuration

```dart
ChatView(
  // ...
  typingIndicatorConfig: TypingIndicatorConfig(
    flashingCircleBrightColor: Colors.grey,
    flashingCircleDarkColor: Colors.black,
    // For custom indicator
    // padding: const EdgeInsets.only(left: 12), 
    // customIndicator: Container(
    //   margin: const EdgeInsets.only(left: 8),
    //   decoration: const BoxDecoration(
    //     color: Colors.white,
    //     borderRadius: BorderRadius.all(Radius.circular(30)),
    //   ),
    //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    //   child: const Text('Typing...'),
    // ),
  ),
  // ...
)
```

Show or hide the indicator from the controller:

```dart
_chatController.setTypingIndicator = true; // Show indicator
_chatController.setTypingIndicator = false; // Hide indicator
```

## Custom Message Reply View Builder

```dart
ChatView(
  // ...
  messageConfig: MessageConfig(
    // by default, true
    showReactionsOnCustomMessages: false,
    customMessageReplyViewBuilder: (ReplyMessage state) {
      return Text(
        state.message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.black,
        ),
      );
    },
  ),
  // ...
)
```

## Custom Reply Message Builder

```dart
ChatView(
  // ...
  replyMessageBuilder: (context, state) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(14),
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 0.4),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 6,
        ),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    state.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.close,
                    size: 16,
                  ),
                  onPressed: () => ChatView.closeReplyMessageView(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  },
  // ...
)
```

`replyMessageBuilder` is shown above the built-in text field, and also above a
custom text field set with `sendMessageBuilder` (see
[Custom Text Field With Reply](#custom-text-field-with-reply)).

The preview is placed above the text field, so it needs no extra space at its
bottom. Above the built-in text field, its height is limited to the space left
in the chat area, so a long list inside it scrolls. On a short screen, such as a
phone in landscape with the keyboard open, the previews scroll so the text field
stays usable. While images are selected, the preview takes up to half of that
space, so the images stay visible.

A tall preview that doesn't scroll, such as a long message shown in full in a
`Column`, can overflow above the built-in text field. Put it in a scroll view, or
limit its text with `maxLines`.

The built-in text field's top corners are square below a preview, even with a
custom `TextFieldConfig.borderRadius`. Set a top `TextFieldConfig.margin` to keep
them rounded.

Above a custom text field, the preview takes up to half of the chat area, or less
on a short screen, and scrolls when it is taller. Give a `ListView` inside it
`shrinkWrap: true`.

**Migrating:** see
[Spacing of previews above the text field](#spacing-of-previews-above-the-text-field).

## Custom Text Field With Reply

With `sendMessageBuilder`, the package draws a reply preview above your text
field only when `replyMessageBuilder` is set. Without it, no preview is drawn
and your text field can show the reply itself.

Either way, `sendMessageBuilder` is rebuilt whenever a reply is set or closed,
and its `replyMessage` argument is the reply to send. You can also read it with
`ChatView.getReplyMessage(context)`. Send the message first, then close the
preview with `ChatView.closeReplyMessageView(context)`, which clears the reply.

`ChatView.closeReplyMessageView` and `ChatView.getReplyMessage` need a context
below `ChatView`. The `context` of the screen that builds `ChatView` is above
it, so wrap your bar in a `Builder` (or call them from inside your bar's own
widget).

```dart
ChatView(
  // ...
  sendMessageBuilder: (replyMessage) => Builder(
    // This context is below ChatView, as closeReplyMessageView needs.
    builder: (context) => MyChatBar(
      onSend: (text) {
        chatController.addMessage(
          Message(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            message: text,
            createdAt: DateTime.now(),
            sentBy: chatController.currentUser.id,
            replyMessage: replyMessage ?? const ReplyMessage(),
          ),
        );
        ChatView.closeReplyMessageView(context);
      },
    ),
  ),
  // Optional: shown above MyChatBar. No bottom margin or padding is needed.
  replyMessageBuilder: (context, state) => Container(
    color: Colors.white,
    padding: const EdgeInsets.all(8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            state.message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close, size: 16),
          onPressed: () => ChatView.closeReplyMessageView(context),
        ),
      ],
    ),
  ),
  // ...
)
```

**Migrating:** before 4.0.0, `replyMessageBuilder` was ignored with a custom
text field. If you set both, its preview now appears. If your
`sendMessageBuilder` already draws its own reply banner, either keep it and
don't set `replyMessageBuilder`, or move the banner into `replyMessageBuilder`
and remove it from your text field. With both, two previews show. Also remove
any bottom margin or padding added to fit the built-in text field.

## Internationalization
ChatView supports internationalization (i18n) for various languages. Add a locale with
`PackageStrings.addLocaleObject`, and the chat uses it when it matches the app's locale. To pick a
locale by hand, call `PackageStrings.setLocale`.

Name the locale with a language code (`pt`) or a language and country joined by a hyphen (`pt-BR`).
A name with an underscore (`pt_BR`) doesn't match the app's locale.

```dart
PackageStrings.addLocaleObject(
  'es',
  const ChatViewLocale(
    today: 'Hoy',
    yesterday: 'Ayer',
    repliedToYou: 'Te respondió',
    repliedBy: 'Respondido por',
    more: 'Más',
    unsend: 'Desenviar',
    reply: 'Responder',
    replyTo: 'Responder a',
    message: 'Mensaje',
    reactionPopupTitle: 'Mantén presionado para multiplicar tu reacción',
    photo: 'Foto',
    send: 'Enviar',
    you: 'Tú',
    report: 'Reportar',
    noMessage: 'No hay mensajes',
    somethingWentWrong: '¡Algo salió mal!',
    reload: 'Recargar',
    search: 'Buscar',
    now: 'Ahora',
    minAgo: 'min atrás',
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
    noChats: 'No hay chats',
    noSearchResults: 'Sin resultados de búsqueda',
    // Optional: these are shown in English when not set.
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

// Optional: always use Spanish, whatever the app's locale is.
PackageStrings.setLocale('es');
```

## Send Image With Message
You can send images along with your messages by enabling the `shouldSendImageWithText` flag in `messageInputConfig` all the other things will be handled by the package itself. Here's how to do it:

```dart
messageInputConfig: MessageInputConfig(
  shouldSendImageWithText: true, // Enable sending images with text
),
```

Picked images wait in a preview above the text field and are sent with the
next text message. The built-in camera and gallery buttons do this on their
own. Your own buttons, such as a `GalleryActionButton` or `CameraActionButton`
in `leadingActions` or `trailingActions`, need to pass the picked image to
`ChatView.handleImageSelection`. Without the flag, that call sends the image
right away through `onSendTap`. It does nothing with a custom text field
(`sendMessageBuilder`), which sends its own messages.

```dart
messageInputConfig: MessageInputConfig(
  shouldSendImageWithText: true,
  textFieldConfig: TextFieldConfig(
    trailingActions: (context, controller) => [
      GalleryActionButton(
        icon: const Icon(Icons.photo_rounded),
        onPressed: (path, replyMessage) {
          // path is null when the user closes the picker.
          if (path == null || path.isEmpty) return;
          ChatView.handleImageSelection(context, path);
        },
      ),
    ],
  ),
),
```

You can also customize the view by using the `builder` field of `MessageInputConfig.selectedImagesConfig`:

```dart
messageInputConfig: MessageInputConfig(
  shouldSendImageWithText: true,
  selectedImagesConfig: SelectedImagesConfig(
    builder: (images, onImageRemove) {
      if (images.isNotEmpty) {
        return SizedBox(
          width: MediaQuery.sizeOf(context).width,
          child: Stack(
            children: [
              Image.file(
                File(images.first),
                height: 100,
              ),
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => onImageRemove(images.first),
                ),
              ),
            ],
          ),
        );
      } else {
        return const SizedBox.shrink();
      }
    },
  ),
),
```

## Backend Integration

Easily connect Chatview UI to any backend using the [**Chatview Connect**](https://pub.dev/packages/chatview_connect)
package. It offers ready-to-use solutions for
real-time messaging with supporting media uploads.


# Migration Guide

## Migration Guide for ChatView 4.0.0
This guide will help you migrate your app from ChatView 3.x to version 4.0.0.

ChatView 4.0.0 renames and regroups the configuration classes and moves them into feature folders, one class per file. The old names are removed, not deprecated, so update them as listed here.

### Minimum Flutter and Dart versions

ChatView 4.0.0 needs Flutter 3.47.0 or newer and Dart 3.13.0 or newer. Upgrade Flutter before
updating ChatView:

```bash
flutter upgrade
```

### Android, iOS and macOS versions

Flutter 3.47 needs Android SDK 24, iOS 15.0 and macOS 12.0 or newer. If your app sets lower
versions, raise them:

```gradle
// android/app/build.gradle
minSdkVersion 24
```

```ruby
# ios/Podfile
platform :ios, '15.0'

# macos/Podfile
platform :osx, '12.0'
```

Raise the deployment target of the Xcode projects to the same versions.

### Move your app to `material_ui`

ChatView now uses the `material_ui` and `cupertino_ui` packages instead of
`package:flutter/material.dart` and `package:flutter/cupertino.dart`. Their widgets and types are
not interchangeable, so use `MaterialApp` and `Scaffold` from `material_ui` around `ChatView` and
`ChatList`. Under the ones from `package:flutter/material.dart`, `ChatView` throws
"No Material widget found" or "No MaterialLocalizations found", and neither widget reads your theme.

Add the package and let `dart fix` update your imports:

```bash
flutter pub add material_ui
dart fix --apply --code=migrate_design_widgets
```

**Before (3.x):**
```dart
import 'package:flutter/material.dart';
```

**After (4.0.0):**
```dart
import 'package:material_ui/material_ui.dart';
```

This also covers the Material types you pass to ChatView, such as `InputDecoration`,
`ButtonStyle` and `TextSelectionThemeData`.

If your app uses `GlobalMaterialLocalizations` from `flutter_localizations`, use the one from
`material_ui` instead:

```dart
MaterialApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  // ...
)
```

If other packages in your app still use `package:flutter/material.dart`, wrap the app in
`MaterialUiCompatibilityBridge` so they keep your theme and localizations:

```dart
MaterialApp(
  builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
  // ...
)
```

The analyzer reports `MaterialUiCompatibilityBridge` as deprecated. This is expected: `material_ui`
marks it that way because it is a temporary migration tool. Remove it once those packages use
`material_ui`.

#### Keeping the old `MaterialApp` for now

If you can't move the whole app yet, add the `material_ui` localizations to your `MaterialApp`,
next to any delegates it already has, and use the `material_ui` `Theme`, `ScaffoldMessenger` and
`Scaffold` on the chat screen. Set the chat's theme on that `Theme`. Without the
`ScaffoldMessenger`, long-pressing a message doesn't show its actions (Reply, Edit, Unsend):

```dart
import 'package:chatview/chatview.dart';
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart' as mui;

MaterialApp(
  localizationsDelegates: const [
    // Your existing delegates.
    ...mui.GlobalMaterialLocalizations.delegates,
  ],
  home: mui.Theme(
    data: mui.ThemeData(),
    child: mui.ScaffoldMessenger(
      child: mui.Scaffold(
        body: ChatView(
          // ...
        ),
      ),
    ),
  ),
)
```

### Edit and Unsend options

The Unsend option used to show on every sent message. It now shows only when
`MessageActionsPopupConfig.onUnsendTap` is set, and the Edit option only when `ChatView.onEditTap`
or `MessageActionsPopupConfig.onEditTap` is set. Editing still needs
`ChatViewFeatures.enableMessageEditing`. Set the callbacks to keep the options:

```dart
ChatView(
  // ...
  features: const ChatViewFeatures(enableMessageEditing: true),
  onEditTap: (message, updatedMessage) {
    // Save the edited message.
  },
  messageActionsPopupConfig: MessageActionsPopupConfig(
    onUnsendTap: (message) {
      // Remove the message.
    },
  ),
)
```

### Edited label uses `editedAt`

The *Edited* label used to show on text messages with `Message.updatedAt` set, which also changes for
other updates, such as reactions. It now shows only when `Message.editedAt` is set.

A message that shows the *Edited* label also starts a new message group. Before, any message with
`updatedAt` set started one, even an image or a message that only got a reaction. Now those messages
stay in their group.

The updated message passed to `ChatView.onEditTap` now has `editedAt` set, and its `updatedAt` is no
longer changed. If you use `updatedAt`, for example to sync messages, set it yourself in `onEditTap`.

If you build messages yourself, for example from your backend, set `editedAt` on the edited ones to
keep the label:

```dart
// Before
Message(
  // ...
  updatedAt: editTime,
)

// After
Message(
  // ...
  editedAt: editTime,
)
```

Version 3.x did not set `editedAt` when a user edited a message, only `updatedAt`. If your database
has messages that were edited in 3.x, they no longer show the label after you upgrade. To keep it,
set `editedAt` on those messages in your database, or keep the old check for text messages with
`MessageConfig.isMessageEdited`:

```dart
messageConfig: MessageConfig(
  isMessageEdited: (message) =>
      message.editedAt != null || message.updatedAt != null,
),
```

### Locale follows the app

`ChatView` and `ChatList` now use the locale added with `PackageStrings.addLocaleObject` that
matches the app's locale, or English when none matches. Before, an added locale was used only after
`PackageStrings.setLocale`. If you named a locale with an underscore (`pt_BR`), use a hyphen
(`pt-BR`) so that it matches. To keep one locale whatever the app's locale is, call `setLocale`:

```dart
PackageStrings.setLocale('en');
```

### `replyMessageBuilder` with a custom text field

`replyMessageBuilder` used to be ignored when `sendMessageBuilder` was set. Its preview now shows
above your text field, so if you set both, remove the reply preview your text field draws itself.
See [Custom Text Field With Reply](#custom-text-field-with-reply).

### Default avatar for users without a photo

A user whose `profilePhoto` is null or empty used to show an empty space. The chat now shows that
user's `defaultAvatarImage`, which is an image loaded from the internet unless you set your own. It
can be an `http(s)` URL, a `data:image` URI or an asset path:

```dart
const ChatUser(
  id: '2',
  name: 'Simform',
  defaultAvatarImage: 'assets/images/avatar.png',
)
```

To keep showing nothing, set `defaultAvatarImage: ''`.

In `ChatViewAppBar`, an empty `profilePicture` now shows the default avatar too. Pass `null` to hide
the avatar.

### Message times and dates in local time

Message times, the "Seen" label and date separators now use the device's time zone. If you create
messages with UTC dates, they no longer show the UTC time.

Pass the real time the message was sent, in UTC or local time. If you add the time zone offset to a
UTC date yourself, remove that, or the offset is applied twice:

```dart
Message(
  id: '1',
  message: 'Hi!',
  createdAt: DateTime.parse('2026-12-28T09:30:00Z'), // Shown as 3:00 PM in India.
  sentBy: '2',
)
```

### Text field action buttons without `onPressed`

`TextFieldActionButton` is now disabled when `onPressed` is not set. Before, it looked enabled but
did nothing. Set `onPressed` on the buttons that should respond to taps.

### Swipe to see message time

The messages now follow the finger and move up to 120 pixels, instead of a part of the bubble's
width. `MessageTimeConfig.animationCurve`, which was
`ChatBackgroundConfiguration.messageTimeAnimationCurve`, now applies only when the messages slide
back after the finger is lifted.

### Image messages are cropped to fill the bubble

Image messages now use `BoxFit.cover`, so an image fills its bubble and the parts that don't fit are
cropped. Before, local and base64 images were stretched to fill it. To show the whole image, set
`fit`:

```dart
ChatView(
  // ...
  messageConfig: const MessageConfig(
    imageMessageConfig: ImageMessageConfig(fit: BoxFit.contain),
  ),
  // ...
)
```

### Emoji search in other languages

ChatView now uses `emoji_picker_flutter` 5, which searches emojis in English unless you choose
another emoji set. If you set `Config.locale` to another language, also set `emojiSet`:

```dart
ChatView(
  // ...
  emojiPickerSheetConfig: const Config(
    locale: Locale('es'),
    emojiSet: getEmojiSetFromAllLocales,
  ),
  // ...
)
```

`getEmojiSetFromAllLocales` adds the emoji names of every language to your app, about 2 MB.

### Voice messages on macOS

The microphone button now also shows in macOS apps. If your app runs on macOS, add the microphone
usage description and entitlement from [For Voice Messages](#for-voice-messages), or hide the button:

```dart
ChatView(
  // ...
  messageInputConfig: const MessageInputConfig(allowRecordingVoice: false),
  // ...
)
```

`allowRecordingVoice: false` hides the button on every platform.

### Voice message waveform height on Android

Android voice message waveforms now look about 1.4× taller. `audio_waveforms` 3.0 fixed how
Android decodes 8-bit, 16-bit and float audio samples ([#512](https://github.com/SimformSolutionsPvtLtd/audio_waveforms/issues/512)),
which used to draw them too short, so they now match the audio. iOS and macOS are unchanged.

If you raised `PlayerWaveStyle.scaleFactor` to make up for the short waveforms, lower it again, or
they will be too tall.

### Scroll notifications reach your app

`ChatView` used to stop the `ScrollUpdateNotification`s of its message list. They now reach your
app, so a `NotificationListener` above `ChatView` may start firing when the messages scroll. If it
is meant for another scroll view, stop the chat's notifications before they reach it:

```dart
NotificationListener<ScrollUpdateNotification>(
  onNotification: (_) => true, // Stops the notification here.
  child: ChatView(
    // ...
  ),
)
```

### Reply suggestions follow config changes

The reply suggestions now update when `replySuggestionsConfig` changes. A config created inside
`build` is a new object each time, so the suggestion items rebuild whenever your widget does. Keep
the config in a field to avoid that.

**Before:**
```dart
@override
Widget build(BuildContext context) {
  return ChatView(
    // ...
    replySuggestionsConfig: ReplySuggestionsConfig(
      onTap: (item) => _onSendTap(item.text, const ReplyMessage(), MessageType.text),
    ),
  );
}
```

**After:**
```dart
// In your State class.
late final _replySuggestionsConfig = ReplySuggestionsConfig(
  onTap: (item) => _onSendTap(item.text, const ReplyMessage(), MessageType.text),
);

@override
Widget build(BuildContext context) {
  return ChatView(
    // ...
    replySuggestionsConfig: _replySuggestionsConfig,
  );
}
```

### Chat list menu on web and desktop

The chat list's web/desktop menu now uses `MenuAnchor`. `popupMenuTheme` no longer styles it, and
it is a little more compact by default. Move that styling to `menuTheme`/`menuButtonTheme`:

**Before (3.x):**
```dart
MaterialApp(
  theme: ThemeData(
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 14),
      menuPadding: const EdgeInsets.symmetric(vertical: 8),
    ),
  ),
)
```

**After (4.0.0):**
```dart
MaterialApp(
  theme: ThemeData(
    // The menu: background, shape and padding.
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    ),
    // Each item: text style and padding.
    menuButtonTheme: MenuButtonThemeData(
      style: MenuItemButton.styleFrom(
        textStyle: const TextStyle(fontSize: 14),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    ),
  ),
)
```

The menu now also closes itself when an action is tapped, and it is no longer a route. If a custom
action in `ChatMenuConfig.actions` calls `Navigator.pop` to close the menu, call it only on Android
and iOS. On web and desktop it now closes the screen the chat list is on. See
[Adding Custom Actions in Menu](#adding-custom-actions-in-menu).

### EditMessageView

`EditMessageView` is no longer exported. The built-in message input still shows the *Editing*
header when a message is edited. With a custom `sendMessageBuilder`, show your own header from
`MessageActionsPopupConfig.onEditTap`.

### Renamed classes

| 3.x | 4.0.0 |
|---|---|
| `FeatureActiveConfig` | `ChatViewFeatures` |
| `ChatViewStateConfiguration` | `ChatViewStateConfig` |
| `ChatViewStateWidgetConfiguration` | `StateWidgetConfig` |
| `ChatBackgroundConfiguration` | `ChatBackgroundConfig` |
| `DefaultGroupSeparatorConfiguration` | `GroupSeparatorConfig` |
| `ChatBubbleConfiguration` | `ChatBubbleConfig` |
| `ChatBubble` | `ChatBubbleStyle` |
| `ProfileCircleConfiguration` | `MessageAvatarConfig` |
| `ReceiptsWidgetConfig` | `ReceiptsConfig` |
| `MessageConfiguration` | `MessageConfig` |
| `EmojiMessageConfiguration` | `EmojiMessageConfig` |
| `ImageMessageConfiguration` | `ImageMessageConfig` |
| `ShareIconConfiguration` | `ShareIconConfig` |
| `LinkPreviewConfiguration` | `LinkPreviewConfig` |
| `VoiceMessageConfiguration` | `VoiceMessageConfig` |
| `MessageReactionConfiguration` | `MessageReactionConfig` |
| `ReactionsBottomSheetConfiguration` | `ReactionsBottomSheetConfig` |
| `ReactionPopupConfiguration` | `ReactionPopupConfig` |
| `EmojiConfiguration` | `ReactionEmojiConfig` |
| `GlassMorphismConfiguration` | `GlassmorphismConfig` |
| `RepliedMessageConfiguration` | `RepliedMessageConfig` |
| `RepliedMsgAutoScrollConfig` | `RepliedMessageScrollConfig` |
| `SwipeToReplyConfiguration` | `SwipeToReplyConfig` |
| `ReplyPopupConfiguration` | `MessageActionsPopupConfig` |
| `SendMessageConfiguration` | `MessageInputConfig` |
| `TextFieldConfiguration` | `TextFieldConfig` |
| `VoiceRecordingConfiguration` | `VoiceRecordingConfig` |
| `CancelRecordConfiguration` | `CancelRecordConfig` |
| `ImagePickerConfiguration` | `ImagePickerConfig` |
| `ImagePickerIconsConfiguration` | `ImagePickerIconsConfig` |
| `OverlayActionWidget` | `PlusMenuAction` |
| `TypeIndicatorConfiguration` | `TypingIndicatorConfig` |
| `ListStateConfig` | `ChatListStateConfig` |
| `ListTileConfig` | `ChatTileConfig` |
| `MuteIconConfig`, `PinIconConfig` | `StatusIconConfig` |

### Renamed parameters

| 3.x | 4.0.0 |
|---|---|
| `ChatView.featureActiveConfig` | `ChatView.features` |
| `ChatView.sendMessageConfig` | `ChatView.messageInputConfig` |
| `ChatView.profileCircleConfig` | `ChatView.avatarConfig` |
| `ChatView.typeIndicatorConfig` | `ChatView.typingIndicatorConfig` |
| `ChatView.replyPopupConfig` | `ChatView.messageActionsPopupConfig` |
| `inComingChatBubbleConfig`, `outgoingChatBubbleConfig` | `incomingBubbleStyle`, `outgoingBubbleStyle` |
| `inComingPlayerWaveStyle` | `incomingPlayerWaveStyle` |
| `repliedMsgAutoScrollConfig` | `repliedMessageScrollConfig` |
| `enableScrollToRepliedMsg`, `enableHighlightRepliedMsg` | `enableScrollToRepliedMessage`, `enableHighlightRepliedMessage` |
| `receiptsWidgetConfig` | `receiptsConfig` |
| `glassMorphismConfig`, `showGlassMorphismEffect` | `glassmorphismConfig`, `showGlassmorphismEffect` |
| `voiceRecordingConfiguration` | `voiceRecordingConfig` |
| `imagePickerConfiguration` | `imagePickerConfig` |
| `ShareIconConfig.defaultIconColor`, `ShareIconConfig.defaultIconBackgroundColor` | `iconColor`, `iconBackgroundColor` |
| `ScrollToBottomButtonConfig.insidePadding` | `iconPadding` |
| `MessageReactionConfig.profileCircleRadius`, `MessageReactionConfig.profileCirclePadding` | `avatarRadius`, `avatarPadding` |
| `ReactionsBottomSheetConfig.profileCircleRadius` | `avatarRadius` |
| `DefaultGroupSeparatorConfiguration.chatSeparatorDatePattern` | `GroupSeparatorConfig.datePattern` |
| `MuteIconConfig.widget`, `PinIconConfig.widget` | `StatusIconConfig.icon` |

### Message list settings move to `MessageListConfig`
Order, sorting, date separators, the loading widget and the swipe-to-see time move from `ChatBackgroundConfiguration` to the new `ChatView.messageListConfig`. `ChatBackgroundConfig` keeps only the background, size and spacing.

Before:
```dart
ChatView(
  chatBackgroundConfig: ChatBackgroundConfiguration(
    backgroundColor: Colors.white,
    groupedListOrder: GroupedListOrder.desc,
    sortEnable: true,
    messageSorter: (a, b) => a.createdAt.compareTo(b.createdAt),
    loadingWidget: const MyLoader(),
    groupSeparatorBuilder: (date) => MySeparator(date),
    defaultGroupSeparatorConfig: DefaultGroupSeparatorConfiguration(
      chatSeparatorDatePattern: 'dd MMM',
    ),
    messageTimeTextStyle: const TextStyle(fontSize: 11),
    messageTimeIconColor: Colors.grey,
    messageTimeAnimationCurve: Curves.easeOut,
  ),
)
```

After:
```dart
ChatView(
  chatBackgroundConfig: const ChatBackgroundConfig(
    backgroundColor: Colors.white,
  ),
  messageListConfig: MessageListConfig(
    order: GroupedListOrder.desc,
    enableSorting: true,
    messageSorter: (a, b) => a.createdAt.compareTo(b.createdAt),
    loadingWidget: const MyLoader(),
    groupSeparatorBuilder: (date) => MySeparator(date),
    groupSeparatorConfig: const GroupSeparatorConfig(datePattern: 'dd MMM'),
    messageTimeConfig: const MessageTimeConfig(
      textStyle: TextStyle(fontSize: 11),
      iconColor: Colors.grey,
      animationCurve: Curves.easeOut,
    ),
  ),
)
```

### `MessageInputConfig` groups its fields
The flat fields of `SendMessageConfiguration` are grouped into `SendButtonConfig`, `ReplyPreviewConfig` and `SelectedImagesConfig`, and `cancelRecordConfig` moves into `VoiceRecordingConfig`.

| 3.x `SendMessageConfiguration` | 4.0.0 `MessageInputConfig` |
|---|---|
| `textFieldBackgroundColor` | `backgroundColor` |
| `defaultSendButtonColor`, `sendButtonIcon`, `sendButtonStyle` | `sendButtonConfig: SendButtonConfig(color:, icon:, style:)` |
| `replyDialogColor`, `replyTitleColor`, `replyMessageColor`, `closeIconColor`, `micIconColor` | `replyPreviewConfig: ReplyPreviewConfig(backgroundColor:, titleColor:, messageColor:, closeIconColor:, micIconColor:)` |
| `selectedImageViewHeight`, `selectedImageMargin`, `imageBorderRadius`, `removeImageIcon`, `removeImageIconColor`, `removeImageIconSize`, `selectedImageViewBuilder` | `selectedImagesConfig: SelectedImagesConfig(height:, margin:, borderRadius:, removeIcon:, removeIconColor:, removeIconSize:, builder:)` |
| `cancelRecordConfiguration` | `voiceRecordingConfig: VoiceRecordingConfig(cancelRecordConfig:)` |
| `editLabel` | Removed. Set `ChatViewLocale.editing` instead. |

Before:
```dart
sendMessageConfig: SendMessageConfiguration(
  textFieldBackgroundColor: Colors.white,
  defaultSendButtonColor: Colors.blue,
  replyTitleColor: Colors.blue,
  closeIconColor: Colors.grey,
  cancelRecordConfiguration: const CancelRecordConfiguration(
    icon: Icon(Icons.close),
  ),
),
```

After:
```dart
messageInputConfig: const MessageInputConfig(
  backgroundColor: Colors.white,
  sendButtonConfig: SendButtonConfig(color: Colors.blue),
  replyPreviewConfig: ReplyPreviewConfig(
    titleColor: Colors.blue,
    closeIconColor: Colors.grey,
  ),
  voiceRecordingConfig: VoiceRecordingConfig(
    cancelRecordConfig: CancelRecordConfig(icon: Icon(Icons.close)),
  ),
),
```

### Message grouping settings move to `MessageGroupingConfig`
`ChatViewFeatures` keeps only the on/off flags, `enableMessageGrouping` included. The grouping threshold, spacing and corner radius move to `ChatBubbleConfig.messageGroupingConfig`, and the threshold is now a `Duration`.

Before:
```dart
featureActiveConfig: const FeatureActiveConfig(
  messageGroupingThresholdMinutes: 5,
  messageGroupSpacing: 4,
  chainedCornerRadius: 6,
),
```

After:
```dart
chatBubbleConfig: const ChatBubbleConfig(
  messageGroupingConfig: MessageGroupingConfig(
    threshold: Duration(minutes: 5),
    spacing: 4,
    chainedCornerRadius: 6,
  ),
),
```

### Pin and mute icons
`MuteIconConfig` and `PinIconConfig` are replaced by `StatusIconConfig`, and their `widget` field is now `icon`.

```dart
tileConfig: ChatTileConfig(
  pinIconConfig: StatusIconConfig(icon: SvgPicture.asset('pin.svg')),
  muteIconConfig: const StatusIconConfig(color: Colors.grey),
),
```

### Spacing of previews above the text field

Before 4.0.0, the built-in text field was drawn over the bottom of the reply and
image previews, so they needed extra space there. They now sit above the text
field, and that space shows as an empty gap. Remove it from:

- `replyMessageBuilder`: the sample in this documentation used a bottom `margin`
  of `17` and a bottom `padding` of `30`.
- `SelectedImagesConfig.builder` (3.x `selectedImageViewBuilder`): any bottom
  margin or padding added to clear the text field.
- `SelectedImagesConfig.height` (3.x `selectedImageViewHeight`): any extra height
  added to keep the images clear of the text field. The default row height is now
  1/8 of the screen height, the same as the images, instead of 1/6.

### ChatView.getReplyMessage

With the text field off (`enableTextField: false`), `ChatView.getReplyMessage` returns an empty
`ReplyMessage` instead of `null`. Check for an empty reply instead of `null`:

**Before (3.x):**
```dart
final reply = ChatView.getReplyMessage(context);
if (reply == null) {
  // Not replying.
}
```

**After (4.0.0):**
```dart
final reply = ChatView.getReplyMessage(context);
if (reply == null || reply.messageId.isEmpty) {
  // Not replying.
}
```

## Migration Guide for ChatView 3.0.0
This guide will help you migrate your code from previous versions of ChatView to version 3.0.0.

## Key Changes

### Voice Recording Configuration

The `VoiceRecordingConfiguration` class has been updated to utilize `RecorderSettings`, which now
encapsulates the recorder settings for both iOS and Android platforms. The `androidOutputFormat`
property has been removed so whatever format will be given by the encoder that will be used.

Previous Usage:
```dart
ChatView(
  sendMessageConfig: SendMessageConfiguration(
    voiceRecordingConfiguration: VoiceRecordingConfiguration(
      sampleRate: 44100,
      bitRate: 128000,
      iosEncoder: IosEncoder.kAudioFormatMPEG4AAC,
      androidEncoder: AndroidEncoder.aacLc,
      androidOutputFormat: AndroidOutputFormat.mpeg4,
    ),
),
```

New Usage:
```dart
ChatView(
  sendMessageConfig: SendMessageConfiguration(
    voiceRecordingConfiguration: VoiceRecordingConfiguration(
        recorderSettings: RecorderSettings(
          bitRate: 128000,
          sampleRate: 44100,
          androidEncoderSettings: AndroidEncoderSettings(
            androidEncoder: AndroidEncoder.aacLc,
          ),
          iosEncoderSettings: IosEncoderSetting(
            iosEncoder: IosEncoder.kAudioFormatMPEG4AAC,
          ),
        ),
    ),
),
```

### Text Field Action Items

You can now add action buttons to the input field using two builders:
- `leadingActions`: widgets shown before the text field.
- `trailingActions`: widgets shown after the text field.

Use built‑in `CameraActionButton`, `GalleryActionButton`, and optionally an `OverlayActionButton`
that groups multiple `OverlayActionWidget`s. Place them on either side as needed. Example below:

```dart
textFieldConfig: TextFieldConfiguration(
  trailingActions: (context, controller) {
    return [
      CameraActionButton(
        icon: const Icon(
          Icons.camera_alt,
        ),
        onPressed: (path, replyMessage) {
          if (path != null) {
            _onSendTap(path, replyMessage ?? const ReplyMessage(), MessageType.image);
          }
        },
      ),
      GalleryActionButton(
        icon: const Icon(
          Icons.photo_library,
        ),
        onPressed: (path, replyMessage) {
          if (path != null) {
            _onSendTap(path, replyMessage ?? const ReplyMessage(), MessageType.image);
          }
        },
      ),
      OverlayActionButton(
        icon: const Icon(Icons.add),
        actions: [
          OverlayActionWidget(
            icon: const Icon(Icons.location_pin),
            label: 'Location',
            onTap: (replyMessage) {},
          ),
          OverlayActionWidget(
            icon: const Icon(Icons.person),
            label: 'Contact',
            onTap: (replyMessage) {},
         ),
        ],
      ),
    ];
  }
),
```

With `shouldSendImageWithText: true`, call `ChatView.handleImageSelection(context, path)` in these
buttons instead of `_onSendTap`, so the image is added to the preview. See
[Send Image With Message](#send-image-with-message).

#### Action position

When the text field grows to several lines, choose where each group of actions sits with
`leadingActionsAlignment` and `trailingActionsAlignment` (`top`, `center` or `bottom`, default
`center`). A single-line field looks the same for all three. These options apply only to the
built-in text field, not to a custom `sendMessageBuilder`.

```dart
textFieldConfig: TextFieldConfiguration(
  // The search button stays beside the last line of text, like most messaging apps.
  leadingActionsAlignment: TextFieldActionsAlignment.bottom,
  // Also keeps the send button at the bottom.
  trailingActionsAlignment: TextFieldActionsAlignment.bottom,
),
```

# Contributors

## Main Contributors

| ![Vatsal Tanna](https://avatars.githubusercontent.com/u/25323183?v=4&s=200) | ![Ujas Majithiya](https://avatars.githubusercontent.com/u/56400956?v=4&s=200) | ![Apurva Kanthraviya](https://avatars.githubusercontent.com/u/65003381?v=4&s=200) | ![Aditya Chavda](https://avatars.githubusercontent.com/u/41247722?v=4&s=200) | ![Yash Dhrangdhariya](https://avatars.githubusercontent.com/u/72062416?v=4&s=200) | ![Japan Shah](https://avatars.githubusercontent.com/u/64722088?v=4&s=200) | ![Vasu Nageshri](https://avatars.githubusercontent.com/u/130688960?v=4&s=200) |
| :----------------------------------------------------------------: | :----------------------------------------------------------------: | :----------------------------------------------------------------: | :----------------------------------------------------------------: | :----------------------------------------------------------------: | :----------------------------------------------------------------: | :-----------------------------------------------------------------: |
|           [Vatsal Tanna](https://github.com/vatsaltanna)           |        [Ujas Majithiya](https://github.com/Ujas-Majithiya)         |         [Apurva Kanthraviya](https://github.com/apurva780)         |         [Aditya Chavda](https://github.com/aditya-chavda)          |    [Yash Dhrangdhariya](https://github.com/Yash-Dhrangdhariya)     |            [Japan Shah](https://github.com/japanshah17)            |             [Vasu Nageshri](https://github.com/Vasusn)              |

## How to Contribute

Contributions are welcome! If you'd like to contribute to this project, please follow these steps:

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Report Issues

If you find any bugs or have feature requests, please create an issue in the [issue tracker](https://github.com/SimformSolutionsPvtLtd/chatview/issues).

## Project Resources

- GitHub Repository: [chatview](https://github.com/SimformSolutionsPvtLtd/chatview).
- Package on pub.dev: [chatview](https://pub.dev/packages/chatview).
- Web Demo: [Chat View Example](https://simformsolutionspvtltd.github.io/chatview/).
- Blog Post: [ChatView: A Cutting-Edge Chat UI Solution](https://medium.com/simform-engineering/chatview-a-cutting-edge-chat-ui-solution-7367b1f9d772).

# License

```
MIT License
Copyright (c) 2022 Simform Solutions
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:
The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
