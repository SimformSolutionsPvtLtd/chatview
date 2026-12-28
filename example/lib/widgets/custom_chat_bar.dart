import 'dart:async';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:chatview/chatview.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../values/colors.dart';
import '../../values/icons.dart';
import 'selected_images_preview.dart';

class CustomChatBar extends StatefulWidget {
  const CustomChatBar({
    required this.chatController,
    required this.replyMessage,
    super.key,
  });

  final ChatController chatController;
  final ReplyMessage replyMessage;

  @override
  State<CustomChatBar> createState() => _CustomChatBarState();
}

class _CustomChatBarState extends State<CustomChatBar> {
  /// Height of the text field and its padding with two lines of text.
  static const _minFieldHeight = 72.0;

  RecorderController? controller;
  final voiceRecordingConfig = const VoiceRecordingConfig();
  final isRecording = ValueNotifier(false);
  final _focusNode = FocusNode();
  final _textController = TextEditingController();
  final _hasTextNotifier = ValueNotifier<bool>(false);

  /// Images picked to send together with the text.
  final _selectedImages = ValueNotifier<List<String>>(const []);

  /// True while a recording starts, stops or is cancelled.
  bool _isRecorderBusy = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android)) {
      controller = RecorderController();
    }
    _textController.addListener(_onTextChanged);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.uiTwoBackground,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (_, area) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Hidden on a short screen, such as in landscape with the keyboard
              // open, so the text field stays usable.
              if (area.maxHeight >=
                  SelectedImagesPreview.height + _minFieldHeight)
                SelectedImagesPreview(
                  images: _selectedImages,
                  onRemove: _removeImage,
                ),
              // Lets a long message scroll instead of overflowing.
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(7, 5.5, 9, 5.5),
                  child: ValueListenableBuilder(
                    valueListenable: isRecording,
                    builder: (context, isRecordingValue, _) => Row(
                      children: <Widget>[
                        if (!isRecordingValue) ...[
                          SizedBox.square(
                            dimension: 32,
                            child: GalleryActionButton(
                              style: IconButton.styleFrom(
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: (path, _) => _addImage(path),
                              icon: SvgPicture.asset(AppIcons.plus),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.all(
                                Radius.circular(15),
                              ),
                              border: Border.fromBorderSide(
                                BorderSide(
                                  width: 0.33,
                                  color: Color(0xFFB2B2B2),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (isRecordingValue &&
                                    controller != null &&
                                    !kIsWeb)
                                  Expanded(
                                    child: AudioWaveforms(
                                      size: const Size(double.maxFinite, 50),
                                      recorderController: controller!,
                                      margin: voiceRecordingConfig.margin,
                                      padding:
                                          voiceRecordingConfig.padding ??
                                          const EdgeInsets.symmetric(
                                            horizontal: 5,
                                          ),
                                      decoration:
                                          voiceRecordingConfig.decoration ??
                                          BoxDecoration(
                                            color: voiceRecordingConfig
                                                .backgroundColor,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                      waveStyle:
                                          voiceRecordingConfig.waveStyle ??
                                          WaveStyle(
                                            extendWaveform: true,
                                            showMiddleLine: false,
                                            waveColor:
                                                voiceRecordingConfig
                                                    .waveStyle
                                                    ?.waveColor ??
                                                Colors.black,
                                          ),
                                    ),
                                  )
                                else
                                  Expanded(
                                    child: TextField(
                                      maxLines: null,
                                      focusNode: _focusNode,
                                      controller: _textController,
                                      textAlignVertical:
                                          TextAlignVertical.bottom,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        letterSpacing: -0.02,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      decoration: const InputDecoration(
                                        isDense: true,
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.fromLTRB(
                                          10,
                                          4,
                                          16,
                                          4,
                                        ),
                                        hintStyle: TextStyle(
                                          color: Color(0xFF999999),
                                          fontSize: 16,
                                        ),
                                      ),
                                      onSubmitted: (_) => _sendMessage(),
                                    ),
                                  ),
                                if (!isRecordingValue) ...[
                                  SizedBox.square(
                                    dimension: 24,
                                    child: EmojiPickerActionButton(
                                      context: context,
                                      style: IconButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                      ),
                                      icon: SvgPicture.asset(AppIcons.sticker),
                                      onPressed: (emoji, replyMessage) {
                                        if (emoji?.isEmpty ?? true) return;
                                        _textController.text =
                                            _textController.text + emoji!;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        AnimatedSize(
                          alignment: Alignment.centerRight,
                          curve: Curves.easeInOut,
                          duration: const Duration(milliseconds: 400),
                          child: ListenableBuilder(
                            listenable: Listenable.merge([
                              _hasTextNotifier,
                              _selectedImages,
                            ]),
                            builder: (_, _) {
                              final canSend =
                                  _hasTextNotifier.value ||
                                  _selectedImages.value.isNotEmpty;
                              if (isRecordingValue) {
                                return Row(
                                  children: [
                                    SizedBox.square(
                                      dimension: 32,
                                      child: IconButton(
                                        onPressed: _cancelRecording,
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(
                                          Icons.stop_circle_outlined,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    SizedBox.square(
                                      dimension: 32,
                                      child: IconButton(
                                        onPressed: _recordOrStop,
                                        padding: EdgeInsets.zero,
                                        style: IconButton.styleFrom(
                                          backgroundColor: AppColors.uiTwoGreen,
                                        ),
                                        icon: SvgPicture.asset(AppIcons.send),
                                      ),
                                    ),
                                  ],
                                );
                              }
                              return Row(
                                children: canSend
                                    ? [
                                        SizedBox.square(
                                          dimension: 32,
                                          child: IconButton(
                                            onPressed: _sendMessage,
                                            padding: EdgeInsets.zero,
                                            style: IconButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.uiTwoGreen,
                                            ),
                                            icon: SvgPicture.asset(
                                              AppIcons.send,
                                            ),
                                          ),
                                        ),
                                      ]
                                    : [
                                        SizedBox.square(
                                          dimension: 32,
                                          child: CameraActionButton(
                                            icon: SvgPicture.asset(
                                              AppIcons.cameraOutline,
                                            ),
                                            style: IconButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                            ),
                                            onPressed: (path, _) =>
                                                _addImage(path),
                                          ),
                                        ),
                                        if (!kIsWeb) ...[
                                          const SizedBox(width: 7),
                                          SizedBox.square(
                                            dimension: 32,
                                            child: IconButton(
                                              onPressed: _recordOrStop,
                                              padding: EdgeInsets.zero,
                                              icon: SvgPicture.asset(
                                                AppIcons.mic,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _selectedImages.dispose();
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focusNode.dispose();
    _hasTextNotifier.dispose();
    final recorder = controller;
    if (recorder != null && isRecording.value) {
      unawaited(_discardRecording(recorder));
    } else if (!_isRecorderBusy) {
      recorder?.dispose();
    }
    // Starting: `_startRecording` still awaits `record()` and discards the
    // recording it started.
    isRecording.dispose();
    super.dispose();
  }

  /// Stops a recording whose screen was closed and deletes its file, or the
  /// microphone stays on.
  Future<void> _discardRecording(RecorderController recorder) async {
    try {
      await _deleteRecording(await recorder.stop());
    } finally {
      recorder.dispose();
    }
  }

  Future<void> _deleteRecording(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  void _onTextChanged() {
    _hasTextNotifier.value = _textController.text.trim().isNotEmpty;
  }

  void _addImage(String? path) {
    if (!mounted || path == null || path.isEmpty) return;
    _selectedImages.value = [..._selectedImages.value, path];
  }

  void _removeImage(String path) =>
      _selectedImages.value = List.of(_selectedImages.value)..remove(path);

  Future<void> _cancelRecording() async {
    if (_isRecorderBusy || !isRecording.value) return;
    _isRecorderBusy = true;
    try {
      await _deleteRecording(await controller?.stop());
      if (mounted) isRecording.value = false;
    } finally {
      _isRecorderBusy = false;
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    final images = _selectedImages.value;
    if (text.isEmpty && images.isEmpty) return;

    final now = DateTime.now();
    // Every image and the text are sent as the reply.
    final contents = [
      for (final image in images) (image, MessageType.image),
      if (text.isNotEmpty) (text, MessageType.text),
    ];
    for (final (index, (content, type)) in contents.indexed) {
      widget.chatController.addMessage(
        Message(
          // The messages share a timestamp, so the index keeps the ids unique.
          id: '${now.millisecondsSinceEpoch}_$index',
          message: content,
          createdAt: now,
          replyMessage: widget.replyMessage,
          messageType: type,
          sentBy: widget.chatController.currentUser.id,
        ),
      );
    }
    // Close the reply preview only after the reply was sent with the messages.
    ChatView.closeReplyMessageView(context);
    _selectedImages.value = const [];
    _textController.clear();
  }

  Future<void> _recordOrStop() async {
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
      await controller?.record(
        recorderSettings: voiceRecordingConfig.recorderSettings,
      );
    } catch (_) {
      if (!mounted) controller?.dispose();
      rethrow;
    }
    final recorder = controller;
    if (!mounted) {
      if (recorder != null) await _discardRecording(recorder);
      return;
    }
    // `record()` returns without recording when the permission is denied.
    isRecording.value = recorder?.isRecording ?? false;
    if (recorder != null && !recorder.hasPermission) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Allow the microphone in Settings to record.'),
          ),
        );
    }
  }

  Future<void> _stopRecording() async {
    final path = await controller?.stop();
    if (!mounted) {
      await _deleteRecording(path);
      return;
    }
    isRecording.value = false;
    if (path?.isEmpty ?? true) return;
    widget.chatController.addMessage(
      Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        message: path!,
        createdAt: DateTime.now(),
        messageType: MessageType.voice,
        replyMessage: widget.replyMessage,
        sentBy: widget.chatController.currentUser.id,
      ),
    );
    ChatView.closeReplyMessageView(context);
  }
}
