import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/product_layout/product_layout_cubit.dart';

/// Switches product collections between grid and list view.
class ProductLayoutToggle extends StatelessWidget {
  const ProductLayoutToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final layout = context.watch<ProductLayoutCubit>().state;
    return SegmentedButton<ProductLayout>(
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: const [
        ButtonSegment(
            value: ProductLayout.grid,
            icon: Icon(Icons.grid_view_rounded),
            tooltip: 'Grid view'),
        ButtonSegment(
            value: ProductLayout.list,
            icon: Icon(Icons.view_agenda_outlined),
            tooltip: 'List view'),
      ],
      selected: {layout},
      onSelectionChanged: (selection) =>
          context.read<ProductLayoutCubit>().select(selection.first),
    );
  }
}
