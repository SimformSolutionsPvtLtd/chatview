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
import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../extensions/extensions.dart';
import '../../models/config_models/chat_view/message_input/cancel_record_config.dart';
import '../../models/config_models/chat_view/message_input/image_picker_icons_config.dart';
import '../../models/config_models/chat_view/message_input/message_input_config.dart';
import '../../models/config_models/chat_view/message_input/text_field_config.dart';
import '../../models/config_models/chat_view/message_input/voice_recording_config.dart';
import '../../utils/constants/constants.dart';
import '../../utils/debounce.dart';
import '../../utils/local_file/local_file.dart';
import '../../utils/package_strings.dart';
import '../../values/enumeration.dart';
import '../../values/typedefs.dart';
import '../action_widgets/camera_action_button.dart';
import '../action_widgets/gallery_action_button.dart';
import 'action_switcher.dart';

class ChatUITextField extends StatefulWidget {
  const ChatUITextField({
    required this.focusNode,
    required this.textEditingController,
    required this.onPressed,
    required this.onRecordingComplete,
    required this.onImageSelected,
    required this.messageInputConfig,
    this.joinsPreviewAbove = false,
    super.key,
  });

  /// Provides configuration of default text field in chat.
  final MessageInputConfig messageInputConfig;

  /// Provides focusNode for focusing text field.
  final FocusNode focusNode;

  /// Provides functions which handles text field.
  final TextEditingController textEditingController;

  /// Provides callback when user tap on text field.
  final VoidCallback onPressed;

  /// Provides callback once voice is recorded.
  final ValueSetter<String?> onRecordingComplete;

  /// Provides callback when user select images from camera/gallery.
  final StringsCallBack onImageSelected;

  /// Whether a preview sits right on top of the text field. Its top corners are
  /// then square, so the chat background doesn't show between the two.
  final bool joinsPreviewAbove;

  @override
  State<ChatUITextField> createState() => _ChatUITextFieldState();
}

class _ChatUITextFieldState extends State<ChatUITextField> {
  late final ValueNotifier<bool> _isTextNotEmptyNotifier = ValueNotifier(
    widget.textEditingController.text.isNotEmpty,
  );

  RecorderController? controller;

  final playerController = PlayerController();

  ValueNotifier<bool> isRecording = ValueNotifier(false);

  MessageInputConfig get messageInputConfig => widget.messageInputConfig;

  VoiceRecordingConfig get voiceRecordingConfig =>
      widget.messageInputConfig.voiceRecordingConfig;

  ImagePickerIconsConfig? get imagePickerIconsConfig =>
      messageInputConfig.imagePickerIconsConfig;

  TextFieldConfig? get textFieldConfig => messageInputConfig.textFieldConfig;

  /// Enabled unless explicitly disabled, including when no config is given.
  bool get _isEnabled => textFieldConfig?.enabled ?? true;

  Color get _backgroundColor =>
      messageInputConfig.backgroundColor ?? Colors.white;

  /// Text colour used when no `textStyle` is given: white on a dark fill, black
  /// on a light one, so typed text is never white on white.
  Color get _defaultTextColor =>
      ThemeData.estimateBrightnessForColor(_backgroundColor) == Brightness.dark
      ? Colors.white
      : Colors.black;

  CancelRecordConfig? get cancelRecordConfig =>
      voiceRecordingConfig.cancelRecordConfig;

  OutlineInputBorder get _outLineBorder => OutlineInputBorder(
    borderSide: const BorderSide(color: Colors.transparent),
    borderRadius:
        widget.messageInputConfig.textFieldConfig?.borderRadius ??
        textFieldBorderRadius,
  );

  ValueNotifier<TypeWriterStatus> composingStatus = ValueNotifier(
    TypeWriterStatus.typed,
  );

  late Debouncer debouncer;

  /// True while a recording starts, stops or is cancelled. Taps are ignored in
  /// that window, and a dispose must not dispose the recorder while it starts.
  bool _isRecorderBusy = false;

  /// The text at the last controller notification, to tell an edit from a
  /// cursor or selection move.
  late String _lastText;

  @override
  void initState() {
    attachListeners();
    _lastText = widget.textEditingController.text;
    // Used to notify instead of onChanged of text field because
    // onChanged is not called when text is set programmatically.
    widget.textEditingController.addListener(_listenTextEditingController);
    debouncer = Debouncer(
      messageInputConfig.textFieldConfig?.compositionThresholdTime ??
          const Duration(seconds: 1),
    );
    super.initState();

    if (defaultTargetPlatform.supportsVoiceMessages) {
      controller = RecorderController();
    }
  }

