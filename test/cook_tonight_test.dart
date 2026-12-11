import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/data/model/main/cook_tonight_response_model.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/cook_tonight_result_entity.dart';
import 'package:rizqmart/features/domain/entities/main/ingredient_entity.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/cook_tonight_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/add_to_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/update_cartitem_quantity_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cook_tonight/get_ingredients_for_dish_usecase.dart';
import 'package:rizqmart/features/domain/utils/cook_tonight/ingredient_matcher.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_state.dart';
import 'package:rizqmart/features/presentation/cubits/cook_tonight/recipe_cart_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/cook_tonight/cook_tonight_page.dart';
import 'package:rizqmart/features/presentation/pages/main/cook_tonight/cook_tonight_result_page.dart';
import 'package:rizqmart/features/presentation/widgets/cook_tonight/dish_input_field.dart';

import 'helpers/home_test_app.dart';

Map<String, dynamic> variant(num? mrp, int stock, [String unit = '1']) => {
      'unitName': unit,
      'unitType': 'kg',
      'mrp': mrp,
      'quantity': stock,
      'imageUrls': <String>[],
    };

ProductEntities product(String id, String name, List<Map<String, dynamic>> v) =>
    ProductEntities(
        id: id,
        name: name,
        category: 'Grocery',
        brand: 'Fixture',
        variantDetails: v);

final tomato = product('tomato', 'Tomato', [variant(40, 10)]);
final rice = product('rice', 'Basmati Rice', [variant(120, 5)]);
final breast = product('breast', 'Chicken Breast', [variant(300, 4)]);
final wings = product('wings', 'Chicken Wings', [variant(250, 4)]);
final noPrice = product('saffron', 'Saffron', [variant(null, 4)]);
final onion = product('onion', 'Onion', [variant(30, 0)]);

const ingredients = [
  IngredientEntity(
      name: 'Tomatoes', quantity: '3 medium', category: 'Vegetables'),
  IngredientEntity(name: 'Basmati rice', quantity: '500g', category: 'Grains'),
  IngredientEntity(name: 'Saffron', quantity: 'a pinch', category: 'Spices'),
];

class FixtureCookRepository implements CookTonightRepository {
  Failure? failure;
  @override
  Future<Either<Failure, CookTonightResultEntity>> getIngredientsForDish(
          {required String dishName, required int servings}) async =>
      failure != null
          ? Left(failure!)
          : Right(CookTonightResultEntity(
              dishName: dishName,
              servings: servings,
              ingredients: ingredients));
}

class CookApp extends StatelessWidget {
  final HomeFixtures fixtures;
  final CookTonightBloc cook;
  final Widget child;
  final double textScale;
  const CookApp(
      {super.key,
      required this.fixtures,
      required this.cook,
      required this.child,
      this.textScale = 1});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: fixtures.navigation),
          BlocProvider.value(value: fixtures.catalog),
          BlocProvider.value(value: fixtures.cart),
          BlocProvider.value(value: cook),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!),
          home: child,
        ),
      );
}

Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

