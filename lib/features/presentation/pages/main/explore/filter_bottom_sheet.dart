import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filteritem/filter_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filteritem/filter_state.dart';

/// Filter choices built only from fields present on the loaded products.
class FilterBottomSheet extends StatelessWidget {
  final List<String> brands;
  final List<String> variants;
  final FilterState initial;
  final ValueChanged<FilterState> onApply;

  const FilterBottomSheet({
    super.key,
    required this.brands,
    required this.variants,
    required this.initial,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider(
      create: (context) => FiltersCubit(
        initialBrand: initial.selectedBrand,
        initialVariant: initial.selectedVariant,
        inStockOnly: initial.inStockOnly,
        offersOnly: initial.offersOnly,
      ),
      child: BlocBuilder<FiltersCubit, FiltersState>(
        builder: (context, state) {
          final cubit = context.read<FiltersCubit>();
          return ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.85),
            child: SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl, AppSpacing.lg, AppSpacing.md, 0),
                  child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Filters', style: theme.textTheme.titleLarge),
                        TextButton(
                            onPressed: cubit.clearAll,
                            child: const Text('Clear all')),
                      ]),
                ),
                const Divider(),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('In stock only'),
                        value: state.inStockOnly,
                        onChanged: cubit.updateInStockOnly,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('On offer only'),
                        subtitle: const Text('Products with a listed discount'),
                        value: state.offersOnly,
                        onChanged: cubit.updateOffersOnly,
                      ),
                      if (brands.length > 1) ...[
                        const SizedBox(height: AppSpacing.lg),
                        FilterSection(
                          title: 'Brand',
                          items: brands,
                          selectedValue: state.selectedBrand,
                          onChanged: cubit.updateBrand,
                        ),
                      ],
                      if (variants.length > 1) ...[
                        const SizedBox(height: AppSpacing.lg),
                        FilterSection(
                          title: 'Pack size',
                          items: variants,
                          selectedValue: state.selectedVariant,
                          onChanged: cubit.updateVariant,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.check),
                      label: const Text('Show results'),
                      onPressed: () {
                        onApply(FilterState(
                          selectedBrand: state.selectedBrand,
                          selectedVariant: state.selectedVariant,
                          inStockOnly: state.inStockOnly,
                          offersOnly: state.offersOnly,
                        ));
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class FilterSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final String? selectedValue;
  final ValueChanged<String?> onChanged;

  const FilterSection({
    super.key,
    required this.title,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final item in items)
              FilterChip(
                label: Text(item),
                selected: selectedValue == item,
                onSelected: (selected) => onChanged(selected ? item : null),
              ),
          ],
        ),
      ],
    );
  }
}
