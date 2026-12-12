import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/routes/auth_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

class SplashScreen extends StatefulWidget {
  final Future<bool> Function()? restoreSession;
  final Future<void> Function()? onAuthenticated;
  const SplashScreen({super.key, this.restoreSession, this.onAuthenticated});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _loading = false;
  bool _failed = false;
  bool _slow = false;
  Timer? _slowTimer;

  @override
  void initState() {
    super.initState();
    // Most starts finish quickly; a spinner only appears if this one doesn't.
    _slowTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _slow = true);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _restore();
    });
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  Future<void> _restore() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final preferences = await SharedPreferences.getInstance();
      final signedIn = await (widget.restoreSession ??
          () async =>
              await FirebaseAuth.instance.authStateChanges().first != null)();
      if (!mounted) return;
      final route = signedIn
          ? AppRoutes.navigationBar
          : preferences.getBool('welcome') == true
              ? AppRoutes.login
              : AppRoutes.welcome;
      Navigator.pushReplacementNamed(context, route);
      if (signedIn) openInitialNotification(onReady: widget.onAuthenticated);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Scaffold(
          body: SafeArea(
              child: AppStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to start Rizq Mart',
                  message: 'Please try restoring your session again.',
                  actionLabel: 'Try again',
                  onAction: _restore)));
    }
    final theme = Theme.of(context);
    return Scaffold(
      // Same colour as the native launch screen, so there is no flash.
      backgroundColor: AppColors.primary500,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(28)),
                child: Image.asset('assets/icons_and_images/appIcon.png',
                    excludeFromSemantics: true),
              ),
              const SizedBox(height: 20),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                builder: (context, value, child) =>
                    Opacity(opacity: value, child: child),
                child: Text('Rizq Mart',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.white, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 28,
                child: _slow
                    ? const SizedBox.square(
                        dimension: 28,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.white,
                            semanticsLabel: 'Restoring your session'))
                    : null,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
