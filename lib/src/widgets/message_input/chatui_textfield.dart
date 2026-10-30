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
import 'dart:io' show File, Platform;

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../extensions/extensions.dart';
import '../../models/config_models/chat_view/message_input/cancel_record_configuration.dart';
import '../../models/config_models/chat_view/message_input/image_picker_icons_configuration.dart';
import '../../models/config_models/chat_view/message_input/send_message_configuration.dart';
import '../../models/config_models/chat_view/message_input/text_field_configuration.dart';
import '../../models/config_models/chat_view/message_input/voice_recording_configuration.dart';
import '../../utils/constants/constants.dart';
import '../../utils/debounce.dart';
import '../../utils/package_strings.dart';
import '../../values/enumeration.dart';
import '../../values/typedefs.dart';
import '../action_widgets/camera_action_button.dart';
import '../action_widgets/gallery_action_button.dart';

class ChatUITextField extends StatefulWidget {
  const ChatUITextField({
    required this.focusNode,
    required this.textEditingController,
    required this.onPressed,
    required this.onRecordingComplete,
    required this.onImageSelected,
    required this.sendMessageConfig,
    super.key,
  });

  /// Provides configuration of default text field in chat.
  final SendMessageConfiguration sendMessageConfig;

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

  @override
  State<ChatUITextField> createState() => _ChatUITextFieldState();
}

class _ChatUITextFieldState extends State<ChatUITextField> {
  late final ValueNotifier<bool> _isTextNotEmptyNotifier =
      ValueNotifier(widget.textEditingController.text.isNotEmpty);

  RecorderController? controller;

  final playerController = PlayerController();

  ValueNotifier<bool> isRecording = ValueNotifier(false);

  bool Function(KeyEvent)? _keyboardHandler;

  SendMessageConfiguration get sendMessageConfig => widget.sendMessageConfig;

  VoiceRecordingConfiguration get voiceRecordingConfig =>
      widget.sendMessageConfig.voiceRecordingConfiguration;

  ImagePickerIconsConfiguration? get imagePickerIconsConfig =>
      sendMessageConfig.imagePickerIconsConfig;

  TextFieldConfiguration? get textFieldConfig =>
      sendMessageConfig.textFieldConfig;

  Color get _backgroundColor =>
      sendMessageConfig.textFieldBackgroundColor ?? Colors.white;

  /// Text colour used when no `textStyle` is given: white on a dark fill, black
  /// on a light one, so typed text is never white on white.
  Color get _defaultTextColor =>
      ThemeData.estimateBrightnessForColor(_backgroundColor) == Brightness.dark
          ? Colors.white
          : Colors.black;

  CancelRecordConfiguration? get cancelRecordConfiguration =>
      sendMessageConfig.cancelRecordConfiguration;

