import 'package:material_ui/material_ui.dart';

import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/config_models/chat_view/message_input/message_input_config.dart';
import '../../utils/constants/constants.dart';
import '../../utils/local_file/local_file.dart';

class SelectedImageViewWidget extends StatelessWidget {
  const SelectedImageViewWidget({required this.messageInputConfig, super.key});

  /// Provides configuration for selected image view appearance.
  final MessageInputConfig? messageInputConfig;

  @override
  Widget build(BuildContext context) {
    final mqSize = MediaQuery.sizeOf(context);
    final editor = ChatViewProvider.of(context).editor;
    final onImageRemove = editor.removeImage;
    return ValueListenableBuilder<List<String>>(
      valueListenable: editor.selectedImages,
      builder: (context, images, child) {
        if (messageInputConfig?.selectedImageViewBuilder != null) {
          return messageInputConfig?.selectedImageViewBuilder?.call(
                images,
                onImageRemove,
              ) ??
              const SizedBox.shrink();
        } else if (images.isEmpty) {
          return const SizedBox.shrink();
        }
        return Container(
          width: mqSize.width,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: textFieldBorderRadius,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(images.length, (index) {
                final imagePath = images[index];
                return SizedBox(
                  height:
                      messageInputConfig?.selectedImageViewHeight ??
                      mqSize.height / 6,
                  child: Container(
                    margin:
                        messageInputConfig?.selectedImageMargin ??
                        const EdgeInsets.symmetric(horizontal: 10),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.all(
                            Radius.circular(
                              messageInputConfig?.imageBorderRadius ?? 12,
                            ),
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
                            iconSize:
                                messageInputConfig?.removeImageIconSize ?? 18,
                            icon:
                                messageInputConfig?.removeImageIcon ??
                                Icon(
                                  Icons.cancel,
                                  color:
                                      messageInputConfig
                                          ?.removeImageIconColor ??
                                      Colors.white,
                                  weight: 1,
                                ),
                            onPressed: () => onImageRemove(imagePath),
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
