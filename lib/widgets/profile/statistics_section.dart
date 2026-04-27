import 'package:flutter/material.dart';
import '../../tasks_provider.dart';

class StatisticsSection extends StatelessWidget {
  final TasksProvider tasksProvider;
  final Color turquoiseColor;

  const StatisticsSection({
    super.key,
    required this.tasksProvider,
    required this.turquoiseColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'الإحصائيات',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                icon: Icons.check_circle_outline,
                title: 'المهام المكتملة',
                value: tasksProvider.completedTasksCount.toString(),
                context: context,
              ),
              _buildStatItem(
                icon: Icons.star,
                title: 'التقييم',
                value: tasksProvider.averageRating.toStringAsFixed(1),
                iconColor: Colors.amber,
                context: context,
              ),
              _buildStatItem(
                icon: Icons.pending_outlined,
                title: 'قيد التنفيذ',
                value: '0',
                iconColor: Colors.orange,
                context: context,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    Color? iconColor,
    required BuildContext context,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: iconColor ?? turquoiseColor, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
