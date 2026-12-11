import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/navigation_bar.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/not_found_page.dart';

class TestCartBloc implements CartBloc {
  final _controller = StreamController<CartState>.broadcast();
  final List<CartEvent> events = [];
  CartState _state = const CartInitialState();
  @override
  CartState get state => _state;
  @override
  Stream<CartState> get stream => _controller.stream;
  @override
  bool get isClosed => _controller.isClosed;
  void send(CartState state) {
    _state = state;
    _controller.add(state);
  }

  @override
  void add(CartEvent event) {
    events.add(event);
    if (event is ResetCartSessionEvent) send(const CartEmptyState());
  }

  @override
  Future<void> close() => _controller.close();
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class NavigationTestApp extends StatelessWidget {
  final NavigationCubit navigation;
  final TestCartBloc cart;
  final IndexedWidgetBuilder? tabBuilder;
  final double textScale;
  final bool dark;
  final GlobalKey<NavigatorState>? navigatorKey;
  const NavigationTestApp(
      {super.key,
      required this.navigation,
      required this.cart,
      this.tabBuilder,
      this.textScale = 1,
      this.dark = false,
      this.navigatorKey});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: navigation),
          BlocProvider<CartBloc>.value(value: cart),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          theme: dark ? AppTheme.dark : AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          initialRoute: AppRoutes.navigationBar,
          onGenerateInitialRoutes: (name) =>
              [_route(RouteSettings(name: name))],
          onGenerateRoute: _route,
        ),
      );

  Route<dynamic> _route(RouteSettings settings) => MaterialPageRoute(
        settings: settings,
        builder: (context) {
          if (AppRoutes.isShellRoute(settings.name)) {
            final index =
                settings.arguments is int ? settings.arguments as int : 0;
            return NavigationBarPage(
                initialIndex: index,
                tabBuilder: tabBuilder ?? (_, index) => ProbeTab(index: index));
          }
          if (settings.name == AppRoutes.login) {
            return Scaffold(
                body: Center(
                    child: TextButton(
              onPressed: () => AppNavigation.enterApp(context),
              child: const Text('Test sign in'),
            )));
          }
          if (settings.name == AppRoutes.wishList) {
            return const ProbeDetail(title: 'Wishlist');
          }
          if (settings.name?.startsWith('/probe/') ?? false) {
            return ProbeDetail(title: settings.name!);
          }
          return const NotFoundPage();
        },
      );
}

class ProbeTab extends StatefulWidget {
  final int index;
  const ProbeTab({super.key, required this.index});
  @override
  State<ProbeTab> createState() => ProbeTabState();
}

class ProbeTabState extends State<ProbeTab> {
  int count = 0;
  final search = TextEditingController();
  final scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    if (widget.index < 2) {
      context.read<SearchCubit>().setItems(['apple', 'pear']);
    }
  }

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Probe tab ${widget.index}')),
        body: Column(children: [
          TextButton(
              onPressed: () => setState(() => count++),
              child: Text('Count $count')),
          TextField(
              key: ValueKey('search-${widget.index}'),
              controller: search,
              decoration: const InputDecoration(labelText: 'Search probe'),
              onChanged: (value) {
                if (widget.index < 2) {
                  context.read<SearchCubit>().search(
                      query: value,
                      matcher: (item, query) =>
                          item.toString().contains(query));
                }
              }),
          Wrap(children: [
            TextButton(
                onPressed: () => Navigator.pushNamed(context, '/probe/product'),
                child: const Text('Open product')),
            TextButton(
                onPressed: () => Navigator.pushNamed(context, '/probe/payment'),
                child: const Text('Open payment')),
            TextButton(
                onPressed: () => Navigator.pushNamed(context, '/probe/chat'),
                child: const Text('Open chat')),
            TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.wishList),
                child: const Text('Wishlist')),
            TextButton(
                onPressed: () => AppNavigation.showSignIn(context),
                child: const Text('Test sign out')),
          ]),
          Expanded(
              child: ListView.builder(
                  controller: scroll,
                  itemCount: 80,
                  itemBuilder: (_, index) =>
                      SizedBox(height: 48, child: Text('Row $index')))),
        ]),
      );
}

class ProbeDetail extends StatelessWidget {
  final String title;
  const ProbeDetail({super.key, required this.title});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: TextButton(
            onPressed: () =>
                AppNavigation.openTab(context, NavigationCubit.cart),
            child: const Text('Go to cart tab')),
      );
}
