import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/widgets/info_card.dart';
import 'package:rizqmart/core/constant/support_contact.dart';

/// What RizqMart is, in plain terms, and how to reach it.
class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About RizqMart')),
      body: InfoPageBody(
        children: [
          const SizedBox(height: AppSpacing.lg),
          ExcludeSemantics(
            child:
                Image.asset('assets/icons_and_images/appIcon.png', height: 72),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('RizqMart',
              textAlign: TextAlign.center,
              style: context.ts.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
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
                leading: Icon(Icons.mail_outline),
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
