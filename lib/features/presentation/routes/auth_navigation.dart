import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rizqmart/features/data/data_source/services/notification_service.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/main.dart' show navigatorKey;

void finishSignIn(BuildContext context, {Future<void> Function()? onReady}) {
  AppNavigation.enterApp(context);
  openInitialNotification(onReady: onReady);
}

void returnToSignIn(BuildContext context) {
  final navigator = Navigator.of(context, rootNavigator: true);
  var found = false;
  navigator.popUntil((route) {
    found = route.settings.name == AppRoutes.login;
    return found || route.isFirst;
  });
  if (!found) AppNavigation.showSignIn(context);
}

void openInitialNotification({Future<void> Function()? onReady}) {
  // Install the shell first so an initial notification opens above it.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(() async {
      try {
        await (onReady ??
            () => NotificationService().checkInitialMessage(navigatorKey))();
      } catch (_) {
        // Optional notification delivery must not block a restored session.
      }
    }());
  });
}
