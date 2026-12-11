import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/user_profile_entities.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// Photo, name and contact details at the top of the account page.
class ProfileHeader extends StatelessWidget {
  final UserProfileEntities profile;
  final VoidCallback onEdit;

  const ProfileHeader({super.key, required this.profile, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final photo = profile.photoUrl?.trim() ?? '';
    final phone = profile.phoneNumber?.trim() ?? '';
    final muted =
        context.ts.bodyMedium?.copyWith(color: context.cs.onSurfaceVariant);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            ProductImage(
              imageUrl: photo.isEmpty ? null : photo,
              width: 64,
              height: 64,
              borderRadius: BorderRadius.circular(32),
              fallbackName: profile.name,
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name.trim().isEmpty ? 'Your name' : profile.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.ts.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted),
                  if (phone.isNotEmpty)
                    Text(phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit profile',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