  @override
  void didUpdateWidget(covariant ChatUITextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follow a swapped controller, otherwise the listener stays on the old one.
    if (oldWidget.textEditingController != widget.textEditingController) {
      oldWidget.textEditingController.removeListener(
        _listenTextEditingController,
      );
      widget.textEditingController.addListener(_listenTextEditingController);
      _lastText = widget.textEditingController.text;
    }
    final oldThreshold =
        oldWidget.messageInputConfig.textFieldConfig?.compositionThresholdTime;
    final newThreshold =
        messageInputConfig.textFieldConfig?.compositionThresholdTime;
    if (oldThreshold != newThreshold) {
      debouncer.dispose();
      debouncer = Debouncer(newThreshold ?? const Duration(seconds: 1));
    }
  }

  @override
  void dispose() {
    // Read before isRecording is disposed.
    final recorder = controller;
    final wasRecording = isRecording.value;
    debouncer.dispose();
    composingStatus.dispose();
    isRecording.dispose();
    _isTextNotEmptyNotifier.dispose();
    widget.textEditingController.removeListener(_listenTextEditingController);
    if (recorder != null && wasRecording) {
      // If a stop is already in flight, this stops it again and the recording
      // is dropped: nothing is left to send it to once the screen is gone.
      unawaited(_discardRecording(recorder));
    } else if (!_isRecorderBusy) {
      recorder?.dispose();
    }
    // Starting: `_startRecording` still awaits `record()` and discards the
    // recording it started, then disposes the recorder.
    playerController.dispose();
    super.dispose();
  }

  /// Stops an in-progress recording whose screen was popped and deletes the
  /// file, since nothing will ever send it.
  Future<void> _discardRecording(RecorderController recorder) async {
    try {
      await _deleteRecording(await recorder.stop());
    } finally {
      recorder.dispose();
    }
  }

  static Future<void> _deleteRecording(String? path) async {
    if (path != null) await deleteLocalFile(path);
  }

  void attachListeners() {
    composingStatus.addListener(() {
      widget.messageInputConfig.textFieldConfig?.onMessageTyping?.call(
        composingStatus.value,
      );
    });
  }

