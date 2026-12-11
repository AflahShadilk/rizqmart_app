import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

class EmptyProductState extends StatelessWidget {
  final bool isSearching;
  final String searchText;
  final VoidCallback onPress;

  const EmptyProductState({
    super.key,
    required this.isSearching,
    required this.searchText,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    return AppStateView(
      icon: Icons.shopping_bag_outlined,
      title: 'No Products Found',
      message: isSearching
          ? 'No products match "$searchText"'
          : 'No products available at the moment',
      actionLabel: isSearching ? 'Clear Search' : null,
      onAction: isSearching ? onPress : null,
    );
  }
}
