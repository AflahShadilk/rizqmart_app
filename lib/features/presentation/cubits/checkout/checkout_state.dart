import 'package:equatable/equatable.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';

class CheckoutState extends Equatable {
  final AddressEntities? address;
  final String deliveryNotes;
  final bool preparing;
  final String? error;

  const CheckoutState({
    this.address,
    this.deliveryNotes = '',
    this.preparing = false,
    this.error,
  });

  CheckoutState copyWith({
    AddressEntities? Function()? address,
    String? deliveryNotes,
    bool? preparing,
    String? Function()? error,
  }) {
    return CheckoutState(
      address: address == null ? this.address : address(),
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      preparing: preparing ?? this.preparing,
      error: error == null ? this.error : error(),
    );
  }

  @override
  List<Object?> get props => [address, deliveryNotes, preparing, error];
}
