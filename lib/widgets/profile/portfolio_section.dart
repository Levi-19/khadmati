import 'package:flutter/material.dart';
import '../../utils/image_utils.dart';
import '../../tasks_provider.dart';

class PortfolioSection extends StatelessWidget {
  final TasksProvider tasksProvider;
  final Color turquoiseColor;

  const PortfolioSection({
    super.key,
    required this.tasksProvider,
    required this.turquoiseColor,
  });

  @override
  Widget build(BuildContext context) {
    final works = tasksProvider.getWorkerPortfolio(tasksProvider.currentUserId);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'معرض الأعمال',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          if (works.isEmpty)
            Text(
              'لا توجد أعمال مرفوعة بعد.',
              style: TextStyle(color: Colors.grey.shade700),
            )
          else
            Column(
              children:
                  works.map((work) {
                    final title = (work['title'] ?? '').toString();
                    final description = (work['description'] ?? '').toString();
                    final images = List<String>.from(
                      work['imagePaths'] as List? ?? const <dynamic>[],
                    );
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              description,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                          if (images.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 92,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: images.length,
                                separatorBuilder:
                                    (_, __) => const SizedBox(width: 8),
                                itemBuilder:
                                    (context, index) =>
                                        _buildPortfolioImage(images[index]),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildPortfolioImage(String imagePath) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 92,
        height: 92,
        child: buildImageByPath(
          imagePath,
          bucket: 'worker-portfolio',
          width: 92,
          height: 92,
          accentColor: turquoiseColor,
        ),
      ),
    );
  }
}
