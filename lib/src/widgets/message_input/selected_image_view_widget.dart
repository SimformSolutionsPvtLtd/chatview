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
    final config = messageInputConfig?.selectedImagesConfig;
    return ValueListenableBuilder<List<String>>(
      valueListenable: editor.selectedImages,
      builder: (context, images, child) {
        if (config?.builder case final builder?) {
          return builder(images, onImageRemove);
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
                  height: config?.height ?? mqSize.height / 6,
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
