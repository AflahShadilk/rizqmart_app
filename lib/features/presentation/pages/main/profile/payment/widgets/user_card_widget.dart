import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/saved_card_entity.dart';
import 'package:rizqmart/features/presentation/widgets/extensions/sized_box.dart';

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

/// A visually stylized card widget displaying a user's saved credit or debit card details.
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
    return Semantics(
      button: onTap != null,
      selected: isSelected,
      label:
          '${card.brand} card ending ${card.last4}, expires ${cardExpiryLabel(card)}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                Color(card.cardColor),
                Color(card.cardColor).withValues(alpha: 0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Color(card.cardColor).withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
            border: isSelected
                ? Border.all(color: context.cs.primary, width: 3)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    card.brand.toUpperCase(),
                    style: context.ts.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Colors.white),
                  if (onDelete != null)
                    IconButton(
                      tooltip: 'Remove card ending ${card.last4}',
                      onPressed: onDelete,
                      icon:
                          const Icon(Icons.delete_outline, color: Colors.white),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              20.h,
              Text(
                '**** **** **** ${card.last4}',
                style: context.ts.headlineSmall?.copyWith(
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              20.h,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CARD HOLDER',
                        style: context.ts.labelSmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      4.h,
                      Text(
                        card.cardHolderName.toUpperCase(),
                        style: context.ts.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EXPIRES',
                        style: context.ts.labelSmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      4.h,
                      Text(
                        isCardExpired(card, DateTime.now())
                            ? 'Expired ${cardExpiryLabel(card)}'
                            : cardExpiryLabel(card),
                        style: context.ts.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
