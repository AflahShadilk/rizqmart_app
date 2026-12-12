import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/bloc/main/review/review_bloc.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/reviews_page.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/add_review_dialog.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/review_card.dart';

/// Latest reviews with a link to all reviews. Writing a review is offered
/// only when the existing purchase check allows it.
class ProductReviewSection extends StatelessWidget {
  final String productId;
  final String productName;
  final String? variantName;
  final FirebaseAuth? auth;

  const ProductReviewSection({
    super.key,
    required this.productId,
    required this.productName,
    this.variantName,
    this.auth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<ReviewBloc>();
    return BlocBuilder<ReviewBloc, ReviewState>(
      buildWhen: (_, state) =>
          state is ReviewsWithPurchaseStatus ||
          state is ReviewsLoaded ||
          state is ReviewError ||
          state is ReviewLoading,
      builder: (context, state) {
        final reviews = switch (state) {
          ReviewsWithPurchaseStatus(:final reviews) => reviews,
          ReviewsLoaded(:final reviews) => reviews,
          _ => null,
        };
        final status = state is ReviewsWithPurchaseStatus ? state : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                    reviews == null || reviews.isEmpty
                        ? 'Reviews'
                        : 'Reviews (${reviews.length})',
                    style: theme.textTheme.titleMedium),
                if (reviews != null && reviews.length > 3)
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider.value(
                          value: bloc,
                          child: ReviewsPage(
                              productId: productId,
                              productName: productName,
                              variantName: variantName,
                              auth: auth),
                        ),
                      ),
                    ),
                    child: Text('See all ${reviews.length} reviews'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (state is ReviewLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(
                    child: CircularProgressIndicator(
                        semanticsLabel: 'Loading reviews')),
              )
            else if (state is ReviewError)
              Row(children: [
                Expanded(
                    child: Text('Unable to load reviews.',
                        style: TextStyle(color: theme.colorScheme.error))),
                TextButton(
                    onPressed: () =>
                        bloc.add(GetReviewsEvent(productId: productId)),
                    child: const Text('Retry')),
              ])
            else if (reviews != null && reviews.isEmpty)
              Text('No reviews yet.', style: theme.textTheme.bodyMedium)
            else if (reviews != null)
              for (final review in reviews.take(3)) ...[
                ReviewCard(review: review),
                const Divider(height: AppSpacing.xl),
              ],
            if (status != null && status.hasPurchased)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  icon: Icon(status.existingReview == null
                      ? Icons.rate_review_outlined
                      : Icons.edit_outlined),
                  label: Text(status.existingReview == null
                      ? 'Write a review'
                      : 'Edit your review'),
                  onPressed: () => openReviewDialog(context,
                      bloc: bloc,
                      productId: productId,
                      variantName: variantName,
                      existingReview: status.existingReview,
                      auth: auth),
                ),
              ),
          ],
        );
      },
    );
  }
}
