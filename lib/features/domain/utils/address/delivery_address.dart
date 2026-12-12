import 'package:rizqmart/features/domain/entities/main/address_entities.dart';

/// The single-line address stored on orders. The format is unchanged from
/// the previous checkout so admin tooling keeps reading it the same way.
String formatDeliveryAddress(AddressEntities a) =>
    '${a.fullName}, ${a.address1}, ${a.address2}, ${a.city}, ${a.state} - ${a.pincode}, Phone: ${a.phoneNumber}';

/// Short, readable address for cards and summaries.
String addressSummary(AddressEntities a) => [
      a.address1,
      a.address2,
      a.city,
      '${a.state} ${a.pincode}'.trim(),
    ].where((part) => part.trim().isNotEmpty).join(', ');
