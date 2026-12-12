import 'package:flutter/material.dart';

class CommonAppLogo extends StatelessWidget {
  const CommonAppLogo({super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        Image.asset('assets/icons_and_images/appIcon.png',
            width: 48, height: 48, excludeFromSemantics: true),
        const SizedBox(width: 12),
        Flexible(
            child: Text('Rizq Mart',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700))),
      ]);
}
