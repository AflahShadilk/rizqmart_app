import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/product_layout_toggle.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';
import 'widgets/product_grid.dart';
import 'widgets/product_sort_row.dart';

class AllProductsPage extends StatefulWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  const AllProductsPage({super.key, required this.products, this.auth});

  @override
  State<AllProductsPage> createState() => _AllProductsPageState();
}

class _AllProductsPageState extends State<AllProductsPage> {
  ProductSort _sort = ProductSort.featured;
  late List<ProductEntities> _sorted = widget.products;

  void _select(ProductSort sort) => setState(() {
        _sort = sort;
        _sorted = sortProducts(widget.products, sort);
      });

  void _showError(BuildContext context, String message) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
          listeners: [
            BlocListener<CartBloc, CartState>(listener: (context, state) {
              if (state is CartErrorState) {
                _showError(context, state.message);
              }
            }),
            BlocListener<WishListBloc, WishListState>(
                listener: (context, state) {
              if (state is FailureWishListState) {
                _showError(context, state.message);
              }
            }),
          ],
          child: Scaffold(
            appBar: AppBar(title: const Text('All products'), actions: const [
              Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: ProductLayoutToggle()),
            ]),
            body: widget.products.isEmpty
                ? const AppStateView(
                    icon: Icons.shopping_basket_outlined,
                    title: 'No products yet',
                    message: 'Please check back soon.')
                : Padding(
                    padding: AppSpacing.pagePadding(
                        MediaQuery.sizeOf(context).width),
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm),
                          child: ProductSortRow(
                              selected: _sort, onSelected: _select)),
                      Expanded(
                          child: ProductGrid(
                              products: _sorted,
                              auth: widget.auth,
                              scrollable: true)),
                    ])),
          ));
}
