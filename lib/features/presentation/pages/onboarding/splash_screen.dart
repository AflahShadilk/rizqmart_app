import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/routes/auth_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_logo.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _restore();
    });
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
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: _failed
              ? AppStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to start Rizq Mart',
                  message: 'Please try restoring your session again.',
                  actionLabel: 'Try again',
                  onAction: _restore)
              : Center(
                  child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CommonAppLogo(),
                            SizedBox(height: 32),
                            CircularProgressIndicator(
                                semanticsLabel: 'Restoring your session'),
                          ])),
                )),
        ),
      );
}
