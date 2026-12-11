import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rizqmart/features/domain/entities/main/review_entity.dart';
import 'package:rizqmart/features/domain/usecase/main/review/add_review_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/check_purchase_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/get_reviews_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/get_user_review_usecase.dart';

part 'review_event.dart';
part 'review_state.dart';

/// Business logic for submitting, retrieving, and validating product reviews by users.
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final AddReviewUseCase addReviewUseCase;
  final GetReviewsUseCase getReviewsUseCase;
  final CheckPurchaseUseCase checkPurchaseUseCase;
  final GetUserReviewUseCase getUserReviewUseCase;
  final FirebaseAuth? auth;

  ReviewBloc({
    required this.addReviewUseCase,
    required this.getReviewsUseCase,
    required this.checkPurchaseUseCase,
    required this.getUserReviewUseCase,
    this.auth,
  }) : super(ReviewInitial()) {
    on<AddReviewEvent>(_onAddReview);
    on<GetReviewsEvent>(_onGetReviews);
  }

  Future<void> _onAddReview(
    AddReviewEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewLoading());
    final result = await addReviewUseCase(event.review);
    result.fold(
      (failure) {
        emit(ReviewError(message: failure.message));
        add(GetReviewsEvent(productId: event.review.productId));
      },
      (_) {
        emit(ReviewAddedSuccess());
        add(GetReviewsEvent(productId: event.review.productId));
      },
    );
  }

  Future<void> _onGetReviews(
    GetReviewsEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewLoading());
    final reviewsResult = await getReviewsUseCase(event.productId);

    await reviewsResult.fold(
      (failure) async => emit(ReviewError(message: failure.message)),
      (reviews) async {
        final currentUser = (auth ?? FirebaseAuth.instance).currentUser;
        if (currentUser == null) {
          emit(
              ReviewsWithPurchaseStatus(reviews: reviews, hasPurchased: false));
          return;
        }
        final purchaseResult =
            await checkPurchaseUseCase(currentUser.uid, event.productId);
        final userReviewResult =
            await getUserReviewUseCase(currentUser.uid, event.productId);
        // Eligibility lookups failing must not hide the reviews themselves;
        // the user simply cannot write a review until they succeed.
        emit(ReviewsWithPurchaseStatus(
          reviews: reviews,
          hasPurchased: purchaseResult.getOrElse(() => false),
          existingReview: userReviewResult.getOrElse(() => null),
        ));
      },
    );
  }
}
