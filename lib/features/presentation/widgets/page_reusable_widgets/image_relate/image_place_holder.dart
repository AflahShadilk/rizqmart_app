import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerPlaceholder extends StatelessWidget {
  final double height;
  final double width;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  const ShimmerPlaceholder({
    super.key,
    this.height = 200,
    this.width = double.infinity,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: shape == BoxShape.rectangle ? borderRadius : null,
        shape: shape,
        color: scheme.surfaceContainerHighest,
      ),
    );
    return ExcludeSemantics(
      child: MediaQuery.disableAnimationsOf(context)
          ? placeholder
          : Shimmer.fromColors(
              baseColor: scheme.surfaceContainerHighest,
              highlightColor: scheme.surface,
              child: placeholder,
            ),
    );
  }
}

class CircularShimmerPlaceholder extends StatelessWidget {
  final double size;
  const CircularShimmerPlaceholder({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) => ShimmerPlaceholder(
        height: size,
        width: size,
        shape: BoxShape.circle,
      );
}

class RectangularShimmerPlaceholder extends StatelessWidget {
  final double height;
  final double width;
  final double borderRadius;

  const RectangularShimmerPlaceholder({
    super.key,
    this.height = 200,
    this.width = double.infinity,
    this.borderRadius = AppSpacing.radius,
  });

  @override
  Widget build(BuildContext context) => ShimmerPlaceholder(
        height: height,
        width: width,
        borderRadius: BorderRadius.circular(borderRadius),
      );
}
