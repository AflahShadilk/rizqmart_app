import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/description/desicription_cubit.dart';

class ProductDescriptionSection extends StatelessWidget {
  final String description;

  const ProductDescriptionSection({super.key, required this.description});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<DesicriptionCubit, bool>(
      builder: (context, expanded) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About this product', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(description,
              maxLines: expanded ? null : 4,
              overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          if (description.length > 160)
            TextButton(
              onPressed: context.read<DesicriptionCubit>().toggle,
              child: Text(expanded ? 'Show less' : 'Read more'),
            ),
        ],
      ),
    );
  }
}
