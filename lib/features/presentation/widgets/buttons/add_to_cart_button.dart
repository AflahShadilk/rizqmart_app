import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/pages/main/cart/widget/cart_quantity_counter.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

class AddToCartButton extends StatefulWidget {
  final ShowProductEntities widget;
  final int variantIndex;
  final int count;
  final bool showQuantity;
  final int? availableQuantity;
  final bool enabled;
  final FirebaseAuth? auth;
  const AddToCartButton(
      {super.key,
      required this.widget,
      this.variantIndex = 0,
      this.count = 1,
      this.showQuantity = false,
      this.availableQuantity,
      this.enabled = true,
      this.auth});
  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton> {
  List<CartEntities> _items = [];
  bool _pending = false;
  @override
  void initState() {
    super.initState();
    final state = context.read<CartBloc>().state;
    if (state is CartLoadedState) _items = state.items;
  }

  void _request(CartEvent event) {
    if (_pending) return;
    final current = context.read<CartBloc>().state;
    if (event is AddToCartEvent &&
        current is CartLoadedState &&
        current.items.any((item) =>
            item.id == event.productId &&
            item.variantIndex == event.item.variantIndex)) {
      return;
    }
    if ((widget.auth ?? FirebaseAuth.instance).currentUser == null) {
      AppNavigation.showSignIn(context);
      return;
    }
    setState(() => _pending = true);
    context.read<CartBloc>().add(event);
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<CartBloc, CartState>(
        listener: (context, state) {
          if (state is CartLoadedState) _items = state.items;
          if (state is CartEmptyState) _items = [];
          if (state is CartLoadedState ||
              state is CartEmptyState ||
              state is CartErrorState) {
            setState(() => _pending = false);
          }
        },
        builder: (context, state) {
          final items = state is CartLoadedState
              ? state.items
              : state is CartEmptyState
                  ? <CartEntities>[]
                  : _items;
          final product = widget.widget;
          final item = items
              .where((item) =>
                  item.id == product.id &&
                  item.variantIndex == widget.variantIndex)
              .firstOrNull;
          final validVariant = widget.variantIndex >= 0 &&
              widget.variantIndex < product.variantDetails.length;
          final stock = widget.availableQuantity;
          final available = widget.enabled &&
              validVariant &&
              (!widget.showQuantity || (stock != null && stock > 0));
          if (widget.showQuantity && item != null) {
            final id = '${product.id}_variant_${widget.variantIndex}';
            return CartQuantityCounter(
                cartItemId: id,
                count: item.count,
                maxCount: !widget.enabled || stock == null
                    ? 0
                    : (stock < 20 ? stock : 20),
                allowRemove: true,
                enabled: !_pending,
                onIncrement: () => _request(IncrementQuantityEvent(id)),
                onDecrement: () => _request(DecrementQuantityEvent(id)));
          }
          void add() {
            if (item != null || !available || _pending) return;
            _request(AddToCartEvent(
                productId: product.id,
                item: CartEntities(
                    id: product.id,
                    name: product.name,
                    brand: product.brand,
                    description: product.description,
                    variantDetails: product.variantDetails,
                    count: widget.count,
                    variantIndex: widget.variantIndex,
                    userId: '',
                    discount: product.discount)));
          }

          if (!widget.showQuantity) {
            return IconButton.filled(
                tooltip: item == null
                    ? 'Add ${product.name} to cart'
                    : 'Already in cart',
                onPressed: available && item == null && !_pending ? add : null,
                icon: const Icon(Icons.add_shopping_cart_outlined));
          }
          return Tooltip(
              message: 'Add ${product.name} to cart',
              child: OutlinedButton.icon(
                  onPressed: available && !_pending ? add : null,
                  icon: _pending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.add, size: 20),
                  label: Text(_pending
                      ? 'Adding'
                      : available
                          ? 'Add'
                          : 'Unavailable')));
        },
      );
}
