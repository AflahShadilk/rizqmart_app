import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final canGoBack = navigator.canPop();
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: AppStateView(
        icon: Icons.search_off_outlined,
        title: '404 - Page Not Found!',
        message: 'The page or product you requested is unavailable.',
        actionLabel: canGoBack ? 'Go back' : 'Back to start',
        onAction: () {
          if (canGoBack) {
            navigator.pop();
          } else {
            navigator.pushNamedAndRemoveUntil(AppRoutes.splash, (_) => false);
          }
        },
      ),
    );
  }
}
