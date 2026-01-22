import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// Progress stepper showing verification stages
class ProgressStepperWidget extends StatelessWidget {
  final String currentStatus;

  const ProgressStepperWidget({
    super.key,
    required this.currentStatus,
  });

  int _getCurrentStep() {
    switch (currentStatus.toLowerCase()) {
      case 'approved':
        return 2;
      case 'under_review':
      case 'submitted':
        return 1;
      case 'rejected':
        return 1; // Rejection usually happens during review
      case 'pending':
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentStep = _getCurrentStep();
    final isRejected = currentStatus.toLowerCase() == 'rejected';

    final steps = [
      _StepData(
        title: 'Documents Submitted',
        subtitle: 'Your documents have been received',
        icon: Icons.upload_file,
      ),
      _StepData(
        title: 'Under Review',
        subtitle: 'Our team is verifying your details',
        icon: Icons.search,
      ),
      _StepData(
        title: 'Verification Complete',
        subtitle: 'Your restaurant is ready to go live',
        icon: Icons.verified,
      ),
    ];

    return Container(
      width: 90.w,
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, 2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verification Progress',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),
          ...List.generate(steps.length, (index) {
            final step = steps[index];
            final isCompleted = index < currentStep;
            final isCurrent = index == currentStep;
            final isLast = index == steps.length - 1;

            return Column(
              children: [
                _buildStepItem(
                  context: context,
                  step: step,
                  isCompleted: isCompleted && !isRejected,
                  isCurrent: isCurrent && !isRejected,
                  isRejected: isRejected && index == 1,
                  theme: theme,
                ),
                if (!isLast)
                  _buildConnector(
                    context: context,
                    isCompleted: isCompleted && !isRejected,
                    theme: theme,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required BuildContext context,
    required _StepData step,
    required bool isCompleted,
    required bool isCurrent,
    required bool isRejected,
    required ThemeData theme,
  }) {
    Color iconColor;
    Color backgroundColor;
    Color textColor;

    if (isRejected) {
      iconColor = const Color(0xFFE53E3E);
      backgroundColor = const Color(0xFFE53E3E).withValues(alpha: 0.1);
      textColor = const Color(0xFFE53E3E);
    } else if (isCompleted) {
      iconColor = const Color(0xFF38A169);
      backgroundColor = const Color(0xFF38A169).withValues(alpha: 0.1);
      textColor = theme.colorScheme.onSurface;
    } else if (isCurrent) {
      iconColor = const Color(0xFFD69E2E);
      backgroundColor = const Color(0xFFD69E2E).withValues(alpha: 0.1);
      textColor = theme.colorScheme.onSurface;
    } else {
      iconColor = theme.colorScheme.onSurface.withValues(alpha: 0.3);
      backgroundColor = theme.colorScheme.onSurface.withValues(alpha: 0.05);
      textColor = theme.colorScheme.onSurface.withValues(alpha: 0.5);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted && !isRejected
                ? CustomIconWidget(
                    iconName: Icons.check.codePoint.toString(),
                    color: iconColor,
                    size: 6.w,
                  )
                : isRejected
                    ? CustomIconWidget(
                        iconName: Icons.close.codePoint.toString(),
                        color: iconColor,
                        size: 6.w,
                      )
                    : CustomIconWidget(
                        iconName: step.icon.codePoint.toString(),
                        color: iconColor,
                        size: 6.w,
                      ),
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: textColor,
                  fontWeight: isCurrent || isCompleted || isRejected
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                step.subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: textColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnector({
    required BuildContext context,
    required bool isCompleted,
    required ThemeData theme,
  }) {
    return Container(
      margin: EdgeInsets.only(left: 6.w, top: 1.h, bottom: 1.h),
      width: 2,
      height: 4.h,
      color: isCompleted
          ? const Color(0xFF38A169)
          : theme.colorScheme.onSurface.withValues(alpha: 0.1),
    );
  }
}

class _StepData {
  final String title;
  final String subtitle;
  final IconData icon;

  _StepData({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
