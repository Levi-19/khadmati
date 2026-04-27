import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  bool _deepCleaning = false;
  bool _ecoFriendly = false;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final workerId = (args?['workerId'] ?? '').toString().trim();
    final workerName = (args?['workerName'] ?? 'المزود').toString();
    final serviceType = (args?['serviceType'] ?? 'خدمة').toString();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(AppIcons.arrowBack),
        ),
        title: Text('حجز الخدمة', style: AppTypography.headline3),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Extra Options
            Text('خيارات إضافية', style: AppTypography.headline3),
            const SizedBox(height: AppSpacing.sm),
            _buildOptionToggle(
              title: 'تنظيف عميق',
              subtitle: 'تنظيف شامل لجميع الأسطح والزوايا',
              value: _deepCleaning,
              onChanged: (value) => setState(() => _deepCleaning = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildOptionToggle(
              title: 'منتجات صديقة للبيئة',
              subtitle: 'استخدام مواد تنظيف طبيعية وآمنة',
              value: _ecoFriendly,
              onChanged: (value) => setState(() => _ecoFriendly = value),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Confirm Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_submitting) return;
                  if (workerId.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تعذر تحديد مزود الخدمة'),
                      ),
                    );
                    return;
                  }
                  _submitBooking(
                    workerId: workerId,
                    workerName: workerName,
                    serviceType: serviceType,
                  );
                },
                style: AppButtons.primaryButton,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('تأكيد الحجز', style: AppTypography.button),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionToggle({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: AppCards.cardDecoration,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodyText1),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Future<void> _submitBooking({
    required String workerId,
    required String workerName,
    required String serviceType,
  }) async {
    setState(() => _submitting = true);
    try {
      final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
      final notes = <String>[
        if (_deepCleaning) 'تنظيف عميق',
        if (_ecoFriendly) 'منتجات صديقة للبيئة',
      ].join(' - ');
      final location = [
        tasksProvider.userGovernorate,
        tasksProvider.userCity,
      ].where((item) => item.trim().isNotEmpty).join(' - ');

      await tasksProvider.sendRequest(
        clientId: tasksProvider.currentUserId,
        clientName: tasksProvider.userFullName,
        serviceType: serviceType,
        location: location.isEmpty ? 'اليمن' : location,
        taskerId: workerId,
        notes: notes.isEmpty ? 'طلب خدمة من التطبيق' : notes,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إرسال الطلب إلى $workerName'),
        ),
      );
      Navigator.pushReplacementNamed(context, '/my_tasks');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }
}
