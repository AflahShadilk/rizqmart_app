import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'product_grid.dart';
import 'product_layout_toggle.dart';

class AllProductsSection extends StatefulWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  final bool isSearching;
  const AllProductsSection(
      {super.key, required this.products, this.auth, this.isSearching = false});

  @override
  State<AllProductsSection> createState() => _AllProductsSectionState();
}

class _AllProductsSectionState extends State<AllProductsSection> {
  ProductCardLayout _layout = ProductCardLayout.grid;

  @override
  void initState() {
    super.initState();
    ProductLayoutPreference.load().then((saved) {
      if (mounted && saved != _layout) setState(() => _layout = saved);
    });
  }

  void _changeLayout(ProductCardLayout layout) {
    setState(() => _layout = layout);
    ProductLayoutPreference.save(layout);
  }

  Future<void> _openAll() async {
    await Navigator.pushNamed(context, AppRoutes.allProduct,
        arguments: widget.products);
    // See all can change the layout; keep Home in step when coming back.
    final saved = await ProductLayoutPreference.load();
    if (mounted && saved != _layout) setState(() => _layout = saved);
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              Text(
                  widget.isSearching
                      ? 'Search results (${widget.products.length})'
                      : 'Shop groceries',
                  style: Theme.of(context).textTheme.titleLarge),
              Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ProductLayoutToggle(
                        layout: _layout, onChanged: _changeLayout),
                    TextButton(
                        onPressed: _openAll, child: const Text('See all')),
                  ]),
            ]),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: ProductGrid(
              key: ValueKey(_layout),
              products: widget.products.take(8).toList(),
              layout: _layout,
              auth: widget.auth),
        ),
      ]);
}
