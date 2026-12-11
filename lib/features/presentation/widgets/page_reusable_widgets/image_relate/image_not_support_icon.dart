import 'package:flutter/material.dart';

class ImageNotSupportIcon extends StatelessWidget {
  final ColorScheme colorScheme;
  final double? size;

  const ImageNotSupportIcon({
    super.key,
    required this.colorScheme,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Image unavailable',
      image: true,
      child: ExcludeSemantics(
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: colorScheme.onSurfaceVariant,
            size: size,
          ),
        ),
      ),
    );
  }
}
