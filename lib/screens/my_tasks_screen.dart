import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design_system.dart';
import '../tasks_provider.dart';
import '../widgets/order_action_card.dart';

class MyTasksScreen extends StatefulWidget {
  const MyTasksScreen({super.key});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _reviewCommentController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _reviewCommentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(AppIcons.arrowBack),
        ),
        title: Text('مهامي', style: AppTypography.headline3),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'منتظرة'),
            Tab(text: 'مكتملة'),
            Tab(text: 'ملغاة'),
          ],
        ),
      ),
      body: Builder(
        builder: (context) {
          // SPRINT-5: Use context.select for granular rebuilds
          final ongoing = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.ongoingTasks);
          final completed = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.completedTasks);
          final cancelled = context.select<TasksProvider, List<Map<String, dynamic>>>((p) => p.cancelledTasks);

          return TabBarView(
            controller: _tabController,
            children: [
              _buildTaskList(ongoing),
              _buildTaskList(completed),
              _buildTaskList(cancelled),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTaskList(List<Map<String, dynamic>> tasks) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_outlined,
              size: 64,
              color: AppColors.onBackground.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'لا توجد مهام',
              style: AppTypography.bodyText1.copyWith(
                color: AppColors.onBackground.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final actions = _buildClientActions(context, task);
        return OrderActionCard(
          orderNo: (task['orderNo'] ?? task['id'] ?? '-').toString(),
          serviceName:
              (task['serviceType'] ?? task['service'] ?? 'خدمة').toString(),
          status: (task['status'] ?? 'غير معروف').toString(),
          counterpartLabel: 'العامل',
          counterpartName:
              (task['taskerName'] ?? task['tasker'] ?? 'غير محدد').toString(),
          location: (task['location'] ?? 'الموقع غير محدد').toString(),
          timeText: _formatOrderDate(task),
          notes: (task['notes'] ?? '').toString(),
          actions: actions,
        );
      },
    );
  }

  List<OrderCardAction> _buildClientActions(
    BuildContext context,
    Map<String, dynamic> task,
  ) {
    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    final status = (task['status'] ?? '').toString();
    final requestId = (task['id'] ?? '').toString();

    final actions = <OrderCardAction>[
      OrderCardAction(
        label: 'محادثة',
        icon: Icons.chat_bubble_outline,
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/chat_details',
            arguments: {
              'requestId': requestId,
              'otherPartyName':
                  task['taskerName'] ?? task['tasker'] ?? 'العامل',
              'otherPartyStatus': 'متصل الآن',
            },
          );
        },
      ),
    ];

    if (_canClientCancel(status)) {
      actions.add(
        OrderCardAction(
          label: 'إلغاء',
          icon: Icons.cancel_outlined,
          type: OrderActionType.danger,
          onPressed: () async {
            final confirmed = await _confirmCancel(context);
            if (!confirmed) return;
            tasksProvider.updateOrderStatus(requestId, 'ملغاة');
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('تم إلغاء الطلب')));
          },
        ),
      );
    }

    if (_canClientConfirmCompletion(status)) {
      actions.add(
        OrderCardAction(
          label: 'تأكيد الإنجاز',
          icon: Icons.task_alt_outlined,
          type: OrderActionType.primary,
          onPressed: () async {
            final confirmed = await _confirmComplete(context);
            if (!confirmed) return;
            tasksProvider.updateOrderStatus(requestId, 'مكتمل');
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم تأكيد إنجاز الطلب')),
            );
          },
        ),
      );
    }

    if (_canClientRate(status, task)) {
      actions.add(
        OrderCardAction(
          label: 'تقييم',
          icon: Icons.star_outline,
          type: OrderActionType.primary,
          onPressed: () => _showReviewDialog(context, requestId),
        ),
      );
    }
    return actions;
  }

  bool _canClientCancel(String status) {
    return status == 'قيد الانتظار' ||
        status == 'مقبول' ||
        status == 'قيد التنفيذ';
  }

  bool _canClientConfirmCompletion(String status) {
    return status == 'مقبول';
  }

  bool _canClientRate(String status, Map<String, dynamic> task) {
    final isCompleted = status == 'مكتمل' || status == 'مكتملة';
    final isReviewed = task['isReviewed'] == true;
    return isCompleted && !isReviewed;
  }

  Future<void> _showReviewDialog(BuildContext context, String requestId) async {
    double selectedRating = 5.0;
    _reviewCommentController.clear();
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setStateDialog) => AlertDialog(
                  title: const Text('تقييم الطلب'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return IconButton(
                            onPressed:
                                () => setStateDialog(() {
                                  selectedRating = index + 1.0;
                                }),
                            icon: Icon(
                              index < selectedRating
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.amber,
                            ),
                          );
                        }),
                      ),
                      TextField(
                        controller: _reviewCommentController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'اكتب تعليقك (اختياري)',
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('إلغاء'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('إرسال'),
                    ),
                  ],
                ),
          ),
    );

    if (result != true || !context.mounted) return;

    final tasksProvider = Provider.of<TasksProvider>(context, listen: false);
    tasksProvider.submitReview(
      requestId: requestId,
      rating: selectedRating,
      comment: _reviewCommentController.text.trim(),
      clientName: tasksProvider.userFullName,
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم إرسال التقييم')));
  }

  Future<bool> _confirmCancel(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('إلغاء الطلب'),
            content: const Text('هل أنت متأكد من إلغاء الطلب؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('تراجع'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                ),
                child: const Text('إلغاء الطلب'),
              ),
            ],
          ),
    );
    return result == true;
  }

  Future<bool> _confirmComplete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('تأكيد الإنجاز'),
            content: const Text('هل تم إنجاز الطلب وتريد تأكيده كمكتمل؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('تراجع'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('تأكيد'),
              ),
            ],
          ),
    );
    return result == true;
  }

  String _formatOrderDate(Map<String, dynamic> task) {
    final raw = (task['createdAt'] ?? '').toString();
    if (raw.isEmpty) return 'الوقت غير محدد';
    try {
      final date = DateTime.parse(raw);
      final d = date.day.toString().padLeft(2, '0');
      final m = date.month.toString().padLeft(2, '0');
      final h = date.hour.toString().padLeft(2, '0');
      final min = date.minute.toString().padLeft(2, '0');
      return '$d/$m/${date.year} - $h:$min';
    } catch (_) {
      return raw;
    }
  }
}
