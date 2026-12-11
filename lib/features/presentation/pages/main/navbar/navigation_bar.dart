import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/widgets/bottom_navigation_bar_widget.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/widgets/page_container.dart';
import 'package:rizqmart/features/presentation/widgets/common/page_responsive.dart';

class NavigationBarPage extends StatefulWidget {
  final int initialIndex;
  final IndexedWidgetBuilder? tabBuilder;

  const NavigationBarPage(
      {super.key, this.initialIndex = NavigationCubit.home, this.tabBuilder});

  @override
  State<NavigationBarPage> createState() => _NavigationBarPageState();
}

class _NavigationBarPageState extends State<NavigationBarPage> {
  final _pagesKey = GlobalKey();
  late final CartBloc _cartBloc;
  int _cartQuantity = 0;

  @override
  void initState() {
    super.initState();
    context.read<NavigationCubit>().updateIndex(widget.initialIndex);
    _cartBloc = context.read<CartBloc>();
    _cartQuantity = _quantity(_cartBloc.state);
    _cartBloc.add(const GetCartItemsEvent());
  }

  int _quantity(CartState state) => state is CartLoadedState
      ? state.items
          .fold(0, (total, item) => total + (item.count > 0 ? item.count : 0))
      : 0;

  @override
  void dispose() {
    if (!_cartBloc.isClosed) _cartBloc.add(const ResetCartSessionEvent());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listenWhen: (_, state) =>
          state is CartLoadedState || state is CartEmptyState,
      listener: (_, state) {
        final quantity = _quantity(state);
        if (quantity != _cartQuantity) setState(() => _cartQuantity = quantity);
      },
      child: BlocBuilder<NavigationCubit, int>(
        builder: (context, selectedIndex) {
          final wide = Responsive.isDesktop(context);
          final bar = BottomNavigationBarWidget(
              selectedIndex: selectedIndex,
              cartQuantity: _cartQuantity,
              useRail: wide);
          final pages = PageContainer(
              key: _pagesKey,
              selectedIndex: selectedIndex,
              tabBuilder: widget.tabBuilder);
          return PopScope(
            canPop: selectedIndex == NavigationCubit.home,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                context
                    .read<NavigationCubit>()
                    .updateIndex(NavigationCubit.home);
              }
            },
            child: ScaffoldMessenger(
              child: Scaffold(
                body: wide
                    ? Row(children: [
                        bar,
                        const VerticalDivider(width: 1),
                        Expanded(child: pages)
                      ])
                    : pages,
                bottomNavigationBar: wide ? null : bar,
              ),
            ),
          );
        },
      ),
    );
  }
}
