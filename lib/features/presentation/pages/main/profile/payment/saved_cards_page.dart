import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/bloc/payment/saved_cards/saved_cards_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/payment/saved_cards/saved_cards_event.dart';
import 'package:rizqmart/features/presentation/bloc/payment/saved_cards/saved_cards_state.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/payment/add_card_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/payment/widgets/user_card_widget.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/payment/widgets/empty_saved_cards_state.dart';
import 'package:rizqmart/features/domain/entities/main/saved_card_entity.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/common/show_toast_actions.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

// ---------------- Saved Cards Page ----------------

/// A page displaying all of the user's saved payment methods, with options to add or remove them.
class SavedCardsPage extends StatefulWidget {
  final FirebaseAuth? auth;
  const SavedCardsPage({super.key, this.auth});

  @override
  State<SavedCardsPage> createState() => _SavedCardsPageState();
}

class _SavedCardsPageState extends State<SavedCardsPage> {
  // ---------------- Variables ----------------

  String get currentUserId =>
      (widget.auth ?? FirebaseAuth.instance).currentUser?.uid ?? '';

  /// Last loaded list, kept while add/remove reloads so the page does not
  /// flash empty.
  List<SavedCardEntity>? _cards;

  // ---------------- Init State ----------------

  @override
  void initState() {
    super.initState();
    if (currentUserId.isNotEmpty) {
      context.read<SavedCardsBloc>().add(LoadSavedCardsEvent(currentUserId));
    }
  }

  // ---------------- Helper Methods ----------------

  void _navigateToAddCard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddCardPage(userId: currentUserId),
      ),
    );
  }

  Future<void> _deleteCard(SavedCardEntity card) async {
    final cards = context.read<SavedCardsBloc>();
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove card?'),
        content: Text(
            'Remove the ${card.brand} card ending ${card.last4} from your saved cards?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Remove', style: TextStyle(color: context.cs.error)),
          ),
        ],
      ),
    );
    if (remove ?? false) {
      cards.add(DeleteSavedCardEvent(card.id, currentUserId));
    }
  }

  // ---------------- Build Method ----------------

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Payment Methods'),
          actions: [
            IconButton(
              tooltip: 'Add card',
              onPressed: currentUserId.isEmpty ? null : _navigateToAddCard,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        body: BlocConsumer<SavedCardsBloc, SavedCardsState>(
          listener: (context, state) {
            if (state is SavedCardOperationSuccess) {
              showToast(context, state.message);
            }
            if (state is SavedCardsError) {
              showToast(context, state.message);
            }
          },
          builder: (context, state) {
            if (state is SavedCardsLoaded) _cards = state.cards;
            final cards = _cards;
            if (currentUserId.isEmpty) {
              return const AppStateView(
                icon: Icons.credit_card_off_outlined,
                title: 'Sign in to manage saved cards',
              );
            }
            if (cards == null) {
              if (state is SavedCardsError) {
                return AppStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to load saved cards',
                  message: 'Please check your connection and try again.',
                  isError: true,
                  actionLabel: 'Retry',
                  onAction: () => context
                      .read<SavedCardsBloc>()
                      .add(LoadSavedCardsEvent(currentUserId)),
                );
              }
              return const Center(
                  child: CircularProgressIndicator(
                      semanticsLabel: 'Loading saved cards'));
            }
            if (cards.isEmpty) {
              return EmptySavedCardsState(onAddCard: _navigateToAddCard);
            }
            return ListView(
              padding: context.pagePadding,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.lock_outline,
                      size: 18, color: context.cs.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Only the card brand, last 4 digits and expiry are stored. '
                      'Card numbers are handled by Stripe.',
                      style: context.ts.bodySmall
                          ?.copyWith(color: context.cs.onSurfaceVariant),
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                for (final card in cards)
                  UserCardWidget(
                    card: card,
                    onDelete: () => _deleteCard(card),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
