import 'package:equatable/equatable.dart';
import 'package:rizqmart/features/domain/entities/main/wish_list_entities.dart';

/// Base abstract class representing actions modifying the wishlist catalogue.
abstract class WishListEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ToggleWishListEvent extends WishListEvent {
  final String productId;
  final String name;
  final String brand;
  final List<Map<String, dynamic>> variantDetails;
  final int variantIndex;
  final String userId;
  ToggleWishListEvent(this.productId, this.name, this.brand,
      this.variantDetails, this.variantIndex, this.userId);
  @override
  List<Object?> get props =>
      [productId, name, variantDetails, variantIndex, userId];
}

class GetAllWishListEvent extends WishListEvent {
  @override
  List<Object?> get props => [];
}

class AddtoWishListEvent extends WishListEvent {
  final String productId;
  final WishListEntities item;
  AddtoWishListEvent(this.productId, this.item);
  @override
  List<Object?> get props => [productId, item];
}

class DeleteWishListEvent extends WishListEvent {
  final String productId;
  DeleteWishListEvent(this.productId);
  @override
  List<Object?> get props => [productId];
}

class ResetWishListEvent extends WishListEvent {}

class WishListStreamEvent extends WishListEvent {
  final int generation;
  final List<WishListEntities>? items;
  final String? error;
  WishListStreamEvent(this.generation, {this.items, this.error});
}
