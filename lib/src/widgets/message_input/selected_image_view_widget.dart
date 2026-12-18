import 'package:material_ui/material_ui.dart';

import '../../inherited_widgets/chat_view_provider.dart';
import '../../models/config_models/chat_view/message_input/send_message_configuration.dart';
import '../../utils/constants/constants.dart';
import '../../utils/local_file/local_file.dart';

class SelectedImageViewWidget extends StatelessWidget {
  const SelectedImageViewWidget({required this.sendMessageConfig, super.key});

  /// Provides configuration for selected image view appearance.
  final SendMessageConfiguration? sendMessageConfig;

  @override
  Widget build(BuildContext context) {
    final mqSize = MediaQuery.sizeOf(context);
    final editor = ChatViewProvider.of(context).editor;
    final onImageRemove = editor.removeImage;
    return ValueListenableBuilder<List<String>>(
      valueListenable: editor.selectedImages,
      builder: (context, images, child) {
        if (sendMessageConfig?.selectedImageViewBuilder != null) {
          return sendMessageConfig?.selectedImageViewBuilder?.call(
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
                      sendMessageConfig?.selectedImageViewHeight ??
                      mqSize.height / 6,
                  child: Container(
                    margin:
                        sendMessageConfig?.selectedImageMargin ??
                        const EdgeInsets.symmetric(horizontal: 10),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.all(
                            Radius.circular(
                              sendMessageConfig?.imageBorderRadius ?? 12,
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
                                sendMessageConfig?.removeImageIconSize ?? 18,
                            icon:
                                sendMessageConfig?.removeImageIcon ??
                                Icon(
                                  Icons.cancel,
                                  color:
                                      sendMessageConfig?.removeImageIconColor ??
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
