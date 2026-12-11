import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AppStateView(
        icon: Icons.search_off_outlined,
        title: '404 - Page Not Found!',
        message: 'The page or product you requested is unavailable.',
      ),
    );
  }
}
