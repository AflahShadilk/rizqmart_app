import 'package:equatable/equatable.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';

/// Base abstract class for dashboard-related intent triggers.
abstract class DashEvent extends Equatable {
  const DashEvent();
  @override
  List<Object?> get props => [];
}

class LoadingProductsEvent extends DashEvent {
  const LoadingProductsEvent();
}

class LoadedProductEvent extends DashEvent {
  final List<ProductEntities> products;
  final int? generation;
  const LoadedProductEvent(this.products, {this.generation});
  @override
  List<Object?> get props => [products];
}

class ErrorLoadingProductEvent extends DashEvent {
  final String message;
  final int? generation;
  const ErrorLoadingProductEvent(this.message, {this.generation});
  @override
  List<Object?> get props => [message];
}

class ResetDashboardEvent extends DashEvent {
  const ResetDashboardEvent();
}
