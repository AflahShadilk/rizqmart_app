import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';

class BottomNavigationBarWidget extends StatelessWidget {
  final int selectedIndex;
  final int cartQuantity;
  final bool useRail;

  const BottomNavigationBarWidget({
    super.key,
    required this.selectedIndex,
    this.cartQuantity = 0,
    this.useRail = false,
  });

  static const labels = ['Home', 'Explore', 'Rizq AI', 'Cart', 'Account'];
  static const icons = [
    Icons.home_outlined,
    Icons.search_outlined,
    Icons.auto_awesome_outlined,
    Icons.shopping_cart_outlined,
    Icons.person_outline,
  ];

  Widget _icon(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    Widget icon = Icon(icons[index], size: AppSpacing.xl);
    if (index == NavigationCubit.ai) {
      icon = Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        child: Icon(icons[index],
            color: scheme.onPrimaryContainer, size: AppSpacing.xl),
      );
    }
    if (index == NavigationCubit.cart) {
      icon = Badge(
        isLabelVisible: cartQuantity > 0,
        label: Text(cartQuantity > 99 ? '99+' : '$cartQuantity'),
        child: icon,
      );
    }
    return icon;
  }

  String _label(int index) => index == NavigationCubit.cart
      ? 'Cart, $cartQuantity items'
      : labels[index];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    void select(int index) =>
        context.read<NavigationCubit>().updateIndex(index);
    if (useRail) {
      return NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: select,
        extended: true,
        minExtendedWidth: 240,
        destinations: List.generate(
            labels.length,
            (index) => NavigationRailDestination(
                  icon: Semantics(
                      label: _label(index),
                      child: ExcludeSemantics(child: _icon(context, index))),
                  label: Text(labels[index]),
                )),
      );
    }
    return Material(
      color: scheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
            border: Border(top: BorderSide(color: scheme.outlineVariant))),
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(
                labels.length,
                (index) => Expanded(
                      child: Semantics(
                        button: true,
                        onTap: () => select(index),
                        selected: selectedIndex == index,
                        label: _label(index),
                        child: ExcludeSemantics(
                          child: Tooltip(
                            message: _label(index),
                            child: InkWell(
                              onTap: () => select(index),
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(minHeight: 80),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.xs,
                                      vertical: AppSpacing.sm),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconTheme(
                                        data: IconThemeData(
                                            color: selectedIndex == index
                                                ? scheme.primary
                                                : scheme.onSurfaceVariant),
                                        child: _icon(context, index),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        labels[index],
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              fontWeight: selectedIndex == index
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: selectedIndex == index
                                                  ? scheme.primary
                                                  : scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )),
          ),
        ),
      ),
    );
  }
}
