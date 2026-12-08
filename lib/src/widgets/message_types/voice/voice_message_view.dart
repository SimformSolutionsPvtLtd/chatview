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

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../chatview.dart';
import '../../../extensions/extensions.dart';
import '../../message_status/in_bubble_time_and_receipt.dart';
import '../../reactions/reaction_widget.dart';

class VoiceMessageView extends StatefulWidget {
  const VoiceMessageView({
    required this.screenWidth,
    required this.message,
    required this.isMessageBySender,
    super.key,
    this.inComingChatBubbleConfig,
    this.outgoingChatBubbleConfig,
    this.onMaxDuration,
    this.messageReactionConfig,
    this.config,
    this.featureActiveConfig,
  });

  /// Provides configuration related to voice message.
  final VoiceMessageConfiguration? config;

  /// Allow user to set width of chat bubble.
  final double screenWidth;

  /// Provides message instance of chat.
  final Message message;
  final ValueSetter<int>? onMaxDuration;

  /// Represents current message is sent by current user.
  final bool isMessageBySender;

  /// Provides configuration of reaction appearance in chat bubble.
  final MessageReactionConfiguration? messageReactionConfig;

  /// Provides configuration of chat bubble appearance from other user of chat.
  final ChatBubble? inComingChatBubbleConfig;

  /// Provides configuration of chat bubble appearance from current user of chat.
  final ChatBubble? outgoingChatBubbleConfig;

  /// Provides configuration of active features in chat.
  final FeatureActiveConfig? featureActiveConfig;

  @override
  State<VoiceMessageView> createState() => _VoiceMessageViewState();
}

class _VoiceMessageViewState extends State<VoiceMessageView> {
  late PlayerController controller;
  late StreamSubscription<PlayerState> playerStateSubscription;

  final ValueNotifier<PlayerState> _playerState = ValueNotifier(
    PlayerState.stopped,
  );

  /// Auto-detected duration read from [PlayerController.maxDuration] once
  /// the audio file is prepared. Used when [VoiceMessageConfiguration.showDuration]
  /// is `true` and [Message.voiceMessageDuration] is not set.
  final ValueNotifier<Duration?> _detectedDuration = ValueNotifier(null);

  PlayerState get playerState => _playerState.value;

  PlayerWaveStyle playerWaveStyle = const PlayerWaveStyle(scaleFactor: 70);

  PlayerWaveStyle get _waveStyle =>
      (widget.isMessageBySender
          ? widget.config?.outgoingPlayerWaveStyle
          : widget.config?.inComingPlayerWaveStyle) ??
      widget.config?.playerWaveStyle ??
      playerWaveStyle;

  @override
  void initState() {
    super.initState();
    controller = PlayerController();
    unawaited(_preparePlayer());
    playerStateSubscription = controller.onPlayerStateChanged.listen(
      (state) => _playerState.value = state,
    );
  }

  Future<void> _preparePlayer() async {
    await controller.preparePlayer(
      path: widget.message.message,
      noOfSamples: _waveStyle.getSamplesForWidth(widget.screenWidth * 0.5),
    );
    // The bubble can scroll out of the list, and be disposed, before the
    // player is prepared.
    if (!mounted) return;
    widget.onMaxDuration?.call(controller.maxDuration);
    _detectedDuration.value = Duration(milliseconds: controller.maxDuration);
  }

