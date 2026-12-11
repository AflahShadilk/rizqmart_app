import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';

class CustomElevatedButton extends StatelessWidget {
  final double fontSize;
  final VoidCallback? onPress;
  final Color color;
  final EdgeInsetsGeometry? padding;
  final String content;

  const CustomElevatedButton({
    super.key,
    required this.fontSize,
    required this.onPress,
    required this.color,
    required this.padding,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: theme.elevatedButtonTheme.style?.copyWith(
            padding: padding == null ? null : WidgetStatePropertyAll(padding),
            textStyle: WidgetStatePropertyAll(
              theme.textTheme.labelLarge?.copyWith(fontSize: fontSize * 0.85),
            ),
          ),
        ),
      ),
      child: MainButton(label: content, onPress: onPress, color: color),
    );
  }
}
