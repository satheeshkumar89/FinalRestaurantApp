import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Status card widget displaying current approval state
class StatusCardWidget extends StatefulWidget {
  final String status;
  final String? verificationNotes;
  final VoidCallback onRefresh;
  final VoidCallback onResubmit;
  final VoidCallback onStartManaging;

  const StatusCardWidget({
    super.key,
    required this.status,
    this.verificationNotes,
    required this.onRefresh,
    required this.onResubmit,
    required this.onStartManaging,
  });

  @override
  State<StatusCardWidget> createState() => _StatusCardWidgetState();
}

class _StatusCardWidgetState extends State<StatusCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getStatusColor() {
    switch (widget.status.toLowerCase()) {
      case 'approved':
        return const Color(0xFF38A169);
      case 'rejected':
        return const Color(0xFFE53E3E);
      case 'submitted':
      case 'under_review':
      case 'pending':
      default:
        return const Color(0xFFD69E2E);
    }
  }

  IconData _getStatusIcon() {
    switch (widget.status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'submitted':
      case 'under_review':
      case 'pending':
      default:
        return Icons.schedule;
    }
  }

  String _getStatusTitle() {
    final status = widget.status.toLowerCase();
    if (status == 'approved') return 'Congratulations!';
    if (status == 'rejected') return 'Verification Failed';

    // Capitalize and replace underscores
    return widget.status.split('_').map((word) {
      if (word.isEmpty) return '';
      return '${word[0].toUpperCase()}${word.substring(1)}';
    }).join(' ');
  }

  String _getStatusMessage() {
    switch (widget.status.toLowerCase()) {
      case 'approved':
        return 'Your restaurant has been verified successfully. You can now start managing orders and grow your business.';
      case 'rejected':
        return widget.verificationNotes ??
            'Your verification was unsuccessful. Please review the reasons below and resubmit your documents.';
      case 'submitted':
      case 'under_review':
      case 'pending':
      default:
        return 'Your documents are being reviewed by our team. This usually takes 24-48 hours. We\'ll notify you once the review is complete.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor();
    final status = widget.status.toLowerCase();
    final isPendingOrReview =
        ['pending', 'submitted', 'under_review'].contains(status);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: 90.w,
        margin: EdgeInsets.symmetric(horizontal: 5.w),
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.08),
              offset: const Offset(0, 4),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: _getStatusIcon().codePoint.toString(),
                  color: statusColor,
                  size: 10.w,
                ),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              _getStatusTitle(),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              _getStatusMessage(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 3.h),
            if (isPendingOrReview) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: Icons.info_outline.codePoint.toString(),
                    color: statusColor,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Estimated time: 24-48 hours',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              TextButton.icon(
                onPressed: widget.onRefresh,
                icon: CustomIconWidget(
                  iconName: Icons.refresh.codePoint.toString(),
                  color: theme.colorScheme.primary,
                  size: 5.w,
                ),
                label: Text(
                  'Refresh Status',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
            if (status == 'approved') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.onStartManaging,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: statusColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Start Managing Orders',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
            if (status == 'rejected') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.onResubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Resubmit Documents',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
