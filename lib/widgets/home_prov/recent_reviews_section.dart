import 'package:flutter/material.dart';
import '../../tasks_provider.dart';

class ProvRecentReviewsSection extends StatelessWidget {
  final TasksProvider tasksProvider;
  final Color turquoiseColor;
  final Color turquoiseLight;

  const ProvRecentReviewsSection({
    super.key,
    required this.tasksProvider,
    required this.turquoiseColor,
    required this.turquoiseLight,
  });

  @override
  Widget build(BuildContext context) {
    final recentReviews = tasksProvider.getRecentReviews(limit: 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر التقييمات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            if (recentReviews.isNotEmpty)
              TextButton(
                onPressed: () {},
                child: Text(
                  'عرض الكل',
                  style: TextStyle(color: turquoiseColor, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (recentReviews.isEmpty)
          _buildEmptyState()
        else
          Column(
            children: recentReviews.map((review) => _buildReviewCard(review)).toList(),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.star_border, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('لا توجد تقييمات بعد', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review) {
    final double rating = review['rating'] ?? 0.0;
    final String comment = review['comment'] ?? '';
    final String clientName = review['clientName'] ?? 'عميل';
    final String createdAt = review['createdAt'] ?? '';

    String formattedDate = 'غير معروف';
    if (createdAt.isNotEmpty) {
      try {
        final date = DateTime.parse(createdAt);
        formattedDate = '${date.day}/${date.month}/${date.year}';
      } catch (_) { formattedDate = createdAt; }
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: turquoiseLight,
                child: Text(
                  clientName.isNotEmpty ? clientName[0] : 'ع',
                  style: TextStyle(color: turquoiseColor, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clientName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (index) => Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  color: turquoiseColor,
                  size: 16,
                )),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
              child: Text(comment, style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4)),
            ),
          ],
        ],
      ),
    );
  }
}
