import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/domain/utils/address/delivery_address.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/widgets/checkout_section.dart';
import 'package:rizqmart/features/presentation/widgets/common/status_chip.dart';

/// Delivery address step. [addresses] is null while the saved list loads.
class CheckoutAddressSection extends StatelessWidget {
  final List<AddressEntities>? addresses;
  final AddressEntities? selected;
  final bool loadFailed;
  final VoidCallback onChange;
  final VoidCallback onAdd;
  final VoidCallback onRetry;

  const CheckoutAddressSection({
    super.key,
    required this.addresses,
    required this.selected,
    required this.loadFailed,
    required this.onChange,
    required this.onAdd,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final address = selected;
    return CheckoutSection(
      step: 1,
      title: 'Delivery address',
      action: address == null
          ? null
          : TextButton(onPressed: onChange, child: const Text('Change')),
      child: () {
        if (address != null) return _AddressSummary(address: address);
        if (loadFailed) {
          return Row(children: [
            Expanded(
              child: Text('Unable to load your addresses.',
                  style:
                      context.ts.bodyMedium?.copyWith(color: context.cs.error)),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ]);
        }
        if (addresses == null) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: Center(
                child: CircularProgressIndicator(
                    semanticsLabel: 'Loading addresses')),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add an address to see delivery details.',
                style: context.ts.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Add address'),
            ),
          ],
        );
      }(),
    );
  }
}

class _AddressSummary extends StatelessWidget {
  final AddressEntities address;
  const _AddressSummary({required this.address});

  @override
  Widget build(BuildContext context) {
    final muted =
        context.ts.bodySmall?.copyWith(color: context.cs.onSurfaceVariant);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: context.cs.primaryContainer,
          child: Icon(Icons.location_on_outlined,
              color: context.cs.onPrimaryContainer),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(address.fullName,
                      style: context.ts.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  if (address.label.trim().isNotEmpty)
                    StatusChip(label: address.label),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(addressSummary(address), style: context.ts.bodyMedium),
              Text('Phone: ${address.phoneNumber}', style: muted),
            ],
          ),
        ),
      ],
    );
  }
}
