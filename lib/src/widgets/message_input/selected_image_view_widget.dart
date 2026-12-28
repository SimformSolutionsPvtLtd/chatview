import 'package:material_ui/material_ui.dart';

import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/config_models/chat_view/message_input/message_input_config.dart';
import '../../utils/constants/constants.dart';
import '../../utils/local_file/local_file.dart';

class SelectedImageViewWidget extends StatelessWidget {
  const SelectedImageViewWidget({
    required this.messageInputConfig,
    this.isPreviewAboveEmpty = false,
    super.key,
  });

  /// Provides configuration for selected image view appearance.
  final MessageInputConfig? messageInputConfig;

  /// Whether the reply or editing preview above takes up no height, such as
  /// when a custom builder returns an empty widget.
  final bool isPreviewAboveEmpty;

  @override
  Widget build(BuildContext context) {
    final mqSize = MediaQuery.sizeOf(context);
    final editor = ChatViewProvider.of(context).editor;
    final config = messageInputConfig?.selectedImagesConfig;
    return ListenableBuilder(
      listenable: Listenable.merge([
        editor.selectedImages,
        editor.replyMessage,
        editor.editingMessage,
      ]),
      builder: (context, _) {
        final images = editor.selectedImages.value;
        if (config?.builder case final builder?) {
          return builder(images, editor.removeImage);
        } else if (images.isEmpty) {
          return const SizedBox.shrink();
        }
        // Another preview sits right above, so rounded top corners would show
        // the chat background between the two.
        final hasPreviewAbove =
            !isPreviewAboveEmpty &&
            (editor.isEditing || editor.replyMessage.value.message.isNotEmpty);
        return Container(
          width: mqSize.width,
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          decoration: BoxDecoration(
            color: messageInputConfig?.backgroundColor ?? Colors.white,
            borderRadius: hasPreviewAbove
                ? null
                : BorderRadius.only(
                    topLeft: textFieldBorderRadius.topLeft,
                    topRight: textFieldBorderRadius.topRight,
                  ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(images.length, (index) {
                final imagePath = images[index];
                return SizedBox(
                  height: config?.height ?? mqSize.height * 0.125,
                  child: Container(
                    margin:
                        config?.margin ??
                        const EdgeInsets.symmetric(horizontal: 10),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.all(
                            Radius.circular(config?.borderRadius ?? 12),
                          ),
                          child: Image(
                            image: localImage(imagePath),
                            height: mqSize.height * 0.125,
                          ),
                        ),
                        Positioned(
                          right: -10,
                          top: -10,
                          child: IconButton(
                            iconSize: config?.removeIconSize ?? 18,
                            icon:
                                config?.removeIcon ??
                                Icon(
                                  Icons.cancel,
                                  color:
                                      config?.removeIconColor ?? Colors.white,
                                  weight: 1,
                                ),
                            onPressed: () => editor.removeImage(imagePath),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
