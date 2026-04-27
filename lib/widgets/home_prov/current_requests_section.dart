import 'package:flutter/material.dart';
import '../../tasks_provider.dart';
import '../order_action_card.dart';

class ProvCurrentRequestsSection extends StatelessWidget {
  final TasksProvider tasksProvider;
  final Color turquoiseColor;
  final Color turquoiseLight;

  const ProvCurrentRequestsSection({
    super.key,
    required this.tasksProvider,
    required this.turquoiseColor,
    required this.turquoiseLight,
  });

  @override
  Widget build(BuildContext context) {
    final requests = tasksProvider.pendingRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'الطلبات الواردة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            _buildNewBadge(),
          ],
        ),
        const SizedBox(height: 12),
        if (requests.isEmpty)
          _buildEmptyState()
        else
          Column(
            children: requests.map((request) => _buildRequestCard(context, request)).toList(),
          ),
      ],
    );
  }

  Widget _buildNewBadge() {
    final pendingCount = tasksProvider.pendingRequests
        .where((req) => req['status'] == 'قيد الانتظار')
        .length;
    return pendingCount > 0
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: turquoiseColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$pendingCount جديد',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          )
        : const SizedBox.shrink();
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: turquoiseLight, shape: BoxShape.circle),
            child: Icon(Icons.inbox_outlined, size: 48, color: turquoiseColor),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد طلبات جديدة حالياً',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 8),
          Text(
            'سيتم إشعارك فوراً عند وصول طلب جديد',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, Map<String, dynamic> request) {
    return OrderActionCard(
      orderNo: (request['orderNo'] ?? request['id'] ?? '-').toString(),
      serviceName: (request['serviceType'] ?? 'خدمة عامة').toString(),
      status: (request['status'] ?? 'غير معروف').toString(),
      counterpartLabel: 'العميل',
      counterpartName: (request['clientName'] ?? 'عميل').toString(),
      location: (request['location'] ?? 'غير محدد').toString(),
      timeText: _formatDateTime((request['createdAt'] ?? '').toString()),
      notes: (request['notes'] ?? '').toString(),
      actions: _buildWorkerActions(context, request),
    );
  }

  List<OrderCardAction> _buildWorkerActions(BuildContext context, Map<String, dynamic> request) {
    final status = (request['status'] ?? '').toString();
    final requestId = (request['id'] ?? '').toString();
    final actions = <OrderCardAction>[
      OrderCardAction(
        label: 'محادثة',
        icon: Icons.chat_bubble_outline,
        onPressed: () => Navigator.pushNamed(context, '/chat_details', arguments: {
          'requestId': requestId,
          'otherPartyName': request['clientName'] ?? 'عميل',
          'otherPartyStatus': 'متصل الآن',
        }),
      ),
    ];

    if (status == 'قيد الانتظار') {
      actions.addAll([
        OrderCardAction(
          label: 'قبول',
          icon: Icons.check_circle_outline,
          type: OrderActionType.primary,
          onPressed: () {
            tasksProvider.updateOrderStatus(requestId, 'مقبول');
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم قبول الطلب')));
          },
        ),
        OrderCardAction(
          label: 'رفض',
          icon: Icons.close,
          type: OrderActionType.danger,
          onPressed: () {
            tasksProvider.updateOrderStatus(requestId, 'مرفوض');
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم رفض الطلب')));
          },
        ),
      ]);
    } else if (status == 'مقبول') {
      actions.add(OrderCardAction(
        label: 'بدء التنفيذ',
        icon: Icons.play_arrow_outlined,
        type: OrderActionType.primary,
        onPressed: () {
          tasksProvider.updateOrderStatus(requestId, 'قيد التنفيذ');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث الحالة إلى قيد التنفيذ')));
        },
      ));
    } else if (status == 'قيد التنفيذ') {
      actions.add(OrderCardAction(
        label: 'إنجاز الطلب',
        icon: Icons.task_alt_outlined,
        type: OrderActionType.primary,
        onPressed: () {
          tasksProvider.completeOrder(requestId);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إنجاز الطلب')));
        },
      ));
    }

    if (status == 'مقبول' || status == 'قيد التنفيذ') {
      actions.add(OrderCardAction(
        label: 'إلغاء',
        icon: Icons.cancel_outlined,
        type: OrderActionType.danger,
        onPressed: () async {
          final confirmed = await _showConfirmCancel(context);
          if (confirmed) {
            tasksProvider.updateOrderStatus(requestId, 'ملغاة');
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء الطلب')));
            }
          }
        },
      ));
    }

    return actions;
  }

  Future<bool> _showConfirmCancel(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: const Text('هل تريد إلغاء هذا الطلب؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('تراجع')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    ) ?? false;
  }

  String _formatDateTime(String raw) {
    if (raw.isEmpty) return 'الوقت غير محدد';
    try {
      final date = DateTime.parse(raw);
      final d = date.day.toString().padLeft(2, '0');
      final m = date.month.toString().padLeft(2, '0');
      final h = date.hour.toString().padLeft(2, '0');
      final min = date.minute.toString().padLeft(2, '0');
      return '$d/$m/${date.year} - $h:$min';
    } catch (_) { return raw; }
  }
}
