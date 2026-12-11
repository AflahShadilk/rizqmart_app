import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';

class CustomCircularProgressIndicator extends StatelessWidget {
  const CustomCircularProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: AppSpacing.xxl,
        height: AppSpacing.xxl,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          semanticsLabel: 'Loading',
        ),
      ),
    );
  }
}
