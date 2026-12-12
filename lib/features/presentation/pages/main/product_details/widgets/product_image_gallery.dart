import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/image/image_index_cubit.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Swipeable variant images with a position indicator and previous/next
/// buttons, which also make the gallery usable without swipe gestures.
class ProductImageGallery extends StatefulWidget {
  final List<String> images;
  final String productName;
  final double height;
  final BorderRadius borderRadius;

  const ProductImageGallery({
    super.key,
    required this.images,
    required this.productName,
    this.height = 300,
    this.borderRadius =
        const BorderRadius.all(Radius.circular(AppSpacing.cardRadius)),
  });

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  final _controller = PageController();

  @override
  void didUpdateWidget(ProductImageGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.join() != widget.images.join()) {
      context.read<ImageIndexCubit>().change(0);
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(page,
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final images = widget.images;
    if (images.isEmpty) {
      return ProductImage(
          imageUrl: null,
          fallbackName: widget.productName,
          height: widget.height,
          borderRadius: widget.borderRadius);
    }
    return SizedBox(
      height: widget.height,
      child: BlocBuilder<ImageIndexCubit, int>(
        builder: (context, index) => Stack(children: [
          Semantics(
            label:
                '${widget.productName} image ${index + 1} of ${images.length}',
            image: true,
            child: PageView.builder(
              controller: _controller,
              onPageChanged: context.read<ImageIndexCubit>().change,
              itemCount: images.length,
              itemBuilder: (context, page) => ProductImage(
                  imageUrl: images[page],
                  fallbackName: widget.productName,
                  height: widget.height,
                  borderRadius: widget.borderRadius),
            ),
          ),
          if (images.length > 1) ...[
            Positioned(
              left: AppSpacing.xs,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filledTonal(
                    tooltip: 'Previous image',
                    onPressed: index > 0 ? () => _go(index - 1) : null,
                    icon: const Icon(Icons.chevron_left)),
              ),
            ),
            Positioned(
              right: AppSpacing.xs,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filledTonal(
                    tooltip: 'Next image',
                    onPressed:
                        index < images.length - 1 ? () => _go(index + 1) : null,
                    icon: const Icon(Icons.chevron_right)),
              ),
            ),
            Positioned(
              bottom: AppSpacing.md,
              left: 0,
              right: 0,
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    images.length,
                    (dot) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 8,
                      width: dot == index ? 20 : 8,
                      decoration: BoxDecoration(
                        color: dot == index
                            ? scheme.primary
                            : scheme.onSurface.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}
