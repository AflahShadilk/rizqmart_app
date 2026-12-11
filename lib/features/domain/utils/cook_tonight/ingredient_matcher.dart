import 'package:rizqmart/features/domain/entities/main/ingredient_entity.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';

/// One store product that may fit an AI ingredient. Only variants with a
/// valid price are offered, so the shopper never sees a guessed price.
class ProductMatch {
  final ProductEntities product;
  final int variantIndex;
  final VariantValues values;

  const ProductMatch(this.product, this.variantIndex, this.values);

  double get price => values.price!;
  int get stock => values.stock ?? 0;
  bool get inStock => stock > 0;

  /// Most of this variant the cart can hold, before counting what is
  /// already in the cart.
  int get maxQuantity =>
      stock > CartLine.cartLimit ? CartLine.cartLimit : stock;

  String get cartItemId => '${product.id}_variant_$variantIndex';
}

class IngredientMatch {
  final IngredientEntity ingredient;

  /// Best first; empty when nothing in the catalog fits.
  final List<ProductMatch> candidates;

  const IngredientMatch(this.ingredient, this.candidates);

  bool get found => candidates.isNotEmpty;
}

/// Matches AI ingredient names to catalog products by shared words. It is a
/// plain text match, not a recommendation, so the UI labels every result as
/// a possible match and lets the shopper change or skip it.
abstract final class IngredientMatcher {
  static const int maxCandidates = 3;

  static const _ignored = {
    'a',
    'an',
    'and',
    'or',
    'of',
    'the',
    'to',
    'for',
    'with',
    'fresh',
    'chopped',
    'sliced',
    'diced',
    'minced',
    'boneless',
    'skinless',
    'large',
    'small',
    'medium',
    'whole',
    'optional',
    'taste',
    'ground',
    'raw',
  };

  static List<IngredientMatch> match(
      List<IngredientEntity> ingredients, List<ProductEntities> catalog) {
    return [
      for (final ingredient in ingredients)
        IngredientMatch(ingredient, _candidates(ingredient.name, catalog)),
    ];
  }

  static List<ProductMatch> _candidates(
      String ingredientName, List<ProductEntities> catalog) {
    final wanted = words(ingredientName);
    if (wanted.isEmpty) return const [];
    final scored = <(int, ProductMatch)>[];
    for (final product in catalog) {
      final name = words(product.name);
      if (name.isEmpty) continue;
      final int score;
      if (name.containsAll(wanted)) {
        score = 2;
      } else if (wanted.containsAll(name)) {
        score = 1;
      } else {
        continue;
      }
      final variant = _bestVariant(product);
      if (variant != null) scored.add((score, variant));
    }
    scored.sort((a, b) {
      if (a.$1 != b.$1) return b.$1 - a.$1;
      if (a.$2.inStock != b.$2.inStock) return a.$2.inStock ? -1 : 1;
      return a.$2.product.name.length - b.$2.product.name.length;
    });
    return scored.take(maxCandidates).map((entry) => entry.$2).toList();
  }

  /// First priced variant in stock, otherwise the first priced variant.
  static ProductMatch? _bestVariant(ProductEntities product) {
    ProductMatch? fallback;
    for (var i = 0; i < product.variantDetails.length; i++) {
      final values = VariantValues.of(product, i);
      if (values.price == null) continue;
      final match = ProductMatch(product, i, values);
      if (match.inStock) return match;
      fallback ??= match;
    }
    return fallback;
  }

  /// Lowercase singular words without filler such as "fresh" or "chopped".
  static Set<String> words(String text) => text
      .toLowerCase()
      .split(RegExp(r'[^a-z]+'))
      .where((word) => word.length > 1 && !_ignored.contains(word))
      .map(_singular)
      .toSet();

  static String _singular(String word) {
    if (word.length > 4 && word.endsWith('ies')) {
      return '${word.substring(0, word.length - 3)}y';
    }
    if (word.length > 4 && word.endsWith('oes')) {
      return word.substring(0, word.length - 2);
    }
    if (word.length > 3 && word.endsWith('s') && !word.endsWith('ss')) {
      return word.substring(0, word.length - 1);
    }
    return word;
  }
}
