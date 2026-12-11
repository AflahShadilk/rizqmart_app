import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/cubits/auth/welcome_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/auth/welcome_state.dart';
import 'package:rizqmart/features/presentation/pages/auth/widgets/auth_page_layout.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/widget/welcome_page_widget.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/widget/onboarding_indicator.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_logo.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

class WelcomeFlow extends StatelessWidget {
  final Future<bool> Function()? saveCompletion;
  const WelcomeFlow({super.key, this.saveCompletion});

  @override
  Widget build(BuildContext context) => BlocProvider(
      create: (_) => WelcomeCubit(),
      child: _WelcomeView(saveCompletion: saveCompletion));
}

class _WelcomeView extends StatefulWidget {
  final Future<bool> Function()? saveCompletion;
  const _WelcomeView({this.saveCompletion});
  @override
  State<_WelcomeView> createState() => _WelcomeViewState();
}

class _WelcomeViewState extends State<_WelcomeView> {
  final _pageController = PageController();
  bool _saving = false;
  bool _changingPage = false;
  String? _error;
  static const _slides = [
    (
      title: 'Fresh groceries, made simple',
      subtitle: 'Browse groceries and everyday essentials in one place.',
      icon: Icons.eco_outlined
    ),
    (
      title: 'Shop your way',
      subtitle:
          'Explore categories, save favourites and keep your grocery list organised.',
      icon: Icons.shopping_basket_outlined
    ),
    (
      title: 'Meet Rizq AI',
      subtitle:
          'Use Cook Tonight to turn a dish into an ingredient list, then review what goes into your cart.',
      icon: Icons.auto_awesome_outlined
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    if (_saving || _changingPage) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await (widget.saveCompletion ??
          () async {
            final preferences = await SharedPreferences.getInstance();
            return preferences.setBool('welcome', true);
          })();
      if (!saved) throw StateError('Onboarding preference was not saved');
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Unable to save your progress. Please try again.';
        });
      }
    }
  }

  Future<void> _next(int current) async {
    if (_saving || _changingPage) return;
    if (current == _slides.length - 1) {
      await _complete();
      return;
    }
    setState(() => _changingPage = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(current + 1);
    } else {
      await _pageController.animateToPage(current + 1,
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
    if (mounted) setState(() => _changingPage = false);
  }

  @override
  Widget build(BuildContext context) => ResponsiveWrapper(child: Scaffold(
        body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
          final padding = AppSpacing.pagePadding(constraints.maxWidth);
          return BlocBuilder<WelcomeCubit, WelcomeState>(
            builder: (context, state) => PageView.builder(
              controller: _pageController,
              physics: _saving ? const NeverScrollableScrollPhysics() : null,
              onPageChanged: (index) =>
                  context.read<WelcomeCubit>().setPage(index),
              itemCount: _slides.length,
              itemBuilder: (context, index) {
                final slide = _slides[index];
                return SingleChildScrollView(
                    padding: padding,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                              minHeight:
                                  (constraints.maxHeight - padding.vertical)
                                      .clamp(0, double.infinity)),
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(children: [
                                  const Expanded(child: CommonAppLogo()),
                                  TextButton(
                                      onPressed: _saving || _changingPage
                                          ? null
                                          : _complete,
                                      child: const Text('Skip')),
                                ]),
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 32),
                                    child: OnboardingPageContent(
                                        title: slide.title,
                                        subtitle: slide.subtitle,
                                        icon: slide.icon)),
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (_error != null)
                                        AuthStatusMessage(
                                            message: _error!, isError: true),
                                      const OnboardingIndicator(pageCount: 3),
                                      const SizedBox(height: 24),
                                      MainButton(
                                          label: index == _slides.length - 1
                                              ? 'Get started'
                                              : 'Next',
                                          onPress: _saving || _changingPage
                                              ? null
                                              : () => _next(index),
                                          isLoading: _saving),
                                    ]),
                              ]),
                        ),
                      ),
                    ));
              },
            ),
          );
        })),
      ));
}
