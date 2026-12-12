import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

/// The app's one add-to-cart control. With [showQuantity] it is an "Add"
/// pill that turns into a green `– n +` stepper once the item is in the
/// cart; without it, a compact icon button. Every change waits for the cart
/// to confirm before the pill updates.
class AddToCartButton extends StatefulWidget {
  final ShowProductEntities widget;

  /// Cart product id when it differs from [widget]'s id (wishlist snapshots
  /// carry `<id>_variant_<n>` ids).
  final String? productId;
  final int variantIndex;
  final int count;
  final bool showQuantity;
  final int? availableQuantity;
  final bool enabled;
  final FirebaseAuth? auth;

  /// Taller pill with a longer label, for sticky purchase bars.
  final bool large;

  /// Fill the available width (grid cards and purchase bars).
  final bool expand;

  /// Called once the cart confirms a new item from this control.
  final VoidCallback? onAdded;

  /// Called with the cart's message when a change from this control fails.
  final ValueChanged<String>? onFailed;
  const AddToCartButton(
      {super.key,
      required this.widget,
      this.productId,
      this.variantIndex = 0,
      this.count = 1,
      this.showQuantity = false,
      this.availableQuantity,
      this.enabled = true,
      this.auth,
      this.large = false,
      this.expand = false,
      this.onAdded,
      this.onFailed});
  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton> {
  List<CartEntities> _items = [];
  bool _pending = false;
  bool _adding = false;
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
    HapticFeedback.lightImpact();
    setState(() {
      _pending = true;
      _adding = event is AddToCartEvent;
    });
    context.read<CartBloc>().add(event);
  }

  String get _id => widget.productId ?? widget.widget.id;

  CartEntities? _inCart(List<CartEntities> items) => items
      .where(
          (item) => item.id == _id && item.variantIndex == widget.variantIndex)
      .firstOrNull;

  @override
  Widget build(BuildContext context) => BlocConsumer<CartBloc, CartState>(
        listener: (context, state) {
          if (state is CartLoadedState) _items = state.items;
          if (state is CartEmptyState) _items = [];
          if (state is CartLoadedState ||
              state is CartEmptyState ||
              state is CartErrorState) {
            final added = _adding && _inCart(_items) != null;
            final failed = _pending && state is CartErrorState;
            setState(() {
              _pending = false;
              _adding = false;
            });
            if (added) widget.onAdded?.call();
            if (failed) widget.onFailed?.call(state.message);
          }
        },
        builder: (context, state) {
          final items = state is CartLoadedState
              ? state.items
              : state is CartEmptyState
                  ? <CartEntities>[]
                  : _items;
          final product = widget.widget;
          final item = _inCart(items);
          final validVariant = widget.variantIndex >= 0 &&
              widget.variantIndex < product.variantDetails.length;
          final stock = widget.availableQuantity;
          final available = widget.enabled &&
              validVariant &&
              (!widget.showQuantity || (stock != null && stock > 0));
          void add() {
            if (item != null || !available || _pending) return;
            _request(AddToCartEvent(
                productId: _id,
                item: CartEntities(
                    id: _id,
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
          final height = widget.large ? 52.0 : 40.0;
          final Widget child;
          if (item != null) {
            final id = '${_id}_variant_${widget.variantIndex}';
            final max = !widget.enabled || stock == null
                ? 0
                : (stock < CartLine.cartLimit ? stock : CartLine.cartLimit);
            child = _Stepper(
                key: const ValueKey('stepper'),
                height: height,
                count: item.count,
                canIncrease: !_pending && item.count < max,
                enabled: !_pending,
                onIncrement: () => _request(IncrementQuantityEvent(id)),
                onDecrement: () => _request(DecrementQuantityEvent(id)));
          } else {
            final String label;
            if (_pending) {
              label = 'Adding';
            } else if (available) {
              label = widget.large ? 'Add to cart' : 'Add';
            } else if (widget.large &&
                widget.enabled &&
                validVariant &&
                stock == 0) {
              label = 'Out of stock';
            } else {
              label = 'Unavailable';
            }
            child = Tooltip(
              key: const ValueKey('add'),
              message: 'Add ${product.name} to cart',
              child: SizedBox(
                height: height,
                width: widget.expand ? double.infinity : null,
                child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        minimumSize: Size(height, height),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: const StadiumBorder()),
                    onPressed: available && !_pending ? add : null,
                    icon: _pending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(
                            available
                                ? Icons.add_rounded
                                : Icons.remove_shopping_cart_outlined,
                            size: 20),
                    label: Text(label,
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
              ),
            );
          }
          return AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: child);
        },
      );
}

/// Green pill stepper showing the cart quantity.
class _Stepper extends StatelessWidget {
  final double height;
  final int count;
  final bool canIncrease;
  final bool enabled;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _Stepper(
      {super.key,
      required this.height,
      required this.count,
      required this.canIncrease,
      required this.enabled,
      required this.onIncrement,
      required this.onDecrement});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconStyle = IconButton.styleFrom(
        foregroundColor: scheme.onPrimary,
        disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.4));
    return Container(
      height: height,
      decoration:
          ShapeDecoration(color: scheme.primary, shape: const StadiumBorder()),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(
            style: iconStyle,
            tooltip: count <= 1 ? 'Remove from cart' : 'Decrease quantity',
            onPressed: enabled ? onDecrement : null,
            icon: Icon(count <= 1 ? Icons.delete_outline : Icons.remove_rounded,
                size: 20)),
        Flexible(
          child: Semantics(
              liveRegion: true,
              label: 'Quantity $count',
              child: ExcludeSemantics(
                  child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Text('$count',
                    key: ValueKey(count),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: scheme.onPrimary)),
              ))),
        ),
        IconButton(
            style: iconStyle,
            tooltip: 'Increase quantity',
            onPressed: canIncrease ? onIncrement : null,
            icon: const Icon(Icons.add_rounded, size: 20)),
      ]),
    );
  }
}
