import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Status toggle widget for online/offline restaurant status
/// Provides visual feedback and haptic confirmation
class StatusToggleWidget extends StatelessWidget {
  final bool isOnline;
  final ValueChanged<bool>? onChanged;

  const StatusToggleWidget({
    super.key,
    required this.isOnline,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor =
        isOnline ? const Color(0xFF38A169) : const Color(0xFF718096);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 2.w,
            height: 2.w,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            isOnline ? 'Online' : 'Offline',
            style: theme.textTheme.titleMedium?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 2.w),
          Switch(
            value: isOnline,
            onChanged: onChanged,
            activeColor: statusColor,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
