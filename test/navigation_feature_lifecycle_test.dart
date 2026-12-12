import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/domain/entities/main/cook_tonight_result_entity.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_state.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/cook_tonight/cook_tonight_page.dart';
import 'package:rizqmart/features/presentation/pages/main/cook_tonight/cook_tonight_result_page.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/widgets/cook_tonight_dashboard_card.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/navigation_bar.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/profile_page.dart';
import 'helpers/navigation_test_app.dart';

class GuestAuth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

class TestCookBloc extends Fake implements CookTonightBloc {
  final controller = StreamController<CookTonightState>.broadcast();
  CookTonightState _state = const CookTonightInitial();
  final events = <CookTonightEvent>[];
  @override
  CookTonightState get state => _state;
  @override
  Stream<CookTonightState> get stream => controller.stream;
  void send(CookTonightState state) {
    _state = state;
    controller.add(state);
  }

  @override
  void add(CookTonightEvent event) {
    events.add(event);
    if (event is ResetCookTonightEvent) send(const CookTonightInitial());
  }

  @override
  Future<void> close() => controller.close();
}

void main() {
  testWidgets('guest Account is safe to open, sign in from and dispose',
      (tester) async {
    final navigation = NavigationCubit();
    final cart = TestCartBloc();
    addTearDown(navigation.close);
    addTearDown(cart.close);
    await tester.pumpWidget(NavigationTestApp(
        navigation: navigation,
        cart: cart,
        tabBuilder: (_, index) => index == NavigationCubit.account
            ? ProfilePage(auth: GuestAuth())
            : ProbeTab(index: index)));
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in to your account'), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Test sign in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home Cook Tonight shortcut opens the single AI tab',
      (tester) async {
    final navigation = NavigationCubit();
    final cart = TestCartBloc();
    addTearDown(navigation.close);
    addTearDown(cart.close);
    await tester.pumpWidget(NavigationTestApp(
        navigation: navigation,
        cart: cart,
        tabBuilder: (_, index) => index == 0
            ? const Center(child: CookTonightDashboardCard())
            : Text('Tab $index')));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(navigation.state, NavigationCubit.ai);
    expect(find.byType(NavigationBarPage, skipOffstage: false), findsOneWidget);
  });

  testWidgets(
      'AI form survives tab changes; delayed results stay in AI and retain its Bloc',
      (tester) async {
    final navigation = NavigationCubit();
    final cart = TestCartBloc();
    final ai = TestCookBloc();
    addTearDown(navigation.close);
    addTearDown(cart.close);
    addTearDown(ai.close);
    await tester.pumpWidget(NavigationTestApp(
        navigation: navigation,
        cart: cart,
        tabBuilder: (_, index) => index == NavigationCubit.ai
            ? BlocProvider<CookTonightBloc>.value(
                value: ai, child: const CookTonightPage(isRootTab: true))
            : ProbeTab(index: index)));
    await tester.tap(find.byTooltip('Rizq AI'));
    await tester.pumpAndSettle();
    expect(find.text('Rizq AI'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'Pasta');
    await tester.ensureVisible(find.text('Get Ingredients'));
    await tester.tap(find.text('Get Ingredients'));
    await tester.pump();
    expect(
        ai.events.whereType<FetchIngredientsEvent>().single.dishName, 'Pasta');
    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();
    ai.send(const CookTonightLoaded(CookTonightResultEntity(
        dishName: 'Pasta', servings: 4, ingredients: [])));
    await tester.pumpAndSettle();
    expect(find.byType(CookTonightResultPage), findsNothing);
    expect(navigation.state, NavigationCubit.home);
    await tester.tap(find.byTooltip('Rizq AI'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Pasta');
    await tester.tap(find.text('View ingredient results'));
    await tester.pumpAndSettle();
    expect(find.byType(CookTonightResultPage), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(ai.events.whereType<ResetCookTonightEvent>(), hasLength(1));
    expect(find.byType(CookTonightResultPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
