import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

/// Order card widget with swipe actions for quick order management
class OrderCardWidget extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCall;

  const OrderCardWidget({
    super.key,
    required this.order,
    this.onTap,
    this.onAccept,
    this.onReject,
    this.onCall,
  });

  String _getStatusDisplay(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return 'New Order';
      case 'accepted':
        return 'Confirmed';
      case 'preparing':
        return 'Preparing';
      case 'ready':
        return 'Ready';
      case 'assigned':
        return 'Partner Assigned';
      case 'handed_over':
        return 'Handed Over';
      case 'reached_restaurant':
        return 'At Restaurant';
      case 'picked_up':
        return 'On the way';
      case 'delivered':
        return 'Delivered';
      case 'rejected':
        return 'Rejected';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.isNotEmpty
            ? status[0].toUpperCase() + status.substring(1).toLowerCase()
            : '';
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return const Color(0xFF3182CE);
      case 'accepted':
        return const Color(0xFF38A169);
      case 'preparing':
        return const Color(0xFFD69E2E);
      case 'ready':
        return const Color(0xFFD69E2E);
      case 'assigned':
        return const Color(0xFF3182CE);
      case 'handed_over':
        return const Color(0xFF38A169);
      case 'reached_restaurant':
        return const Color(0xFFD69E2E);
      case 'picked_up':
        return const Color(0xFF805AD5);
      case 'delivered':
        return const Color(0xFF38A169);
      case 'rejected':
        return const Color(0xFFE53E3E);
      case 'cancelled':
        return const Color(0xFFE53E3E);
      default:
        return Colors.grey;
    }
  }

  double _getProgressValue(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return 0.1;
      case 'accepted':
        return 0.25;
      case 'preparing':
        return 0.35;
      case 'ready':
        return 0.50;
      case 'assigned':
        return 0.65;
      case 'handed_over':
        return 0.80;
      case 'reached_restaurant':
        return 0.90;
      case 'picked_up':
        return 0.95;
      case 'delivered':
        return 1.0;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = order['status']?.toString().toLowerCase() ?? '';
    final isNew = status == 'new' || status == 'pending';
    final isCompleted = status == 'delivered' ||
        status == 'completed' ||
        status == 'handed_over' ||
        status == 'reached_restaurant' ||
        status == 'picked_up';
    final isOngoing =
        !isNew && !isCompleted && status != 'cancelled' && status != 'rejected';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Slidable(
        key: ValueKey(order['id']),
        startActionPane: isNew
            ? ActionPane(
                motion: const DrawerMotion(),
                extentRatio: 0.5,
                children: [
                  SlidableAction(
                    onPressed: (_) => onAccept?.call(),
                    backgroundColor: const Color(0xFF38A169),
                    foregroundColor: Colors.white,
                    icon: Icons.check_circle,
                    label: 'Accept',
                    borderRadius: BorderRadius.circular(12),
                  ),
                  SlidableAction(
                    onPressed: (_) => onCall?.call(),
                    backgroundColor: const Color(0xFF3182CE),
                    foregroundColor: Colors.white,
                    icon: Icons.phone,
                    label: 'Call',
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              )
            : null,
        endActionPane: isNew
            ? ActionPane(
                motion: const DrawerMotion(),
                extentRatio: 0.25,
                children: [
                  SlidableAction(
                    onPressed: (_) => onReject?.call(),
                    backgroundColor: const Color(0xFFE53E3E),
                    foregroundColor: Colors.white,
                    icon: Icons.cancel,
                    label: 'Reject',
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              )
            : null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withValues(alpha: 0.08),
                  offset: const Offset(0, 2),
                  blurRadius: 8,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'receipt_long',
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Text(
                                '#${order['id']}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isNew &&
                          order['countdown'] != null &&
                          order['countdown'] > 0)
                        _buildCountdownBadge(context, order['countdown']),
                      if (!isNew)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildStatusBadge(
                              context,
                              _getStatusDisplay(status),
                              _getStatusColor(status),
                            ),
                            if (isOngoing) ...[
                              SizedBox(height: 0.5.h),
                              SizedBox(
                                width: 15.w,
                                child: LinearProgressIndicator(
                                  value: _getProgressValue(status),
                                  backgroundColor: _getStatusColor(status)
                                      .withValues(alpha: 0.1),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      _getStatusColor(status)),
                                  minHeight: 4,
                                ),
                              ),
                            ],
                          ],
                        ),
                    ],
                  ),
                  SizedBox(height: 1.5.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoRow(
                          context,
                          'shopping_bag',
                          '${order['itemsCount']} items',
                        ),
                      ),
                      Expanded(
                        child: _buildInfoRow(
                          context,
                          'access_time',
                          order['time'],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.5.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${order['amount'].toStringAsFixed(2)}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      _buildPaymentBadge(context, order['paymentType']),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String icon, String text) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CustomIconWidget(
          iconName: icon,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          size: 16,
        ),
        SizedBox(width: 1.w),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCountdownBadge(BuildContext context, int seconds) {
    final theme = Theme.of(context);
    final isUrgent = seconds <= 30;
    final color = isUrgent ? const Color(0xFFE53E3E) : const Color(0xFFD69E2E);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: 'timer',
            color: color,
            size: 14,
          ),
          SizedBox(width: 1.w),
          Text(
            '${seconds}s',
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status, Color color) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: theme.textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPaymentBadge(BuildContext context, String paymentType) {
    final theme = Theme.of(context);
    final isCash = paymentType.toLowerCase() == 'cash';
    final icon = isCash ? 'payments' : 'credit_card';
    final color = isCash ? const Color(0xFF38A169) : const Color(0xFF3182CE);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: icon,
            color: color,
            size: 14,
          ),
          SizedBox(width: 1.w),
          Text(
            paymentType,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
