import 'package:flutter/material.dart';
import '../design_system.dart';

class ServiceDetailsScreen extends StatelessWidget {
  const ServiceDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceName =
        ModalRoute.of(context)!.settings.arguments as String? ?? 'سباكة';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(AppIcons.arrowBack),
                    style: AppButtons.iconButton,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(serviceName, style: AppTypography.headline2),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Service Image Placeholder
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.plumbing, size: 80, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Rating and Info
              Row(
                children: [
                  Row(
                    children: List.generate(
                      5,
                      (index) => const Icon(
                        AppIcons.star,
                        color: Colors.amber,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text('4.8 (120 تقييم)', style: AppTypography.bodyText2),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('وصف الخدمة', style: AppTypography.headline3),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'نقدم خدمات السباكة المتخصصة للمنازل والمكاتب. تشمل إصلاح التسربات، تركيب الأنابيب، وصيانة الأجهزة الصحية.',
                style: AppTypography.bodyText1,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('ما يشمله العرض', style: AppTypography.headline3),
              const SizedBox(height: AppSpacing.sm),
              _buildIncludedItem('فحص شامل للأنابيب'),
              _buildIncludedItem('إصلاح التسربات'),
              _buildIncludedItem('تركيب الأجهزة الصحية'),
              _buildIncludedItem('ضمان لمدة شهر'),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/tasker_profile');
                  },
                  style: AppButtons.primaryButton,
                  child: Text('احجز الآن', style: AppTypography.button),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncludedItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(AppIcons.check, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(text, style: AppTypography.bodyText2),
        ],
      ),
    );
  }
}

