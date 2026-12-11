import 'package:equatable/equatable.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';

/// Entity representing an item added to the shopping cart, including its selected variant and quantity.
class CartEntities extends Equatable implements ShowProductEntities {
  @override
  final String id;
  @override
  final String name;
  @override
  final String brand;
  @override
  final String? description;
  @override
  final List<Map<String, dynamic>> variantDetails;
  final int count;
  final int variantIndex;
  final String userId;
  @override
  final double? discount;

  @override
  final double rating;
  @override
  final int reviewCount;

  /// Unit price recorded when the item was ordered; null for cart rows.
  final double? priceAtPurchase;

  const CartEntities({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.variantDetails,
    required this.count,
    required this.variantIndex,
    required this.userId,
    this.discount,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.priceAtPurchase,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        brand,
        description,
        variantDetails,
        count,
        variantIndex,
        userId,
        discount,
        rating,
        reviewCount,
        priceAtPurchase,
      ];
}
