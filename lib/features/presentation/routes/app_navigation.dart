import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

abstract final class AppNavigation {
  static void openTab(BuildContext context, int index) {
    if (index < 0 || index >= NavigationCubit.tabCount) return;
    context.read<NavigationCubit>().updateIndex(index);
    final navigator = Navigator.of(context, rootNavigator: true);
    var foundShell = false;
    navigator.popUntil((route) {
      if (AppRoutes.isShellRoute(route.settings.name)) {
        foundShell = true;
        return true;
      }
      return route.isFirst;
    });
    if (!foundShell) {
      navigator.pushReplacementNamed(AppRoutes.navigationBar, arguments: index);
    }
  }

  static void enterApp(BuildContext context) {
    context.read<NavigationCubit>().updateIndex(NavigationCubit.home);
    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
      AppRoutes.navigationBar,
      (_) => false,
    );
  }

  static void showSignIn(BuildContext context) {
    context.read<NavigationCubit>().updateIndex(NavigationCubit.home);
    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  }
}
