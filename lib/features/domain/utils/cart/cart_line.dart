import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';

enum CartLineProblem { unavailable, priceUnavailable, outOfStock, exceedsStock }

/// Display and checkout readiness for one cart row. The price is the one
/// stored on the cart item (what checkout charges); stock comes from the live
/// catalog when it is loaded, otherwise from the cart snapshot.
class CartLine {
  final CartEntities item;
  final VariantValues values;
  final int? stock;
  final CartLineProblem? problem;

  /// Existing per-item cart limit enforced by the cart data source.
  static const int cartLimit = 20;

  const CartLine._(this.item, this.values, this.stock, this.problem);

  factory CartLine.of(CartEntities item, List<ProductEntities>? catalog) {
    final values = VariantValues.of(item, item.variantIndex);
    VariantValues? live;
    var missing = values.variant == null;
    if (catalog != null) {
      final product = catalog.where((p) => p.id == item.id).firstOrNull;
      live =
          product == null ? null : VariantValues.of(product, item.variantIndex);
      missing = missing || live?.variant == null;
    }
    final stock = live?.stock ?? values.stock;
    final CartLineProblem? problem;
    if (missing) {
      problem = CartLineProblem.unavailable;
    } else if (values.price == null) {
      problem = CartLineProblem.priceUnavailable;
    } else if (stock == 0) {
      problem = CartLineProblem.outOfStock;
    } else if (stock != null && item.count > stock) {
      problem = CartLineProblem.exceedsStock;
    } else {
      problem = null;
    }
    return CartLine._(item, values, stock, problem);
  }

  String get cartItemId => '${item.id}_variant_${item.variantIndex}';

  int get maxQuantity =>
      stock == null || stock! > cartLimit ? cartLimit : stock!;

  double? get lineTotal =>
      values.price == null ? null : values.price! * item.count;

  String? get problemMessage => switch (problem) {
        CartLineProblem.unavailable => 'No longer available',
        CartLineProblem.priceUnavailable => 'Price unavailable',
        CartLineProblem.outOfStock => 'Out of stock',
        CartLineProblem.exceedsStock => 'Only $stock left',
        null => null,
      };
}

List<CartLine> cartLines(
        List<CartEntities> items, List<ProductEntities>? catalog) =>
    [for (final item in items) CartLine.of(item, catalog)];

String rupees(double amount) => '₹${amount.toStringAsFixed(2)}';
