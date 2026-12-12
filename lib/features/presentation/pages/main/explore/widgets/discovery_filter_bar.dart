import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/product_layout_toggle.dart';

/// Result count, sort, filter entry point and removable active filters.
class DiscoveryFilterBar extends StatelessWidget {
  final FilterState filters;
  final FilterCubit cubit;
  final int resultCount;
  final VoidCallback onOpenFilters;

  const DiscoveryFilterBar({
    super.key,
    required this.filters,
    required this.cubit,
    required this.resultCount,
    required this.onOpenFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = filters.activeFilterCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.xs),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                resultCount == 1 ? '1 product' : '$resultCount products',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              const ProductLayoutToggle(),
              PopupMenuButton<ProductSort>(
                tooltip: 'Sort products, ${filters.sort.label}',
                initialValue: filters.sort,
                onSelected: cubit.setSort,
                itemBuilder: (context) => [
                  for (final sort in ProductSort.values)
                    CheckedPopupMenuItem(
                      value: sort,
                      checked: sort == filters.sort,
                      child: Text(sort.label),
                    ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.swap_vert, size: 20),
                    SizedBox(width: AppSpacing.xs),
                    Text('Sort'),
                  ]),
                ),
              ),
              IconButton(
                tooltip: active == 0
                    ? 'Filter products'
                    : 'Filter products, $active active',
                onPressed: onOpenFilters,
                icon: Badge(
                  isLabelVisible: active > 0,
                  label: Text('$active'),
                  child: const Icon(Icons.tune),
                ),
              ),
            ]),
          ],
        ),
        if (active > 0)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (filters.selectedBrand != null)
                _ActiveFilter(
                    label: filters.selectedBrand!, onRemove: cubit.removeBrand),
              if (filters.selectedVariant != null)
                _ActiveFilter(
                    label: filters.selectedVariant!,
                    onRemove: cubit.removeVariant),
              if (filters.inStockOnly)
                _ActiveFilter(
                    label: 'In stock',
                    onRemove: () => cubit.setInStockOnly(false)),
              if (filters.offersOnly)
                _ActiveFilter(
                    label: 'On offer',
                    onRemove: () => cubit.setOffersOnly(false)),
              TextButton(
                  onPressed: cubit.clearFilter, child: const Text('Clear all')),
            ],
          ),
      ]),
    );
  }
}

class _ActiveFilter extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _ActiveFilter({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) => InputChip(
        label: Text(label),
        onDeleted: onRemove,
        deleteButtonTooltipMessage: 'Remove $label filter',
      );
}