void main() {
  group('IngredientMatcher', () {
    test('matches plural and multi-word names and reports missing items', () {
      final matches =
          IngredientMatcher.match(ingredients, [tomato, rice, noPrice, breast]);
      expect(matches[0].candidates.single.product.id, 'tomato');
      expect(matches[1].candidates.single.product.id, 'rice');
      // Saffron exists but has no valid price, so it is not offered.
      expect(matches[2].found, isFalse);
    });

    test('ranks in-stock products first and caps the candidates', () {
      final oil = [
        for (var i = 0; i < 5; i++)
          product('oil$i', 'Sunflower Oil $i', [variant(100, i == 3 ? 2 : 0)])
      ];
      final match = IngredientMatcher.match(
              const [IngredientEntity(name: 'Oil', quantity: '', category: '')],
              oil)
          .single;
      expect(match.candidates, hasLength(IngredientMatcher.maxCandidates));
      expect(match.candidates.first.product.id, 'oil3');
    });

    test('picks an in-stock variant and ignores filler words', () {
      final p = product('mix', 'Onion', [variant(30, 0), variant(55, 6, '2')]);
      final match = IngredientMatcher.match(const [
        IngredientEntity(
            name: 'Fresh chopped onions', quantity: '', category: '')
      ], [
        p
      ]).single.candidates.single;
      expect(match.variantIndex, 1);
      expect(match.price, 55);
    });

    test('does not match unrelated products', () {
      expect(
          IngredientMatcher.match(const [
            IngredientEntity(name: 'Chicken', quantity: '', category: '')
          ], [
            tomato,
            rice
          ]).single.found,
          isFalse);
    });
  });

  test('AI response parsing skips malformed entries and caps the list', () {
    final model = CookTonightResponseModel.fromIngredientList(
        dishName: 'Soup',
        servings: 2,
        json: [
          'not a map',
          {'name': '  ', 'quantity': '1'},
          {'name': 'Carrot', 'quantity': 2, 'category': null},
          for (var i = 0; i < 12; i++)
            {'name': 'Item $i', 'quantity': '1', 'category': 'Pantry'},
        ]);
    expect(
        model.ingredients, hasLength(CookTonightResponseModel.maxIngredients));
    expect(model.ingredients.first.name, 'Carrot');
    expect(model.ingredients.first.quantity, '');
  });

  group('CookTonightBloc errors', () {
    test('never shows raw API errors', () async {
      final repo = FixtureCookRepository()
        ..failure = const ServerFailure('Gemini API error 403: {"key":"x"}');
      final bloc = CookTonightBloc(GetIngredientsForDishUsecase(repo));
      bloc.add(const FetchIngredientsEvent(dishName: 'Soup', servings: 2));
      final error = await bloc.stream.firstWhere((s) => s is CookTonightError)
          as CookTonightError;
      expect(error.message, isNot(contains('Gemini')));
      expect(error.message, contains('Rizq AI could not'));
      await bloc.close();
    });

    test('explains connection problems', () async {
      final repo = FixtureCookRepository()..failure = const NetworkFailure();
      final bloc = CookTonightBloc(GetIngredientsForDishUsecase(repo));
      bloc.add(const FetchIngredientsEvent(dishName: 'Soup', servings: 2));
      final error = await bloc.stream.firstWhere((s) => s is CookTonightError)
          as CookTonightError;
      expect(error.message, contains('internet connection'));
      await bloc.close();
    });
  });

  group('RecipeCartCubit', () {
    test('adds new products and tops up existing ones without overwriting',
        () async {
      final fixtures = HomeFixtures();
      final repo = fixtures.cartRepository;
      final cubit = RecipeCartCubit(
          AddToCartUsecase(repo), UpdateCartitemQuantityUsecase(repo));
      final matches = IngredientMatcher.match(ingredients, [tomato, rice]);
      final existing = CartEntities(
          id: 'rice',
          name: 'Basmati Rice',
          brand: 'Fixture',
          description: null,
          variantDetails: rice.variantDetails,
          count: 2,
          variantIndex: 0,
          userId: 'offline');
      await cubit.addAll([
        RecipeCartPick(matches[0].candidates.single, 3),
        RecipeCartPick(matches[1].candidates.single, 1),
      ], [
        existing
      ]);
      expect(repo.actions, ['add:tomato', 'quantity:rice_variant_0:3']);
      expect(repo.items.single.count, 3);
      expect(cubit.state,
          const RecipeCartDone(added: 2, failed: [], failedIds: {}));
      await cubit.close();
      await fixtures.close();
    });

    test('reports products that could not be added', () async {
      final fixtures = HomeFixtures();
      final repo = fixtures.cartRepository..failWrites = true;
      final cubit = RecipeCartCubit(
          AddToCartUsecase(repo), UpdateCartitemQuantityUsecase(repo));
      final match = IngredientMatcher.match(ingredients, [tomato])[0];
      await cubit.addAll([RecipeCartPick(match.candidates.single, 1)], []);
      expect(
          cubit.state,
          const RecipeCartDone(
              added: 0, failed: ['Tomato'], failedIds: {'tomato_variant_0'}));
      await cubit.close();
      await fixtures.close();
    });
  });

  group('Ingredient results page', () {
    late HomeFixtures fixtures;
    late CookTonightBloc cook;

    Future<void> open(WidgetTester tester,
        {List<IngredientEntity> list = ingredients,
        double width = 400,
        double textScale = 1,
        bool guest = false,
        Future<bool> Function({String? subject})? sendReport}) async {
      tester.view.physicalSize = Size(width, width < 400 ? 800 : 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fixtures = HomeFixtures(auth: guest ? HomeAuth(null) : null);
      fixtures.catalogRepository.products = [
        tomato,
        rice,
        breast,
        wings,
        noPrice,
        onion
      ];
      fixtures.cart.add(GetCartItemsEvent());
      cook = CookTonightBloc(
          GetIngredientsForDishUsecase(FixtureCookRepository()));
      addTearDown(() async {
        await cook.close();
        await fixtures.close();
      });
      final repo = fixtures.cartRepository;
      await tester.pumpWidget(CookApp(
        fixtures: fixtures,
        cook: cook,
        textScale: textScale,
        child: CookTonightResultPage(
          result: CookTonightResultEntity(
              dishName: 'Biryani', servings: 4, ingredients: list),
          auth: fixtures.auth,
          sendReport: sendReport ?? ({String? subject}) async => false,
          createCubit: () => RecipeCartCubit(
              AddToCartUsecase(repo), UpdateCartitemQuantityUsecase(repo)),
        ),
      ));
      await settle(tester);
    }

    testWidgets('shows AI notice, store matches and missing items',
        (tester) async {
      await open(tester);
      expect(find.textContaining('AI-generated list'), findsOneWidget);
      expect(find.text('2 of 3 found in store'), findsOneWidget);
      expect(find.text('Possible match'), findsNWidgets(2));
      expect(find.text('Not found in store'), findsOneWidget);
      expect(find.text('Recipe amount: 500g'), findsOneWidget);
      expect(find.text('Add 2 to cart'), findsOneWidget);
      // 40 + 120 for one of each selected product.
      expect(find.text('₹160.00'), findsOneWidget);
    });

    testWidgets('adds only what the shopper picked, after confirmation',
        (tester) async {
      await open(tester);
      expect(fixtures.cartRepository.actions, isEmpty);
      await tester.tap(find.byTooltip('Increase Tomato'));
      await tester.pump();
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pump();
      expect(find.text('Add 1 to cart'), findsOneWidget);
      expect(find.text('₹80.00'), findsOneWidget);
      await tester.tap(find.text('Add 1 to cart'));
      await settle(tester);
      expect(fixtures.cartRepository.actions, ['add:tomato']);
      expect(fixtures.cartRepository.items.single.count, 2);
      expect(find.text('Added 1 product to cart'), findsOneWidget);
      expect(find.text('View cart'), findsOneWidget);
      expect(find.text('Select products'), findsOneWidget);
      expect(find.text('2 already in cart'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('keeps failed products selected and says which failed',
        (tester) async {
      await open(tester);
      fixtures.cartRepository.failWrites = true;
      await tester.tap(find.text('Add 2 to cart'));
      await settle(tester);
      expect(find.text('Could not add to cart. Please try again.'),
          findsOneWidget);
      expect(find.text('Add 2 to cart'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('guests are asked to sign in and nothing is written',
        (tester) async {
      await open(tester, guest: true);
      await tester.tap(find.text('Add 2 to cart'));
      await tester.pump();
      expect(find.text('Sign in to add these to your cart.'), findsOneWidget);
      expect(fixtures.cartRepository.actions, isEmpty);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('out of stock matches cannot be picked; products can change',
        (tester) async {
      await open(tester, list: const [
        IngredientEntity(name: 'Onion', quantity: '2', category: 'Vegetables'),
        IngredientEntity(name: 'Chicken', quantity: '1kg', category: 'Meat'),
      ]);
      expect(find.text('Out of stock'), findsOneWidget);
      expect(find.text('Add 1 to cart'), findsOneWidget);
      final first = find.text('Chicken Breast').evaluate().isNotEmpty
          ? 'Chicken Breast'
          : 'Chicken Wings';
      final other =
          first == 'Chicken Breast' ? 'Chicken Wings' : 'Chicken Breast';
      await tester.tap(find.text('Change product'));
      await tester.pumpAndSettle();
      expect(find.text('Possible matches for Chicken'), findsOneWidget);
      await tester.tap(find.text(other).last);
      await tester.pumpAndSettle();
      expect(find.text(other), findsOneWidget);
      expect(find.text(first), findsNothing);
      await tester.tap(find.text('Add 1 to cart'));
      await settle(tester);
      expect(fixtures.cartRepository.actions,
          ['add:${other == 'Chicken Wings' ? 'wings' : 'breast'}']);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('fits a 320 px screen at 200% text', (tester) async {
      await open(tester, width: 320, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.text('Not found in store'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AI results can be reported', (tester) async {
      final subjects = <String?>[];
      await open(tester, sendReport: ({String? subject}) async {
        subjects.add(subject);
        return subjects.length > 1;
      });
      await tester.tap(find.byTooltip('Report AI result'));
      await settle(tester);
      expect(subjects.single, 'Rizq AI report: Biryani');
      // Without a mail app the shopper is told where to write.
      expect(find.textContaining('support@rizqmart.com'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.byTooltip('Report AI result'));
      await settle(tester);
      expect(find.textContaining('support@rizqmart.com'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('back resets the AI search', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      expect(cook.state, isA<CookTonightInitial>());
    });
  });

  testWidgets('dish name is limited and AI errors stay friendly',
      (tester) async {
    final fixtures = HomeFixtures();
    final repo = FixtureCookRepository()..failure = const NetworkFailure();
    final cook = CookTonightBloc(GetIngredientsForDishUsecase(repo));
    addTearDown(() async {
      await cook.close();
      await fixtures.close();
    });
    await tester.pumpWidget(CookApp(
        fixtures: fixtures, cook: cook, child: const CookTonightPage()));
    await tester.enterText(find.byType(TextField), 'x' * 80);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        hasLength(DishInputField.maxLength));
    await tester.ensureVisible(find.text('Get Ingredients'));
    await tester.tap(find.text('Get Ingredients'));
    await settle(tester);
    expect(find.text('Check your internet connection and try again.'),
        findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
