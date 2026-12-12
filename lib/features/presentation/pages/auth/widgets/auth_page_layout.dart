import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_logo.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

class AuthPageLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;
  final bool showBack;

  const AuthPageLayout(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.child,
      this.onBack,
      this.showBack = false});

  @override
  Widget build(BuildContext context) => ResponsiveWrapper(
        child: Scaffold(
          appBar: !showBack
              ? null
              : AppBar(
                  automaticallyImplyLeading: false,
                  leading: IconButton(
                      tooltip: 'Back to sign in',
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back)),
                ),
          body: SafeArea(
              child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: AppSpacing.pagePadding(constraints.maxWidth),
              child: Center(
                  child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: AutofillGroup(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    const CommonAppLogo(),
                    const SizedBox(height: AppSpacing.xl),
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: AppSpacing.sm),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
                    const SizedBox(height: AppSpacing.xl),
                    child,
                    const SizedBox(height: AppSpacing.lg),
                  ],
                )),
              )),
            ),
          )),
        ),
      );
}

class AuthStatusMessage extends StatelessWidget {
  final String message;
  final bool isError;
  const AuthStatusMessage(
      {super.key, required this.message, this.isError = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground =
        isError ? scheme.onErrorContainer : scheme.onPrimaryContainer;
    return Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: AppSpacing.lg),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isError ? scheme.errorContainer : scheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
                color: foreground),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
                child: Text(message,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: foreground))),
          ]),
        ));
  }
}
