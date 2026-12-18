import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';

import '../../extensions/extensions.dart';

/// The chat tile's context menu on web and desktop.
///
/// Uses [MenuAnchor] and [MenuItemButton] rather than `showMenu` and
/// `PopupMenuItem`, so the menu supports arrow keys and Escape, highlights on
/// hover, closes when the user clicks outside it, and pushes no route.
class ChatListTileContextMenuWeb extends StatefulWidget {
  const ChatListTileContextMenuWeb({
    required this.chatId,
    required this.child,
    required this.actions,
    required this.errorColor,
    required this.highlightColor,
    required this.highlightNotifier,
    super.key,
  });

  final String chatId;
  final Widget child;
  final Color errorColor;
  final Color highlightColor;
  final List<Widget> actions;
  final ValueNotifier<String?> highlightNotifier;

  @override
  State<ChatListTileContextMenuWeb> createState() =>
      _ChatListTileContextMenuWebState();
}

class _ChatListTileContextMenuWebState
    extends State<ChatListTileContextMenuWeb> {
  final _menuController = MenuController();

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller: _menuController,
      onOpen: () => widget.highlightNotifier.value = widget.chatId,
      onClose: () {
        // Another tile's menu may have opened and taken the highlight.
        if (widget.highlightNotifier.value == widget.chatId) {
          widget.highlightNotifier.value = null;
        }
      },
      menuChildren: [
        for (final action in widget.actions)
          action is CupertinoContextMenuAction
              ? action.toMenuItemButton(errorColor: widget.errorColor)
              : MenuItemButton(
                  onPressed: () {},
                  // An action with its own tap handler wins the tap, so the
                  // button never activates. A Listener closes the menu
                  // without taking the tap from it.
                  child: Listener(
                    onPointerUp: (_) => _menuController.close(),
                    child: action,
                  ),
                ),
      ],
      child: ValueListenableBuilder<String?>(
        valueListenable: widget.highlightNotifier,
        builder: (context, highlightedChatId, _) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          // On web, show menu on long press instead of right-click,
          // since right-click conflicts with the browser’s context menu.
          onLongPressStart: kIsWeb
              ? (details) =>
                    _menuController.open(position: details.localPosition)
              : null,
          // On desktop, show menu on right-click. On web, this is disabled
          // to avoid conflict with the browser’s context menu.
          onSecondaryTapDown: kIsWeb
              ? null
              : (details) =>
                    _menuController.open(position: details.localPosition),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: highlightedChatId == widget.chatId
                  ? widget.highlightColor
                  : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // A menu still open is closed without onClose, so clear the highlight
    // here. After the frame: the tree is locked while it is disposed.
    final notifier = widget.highlightNotifier;
    final chatId = widget.chatId;
    if (notifier.value == chatId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (notifier.value == chatId) notifier.value = null;
      });
    }
    super.dispose();
  }
}
