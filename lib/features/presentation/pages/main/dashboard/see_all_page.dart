import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'widgets/product_grid.dart';
import 'widgets/product_layout_toggle.dart';

class AllProductsPage extends StatefulWidget {
  final List<ProductEntities> products;
  final FirebaseAuth? auth;
  const AllProductsPage({super.key, required this.products, this.auth});

  @override
  State<AllProductsPage> createState() => _AllProductsPageState();
}

class _AllProductsPageState extends State<AllProductsPage> {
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

  void _showError(String message) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
          listeners: [
            BlocListener<CartBloc, CartState>(listener: (context, state) {
              if (state is CartErrorState) _showError(state.message);
            }),
            BlocListener<WishListBloc, WishListState>(
                listener: (context, state) {
              if (state is FailureWishListState) _showError(state.message);
            }),
          ],
          child: Scaffold(
            appBar: AppBar(
              title: const Text('All products'),
              actions: [
                if (widget.products.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: ProductLayoutToggle(
                        layout: _layout, onChanged: _changeLayout),
                  ),
              ],
            ),
            body: widget.products.isEmpty
                ? const AppStateView(
                    icon: Icons.shopping_basket_outlined,
                    title: 'No products yet',
                    message: 'Please check back soon.')
                : ProductGrid(
                    key: ValueKey(_layout),
                    products: widget.products,
                    auth: widget.auth,
                    layout: _layout,
                    scrollable: true,
                    padding: AppSpacing.pagePadding(
                        MediaQuery.sizeOf(context).width)),
          ));
}
