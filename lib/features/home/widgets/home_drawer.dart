import 'package:adool_build/core/providers/firebase_providers.dart';
import 'package:adool_build/core/theme/app_colors.dart';
import 'package:adool_build/features/auth/controllers/auth_controller.dart';
import 'package:adool_build/features/profile/controllers/profile_controller.dart';
import 'package:adool_build/features/profile/views/edit_profile_screen.dart';
import 'package:adool_build/features/profile/widgets/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({super.key});

  void _openEditProfile(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final user = ref.watch(authStateChangesProvider).value;
    final profile = profileAsync.value;
    final displayName = profile?.fullName.trim().isNotEmpty == true
        ? profile!.fullName
        : user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : 'My Account';
    final email = profile?.email ?? user?.email ?? '';
    final photoUrl = profile?.photoUrl ?? user?.photoURL;
    final initials = _initials(displayName);

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: AppColors.primary.withValues(alpha: 0.08),
              child: InkWell(
                onTap: () => _openEditProfile(context),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProfileAvatar(
                        initials: initials,
                        photoUrl: photoUrl,
                        radius: 28,
                        showCameraButton: false,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tap to edit profile',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.home_outlined,
                color: AppColors.primary,
              ),
              title: const Text('My Properties'),
              selected: true,
              selectedColor: AppColors.primary,
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(
                Icons.person_outline,
                color: AppColors.primary,
              ),
              title: const Text('Edit Profile'),
              onTap: () => _openEditProfile(context),
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text(
                'Logout',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(authControllerProvider.notifier).signOut();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
