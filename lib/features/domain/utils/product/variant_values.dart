import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';

/// Validated display values for one product variant. Malformed catalog data
/// yields null values so callers can avoid showing or selling a wrong price.
class VariantValues {
  final Map<String, dynamic>? variant;
  final double? mrp;
  final double discount;
  final double? price;
  final int? stock;
  final String? image;
  final String unit;

  const VariantValues._({
    required this.variant,
    required this.mrp,
    required this.discount,
    required this.price,
    required this.stock,
    required this.image,
    required this.unit,
  });

  factory VariantValues.of(ShowProductEntities product, [int index = 0]) {
    final variant = index >= 0 && index < product.variantDetails.length
        ? product.variantDetails[index]
        : null;
    final rawMrp = variant?['mrp'];
    final mrp = rawMrp is num && rawMrp.isFinite && rawMrp >= 0
        ? rawMrp.toDouble()
        : null;
    final rawDiscount = product.discount ?? 0;
    final validDiscount =
        rawDiscount.isFinite && rawDiscount >= 0 && rawDiscount <= 100;
    final discount = validDiscount ? rawDiscount : 0.0;
    final rawQuantity = variant?['quantity'];
    final images = variant?['imageUrls'];
    return VariantValues._(
      variant: variant,
      mrp: mrp,
      discount: discount,
      price: mrp == null || !validDiscount ? null : mrp * (1 - discount / 100),
      stock: rawQuantity is num && rawQuantity.isFinite && rawQuantity >= 0
          ? rawQuantity.floor()
          : null,
      image: images is List
          ? images
              .whereType<String>()
              .where((image) => image.trim().isNotEmpty)
              .firstOrNull
          : null,
      unit: variantLabel(variant),
    );
  }

  bool get hasOffer => discount > 0 && price != null;

  static String variantLabel(Map<String, dynamic>? variant) =>
      [variant?['unitName'], variant?['unitType']]
          .where((part) => part != null && part.toString().trim().isNotEmpty)
          .map((part) => part.toString().trim())
          .join(' ');
}
