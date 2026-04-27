import 'package:flutter/material.dart';
import '../design_system.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(AppIcons.arrowBack),
        ),
        title: Text('الإعدادات', style: AppTypography.headline3),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            // Notifications
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: AppCards.cardDecoration,
              child: Row(
                children: [
                  Icon(AppIcons.notification, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الإشعارات', style: AppTypography.bodyText1),
                        Text(
                          'تلقي إشعارات عن التحديثات والعروض',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _notificationsEnabled,
                    onChanged:
                        (value) =>
                            setState(() => _notificationsEnabled = value),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Privacy Policy
            _buildSettingsItem(
              icon: AppIcons.privacy,
              title: 'سياسة الخصوصية',
              onTap: () {},
            ),

            // Terms & Conditions
            _buildSettingsItem(
              icon: AppIcons.terms,
              title: 'الشروط والأحكام',
              onTap: () {},
            ),

            // App Version
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: AppCards.cardDecoration,
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'إصدار التطبيق',
                      style: AppTypography.bodyText1,
                    ),
                  ),
                  Text('1.0.0', style: AppTypography.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: AppCards.cardDecoration,
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: AppTypography.bodyText1),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
