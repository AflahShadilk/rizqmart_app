import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/data/model/main/explore_model.dart';
import 'package:rizqmart/features/domain/entities/main/explore_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/explore_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/explore/get_category_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/explore/get_productbycategory_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/explore/get_products_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/explore/search_products_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/explore_page.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/product_by_category_page.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'home_test_app.dart';

const appleProduct = ExploreEntities(
    id: 'apple',
    name: 'Fixture apples',
    brand: 'Orchard',
    category: 'Fruits',
    categoryImage: '',
    discount: 10,
    features: false,
    variantDetails: [
      {
        'unitName': '500',
        'unitType': 'g',
        'mrp': 80,
        'quantity': 5,
        'imageUrls': <String>[]
      },
      {
        'unitName': '1',
        'unitType': 'kg',
        'mrp': 150,
        'quantity': 0,
        'imageUrls': <String>[]
      },
    ]);
const bananaProduct = ExploreEntities(
    id: 'banana',
    name: 'Fixture bananas',
    brand: 'Tropic',
    category: 'fruits ',
    categoryImage: '',
    discount: 0,
    features: false,
    rating: 4.5,
    reviewCount: 2,
    variantDetails: [
      {
        'unitName': '1',
        'unitType': 'dozen',
        'mrp': 60,
        'quantity': 10,
        'imageUrls': <String>[]
      },
    ]);
const mangoProduct = ExploreEntities(
    id: 'mango',
    name: 'Fixture mangoes',
    brand: 'Orchard',
    category: 'Fruits',
    categoryImage: '',
    discount: 0,
    features: false,
    variantDetails: [
      {
        'unitName': '1',
        'unitType': 'kg',
        'mrp': 200,
        'quantity': 0,
        'imageUrls': <String>[]
      },
    ]);
const milkProduct = ExploreEntities(
    id: 'milk',
    name: 'Fixture milk',
    brand: 'Farm',
    category: 'Dairy',
    categoryImage: '',
    discount: 5,
    features: false,
    variantDetails: [
      {
        'unitName': '1',
        'unitType': 'L',
        'mrp': 50,
        'quantity': 3,
        'imageUrls': <String>[]
      },
    ]);
const chipsProduct = ExploreEntities(
    id: 'chips',
    name: 'Fixture chips',
    brand: 'Crunch',
    category: 'Snacks',
    categoryImage: '',
    discount: 0,
    features: false,
    variantDetails: [
      {
        'unitName': '100',
        'unitType': 'g',
        'mrp': 20,
        'quantity': 1,
        'imageUrls': <String>[]
      },
    ]);

const exploreCategories = [
  CategoryModel(id: 'fruits', categoryName: 'Fruits', logoUrl: ''),
  CategoryModel(id: 'dairy', categoryName: 'Dairy', logoUrl: ''),
  CategoryModel(id: 'bakery', categoryName: 'Bakery', logoUrl: ''),
];

class ExploreFixtureRepository implements ExploreRepository {
  List<ExploreEntities> products = [
    appleProduct,
    bananaProduct,
    mangoProduct,
    milkProduct,
    chipsProduct
  ];
  List<CategoryModel> categories = exploreCategories;
  Failure? failure;
  bool throwError = false;
  int productLoads = 0;

  @override
  Stream<Either<Failure, List<ExploreEntities>>> getAllProducts() {
    productLoads++;
    if (throwError) return Stream.error(StateError('offline'));
    return Stream.value(failure == null ? Right(products) : Left(failure!));
  }

  @override
  Stream<Either<Failure, List<CategoryModel>>> getCategories() =>
      Stream.value(Right(categories));

  @override
  Stream<Either<Failure, List<ExploreEntities>>> getProductbyCategory(
          String category) =>
      Stream.value(Right(
          products.where((product) => product.category == category).toList()));

  @override
  Stream<Either<Failure, List<ExploreEntities>>> searchProducts(String query) =>
      throw UnimplementedError();
}

ExploreBloc exploreBloc(ExploreRepository repository) => ExploreBloc(
    getProductUsecase: GetProductsUsecase(repository),
    getProductbycategoryUsecase: GetProductbycategoryUsecase(repository),
    searchProductsUsecase: SearchProductsUsecase(repository),
    getCategoryUsecase: GetCategoryUsecase(repository));

class ExploreTestApp extends StatelessWidget {
  final HomeFixtures fixtures;
  final ExploreFixtureRepository repository;
  final String? category;
  final bool dark;
  final double textScale;
  final List<RouteSettings>? visited;

  const ExploreTestApp({
    super.key,
    required this.fixtures,
    required this.repository,
    this.category,
    this.dark = false,
    this.textScale = 1,
    this.visited,
  });

  Route<dynamic> _route(RouteSettings settings) {
    visited?.add(settings);
    return MaterialPageRoute(
        settings: settings,
        builder: (context) {
          if (settings.name == AppRoutes.productByCategory) {
            return BlocProvider(
                create: (_) => exploreBloc(repository),
                child: ProductByCategoryPage(
                    categoryName: settings.arguments as String,
                    auth: fixtures.auth));
          }
          if (settings.name == AppRoutes.productDetails) {
            final args = settings.arguments as Map<String, dynamic>;
            final product = args['product'] as ExploreEntities;
            return Scaffold(
                appBar: AppBar(title: const Text('Fixture details')),
                body: Text('${product.name} variant ${args['variantIndex']}'));
          }
          return BlocProvider(
              create: (_) => exploreBloc(repository),
              child: BlocProvider(
                  create: (_) => SearchCubit(),
                  child: ExplorePage(auth: fixtures.auth)));
        });
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: fixtures.cart),
            BlocProvider.value(value: fixtures.wishlist),
            BlocProvider.value(value: fixtures.navigation),
            BlocProvider.value(value: fixtures.layout),
          ],
          child: MaterialApp(
              theme: dark ? AppTheme.dark : AppTheme.light,
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!),
              onGenerateInitialRoutes: (_) => [
                    _route(category == null
                        ? const RouteSettings(name: '/')
                        : RouteSettings(
                            name: AppRoutes.productByCategory,
                            arguments: category))
                  ],
              onGenerateRoute: _route));
}

Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}
