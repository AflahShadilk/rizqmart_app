import 'package:flutter/material.dart';

class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  const GoogleSignInButton({super.key, this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (isLoading)
            const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2, semanticsLabel: 'Signing in with Google'))
          else
            Image.asset(
                'packages/flutter_signin_button/assets/logos/google_light.png',
                width: 24,
                height: 24,
                excludeFromSemantics: true),
          const SizedBox(width: 12),
          const Flexible(
              child: Text('Continue with Google', textAlign: TextAlign.center)),
        ]),
      );
}
