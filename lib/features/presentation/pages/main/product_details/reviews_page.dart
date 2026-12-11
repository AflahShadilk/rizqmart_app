import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/review_entity.dart';
import 'package:rizqmart/features/presentation/bloc/main/review/review_bloc.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/add_review_dialog.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/widgets/review_card.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

/// All reviews for a product, with write/edit for customers who bought it.
class ReviewsPage extends StatefulWidget {
  final String productId;
  final String productName;
  final String? variantName;
  final FirebaseAuth? auth;

  const ReviewsPage({
    super.key,
    required this.productId,
    required this.productName,
    this.variantName,
    this.auth,
  });

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  @override
  void initState() {
    super.initState();
    final state = context.read<ReviewBloc>().state;
    if (state is! ReviewsWithPurchaseStatus && state is! ReviewsLoaded) {
      context
          .read<ReviewBloc>()
          .add(GetReviewsEvent(productId: widget.productId));
    }
  }

  Widget _list(List<ReviewEntity> reviews) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
        itemCount: reviews.length,
        separatorBuilder: (_, __) => const Divider(height: AppSpacing.xxl),
        itemBuilder: (_, index) => ReviewCard(review: reviews[index]),
      );

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReviewBloc>();
    return ResponsiveWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: Text('Reviews for ${widget.productName}',
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        floatingActionButton: BlocBuilder<ReviewBloc, ReviewState>(
          builder: (context, state) {
            if (state is! ReviewsWithPurchaseStatus || !state.hasPurchased) {
              return const SizedBox.shrink();
            }
            final editing = state.existingReview != null;
            return FloatingActionButton.extended(
              onPressed: () => openReviewDialog(context,
                  bloc: bloc,
                  productId: widget.productId,
                  variantName: widget.variantName,
                  existingReview: state.existingReview,
                  auth: widget.auth),
              label: Text(editing ? 'Edit your review' : 'Write a review'),
              icon: Icon(editing ? Icons.edit_outlined : Icons.rate_review),
            );
          },
        ),
        body: BlocBuilder<ReviewBloc, ReviewState>(
          buildWhen: (_, state) => state is! ReviewAddedSuccess,
          builder: (context, state) {
            final reviews = switch (state) {
              ReviewsWithPurchaseStatus(:final reviews) => reviews,
              ReviewsLoaded(:final reviews) => reviews,
              _ => null,
            };
            if (state is ReviewError) {
              return AppStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to load reviews',
                  message: 'Please check your connection and try again.',
                  isError: true,
                  actionLabel: 'Retry',
                  onAction: () =>
                      bloc.add(GetReviewsEvent(productId: widget.productId)));
            }
            if (reviews == null) {
              return const Center(
                  child: CircularProgressIndicator(
                      semanticsLabel: 'Loading reviews'));
            }
            if (reviews.isEmpty) {
              final canWrite =
                  state is ReviewsWithPurchaseStatus && state.hasPurchased;
              return AppStateView(
                  icon: Icons.rate_review_outlined,
                  title: 'No reviews yet',
                  message: canWrite
                      ? 'Be the first to review this product.'
                      : 'Customers who buy this product can review it.');
            }
            return _list(reviews);
          },
        ),
      ),
    );
  }
}
