import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class OrderProgressWidget extends StatelessWidget {
  final String currentStatus;
  final DateTime orderTime;
  final DateTime? estimatedDeliveryTime;

  const OrderProgressWidget({
    super.key,
    required this.currentStatus,
    required this.orderTime,
    this.estimatedDeliveryTime,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = _getOrderSteps();
    final currentStepIndex = _getCurrentStepIndex();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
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
            'Order Progress',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 3.h),
          _buildProgressTimeline(context, steps, currentStepIndex),
          SizedBox(height: 2.h),
          if (estimatedDeliveryTime != null) _buildEstimatedTime(context),
        ],
      ),
    );
  }

  Widget _buildProgressTimeline(
      BuildContext context, List<OrderStep> steps, int currentIndex) {
    final theme = Theme.of(context);

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final isLast = index == steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 6.w,
                  height: 6.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted || isCurrent
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                    border: Border.all(
                      color: isCompleted || isCurrent
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: isCompleted
                      ? CustomIconWidget(
                          iconName: 'check',
                          color: theme.colorScheme.onPrimary,
                          size: 3.w,
                        )
                      : isCurrent
                          ? Container(
                              width: 2.w,
                              height: 2.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.colorScheme.onPrimary,
                              ),
                            )
                          : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 8.h,
                    color: isCompleted
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                  ),
              ],
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                      color: isCompleted || isCurrent
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    step.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  if (step.time != null) ...[
                    SizedBox(height: 0.5.h),
                    Text(
                      _formatTime(step.time!),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  if (!isLast) SizedBox(height: 2.h),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildEstimatedTime(BuildContext context) {
    final theme = Theme.of(context);
    final remainingTime = estimatedDeliveryTime!.difference(DateTime.now());
    final minutes = remainingTime.inMinutes;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'schedule',
            color: theme.colorScheme.primary,
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated Delivery',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                Text(
                  minutes > 0 ? '$minutes minutes' : 'Arriving soon',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<OrderStep> _getOrderSteps() {
    return [
      OrderStep(
        title: 'Order Confirmed',
        description: 'Your order has been confirmed by the restaurant',
        time: orderTime,
      ),
      OrderStep(
        title: 'Preparing',
        description: 'Restaurant is preparing your delicious meal',
        time: currentStatus == 'preparing' || _getCurrentStepIndex() > 1
            ? orderTime.add(const Duration(minutes: 5))
            : null,
      ),
      OrderStep(
        title: 'Ready for Pickup',
        description: 'Your order is ready and waiting for pickup',
        time: currentStatus == 'ready' || _getCurrentStepIndex() > 2
            ? orderTime.add(const Duration(minutes: 15))
            : null,
      ),
      OrderStep(
        title: 'On the Way',
        description: 'Delivery rider is on the way to your location',
        time: currentStatus == 'on_way' || _getCurrentStepIndex() > 3
            ? orderTime.add(const Duration(minutes: 20))
            : null,
      ),
      OrderStep(
        title: 'Delivered',
        description: 'Your order has been delivered successfully',
        time: currentStatus == 'delivered'
            ? orderTime.add(const Duration(minutes: 30))
            : null,
      ),
    ];
  }

  int _getCurrentStepIndex() {
    switch (currentStatus.toLowerCase()) {
      case 'confirmed':
        return 0;
      case 'preparing':
        return 1;
      case 'ready':
        return 2;
      case 'on_way':
        return 3;
      case 'delivered':
        return 4;
      default:
        return 0;
    }
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}

class OrderStep {
  final String title;
  final String description;
  final DateTime? time;

  OrderStep({
    required this.title,
    required this.description,
    this.time,
  });
}
