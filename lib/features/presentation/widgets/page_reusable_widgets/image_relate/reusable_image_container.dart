import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/image_not_support_icon.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/image_place_holder.dart';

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

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        height: height,
        width: width,
        color: Theme.of(context).colorScheme.primaryContainer,
        child: url.isEmpty
            ? _fallback(context)
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheHeight:
                    height.isFinite && height > 0 ? (height * 3).round() : null,
                memCacheWidth:
                    width.isFinite && width > 0 ? (width * 3).round() : null,
                imageBuilder: (context, provider) => Image(
                  image: provider,
                  fit: BoxFit.cover,
                  semanticLabel: fallbackName ?? 'Product image',
                ),
                placeholder: (context, url) => RectangularShimmerPlaceholder(
                  height: height,
                  width: width,
                ),
                errorWidget: (context, url, error) => _fallback(context),
              ),
      ),
    );
  }
}
