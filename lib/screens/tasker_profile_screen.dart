import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../design_system.dart';
import '../tasks_provider.dart';
import '../utils/image_utils.dart';

class TaskerProfileScreen extends StatefulWidget {
  const TaskerProfileScreen({super.key});

  @override
  State<TaskerProfileScreen> createState() => _TaskerProfileScreenState();
}

class _TaskerProfileScreenState extends State<TaskerProfileScreen> {
  bool _reviewsLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reviewsLoaded) return;
    final tasker =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final workerId = (tasker?['id'] ?? '').toString();
    if (workerId.isEmpty) return;
    _reviewsLoaded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TasksProvider>().loadWorkerReviewsForProfile(workerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasker =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

    final professions =
        (tasker?['professions'] as List? ?? const <dynamic>[])
            .map((item) => item.toString())
            .toList();
    final name = (tasker?['fullName'] ?? 'غير معروف').toString();
    final rating = (tasker?['rating'] ?? 0.0).toDouble();
    final image = (tasker?['profileImage'] ?? '').toString();
    final description = (tasker?['bio'] ?? 'لا يوجد وصف').toString();
    final workerId = (tasker?['id'] ?? '').toString();
    final specialty =
        (tasker?['primaryProfession'] ??
                (professions.isNotEmpty ? professions.first : 'عام'))
            .toString();
    final skills = <String>{
      ...professions.where((item) => item.trim().isNotEmpty),
      if (specialty.trim().isNotEmpty) specialty,
    }.toList();
    final completedTasks = tasker?['completedTasks'] ?? 0;
    final yearsOfExperience =
        int.tryParse((tasker?['yearsOfExperience'] ?? '').toString()) ?? 0;
    final experience =
        yearsOfExperience > 0 ? '$yearsOfExperience سنوات' : 'غير محدد';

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
                  Text('الملف الشخصي', style: AppTypography.headline2),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: AppColors.secondary,
                      child: ClipOval(
                        child:
                            image.isEmpty
                                ? Icon(
                                  Icons.person,
                                  size: 60,
                                  color: AppColors.primary,
                                )
                                : buildImageByPath(
                                  image,
                                  bucket: 'avatars',
                                  width: 120,
                                  height: 120,
                                  accentColor: AppColors.primary,
                                ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(name, style: AppTypography.headline2),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: List.generate(
                            5,
                            (index) => Icon(
                              AppIcons.star,
                              color:
                                  index < rating.floor()
                                      ? Colors.amber
                                      : Colors.grey,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '$rating ($completedTasks مهمة)',
                          style: AppTypography.bodyText2,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('الخبرة: $experience', style: AppTypography.bodyText2),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),
              Text('المهارات', style: AppTypography.headline3),
              const SizedBox(height: AppSpacing.sm),
              if (skills.isEmpty)
                Text('لا توجد مهارات مضافة', style: AppTypography.bodyText2)
              else
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: skills.map(_buildSkillChip).toList(),
                ),

              const SizedBox(height: AppSpacing.lg),
              Text('عن المزود', style: AppTypography.headline3),
              const SizedBox(height: AppSpacing.sm),
              Text(description, style: AppTypography.bodyText1),

              const SizedBox(height: AppSpacing.lg),
              Text('معرض الأعمال', style: AppTypography.headline3),
              const SizedBox(height: AppSpacing.sm),
              _buildPortfolioSection(context, workerId),

              const SizedBox(height: AppSpacing.lg),
              Text('التقييمات', style: AppTypography.headline3),
              const SizedBox(height: AppSpacing.sm),
              _buildReviewsSection(workerId),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/chat_details',
                          arguments: <String, dynamic>{
                            'otherPartyId': workerId,
                            'otherPartyName': name,
                          },
                        );
                      },
                  style: AppButtons.primaryButton,
                  child: Text('تواصل مع المزود', style: AppTypography.button),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/booking',
                      arguments: <String, dynamic>{
                        'workerId': workerId,
                        'workerName': name,
                        'serviceType': specialty,
                      },
                    );
                  },
                  style: AppButtons.secondaryButton.copyWith(
                    side: WidgetStateProperty.all(
                      const BorderSide(color: Color(0xFF1ABC9C), width: 2),
                    ),
                  ),
                  child: Text(
                    'اطلب الخدمة الآن',
                    style: AppTypography.button.copyWith(
                      color: const Color(0xFF1ABC9C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPortfolioSection(BuildContext context, String workerId) {
    return Builder(
      builder: (context) {
        // SPRINT-5: Granular select for worker portfolio
        final portfolio = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.getWorkerPortfolio(workerId));
        if (portfolio.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppCards.cardDecoration,
            child: Text(
              'لا توجد أعمال مرفوعة بعد.',
              style: AppTypography.bodyText2,
              textAlign: TextAlign.center,
            ),
          );
        }

        return Column(
          children:
              portfolio.map((work) {
                final images = List<String>.from(
                  work['imagePaths'] as List? ?? const <dynamic>[],
                );
                final createdAt = (work['createdAt'] ?? '').toString();
                return Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: AppCards.cardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (work['title'] ?? '').toString(),
                        style: AppTypography.headline3,
                      ),
                      if ((work['description'] ?? '')
                          .toString()
                          .isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          (work['description'] ?? '').toString(),
                          style: AppTypography.bodyText2,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: 120,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: images.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: buildImageByPath(
                                images[index],
                                bucket: 'worker-portfolio',
                                width: 120,
                                height: 120,
                                accentColor: AppColors.primary,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _formatWorkDate(createdAt),
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                );
              }).toList(),
        );
      }
    );
  }



  String _formatWorkDate(String isoDate) {
    if (isoDate.isEmpty) return '';
    final date = DateTime.tryParse(isoDate);
    if (date == null) return '';
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  Widget _buildSkillChip(String skill) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        skill,
        style: AppTypography.bodyText2.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildReviewItem(String name, int rating, String comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppCards.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(name, style: AppTypography.bodyText1),
              const Spacer(),
              Row(
                children: List.generate(
                  rating,
                  (index) =>
                      const Icon(AppIcons.star, color: Colors.amber, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(comment, style: AppTypography.bodyText2),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(String workerId) {
    return Builder(
      builder: (context) {
        // SPRINT-5: Granular select for worker reviews
        final reviews = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.getWorkerReviewsForProfile(workerId));
        if (reviews.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: AppCards.cardDecoration,
            child: Text(
              'لا توجد تقييمات بعد.',
              style: AppTypography.bodyText2,
              textAlign: TextAlign.center,
            ),
          );
        }
        return Column(
          children:
              reviews
                  .map(
                    (review) => _buildReviewItem(
                      (review['clientName'] ?? 'مستخدم').toString(),
                      (review['rating'] is num)
                          ? (review['rating'] as num).round()
                          : 0,
                      (review['comment'] ?? '').toString().isEmpty
                          ? 'بدون تعليق'
                          : (review['comment'] ?? '').toString(),
                    ),
                  )
                  .toList(),
        );
      }
    );
  }
}
