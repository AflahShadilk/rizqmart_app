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

class _PageContainerState extends State<PageContainer>
    with SingleTickerProviderStateMixin {
  final List<Widget?> _pages = List.filled(NavigationCubit.tabCount, null);

  // Fade-through on tab switch; pages stay alive, so scroll is kept.
  late final AnimationController _fade = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220), value: 1);
  late final Animation<double> _opacity =
      CurvedAnimation(parent: _fade, curve: Curves.easeOut);
  late final Animation<double> _scale = Tween<double>(begin: 0.98, end: 1)
      .animate(CurvedAnimation(parent: _fade, curve: Curves.easeOutCubic));

  @override
  void didUpdateWidget(PageContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex &&
        !MediaQuery.disableAnimationsOf(context)) {
      _fade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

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
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: IndexedStack(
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
        ),
      ),
    );
  }
}
