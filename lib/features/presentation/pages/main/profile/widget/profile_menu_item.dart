import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

/// One tappable row in an account menu group.
class ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      minVerticalPadding: AppSpacing.md,
      leading: ExcludeSemantics(
        child: CircleAvatar(
          radius: 20,
          backgroundColor: context.cs.primaryContainer.withValues(alpha: 0.7),
          child: Icon(icon, size: 20, color: context.cs.onPrimaryContainer),
        ),
      ),
      title: Text(title,
          style: context.ts.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!,
              style: context.ts.bodySmall
                  ?.copyWith(color: context.cs.onSurfaceVariant)),
      trailing:
          Icon(Icons.chevron_right_rounded, color: context.cs.onSurfaceVariant),
    );
  }
}

/// Titled card holding related account menu rows.
class ProfileMenuGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const ProfileMenuGroup(
      {super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs, AppSpacing.lg, AppSpacing.xs, AppSpacing.sm),
          child: Semantics(
            header: true,
            child: Text(title,
                style: context.ts.labelLarge?.copyWith(
                    color: context.cs.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4)),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 72),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
