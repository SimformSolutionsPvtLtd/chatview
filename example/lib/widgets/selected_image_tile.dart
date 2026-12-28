import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// An image picked to send, with a button to remove it.
class SelectedImageTile extends StatelessWidget {
  const SelectedImageTile({
    required this.path,
    required this.size,
    required this.onRemove,
    super.key,
  });

  final String path;

  /// Width and height of the image.
  final double size;

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          child: Image(
            // On the web, the picker returns a URL instead of a file path.
            image: kIsWeb ? NetworkImage(path) : FileImage(File(path)),
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            onPressed: onRemove,
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.cancel, size: 20, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
