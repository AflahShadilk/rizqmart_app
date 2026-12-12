import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/widgets/common/status_chip.dart';

enum _AddressAction { makeDefault, edit, delete }

/// Address card: label chip, default badge, name, phone and address, with
/// set-default, edit and delete in a menu.
class AddressCard extends StatelessWidget {
  final AddressEntities address;
  final String userId;
  final VoidCallback onEdit;

  const AddressCard({
    super.key,
    required this.address,
    required this.userId,
    required this.onEdit,
  });

  void _onAction(BuildContext context, _AddressAction action) {
    switch (action) {
      case _AddressAction.makeDefault:
        context
            .read<AddressBloc>()
            .add(SetDefaultAddressEvent(userId: userId, addressId: address.id));
      case _AddressAction.edit:
        onEdit();
      case _AddressAction.delete:
        _showDeleteDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final muted = context.ts.bodyMedium?.copyWith(color: cs.onSurfaceVariant);
    final lines = [
      [address.address1, address.address2]
          .where((part) => part.trim().isNotEmpty)
          .join(', '),
      '${address.city}, ${address.state} - ${address.pincode}',
    ];
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(
            color: address.isDefault ? cs.primary : cs.outlineVariant,
            width: address.isDefault ? 1.5 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: cs.primaryContainer.withValues(alpha: 0.7),
                  child: Icon(_getLabelIcon(address.label),
                      size: 20, color: cs.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(address.fullName,
                              style: context.ts.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          if (address.label.trim().isNotEmpty)
                            StatusChip(label: address.label),
                          if (address.isDefault)
                            const StatusChip(
                                label: 'Default', tone: StatusTone.success),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final line in lines)
                        Text(line, style: context.ts.bodyMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Phone: ${address.phoneNumber}', style: muted),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<_AddressAction>(
                tooltip: 'Address options for ${address.fullName}',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) => _onAction(context, action),
                itemBuilder: (_) => [
                  if (!address.isDefault)
                    const PopupMenuItem(
                        value: _AddressAction.makeDefault,
                        child: ListTile(
                            leading: Icon(Icons.check_circle_outline),
                            title: Text('Set as default'))),
                  const PopupMenuItem(
                      value: _AddressAction.edit,
                      child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Edit'))),
                  PopupMenuItem(
                      value: _AddressAction.delete,
                      child: ListTile(
                          leading: Icon(Icons.delete_outline, color: cs.error),
                          title: Text('Delete',
                              style: TextStyle(color: cs.error)))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Helper Methods ----------------

  IconData _getLabelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_outlined;
      case 'work':
        return Icons.work_outline;
      case 'other':
        return Icons.location_on_outlined;
      default:
        return Icons.location_on_outlined;
    }
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text(
            'Remove ${address.label.trim().isEmpty ? 'this address' : 'your ${address.label} address'} from your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<AddressBloc>().add(
                    DeleteAddressEvent(
                      userId: userId,
                      addressId: address.id,
                    ),
                  );
              Navigator.pop(dialogContext);
            },
            style: TextButton.styleFrom(
              foregroundColor: context.cs.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
