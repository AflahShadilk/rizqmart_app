import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/product_layout_toggle.dart';

/// Heading of Home's product list: title, grid/list switch and See all.
/// The products themselves are a [SliverProductGrid] below it.
class AllProductsSection extends StatelessWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  final bool isSearching;
  const AllProductsSection(
      {super.key, required this.products, this.auth, this.isSearching = false});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                  isSearching
                      ? 'Search results (${products.length})'
                      : 'Shop groceries',
                  style: Theme.of(context).textTheme.titleLarge),
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                const ProductLayoutToggle(),
                TextButton(
                    onPressed: () => Navigator.pushNamed(
                        context, AppRoutes.allProduct,
                        arguments: products),
                    child: const Text('See all')),
              ]),
            ]),
        const SizedBox(height: 12),
      ]);
}