  // Web only: Enter sends, Shift+Enter falls through so the TextField inserts
  // a newline itself. Runs only while the TextField below has focus.
  KeyEventResult _onKeyEvent(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.enter ||
        HardwareKeyboard.instance.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    // Underlined IME text (CJK): Enter confirms it, it must not send.
    if (widget.textEditingController.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    if (widget.textEditingController.text.trim().isNotEmpty) _onPressed();
    return KeyEventResult.handled; // swallow Enter so no newline is inserted
  }

  @override
  Widget build(BuildContext context) {
    final outlineBorder = _outLineBorder;
    final borderRadius = textFieldConfig?.borderRadius ?? textFieldBorderRadius;
    return Container(
      padding:
          textFieldConfig?.padding ?? const EdgeInsets.symmetric(horizontal: 6),
      margin: textFieldConfig?.margin,
      decoration: BoxDecoration(
        borderRadius: widget.joinsPreviewAbove
            ? borderRadius.copyWith(topLeft: Radius.zero, topRight: Radius.zero)
            : borderRadius,
        color: _backgroundColor,
      ),
      child: ValueListenableBuilder<bool>(
        valueListenable: isRecording,
        builder: (_, isRecordingValue, child) {
          return Row(
            crossAxisAlignment:
                textFieldConfig?.trailingActionsAlignment.crossAxisAlignment ??
                CrossAxisAlignment.center,
            children: [
              if (isRecordingValue && controller != null && !kIsWeb)
                Expanded(
                  child: AudioWaveforms(
                    size: const Size(double.maxFinite, 50),
                    recorderController: controller!,
                    margin: voiceRecordingConfig.margin,
                    padding:
                        voiceRecordingConfig.padding ??
                        EdgeInsets.symmetric(
                          horizontal: cancelRecordConfig == null ? 8 : 5,
                        ),
                    decoration:
                        voiceRecordingConfig.decoration ??
                        BoxDecoration(
                          color: voiceRecordingConfig.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                    waveStyle:
                        voiceRecordingConfig.waveStyle ??
                        WaveStyle(
                          extendWaveform: true,
                          showMiddleLine: false,
                          waveColor:
                              voiceRecordingConfig.waveStyle?.waveColor ??
                              Colors.black,
                        ),
                  ),
                )
              else
                Expanded(
                  child: Row(
                    crossAxisAlignment:
                        textFieldConfig
                            ?.leadingActionsAlignment
                            .crossAxisAlignment ??
                        CrossAxisAlignment.center,
                    children: [
                      ValueListenableBuilder(
                        valueListenable: _isTextNotEmptyNotifier,
                        builder: (context, isNotEmpty, _) {
                          final hideLeadingActions =
                              (textFieldConfig?.hideLeadingActionsOnType ??
                                  false) &&
                              isNotEmpty;
                          if (hideLeadingActions) {
                            return const SizedBox.shrink();
                          }
                          final actions = textFieldConfig?.leadingActions?.call(
                            context,
                            widget.textEditingController,
                          );
                          final showActions =
                              !hideLeadingActions && actions != null;
                          return ActionSwitcher(
                            isLeading: true,
                            child: showActions
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: actions,
                                  )
                                : const SizedBox.shrink(),
                          );
                        },
                      ),
                      Expanded(
                        child: Focus(
                          canRequestFocus: false,
                          skipTraversal: true,
                          onKeyEvent: kIsWeb ? _onKeyEvent : null,
                          child: TextField(
                            focusNode: widget.focusNode,
                            controller: widget.textEditingController,
                            style:
                                textFieldConfig?.textStyle ??
                                TextStyle(color: _defaultTextColor),
                            maxLines: textFieldConfig?.maxLines ?? 5,
                            minLines: textFieldConfig?.minLines ?? 1,
                            keyboardType: textFieldConfig?.textInputType,
                            inputFormatters: textFieldConfig?.inputFormatters,
                            enabled: textFieldConfig?.enabled,
                            textCapitalization:
                                textFieldConfig?.textCapitalization ??
                                TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText:
                                  textFieldConfig?.hintText ??
                                  PackageStrings.currentLocale.message,
                              fillColor: _backgroundColor,
                              filled: true,
                              hintMaxLines: textFieldConfig?.hintMaxLines ?? 1,
                              hintStyle:
                                  textFieldConfig?.hintStyle ??
                                  TextStyle(
                                    overflow: TextOverflow.ellipsis,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey.shade600,
                                    letterSpacing: 0.25,
                                  ),
                              contentPadding:
                                  textFieldConfig?.contentPadding ??
                                  const EdgeInsets.symmetric(horizontal: 6),
                              border: outlineBorder,
                              focusedBorder: outlineBorder,
                              enabledBorder: outlineBorder,
                              disabledBorder: outlineBorder,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ValueListenableBuilder<bool>(
                valueListenable: _isTextNotEmptyNotifier,
                builder: (_, isNotEmpty, child) {
                  return ActionSwitcher(
                    isLeading: false,
                    child: _buildTrailing(
                      context,
                      isNotEmpty: isNotEmpty,
                      isRecordingValue: isRecordingValue,
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTrailing(
    BuildContext context, {
    required bool isNotEmpty,
    required bool isRecordingValue,
  }) {
    if (isNotEmpty) {
      final sendButtonConfig = messageInputConfig.sendButtonConfig;
      return IconButton(
        color: sendButtonConfig?.color ?? Colors.green,
        style: sendButtonConfig?.style,
        onPressed: _isEnabled ? _onPressed : null,
        icon: sendButtonConfig?.icon ?? const Icon(Icons.send),
      );
    } else {
      return Row(
        children: [
          if (!isRecordingValue)
            ...textFieldConfig?.trailingActions?.call(
                  context,
                  widget.textEditingController,
                ) ??
                [
                  CameraActionButton(
                    imagePickerConfig: messageInputConfig.imagePickerConfig,
                    icon:
                        imagePickerIconsConfig?.cameraImagePickerIcon ??
                        Icon(
                          Icons.camera_alt_outlined,
                          color: imagePickerIconsConfig?.cameraIconColor,
                        ),
                    onPressed: !_isEnabled
                        ? null
                        : (path, _) => widget.onImageSelected(path ?? '', ''),
                  ),
                  GalleryActionButton(
                    imagePickerConfig: messageInputConfig.imagePickerConfig,
                    icon:
                        imagePickerIconsConfig?.galleryImagePickerIcon ??
                        Icon(
                          Icons.image,
                          color: imagePickerIconsConfig?.galleryIconColor,
                        ),
                    onPressed: !_isEnabled
                        ? null
                        : (path, _) => widget.onImageSelected(path ?? '', ''),
                  ),
                ],

          // Always add the voice button at the end if allowed
          if ((messageInputConfig.allowRecordingVoice) &&
              defaultTargetPlatform.supportsVoiceMessages)
            IconButton(
              onPressed: _isEnabled ? _recordOrStop : null,
              icon:
                  (isRecordingValue
                      ? voiceRecordingConfig.stopIcon
                      : voiceRecordingConfig.micIcon) ??
                  Icon(
                    isRecordingValue ? Icons.stop : Icons.mic,
                    color: voiceRecordingConfig.recorderIconColor,
                  ),
            ),

          if (isRecordingValue && cancelRecordConfig != null)
            IconButton(
              onPressed: _cancelRecording,
              icon:
                  cancelRecordConfig?.icon ?? const Icon(Icons.cancel_outlined),
              color:
                  cancelRecordConfig?.iconColor ??
                  voiceRecordingConfig.recorderIconColor,
            ),
        ],
      );
    }
  }

  void _onPressed() {
    _isTextNotEmptyNotifier.value = false;
    widget.onPressed();
  }

  Future<void> _cancelRecording() async {
    assert(
      defaultTargetPlatform.supportsVoiceMessages,
      'Voice messages are only supported on Android, iOS and macOS',
    );
    if (_isRecorderBusy || !isRecording.value) return;
    _isRecorderBusy = true;
    try {
      cancelRecordConfig?.onCancel?.call();
      await _deleteRecording(await controller?.stop());
      if (mounted) isRecording.value = false;
    } finally {
      _isRecorderBusy = false;
    }
  }

  Future<void> _recordOrStop() async {
    assert(
      defaultTargetPlatform.supportsVoiceMessages,
      'Voice messages are only supported on Android, iOS and macOS',
    );
    // A second tap would start a second recording or send this one twice.
    if (_isRecorderBusy) return;
    _isRecorderBusy = true;
    try {
      await (isRecording.value ? _stopRecording() : _startRecording());
    } finally {
      _isRecorderBusy = false;
    }
  }

  Future<void> _startRecording() async {
    try {
      final playerMode =
          chatListConfig.messageConfig?.voiceMessageConfig?.playerMode;
      if (playerMode?.isSingle ?? false) {
        await playerController.pauseAllPlayers();
        if (!mounted) {
          // Disposed while pausing: dispose left the recorder to us.
          controller?.dispose();
          return;
        }
      }
      await controller?.record(
        recorderSettings: voiceRecordingConfig.recorderSettings,
      );
    } catch (_) {
      // dispose left the recorder to us.
      if (!mounted) controller?.dispose();
      rethrow;
    }
    final recorder = controller;
    if (!mounted) {
      // Disposed while starting: stop what just started and delete the file,
      // or the microphone stays on.
      if (recorder != null) await _discardRecording(recorder);
      return;
    }
    // `record()` returns without recording when the permission is denied.
    isRecording.value = recorder?.isRecording ?? false;
    if (recorder != null && !recorder.hasPermission) {
      voiceRecordingConfig.onPermissionDenied?.call();
    }
  }

  Future<void> _stopRecording() async {
    final path = await controller?.stop();
    if (!mounted) {
      // Disposed mid-stop: nothing is left to send the recording to.
      await _deleteRecording(path);
      return;
    }
    isRecording.value = false;
    widget.onRecordingComplete(path);
  }

  void _listenTextEditingController() {
    final text = widget.textEditingController.text;
    // The controller also notifies when only the cursor or selection moves,
    // which is not typing.
    if (text == _lastText) return;
    _lastText = text;
    _onChanged(text);
  }

  /// Sets `typing` on every edit and reverts to `typed` after the debounce;
  /// an empty field (cleared or sent) is `typed` immediately.
  ///
  /// `onInterrupt` was removed: it missed edits spaced beyond the threshold.
  void _onChanged(String inputText) {
    if (inputText.isEmpty) {
      debouncer.cancel();
      composingStatus.value = TypeWriterStatus.typed;
    } else {
      composingStatus.value = TypeWriterStatus.typing;
      debouncer.run(
        onComplete: () => composingStatus.value = TypeWriterStatus.typed,
      );
    }
    _isTextNotEmptyNotifier.value = inputText.trim().isNotEmpty;
  }
}

extension on TextFieldActionsAlignment {
  CrossAxisAlignment get crossAxisAlignment => switch (this) {
    TextFieldActionsAlignment.top => CrossAxisAlignment.start,
    TextFieldActionsAlignment.center => CrossAxisAlignment.center,
    TextFieldActionsAlignment.bottom => CrossAxisAlignment.end,
  };
}
