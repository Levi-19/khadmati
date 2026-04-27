import 'package:flutter/material.dart';
import '../../tasks_provider.dart';

class ProvWorkStatusCard extends StatelessWidget {
  final TasksProvider tasksProvider;
  final Color turquoiseColor;
  final Color turquoiseLight;

  const ProvWorkStatusCard({
    super.key,
    required this.tasksProvider,
    required this.turquoiseColor,
    required this.turquoiseLight,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = tasksProvider.isAvailable;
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isAvailable ? Icons.check_circle : Icons.do_not_disturb,
                    color: isAvailable ? turquoiseColor : Colors.orange,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'حالة العمل',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isAvailable ? 'متاح للعمل' : 'غير متاح',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isAvailable ? turquoiseColor : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Switch(
                value: isAvailable,
                onChanged: (value) async {
                  await tasksProvider.updateAvailability(value);
                },
                activeColor: turquoiseColor,
                activeTrackColor: turquoiseColor.withValues(alpha: 0.3),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isAvailable ? turquoiseLight : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: isAvailable ? turquoiseColor : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isAvailable
                        ? 'يمكنك الآن استقبال طلبات العملاء الجدد'
                        : 'لن تظهر لك طلبات جديدة حتى تغير حالتك',
                    style: TextStyle(
                      fontSize: 12,
                      color: isAvailable ? turquoiseColor : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
