import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/bloc/main/product/single_product_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/review/review_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/features/presentation/cubits/description/desicription_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/image/image_index_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/variantselection/variant_selection_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_description_section.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_image_gallery.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_offers_section.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_price_section.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_purchase_bar.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_review_section.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_title_section.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/product_variant_selector.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/like_button.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

/// Product details with live price/stock, variants, offers, reviews and a
/// sticky purchase bar.
class ProductDetailsPage extends StatefulWidget {
  final ShowProductEntities product;
  final int variantIndex;
  final FirebaseAuth? auth;

  const ProductDetailsPage({
    super.key,
    required this.product,
    this.variantIndex = 0,
    this.auth,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  // Wishlist entries use "<productId>_variant_<index>" ids.
  late final String _productId = widget.product.id.split('_variant_').first;
  late final _variant = VariantSelectionCubit()
    ..selectVariant(widget.variantIndex);
  final _imageIndex = ImageIndexCubit();
  final _description = DesicriptionCubit();
  late final ReviewBloc _reviews = sl<ReviewBloc>()
    ..add(GetReviewsEvent(productId: _productId));
  late final SingleProductBloc _live = sl<SingleProductBloc>()
    ..add(GetSingleProductEvent(_productId));

  @override
  void initState() {
    super.initState();
    final wishlist = context.read<WishListBloc>();
    final user = (widget.auth ?? FirebaseAuth.instance).currentUser;
    if (user != null && wishlist.state is! LoadedWishListState) {
      wishlist.add(GetAllWishListEvent());
    }
  }

  @override
  void dispose() {
    _variant.close();
    _imageIndex.close();
    _description.close();
    _reviews.close();
    _live.close();
    super.dispose();
  }

  void _selectVariant(int index) {
    _variant.selectVariant(index);
    _imageIndex.change(0);
  }

  List<String> _images(VariantValues values) {
    final images = values.variant?['imageUrls'];
    return images is List
        ? images
            .whereType<String>()
            .where((image) => image.trim().isNotEmpty)
            .toList()
        : const [];
  }

  List<Widget> _details(
      ShowProductEntities product, int index, VariantValues values,
      {required bool refreshFailed}) {
    final description = product.description?.trim() ?? '';
    return [
      if (refreshFailed)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Text('Unable to refresh this product. Showing saved details.',
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      ProductTitleSection(product: product),
      const SizedBox(height: AppSpacing.lg),
      ProductPriceSection(values: values),
      if (product.variantDetails.length > 1) ...[
        const SizedBox(height: AppSpacing.xl),
        ProductVariantSelector(
            product: product, selectedIndex: index, onSelected: _selectVariant),
      ],
      const SizedBox(height: AppSpacing.xl),
      ProductOffersSection(productId: _productId),
      if (description.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        ProductDescriptionSection(description: description),
      ],
      const SizedBox(height: AppSpacing.xl),
      ProductReviewSection(
          productId: _productId,
          productName: product.name,
          variantName: values.unit.isEmpty ? null : values.unit,
          auth: widget.auth),
      const SizedBox(height: AppSpacing.xl),
    ];
  }

  Widget _page(ShowProductEntities product, {required bool refreshFailed}) =>
      BlocBuilder<VariantSelectionCubit, int>(
        builder: (context, selected) {
          final index =
              selected >= 0 && selected < product.variantDetails.length
                  ? selected
                  : 0;
          final values = VariantValues.of(product, index);
          ProductImageGallery gallery(
                  {double height = 300, bool edge = false}) =>
              ProductImageGallery(
                  images: _images(values),
                  productName: product.name,
                  height: height,
                  borderRadius: edge
                      ? BorderRadius.zero
                      : const BorderRadius.all(
                          Radius.circular(AppSpacing.cardRadius)));
          final details =
              _details(product, index, values, refreshFailed: refreshFailed);
          return Scaffold(
            appBar: AppBar(
              title: Text(product.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              actions: [
                LikeButton(
                    productId: _productId,
                    productName: product.name,
                    brand: product.brand,
                    variantDetails: product.variantDetails,
                    selectedVariantIndex: index,
                    auth: widget.auth),
              ],
            ),
            body: LayoutBuilder(builder: (context, constraints) {
              final padding = AppSpacing.pagePadding(constraints.maxWidth);
              if (constraints.maxWidth >= 840) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: Padding(padding: padding, child: gallery())),
                        Expanded(
                          child: ListView(
                              key: const PageStorageKey('product-details'),
                              padding: padding,
                              children: details),
                        ),
                      ],
                    ),
                  ),
                );
              }
              // Phones: an edge-to-edge square photo, then the details on
              // a rounded sheet that overlaps the photo slightly.
              final photo = constraints.maxWidth.clamp(240.0, 480.0);
              return ListView(
                key: const PageStorageKey('product-details'),
                padding: EdgeInsets.zero,
                children: [
                  gallery(height: photo, edge: true),
                  Transform.translate(
                    offset: const Offset(0, -AppSpacing.lg),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppSpacing.dialogRadius)),
                      ),
                      child: Padding(
                        padding: padding.copyWith(top: AppSpacing.xl),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: details),
                      ),
                    ),
                  ),
                ],
              );
            }),
            bottomNavigationBar: product.variantDetails.isEmpty
                ? null
                : ProductPurchaseBar(
                    product: product,
                    productId: _productId,
                    variantIndex: index,
                    auth: widget.auth),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _variant),
        BlocProvider.value(value: _imageIndex),
        BlocProvider.value(value: _description),
        BlocProvider.value(value: _reviews),
        BlocProvider.value(value: _live),
      ],
      child: ResponsiveWrapper(
        child: BlocListener<ReviewBloc, ReviewState>(
          listener: (context, state) {
            if (state is ReviewAddedSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Thanks, your review is saved')));
            }
          },
          child: BlocBuilder<SingleProductBloc, SingleProductState>(
            builder: (context, state) => _page(
                state is SingleProductLoaded ? state.product : widget.product,
                refreshFailed: state is SingleProductError),
          ),
        ),
      ),
    );
  }
}
