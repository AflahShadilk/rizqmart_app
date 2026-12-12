import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/entities/main/review_entity.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/dashboard_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/review_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/dashboard/get_product_by_id_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/add_review_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/check_purchase_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/get_reviews_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/get_user_review_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/product/single_product_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/review/review_bloc.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/view_details_page.dart';
import 'package:rizqmart/features/presentation/pages/main/wishlist/wish_list_page.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'home_test_app.dart';

const detailProduct = ProductEntities(
    id: 'oil',
    name: 'Fixture oil',
    brand: 'Press',
    category: 'Pantry',
    description: 'Cold pressed fixture oil for offline tests.',
    discount: 10,
    rating: 4,
    reviewCount: 4,
    variantDetails: [
      {
        'unitName': '500',
        'unitType': 'ml',
        'mrp': 100,
        'quantity': 3,
        'imageUrls': <String>[]
      },
      {
        'unitName': '1',
        'unitType': 'L',
        'mrp': 180,
        'quantity': 0,
        'imageUrls': <String>[]
      },
    ]);

ReviewEntity fixtureReview(int index, {String userId = 'other'}) =>
    ReviewEntity(
        id: 'review$index',
        productId: 'oil',
        userId: userId,
        userName: 'Reviewer $index',
        rating: 4,
        comment: 'Fixture review $index',
        createdAt: DateTime(2026, 12, index + 1));

class ProductFixtureRepository implements DashboardRepository {
  ProductEntities? live = detailProduct;
  Failure? failure;
  final requested = <String>[];
  @override
  Stream<Either<Failure, ProductEntities>> getProductById(String id) {
    requested.add(id);
    return Stream.value(failure == null ? Right(live!) : Left(failure!));
  }

  @override
  Stream<Either<Failure, List<ProductEntities>>> getAllProducts() =>
      throw UnimplementedError();
}

class ReviewFixtureRepository implements ReviewRepository {
  List<ReviewEntity> reviews = List.generate(4, fixtureReview);
  bool purchased = false;
  ReviewEntity? own;
  bool failPurchaseCheck = false;
  final added = <ReviewEntity>[];
  @override
  Future<Either<Failure, void>> addReview(ReviewEntity review) async {
    added.add(review);
    reviews = [review, ...reviews];
    own = review;
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<ReviewEntity>>> getReviews(
          String productId) async =>
      Right(reviews);

  @override
  Future<Either<Failure, ReviewEntity?>> getUserReviewForProduct(
          String userId, String productId) async =>
      Right(own);

  @override
  Future<Either<Failure, bool>> hasUserPurchasedProduct(
          String userId, String productId) async =>
      failPurchaseCheck
          ? const Left(NetworkFailure('offline'))
          : Right(purchased);
}

class ProductFixtures {
  final home = HomeFixtures();
  final products = ProductFixtureRepository();
  final reviews = ReviewFixtureRepository();

  void register() {
    sl.registerFactory<ReviewBloc>(() => ReviewBloc(
        addReviewUseCase: AddReviewUseCase(repository: reviews),
        getReviewsUseCase: GetReviewsUseCase(repository: reviews),
        checkPurchaseUseCase: CheckPurchaseUseCase(repository: reviews),
        getUserReviewUseCase: GetUserReviewUseCase(repository: reviews),
        auth: home.auth));
    sl.registerFactory<SingleProductBloc>(() => SingleProductBloc(
        getProductByIdUseCase: GetProductByIdUseCase(products)));
  }

  Future<void> close() async {
    await sl.reset();
    await home.close();
  }
}

class ProductTestApp extends StatelessWidget {
  final ProductFixtures fixtures;
  final ShowProductEntities product;
  final int variantIndex;
  final bool wishlist;
  final bool dark;
  final double textScale;
  const ProductTestApp(
      {super.key,
      required this.fixtures,
      this.product = detailProduct,
      this.variantIndex = 0,
      this.wishlist = false,
      this.dark = false,
      this.textScale = 1});

  Route<dynamic> _route(RouteSettings settings) => MaterialPageRoute(
      settings: settings,
      builder: (_) {
        if (settings.name == AppRoutes.productDetails) {
          final args = settings.arguments as Map;
          return ProductDetailsPage(
              product: args['product'] as ShowProductEntities,
              variantIndex: args['variantIndex'] as int,
              auth: fixtures.home.auth);
        }
        if (settings.name == AppRoutes.wishList) {
          return FavoritePage(auth: fixtures.home.auth);
        }
        return Scaffold(body: Text(settings.name ?? 'Offline route'));
      });

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: fixtures.home.catalog),
            BlocProvider.value(value: fixtures.home.cart),
            BlocProvider.value(value: fixtures.home.wishlist),
            BlocProvider.value(value: fixtures.home.coupons),
            BlocProvider.value(value: fixtures.home.navigation),
            BlocProvider.value(value: fixtures.home.layout),
          ],
          child: MaterialApp(
              theme: dark ? AppTheme.dark : AppTheme.light,
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!),
              onGenerateInitialRoutes: (_) => [
                    _route(wishlist
                        ? const RouteSettings(name: AppRoutes.wishList)
                        : RouteSettings(
                            name: AppRoutes.productDetails,
                            arguments: {
                                'product': product,
                                'variantIndex': variantIndex
                              }))
                  ],
              onGenerateRoute: _route));
}

Future<void> productSettle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}
