import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/image_not_support_icon.dart';

class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final double height;
  final double width;
  final BorderRadius borderRadius;
  final String? fallbackName;

  const ProductImage({
    super.key,
    required this.imageUrl,
    this.height = 110,
    this.width = double.infinity,
    this.borderRadius =
        const BorderRadius.all(Radius.circular(AppSpacing.radius)),
    this.fallbackName,
  });

  Widget _fallback(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = fallbackName?.trim() ?? '';
    if (name.isEmpty) {
      return ImageNotSupportIcon(colorScheme: scheme, size: AppSpacing.xl);
    }
    final parts = name.split(RegExp(r'\s+'));
    final initials = parts.length == 1
        ? parts.first.characters.first
        : '${parts.first.characters.first}${parts.last.characters.first}';
    return Semantics(
      label: 'Image unavailable for $name',
      image: true,
      child: ExcludeSemantics(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                initials.toUpperCase(),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Decode size in physical pixels for one side, or null when unknown.
  static int? _decodeSize(double logical, double ratio) =>
      logical.isFinite && logical > 0 ? (logical * ratio).round() : null;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        height: height,
        width: width,
        color: scheme.primaryContainer,
        child: url.isEmpty
            ? _fallback(context)
            : LayoutBuilder(builder: (context, constraints) {
                // Decode at the size actually drawn, so scrolling lists do
                // not hold full-resolution photos in memory. Only one side
                // is given to keep the aspect ratio for BoxFit.cover.
                final ratio = MediaQuery.devicePixelRatioOf(context);
                final decodeWidth = _decodeSize(constraints.maxWidth, ratio);
                return CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  memCacheWidth: decodeWidth,
                  memCacheHeight: decodeWidth == null
                      ? _decodeSize(constraints.maxHeight, ratio)
                      : null,
                  fadeInDuration: const Duration(milliseconds: 150),
                  fadeOutDuration: Duration.zero,
                  placeholderFadeInDuration: Duration.zero,
                  useOldImageOnUrlChange: true,
                  imageBuilder: (context, provider) => Image(
                    image: provider,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    semanticLabel: fallbackName ?? 'Product image',
                  ),
                  // A plain tint instead of a shimmer: dozens of animated
                  // placeholders made scrolling stutter on phones.
                  placeholder: (context, url) => ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: const SizedBox.expand(),
                  ),
                  errorWidget: (context, url, error) => _fallback(context),
                );
              }),
      ),
    );
  }
}