  OutlineInputBorder get _outLineBorder => OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.transparent),
        borderRadius: widget.sendMessageConfig.textFieldConfig?.borderRadius ??
            BorderRadius.circular(textFieldBorderRadius),
      );

  ValueNotifier<TypeWriterStatus> composingStatus =
      ValueNotifier(TypeWriterStatus.typed);

  late Debouncer debouncer;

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
      sendMessageConfig.textFieldConfig?.compositionThresholdTime ??
          const Duration(seconds: 1),
    );
    super.initState();

    if (!kIsWeb && (Platform.isIOS || Platform.isAndroid)) {
      controller = RecorderController();
    }
    if (kIsWeb) {
      if (_attachHardwareKeyboardHandler() case final handler) {
        _keyboardHandler = handler;
        HardwareKeyboard.instance.addHandler(handler);
      }
    }
  }

  @override
  void didUpdateWidget(covariant ChatUITextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follow a swapped controller, otherwise the listener stays on the old one.
    if (oldWidget.textEditingController != widget.textEditingController) {
      oldWidget.textEditingController
          .removeListener(_listenTextEditingController);
      widget.textEditingController.addListener(_listenTextEditingController);
      _lastText = widget.textEditingController.text;
    }
    final oldThreshold =
        oldWidget.sendMessageConfig.textFieldConfig?.compositionThresholdTime;
    final newThreshold =
        sendMessageConfig.textFieldConfig?.compositionThresholdTime;
    if (oldThreshold != newThreshold) {
      debouncer.dispose();
      debouncer = Debouncer(newThreshold ?? const Duration(seconds: 1));
    }
  }

  @override
  void dispose() {
    debouncer.dispose();
    composingStatus.dispose();
    isRecording.dispose();
    _isTextNotEmptyNotifier.dispose();
    if (_keyboardHandler case final handler?) {
      HardwareKeyboard.instance.removeHandler(handler);
    }
    widget.textEditingController.removeListener(_listenTextEditingController);
    controller?.dispose();
    playerController.dispose();
    super.dispose();
  }

  void attachListeners() {
    composingStatus.addListener(() {
      widget.sendMessageConfig.textFieldConfig?.onMessageTyping
          ?.call(composingStatus.value);
    });
  }

  // Attaches a hardware keyboard handler to handle Enter key events.
  // This is only applicable for web platforms.
  // It checks if the Enter key is pressed then sends the message
  // or inserts a new line based on whether Enter + Shift is pressed.
  bool Function(KeyEvent) _attachHardwareKeyboardHandler() {
    return (KeyEvent event) {
      if (event is! KeyDownEvent ||
          event.logicalKey != LogicalKeyboardKey.enter) {
        return false;
      }

      final pressedKeys = HardwareKeyboard.instance.logicalKeysPressed;
      final isShiftPressed = pressedKeys.any(
        (key) =>
            key == LogicalKeyboardKey.shiftLeft ||
            key == LogicalKeyboardKey.shiftRight,
      );
      if (!isShiftPressed) {
        // Send message on Enter
        final text = widget.textEditingController.text;
        if (text.trim().isNotEmpty) {
          _onPressed();
        }
      } else {
        // Shift+Enter: insert new line
        final text = widget.textEditingController.text;
        final selection = widget.textEditingController.selection;

        // Insert a newline ('\n') at the current cursor position or
        // replace selected text with it.
        final newText = text.replaceRange(
          selection.start,
          selection.end,
          '\n',
        );
        widget.textEditingController
          ..text = newText
          ..selection = TextSelection.collapsed(offset: selection.start + 1);
      }
      return true;
    };
  }

  @override
  Widget build(BuildContext context) {
    final outlineBorder = _outLineBorder;
    return Container(
      padding:
          textFieldConfig?.padding ?? const EdgeInsets.symmetric(horizontal: 6),
      margin: textFieldConfig?.margin,
      decoration: BoxDecoration(
        borderRadius: textFieldConfig?.borderRadius ??
            BorderRadius.circular(textFieldBorderRadius),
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
                    padding: voiceRecordingConfig.padding ??
                        EdgeInsets.symmetric(
                          horizontal: cancelRecordConfiguration == null ? 8 : 5,
                        ),
                    decoration: voiceRecordingConfig.decoration ??
                        BoxDecoration(
                          color: voiceRecordingConfig.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                    waveStyle: voiceRecordingConfig.waveStyle ??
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
                    crossAxisAlignment: textFieldConfig
                            ?.leadingActionsAlignment.crossAxisAlignment ??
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
                          return AnimatedSize(
                            duration: textFieldActionAnimationDuration,
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.centerLeft,
                            child: AnimatedSwitcher(
                              duration: textFieldActionAnimationDuration,
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              layoutBuilder: (currentChild, previousChildren) {
                                return Stack(
                                  alignment: Alignment.centerLeft,
                                  children: [
                                    ...previousChildren,
                                    if (currentChild != null) currentChild,
                                  ],
                                );
                              },
                              transitionBuilder: (child, animation) {
                                return ClipRect(
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(-0.35, 0),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                              child: showActions
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: actions,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          );
                        },
                      ),
                      Expanded(
                        child: TextField(
                          focusNode: widget.focusNode,
                          controller: widget.textEditingController,
                          style: textFieldConfig?.textStyle ??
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
                            hintText: textFieldConfig?.hintText ??
                                PackageStrings.currentLocale.message,
                            fillColor: _backgroundColor,
                            filled: true,
                            hintMaxLines: textFieldConfig?.hintMaxLines ?? 1,
                            hintStyle: textFieldConfig?.hintStyle ??
                                TextStyle(
                                  overflow: TextOverflow.ellipsis,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 0.25,
                                ),
                            contentPadding: textFieldConfig?.contentPadding ??
                                const EdgeInsets.symmetric(horizontal: 6),
                            border: outlineBorder,
                            focusedBorder: outlineBorder,
                            enabledBorder: outlineBorder,
                            disabledBorder: outlineBorder,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ValueListenableBuilder<bool>(
                valueListenable: _isTextNotEmptyNotifier,
                builder: (_, isNotEmpty, child) {
                  return AnimatedSize(
                    duration: textFieldActionAnimationDuration,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.centerRight,
                    child: AnimatedSwitcher(
                      duration: textFieldActionAnimationDuration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      // Right-align and keep the incoming child on top so the
                      // bar never expands to the union of both children.
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            ...previousChildren,
                            if (currentChild != null) currentChild,
                          ],
                        );
                      },
                      transitionBuilder: (child, animation) {
                        return ClipRect(
                          child: FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.35, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: _buildTrailing(
                        context,
                        isNotEmpty: isNotEmpty,
                        isRecordingValue: isRecordingValue,
                      ),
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
      return IconButton(
        color: sendMessageConfig.defaultSendButtonColor ?? Colors.green,
        style: sendMessageConfig.sendButtonStyle,
        onPressed: (textFieldConfig?.enabled ?? true) ? _onPressed : null,
        icon: sendMessageConfig.sendButtonIcon ?? const Icon(Icons.send),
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
                    icon: imagePickerIconsConfig?.cameraImagePickerIcon ??
                        Icon(
                          Icons.camera_alt_outlined,
                          color: imagePickerIconsConfig?.cameraIconColor,
                        ),
                    onPressed: !(textFieldConfig?.enabled ?? false)
                        ? null
                        : (path, _) => widget.onImageSelected(
                              path ?? '',
                              '',
                            ),
                  ),
                  GalleryActionButton(
                    icon: imagePickerIconsConfig?.galleryImagePickerIcon ??
                        Icon(
                          Icons.image,
                          color: imagePickerIconsConfig?.galleryIconColor,
                        ),
                    onPressed: !(textFieldConfig?.enabled ?? false)
                        ? null
                        : (path, _) => widget.onImageSelected(
                              path ?? '',
                              '',
                            ),
                  ),
                ],

          // Always add the voice button at the end if allowed
          if ((sendMessageConfig.allowRecordingVoice) &&
              !kIsWeb &&
              (Platform.isIOS || Platform.isAndroid))
            IconButton(
              onPressed:
                  (textFieldConfig?.enabled ?? true) ? _recordOrStop : null,
              icon: (isRecordingValue
                      ? voiceRecordingConfig.stopIcon
                      : voiceRecordingConfig.micIcon) ??
                  Icon(
                    isRecordingValue ? Icons.stop : Icons.mic,
                    color: voiceRecordingConfig.recorderIconColor,
                  ),
            ),

          if (isRecordingValue && cancelRecordConfiguration != null)
            IconButton(
              onPressed: () {
                cancelRecordConfiguration?.onCancel?.call();
                unawaited(_cancelRecording());
              },
              icon: cancelRecordConfiguration?.icon ??
                  const Icon(Icons.cancel_outlined),
              color: cancelRecordConfiguration?.iconColor ??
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
      defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android,
      'Voice messages are only supported with android and ios platform',
    );
    if (!isRecording.value) return;
    final path = await controller?.stop();
    if (path == null) {
      isRecording.value = false;
      return;
    }
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }

    isRecording.value = false;
  }

  Future<void> _recordOrStop() async {
    assert(
      defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android,
      'Voice messages are only supported with android and ios platform',
    );
    if (!isRecording.value) {
      if (chatListConfig
              .messageConfig?.voiceMessageConfig?.playerMode.isSingle ??
          false) {
        await playerController.pauseAllPlayers();
      }
      await controller?.record(
        recorderSettings: voiceRecordingConfig.recorderSettings,
      );
      isRecording.value = true;
    } else {
      final path = await controller?.stop();
      isRecording.value = false;
      widget.onRecordingComplete(path);
    }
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
