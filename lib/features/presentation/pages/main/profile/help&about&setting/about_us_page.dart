import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/widgets/info_card.dart';
import 'package:rizqmart/core/constant/support_contact.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_menu_item.dart';

/// What RizqMart is, in plain terms, and how to reach it.
class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About RizqMart')),
      body: InfoPageBody(
        children: [
          const SizedBox(height: AppSpacing.md),
          DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      context.cs.primaryContainer,
                      context.cs.secondaryContainer,
                    ]),
                borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
              child: Column(children: [
                ExcludeSemantics(
                  child: Container(
                    width: 88,
                    height: 88,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: context.cs.surface,
                        borderRadius: BorderRadius.circular(24)),
                    child: Image.asset('assets/icons_and_images/appIcon.png'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('RizqMart',
                    textAlign: TextAlign.center,
                    style: context.ts.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: context.cs.onPrimaryContainer)),
                const SizedBox(height: AppSpacing.xs),
                Text('Groceries and everyday essentials',
                    textAlign: TextAlign.center,
                    style: context.ts.bodyMedium?.copyWith(
                        color: context.cs.onPrimaryContainer
                            .withValues(alpha: 0.8))),
              ]),
            ),
          ),
          InfoCard(
            title: 'Who we are',
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'RizqMart is an online grocery store for fresh groceries and '
                  'everyday essentials, delivered to your address. Our aim is '
                  'to make grocery shopping convenient and affordable.',
                  style: context.ts.bodyLarge,
                ),
              ),
            ],
          ),
          const InfoCard(
            title: 'Contact',
            children: [
              ListTile(
                leading: TonalIcon(Icons.mail_outline),
                title: Text('Email'),
                subtitle: Text(supportEmail),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
