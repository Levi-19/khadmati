import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';
import '../utils/image_utils.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              // Profile Header
              Builder(
                builder: (context) {
                  final profileImagePath = context.select<TasksProvider, String?>((p) => p.profileImagePath);
                  final userFullName = context.select<TasksProvider, String>((p) => p.userFullName);
                  final userCity = context.select<TasksProvider, String>((p) => p.userCity);
                  final userGovernorate = context.select<TasksProvider, String>((p) => p.userGovernorate);
                  
                  final city = userCity.trim();
                  final locationText =
                      city.isEmpty
                          ? userGovernorate
                          : '$userGovernorate - $city';

                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: AppCards.cardDecoration,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.secondary,
                          child: ClipOval(
                            child: buildImageByPath(
                              profileImagePath ?? '',
                              bucket: 'avatars',
                              width: 100,
                              height: 100,
                              accentColor: AppColors.primary,
                              placeholder: Icon(Icons.person, size: 50, color: AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          userFullName,
                          style: AppTypography.headline2,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(locationText, style: AppTypography.bodyText2),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                '/client_edit_profile',
                              );
                            },
                            icon: const Icon(AppIcons.edit),
                            label: Text(
                              'تعديل الملف الشخصي',
                              style: AppTypography.button.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            style: AppButtons.secondaryButton,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              // Menu Items
              _buildMenuItem(
                icon: Icons.person_outline,
                title: 'معلوماتي',
                onTap: () {},
              ),
              _buildMenuItem(
                icon: Icons.location_on_outlined,
                title: 'العناوين',
                onTap: () {},
              ),
              _buildMenuItem(
                icon: Icons.favorite_outline,
                title: 'المفضلة',
                onTap: () {},
              ),
              _buildMenuItem(
                icon: Icons.support_outlined,
                title: 'الدعم والمساعدة',
                onTap: () {},
              ),
              _buildMenuItem(
                icon: AppIcons.settings,
                title: 'الإعدادات',
                onTap: () {
                  Navigator.pushNamed(context, '/settings');
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildMenuItem(
                icon: AppIcons.logout,
                title: 'تسجيل الخروج',
                onTap: () {
                  _showLogoutDialog(context);
                },
                isDestructive: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      decoration: AppCards.cardDecoration,
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? AppColors.error : AppColors.primary,
        ),
        title: Text(
          title,
          style: AppTypography.bodyText1.copyWith(
            color: isDestructive ? AppColors.error : AppColors.onBackground,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('تسجيل الخروج', style: AppTypography.headline3),
            content: Text(
              'هل أنت متأكد من تسجيل الخروج؟',
              style: AppTypography.bodyText1,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'إلغاء',
                  style: AppTypography.button.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  await Provider.of<TasksProvider>(
                    context,
                    listen: false,
                  ).signOutUser();
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: Text(
                  'تسجيل الخروج',
                  style: AppTypography.button.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
    );
  }

}
