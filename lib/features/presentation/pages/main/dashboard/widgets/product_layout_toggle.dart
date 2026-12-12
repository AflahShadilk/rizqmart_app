import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the shopper's grid/list choice across Home and See all.
abstract final class ProductLayoutPreference {
  static const prefsKey = 'product_layout';

  static Future<ProductCardLayout> load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(prefsKey);
      return saved == ProductCardLayout.list.name
          ? ProductCardLayout.list
          : ProductCardLayout.grid;
    } catch (_) {
      // Preferences unavailable: fall back to the grid.
      return ProductCardLayout.grid;
    }
  }

  static Future<void> save(ProductCardLayout layout) async {
    try {
      await (await SharedPreferences.getInstance())
          .setString(prefsKey, layout.name);
    } catch (_) {
      // Not saving only means the choice resets on the next launch.
    }
  }
}

class ProductLayoutToggle extends StatelessWidget {
  final ProductCardLayout layout;
  final ValueChanged<ProductCardLayout> onChanged;

  const ProductLayoutToggle(
      {super.key, required this.layout, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget option(ProductCardLayout value, IconData icon, String label) {
      final selected = layout == value;
      return Tooltip(
        message: label,
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: selected ? null : () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 48,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? scheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon,
                  size: 20,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        option(ProductCardLayout.grid, Icons.grid_view_rounded, 'Grid view'),
        option(ProductCardLayout.list, Icons.view_agenda_outlined, 'List view'),
      ]),
    );
  }
}
