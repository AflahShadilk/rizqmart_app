import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/saved_card_entity.dart';
import 'package:rizqmart/features/presentation/widgets/common/status_chip.dart';

/// Whether a saved card's expiry month has passed. Unknown expiry (0) counts
/// as expired so it is never charged blindly.
bool isCardExpired(SavedCardEntity card, DateTime now) {
  if (card.expiryMonth < 1 || card.expiryMonth > 12 || card.expiryYear < 1) {
    return true;
  }
  final year = card.expiryYear < 100 ? 2000 + card.expiryYear : card.expiryYear;
  // Cards are valid through the last day of their expiry month.
  return !now.isBefore(DateTime(year, card.expiryMonth + 1));
}

String cardExpiryLabel(SavedCardEntity card) {
  if (card.expiryMonth < 1 || card.expiryMonth > 12 || card.expiryYear < 1) {
    return '--/--';
  }
  final year = (card.expiryYear % 100).toString().padLeft(2, '0');
  return '${card.expiryMonth.toString().padLeft(2, '0')}/$year';
}

/// A saved card as a compact row: a small card shape in the card's colour
/// with its brand, the masked number and expiry, and a check when chosen or
/// a remove button on the saved cards page.
class UserCardWidget extends StatelessWidget {
  final SavedCardEntity card;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const UserCardWidget({
    super.key,
    required this.card,
    this.isSelected = false,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final expired = isCardExpired(card, DateTime.now());
    final brand = card.brand.trim().isEmpty ? 'Card' : card.brand.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Semantics(
        button: onTap != null,
        selected: isSelected,
        label:
            '$brand card ending ${card.last4}, expires ${cardExpiryLabel(card)}',
        child: Material(
          color: isSelected
              ? cs.primaryContainer.withValues(alpha: 0.45)
              : cs.surface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              side: BorderSide(
                  color: isSelected ? cs.primary : cs.outlineVariant,
                  width: isSelected ? 2 : 1)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(children: [
                ExcludeSemantics(
                  child: Container(
                    width: 56,
                    height: 38,
                    padding: const EdgeInsets.all(AppSpacing.xs + 2),
                    alignment: Alignment.bottomLeft,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: LinearGradient(
                        colors: [
                          Color(card.cardColor),
                          Color(card.cardColor).withValues(alpha: 0.75),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: FittedBox(
                      child: Text(brand.toUpperCase(),
                          style: context.ts.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontStyle: FontStyle.italic)),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('**** **** **** ${card.last4}',
                            style: context.ts.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700, letterSpacing: 1)),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (card.cardHolderName.trim().isNotEmpty)
                              Text(card.cardHolderName,
                                  style: context.ts.bodySmall
                                      ?.copyWith(color: cs.onSurfaceVariant)),
                            expired
                                ? StatusChip(
                                    label: 'Expired ${cardExpiryLabel(card)}',
                                    tone: StatusTone.error)
                                : Text('Expires ${cardExpiryLabel(card)}',
                                    style: context.ts.bodySmall
                                        ?.copyWith(color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle_rounded, color: cs.primary),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Remove card ending ${card.last4}',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
