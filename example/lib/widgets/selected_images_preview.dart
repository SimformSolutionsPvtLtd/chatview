import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'selected_image_tile.dart';

/// Row of the images picked to send, each with a button to remove it.
///
/// Scrolls sideways when the images don't fit.
class SelectedImagesPreview extends StatelessWidget {
  const SelectedImagesPreview({
    required this.images,
    required this.onRemove,
    super.key,
  });

  final ValueListenable<List<String>> images;
  final ValueSetter<String> onRemove;

  static const _imageSize = 80.0;
  static const _padding = EdgeInsets.fromLTRB(8, 8, 8, 2);

  /// Height of the row while there are images to show.
  static final double height = _imageSize + _padding.vertical;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: images,
      builder: (_, paths, _) {
        if (paths.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: _padding,
            child: Row(
              spacing: 8,
              children: [
                for (final path in paths)
                  SelectedImageTile(
                    path: path,
                    size: _imageSize,
                    onRemove: () => onRemove(path),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