  @override
  void dispose() {
    unawaited(playerStateSubscription.cancel());
    controller.dispose();
    _playerState.dispose();
    _detectedDuration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showTime = widget.featureActiveConfig?.showTimeInChatBubble ?? false;
    final showReceipt = InBubbleTimeAndReceipt.shouldShowReceipt(
      isMessageBySender: widget.isMessageBySender,
      outgoingChatBubbleConfig: widget.outgoingChatBubbleConfig,
      featureActiveConfig: widget.featureActiveConfig,
    );
    final reactions = widget.message.reaction.reactions;
    final verticalMargin = reactions.isNotEmpty ? 15.0 : 0.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration:
              widget.config?.decoration ??
              BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: widget.isMessageBySender
                    ? widget.outgoingChatBubbleConfig?.color
                    : widget.inComingChatBubbleConfig?.color,
                border: widget.isMessageBySender
                    ? widget.outgoingChatBubbleConfig?.border
                    : widget.inComingChatBubbleConfig?.border,
              ),
          padding:
              widget.config?.padding ??
              const EdgeInsets.symmetric(horizontal: 8),
          // Horizontal margin matches the text bubble (5 left, 6 right) so
          // voice bubbles line up with other message types.
          margin:
              widget.config?.margin ??
              EdgeInsets.fromLTRB(5, verticalMargin, 6, verticalMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<PlayerState>(
                    builder: (context, state, child) {
                      return IconButton(
                        onPressed: _playOrPause,
                        icon:
                            state.isStopped ||
                                state.isPaused ||
                                state.isInitialised
                            ? widget.config?.playIcon?.call(
                                    widget.isMessageBySender,
                                  ) ??
                                  const Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                  )
                            : widget.config?.pauseIcon?.call(
                                    widget.isMessageBySender,
                                  ) ??
                                  const Icon(Icons.stop, color: Colors.white),
                      );
                    },
                    valueListenable: _playerState,
                  ),
                  AudioFileWaveforms(
                    size: Size(widget.screenWidth * 0.50, 20),
                    playerController: controller,
                    waveformType: WaveformType.fitWidth,
                    playerWaveStyle: _waveStyle,
                    padding:
                        widget.config?.waveformPadding ??
                        const EdgeInsets.only(right: 10),
                    margin: widget.config?.waveformMargin,
                    animationCurve:
                        widget.config?.animationCurve ?? Curves.easeIn,
                    animationDuration:
                        widget.config?.animationDuration ??
                        const Duration(milliseconds: 500),
                    enableSeekGesture: widget.config?.enableSeekGesture ?? true,
                  ),
                  if ((widget.config?.showDuration ?? false) ||
                      widget.message.voiceMessageDuration != null)
                    ValueListenableBuilder<Duration?>(
                      valueListenable: _detectedDuration,
                      builder: (context, detectedDur, _) {
                        final dur =
                            widget.message.voiceMessageDuration ?? detectedDur;
                        if (dur == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            _formatDuration(dur),
                            style:
                                widget.config?.durationTextStyleBuilder?.call(
                                  widget.isMessageBySender,
                                ) ??
                                widget.config?.durationTextStyle ??
                                TextStyle(
                                  fontSize: 12,
                                  color: widget.isMessageBySender
                                      ? Colors.white
                                      : Colors.black,
                                ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              if (showTime || showReceipt)
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 4),
                  child: InBubbleTimeAndReceipt(
                    message: widget.message,
                    showTime: showTime,
                    showReceipt: showReceipt,
                    outgoingChatBubbleConfig: widget.outgoingChatBubbleConfig,
                    timeStyle:
                        TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: widget.isMessageBySender
                              ? Colors.white70
                              : Colors.black54,
                        ).merge(
                          widget.isMessageBySender
                              ? widget
                                    .outgoingChatBubbleConfig
                                    ?.messageTimeTextStyle
                              : widget
                                    .inComingChatBubbleConfig
                                    ?.messageTimeTextStyle,
                        ),
                  ),
                ),
            ],
          ),
        ),
        if (reactions.isNotEmpty)
          ReactionWidget(
            isMessageBySender: widget.isMessageBySender,
            reaction: widget.message.reaction,
            config: widget.messageReactionConfig,
          ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final format = widget.config?.durationFormat ?? VoiceDurationFormat.hhmmss;
    if (format.isMmss) {
      final minutes = duration.inMinutes
          .remainder(60)
          .toString()
          .padLeft(2, '0');
      final seconds = duration.inSeconds
          .remainder(60)
          .toString()
          .padLeft(2, '0');
      return '$minutes:$seconds';
    }

    if (format.isAdaptive) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes
          .remainder(60)
          .toString()
          .padLeft(2, '0');
      final seconds = duration.inSeconds
          .remainder(60)
          .toString()
          .padLeft(2, '0');
      return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
    }

    return duration.toHHMMSS();
  }

  void _playOrPause() {
    assert(
      defaultTargetPlatform.supportsVoiceMessages,
      'Voice messages are only supported on Android, iOS and macOS',
    );
    if (playerState.isInitialised ||
        playerState.isPaused ||
        playerState.isStopped) {
      if (widget.config?.playerMode.isSingle ?? false) {
        unawaited(controller.pauseAllPlayers());
      }
      unawaited(controller.startPlayer());
      unawaited(controller.setFinishMode(finishMode: FinishMode.pause));
    } else {
      unawaited(controller.pausePlayer());
    }
  }
}
