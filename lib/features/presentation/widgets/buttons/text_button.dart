import 'package:flutter/material.dart';

class AuthTextButton extends StatelessWidget {
  final VoidCallback? onPress;
  final String content;
  final Color color;

  const AuthTextButton({
    super.key,
    required this.onPress,
    required this.content,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPress,
      style: TextButton.styleFrom(foregroundColor: color),
      child: Text(content, textAlign: TextAlign.center),
    );
  }
}
