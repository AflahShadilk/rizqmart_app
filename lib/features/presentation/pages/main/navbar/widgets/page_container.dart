import 'package:rizqmart/features/presentation/bloc/main/explore/explore_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/presentation/bloc/main/cook_tonight/cook_tonight_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/cart/cart_page.dart';
import 'package:rizqmart/features/presentation/pages/main/cook_tonight/cook_tonight_page.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/dashboard_page.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/explore_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/profile_page.dart';

class PageContainer extends StatefulWidget {
  final int selectedIndex;
  final IndexedWidgetBuilder? tabBuilder;

  const PageContainer(
      {super.key, required this.selectedIndex, this.tabBuilder});

  @override
  State<PageContainer> createState() => _PageContainerState();
}

class _PageContainerState extends State<PageContainer> {
  final List<Widget?> _pages = List.filled(NavigationCubit.tabCount, null);

  Widget _buildTab(BuildContext context, int index) {
    final page = widget.tabBuilder?.call(context, index) ??
        switch (index) {
          NavigationCubit.home => const DashboardPage(),
          NavigationCubit.explore => BlocProvider(
              create: (_) => sl<ExploreBloc>(), child: const ExplorePage()),
          NavigationCubit.ai => BlocProvider(
              create: (_) => sl<CookTonightBloc>(),
              child: const CookTonightPage(isRootTab: true)),
          NavigationCubit.cart => const CartPage(),
          _ => const ProfilePage(),
        };
    if (index == NavigationCubit.home || index == NavigationCubit.explore) {
      return BlocProvider(create: (_) => SearchCubit(), child: page);
    }
    return page;
  }

  @override
  Widget build(BuildContext context) {
    _pages[widget.selectedIndex] ??= _buildTab(context, widget.selectedIndex);
    return IndexedStack(
      index: widget.selectedIndex,
      children: List.generate(NavigationCubit.tabCount, (index) {
        final active = index == widget.selectedIndex;
        return TickerMode(
          enabled: active,
          child: ExcludeFocus(
            excluding: !active,
            child: HeroMode(
              enabled: active,
              child: _pages[index] ?? const SizedBox.shrink(),
            ),
          ),
        );
      }),
    );
  }
}
