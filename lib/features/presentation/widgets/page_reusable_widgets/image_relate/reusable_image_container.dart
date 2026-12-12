import 'dart:math';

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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final url = imageUrl?.trim() ?? '';
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: width,
        child: url.isEmpty
            ? ColoredBox(
                color: scheme.primaryContainer, child: _fallback(context))
            : ColoredBox(
                color: scheme.surfaceContainerHigh,
                child: LayoutBuilder(builder: (context, constraints) {
                  final boxWidth = constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : height;
                  final boxHeight = constraints.maxHeight.isFinite
                      ? constraints.maxHeight
                      : height;
                  // Decode only one side so the photo keeps its shape; the
                  // longer box side times the screen density is enough for
                  // BoxFit.cover and keeps big catalog photos cheap to scroll.
                  final decode = (max(boxWidth, boxHeight) *
                          MediaQuery.devicePixelRatioOf(context))
                      .round()
                      .clamp(64, 1600);
                  return CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    width: boxWidth,
                    height: boxHeight,
                    memCacheWidth: boxWidth >= boxHeight ? decode : null,
                    memCacheHeight: boxWidth >= boxHeight ? null : decode,
                    fadeInDuration: const Duration(milliseconds: 150),
                    fadeOutDuration: Duration.zero,
                    placeholderFadeInDuration: Duration.zero,
                    useOldImageOnUrlChange: true,
                    imageBuilder: (context, provider) => Image(
                      image: provider,
                      fit: BoxFit.cover,
                      width: boxWidth,
                      height: boxHeight,
                      gaplessPlayback: true,
                      semanticLabel: fallbackName ?? 'Product image',
                    ),
                    // A still placeholder: dozens of animated shimmers in a
                    // scrolling grid cost frames on mid-range phones.
                    placeholder: (context, url) => Center(
                      child: Icon(Icons.image_outlined,
                          size: AppSpacing.xl,
                          color:
                              scheme.onSurfaceVariant.withValues(alpha: 0.35)),
                    ),
                    errorWidget: (context, url, error) => ColoredBox(
                        color: scheme.primaryContainer,
                        child: _fallback(context)),
                  );
                }),
              ),
      ),
    );
  }
}
