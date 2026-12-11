import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/add_to_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/update_cartitem_quantity_usecase.dart';
import 'package:rizqmart/features/domain/utils/cook_tonight/ingredient_matcher.dart';

/// One product the shopper picked from the ingredient list.
class RecipeCartPick extends Equatable {
  final ProductMatch match;
  final int quantity;

  const RecipeCartPick(this.match, this.quantity);

  @override
  List<Object?> get props => [match.cartItemId, quantity];
}

sealed class RecipeCartState extends Equatable {
  const RecipeCartState();

  @override
  List<Object?> get props => [];
}

class RecipeCartIdle extends RecipeCartState {
  const RecipeCartIdle();
}

class RecipeCartAdding extends RecipeCartState {
  const RecipeCartAdding();
}

/// Result of one "Add to cart" press. Products are written one by one, so
/// some can succeed while others fail.
class RecipeCartDone extends RecipeCartState {
  final int added;

  /// Product names that could not be added, for the message.
  final List<String> failed;

  /// Cart item ids that could not be added, so they stay selected.
  final Set<String> failedIds;

  const RecipeCartDone(
      {required this.added, required this.failed, required this.failedIds});

  @override
  List<Object?> get props => [added, failed, failedIds];
}

/// Adds the picked products to the cart only when the shopper asks. Each
/// write waits for the cart repository, so the result says what really
/// reached the cart. The shared cart stream refreshes the cart screen.
class RecipeCartCubit extends Cubit<RecipeCartState> {
  final AddToCartUsecase _addToCart;
  final UpdateCartitemQuantityUsecase _updateQuantity;

  RecipeCartCubit(this._addToCart, this._updateQuantity)
      : super(const RecipeCartIdle());

  Future<void> addAll(
      List<RecipeCartPick> picks, List<CartEntities> cartItems) async {
    if (state is RecipeCartAdding || picks.isEmpty) return;
    emit(const RecipeCartAdding());
    var added = 0;
    final failed = <String>[];
    final failedIds = <String>{};
    for (final pick in picks) {
      final match = pick.match;
      final existing = cartItems
          .where((item) =>
              item.id == match.product.id &&
              item.variantIndex == match.variantIndex)
          .firstOrNull;
      // Adding an existing row would overwrite its count, so update it.
      final result = existing == null
          ? await _addToCart(
              match.product.id,
              CartEntities(
                  id: match.product.id,
                  name: match.product.name,
                  brand: match.product.brand,
                  description: match.product.description,
                  variantDetails: match.product.variantDetails,
                  count: pick.quantity,
                  variantIndex: match.variantIndex,
                  userId: '',
                  discount: match.product.discount))
          : await _updateQuantity(
              match.cartItemId, existing.count + pick.quantity);
      result.fold((_) {
        failed.add(match.product.name);
        failedIds.add(match.cartItemId);
      }, (_) => added++);
    }
    if (!isClosed) {
      emit(RecipeCartDone(added: added, failed: failed, failedIds: failedIds));
    }
  }
}
