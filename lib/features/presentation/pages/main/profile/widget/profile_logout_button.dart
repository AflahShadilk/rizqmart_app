import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signout/sign_out_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signout/sign_out_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signout/sign_out_state.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/show_toast_actions.dart';
import 'package:rizqmart/features/presentation/widgets/dialogs/logout_dailog.dart';

/// Log out with confirmation; returns to sign in on success.
class ProfileLogoutButton extends StatelessWidget {
  const ProfileLogoutButton({super.key});

  Future<void> _confirm(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to shop.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Stay signed in')),
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<SignOutBloc>().add(SignOutRequestedEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignOutBloc, SignOutState>(
      listener: (context, state) {
        if (state is LoadingSignOutState) {
          showLoadingDialog(context);
          return;
        }
        Navigator.of(context, rootNavigator: true).pop();
        if (state is SignOutFailureState) {
          showToast(context, state.error, type: ToastType.error);
        }
        if (state is SignOutSuccessState) {
          AppNavigation.showSignIn(context);
        }
      },
      child: OutlinedButton.icon(
        onPressed: () => _confirm(context),
        style: OutlinedButton.styleFrom(foregroundColor: context.cs.error),
        icon: const Icon(Icons.logout),
        label: const Text('Log out'),
      ),
    );
  }
}
