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
import 'dart:math' as math;

import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:flutter/scheduler.dart';

import '../../extensions/extensions.dart';
import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/config_models/chat_view/message_input/suggestion_list_config.dart';
import '../../utils/constants/constants.dart';
import 'suggestion_item.dart';

class SuggestionList extends StatefulWidget {
  const SuggestionList({super.key});

  @override
  State<SuggestionList> createState() => _SuggestionListState();
}

class _SuggestionListState extends State<SuggestionList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  List<SuggestionItemData> suggestions = [];
  bool isSuggestionListEmpty = false;

  /// Cached so the per-frame animation listener does not repeat the inherited
  /// widget lookup on every tick.
  ValueListenable<List<SuggestionItemData>>? _newSuggestions;

  late ChatController _chatController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chatController = ChatViewProvider.of(context).chatController;
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: suggestionListAnimationDuration,
      vsync: this,
    )..addStatusListener(_clearSuggestionsOnCollapse);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _newSuggestions = _chatController.newSuggestions
        ..addListener(animateSuggestionList);
    });
  }

  /// The items are the `AnimatedBuilder.child`, so after the collapse
  /// `setState` is needed to unmount them.
  ///
  /// Example: `removeReplySuggestions()` collapses the list to zero height;
  /// without the `setState`, the old `SuggestionItem`s stay mounted, hidden.
  void _clearSuggestionsOnCollapse(AnimationStatus status) {
    if (status == AnimationStatus.dismissed &&
        isSuggestionListEmpty &&
        suggestions.isNotEmpty) {
      _setSuggestions(const []);
    }
  }

  /// A host may call `addReplySuggestions` while the tree builds; `setState`
  /// would throw there, so wait for the frame to end.
  void _setSuggestions(List<SuggestionItemData> value) {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => suggestions = value);
      });
    } else if (mounted) {
      setState(() => suggestions = value);
    }
  }

  @override
  void activate() {
    super.activate();
    _newSuggestions = _chatController.newSuggestions
      ..addListener(animateSuggestionList);
  }

  void animateSuggestionList() {
    final newSuggestions = _chatController.newSuggestions;
    isSuggestionListEmpty = newSuggestions.value.isEmpty;
    // Keep the old items while the list collapses; show new ones at once.
    if (!isSuggestionListEmpty) _setSuggestions(newSuggestions.value);
    unawaited(
      isSuggestionListEmpty ? _controller.reverse() : _controller.forward(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final suggestionsItemConfig = suggestionsConfig?.itemConfig;
    final suggestionsListConfig =
        suggestionsConfig?.listConfig ?? const SuggestionListConfig();
    return Container(
      alignment: suggestionsListConfig.axisAlignment.alignment,
      decoration: suggestionsListConfig.decoration,
      padding: suggestionsListConfig.padding ?? const EdgeInsets.only(left: 8),
      margin: suggestionsListConfig.margin,
      // TODO: Switch to SizeTransition once support for
      // `fixedCrossAxisSizeFactor` is provided.
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          // Built once, not per frame; the builder only sets `heightFactor`.
          child: suggestionsConfig?.suggestionItemType.isScrollType ?? false
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _suggestionListWidget(suggestionsItemConfig),
                  ),
                )
              : Wrap(
                  runSpacing:
                      suggestionsConfig?.spaceBetweenSuggestionItemRow ?? 10,
                  alignment: WrapAlignment.end,
                  children: _suggestionListWidget(suggestionsItemConfig),
                ),
          builder: (_, child) => Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: math.max(_controller.value, 0),
            widthFactor: 1,
            child: child,
          ),
        ),
      ),
    );
  }

  List<Widget> _suggestionListWidget(
    SuggestionItemConfig? suggestionsItemConfig,
  ) {
    final suggestionsListConfig =
        suggestionsConfig?.listConfig ?? const SuggestionListConfig();
    return List.generate(suggestions.length, (index) {
      final suggestion = suggestions[index];
      return suggestion.config?.customItemBuilder?.call(index, suggestion) ??
          suggestionsItemConfig?.customItemBuilder?.call(index, suggestion) ??
          Padding(
            padding: EdgeInsets.only(
              // To keep space between text field and suggestion list
              bottom: 8,
              right: index == suggestions.length
                  ? 0
                  : suggestionsListConfig.itemSeparatorWidth,
            ),
            child: SuggestionItem(suggestionItemData: suggestion),
          );
    });
  }

  @override
  void deactivate() {
    _newSuggestions?.removeListener(animateSuggestionList);
    super.deactivate();
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_clearSuggestionsOnCollapse)
      ..dispose();
    super.dispose();
  }
}
