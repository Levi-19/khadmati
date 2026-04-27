import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';
import '../utils/image_utils.dart';

class TaskersListScreen extends StatelessWidget {
  const TaskersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceName = ModalRoute.of(context)?.settings.arguments as String?;
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    final bool showAll = serviceName == null || serviceName.trim().isEmpty;
    final List<Map<String, dynamic>> taskers =
        showAll
            ? tasksProvider.getFilteredWorkers()
            : tasksProvider.getTaskersByTerm(serviceName);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(AppIcons.arrowBack),
                    style: AppButtons.iconButton,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    showAll ? 'كل المزودين' : 'نتائج $serviceName',
                    style: AppTypography.headline2,
                  ),
                ],
              ),
            ),
            // Taskers List
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListView.builder(
                  itemCount: taskers.length,
                  itemBuilder: (context, index) {
                    final tasker = taskers[index];
                    final bool isAvailable = tasker['isAvailable'] == true;
                    final String statusText = isAvailable ? 'متاح' : 'مشغول';
                    final Color statusColor =
                        isAvailable ? Colors.green : AppColors.error;
                    return GestureDetector(
                      onTap: () {
                        // حفظ الفني المختار في الـ Provider
                        Provider.of<TasksProvider>(
                          context,
                          listen: false,
                        ).setSelectedTasker(tasker);
                        // الانتقال إلى صفحة الملف الشخصي مع تمرير البيانات
                        Navigator.pushNamed(
                          context,
                          '/tasker_profile',
                          arguments: tasker,
                        );
                      },

                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        decoration: AppCards.cardDecoration,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top row: Image + Name + Availability
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: AppColors.secondary,
                                  child: ClipOval(
                                    child: buildImageByPath(
                                      (tasker['profileImage'] ?? '').toString(),
                                      bucket: 'avatars',
                                      width: 100,
                                      height: 100,
                                      accentColor: AppColors.primary,
                                      placeholder: Icon(Icons.person, color: AppColors.primary, size: 45),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              (tasker['fullName'] ??
                                                      'مزود خدمة')
                                                  .toString(),
                                              style: AppTypography.headline3,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(
                                                alpha: 0.12,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: statusColor.withValues(
                                                  alpha: 0.45,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              statusText,
                                              style: AppTypography.caption
                                                  .copyWith(
                                                    color: statusColor,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Row(
                                        children: [
                                          const Icon(
                                            AppIcons.star,
                                            color: Color.fromARGB(255, 0, 0, 0),
                                            size: 16,
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Text(
                                            tasker['rating'].toString(),
                                            style: AppTypography.bodyText1,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_outline,
                                            color: Color.fromARGB(255, 0, 0, 0),
                                            size: 16,
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          Text(
                                            'المهام المنجزة: ${tasker['completedTasks']}',
                                            style: AppTypography.caption,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            // Description
                            Text(
                              (tasker['bio'] ?? '').toString(),
                              style: AppTypography.caption,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
