import 'package:flutter/material.dart';

import '../design_system.dart';

enum OrderActionType { primary, secondary, danger }

class OrderCardAction {
  const OrderCardAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.type = OrderActionType.secondary,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final OrderActionType type;
}

class OrderActionCard extends StatefulWidget {
  const OrderActionCard({
    super.key,
    required this.orderNo,
    required this.serviceName,
    required this.status,
    required this.counterpartLabel,
    required this.counterpartName,
    required this.location,
    required this.timeText,
    required this.actions,
    this.notes,
    this.enableDetailsToggle = true,
    this.initiallyExpanded = false,
  });

  final String orderNo;
  final String serviceName;
  final String status;
  final String counterpartLabel;
  final String counterpartName;
  final String location;
  final String timeText;
  final List<OrderCardAction> actions;
  final String? notes;
  final bool enableDetailsToggle;
  final bool initiallyExpanded;

  @override
  State<OrderActionCard> createState() => _OrderActionCardState();
}

class _OrderActionCardState extends State<OrderActionCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(widget.status);
    final hasNotes = (widget.notes ?? '').trim().isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(12),
      decoration: AppCards.cardDecoration.copyWith(
        border: Border.all(color: statusColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.serviceName,
                      style: AppTypography.headline3.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '#${widget.orderNo}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onBackground.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              _StatusChip(label: widget.status, color: statusColor),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(
            icon: Icons.person_outline,
            label: '${widget.counterpartLabel}: ${widget.counterpartName}',
          ),
          const SizedBox(height: 2),
          _InfoRow(icon: AppIcons.location, label: widget.location),
          const SizedBox(height: 2),
          _InfoRow(icon: AppIcons.time, label: widget.timeText),
          if (widget.enableDetailsToggle) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _expanded = !_expanded;
                  });
                },
                icon: Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.primary,
                ),
                label: Text(
                  _expanded ? 'إخفاء التفاصيل' : 'عرض التفاصيل',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ),
          ],
          if (_expanded) ...[
            const SizedBox(height: AppSpacing.sm),
            _DetailsPanel(
              status: widget.status,
              counterpartLabel: widget.counterpartLabel,
              counterpartName: widget.counterpartName,
              location: widget.location,
              timeText: widget.timeText,
              notes: hasNotes ? widget.notes!.trim() : null,
            ),
          ],
          if (widget.actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final bool dense = widget.actions.length > 2;
                final width =
                    dense
                        ? (constraints.maxWidth - AppSpacing.sm) / 2
                        : constraints.maxWidth;
                return Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: widget.actions
                      .map(
                        (action) => SizedBox(
                          width: width,
                          child: _ActionButton(action: action),
                        ),
                      )
                      .toList(growable: false),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Color _statusColor(String statusText) {
    switch (statusText) {
      case 'قيد الانتظار':
        return const Color(0xFFE67E22);
      case 'مقبول':
        return AppColors.primary;
      case 'قيد التنفيذ':
        return const Color(0xFF1565C0);
      case 'مكتمل':
      case 'مكتملة':
        return const Color(0xFF2E7D32);
      case 'مرفوض':
      case 'ملغاة':
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }
}

class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel({
    required this.status,
    required this.counterpartLabel,
    required this.counterpartName,
    required this.location,
    required this.timeText,
    this.notes,
  });

  final String status;
  final String counterpartLabel;
  final String counterpartName;
  final String location;
  final String timeText;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تفاصيل الطلب',
            style: AppTypography.bodyText1.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          _DetailLine(label: 'الحالة', value: status),
          _DetailLine(label: counterpartLabel, value: counterpartName),
          _DetailLine(label: 'الموقع', value: location),
          _DetailLine(label: 'الوقت', value: timeText),
          if ((notes ?? '').trim().isNotEmpty)
            _DetailLine(label: 'الملاحظات', value: notes!),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: AppTypography.bodyText2.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyText2.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.onBackground.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 3),
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyText2.copyWith(
              fontSize: 13,
              color: AppColors.onBackground.withValues(alpha: 0.8),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.action});

  final OrderCardAction action;

  @override
  Widget build(BuildContext context) {
    switch (action.type) {
      case OrderActionType.primary:
        return ElevatedButton.icon(
          onPressed: action.onPressed,
          style: AppButtons.primaryButton,
          icon: Icon(action.icon),
          label: Text(action.label),
        );
      case OrderActionType.danger:
        return OutlinedButton.icon(
          onPressed: action.onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: AppColors.error),
            foregroundColor: AppColors.error,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: Icon(action.icon),
          label: Text(action.label),
        );
      case OrderActionType.secondary:
        return OutlinedButton.icon(
          onPressed: action.onPressed,
          style: AppButtons.secondaryButton,
          icon: Icon(action.icon),
          label: Text(action.label),
        );
    }
  }
}
