import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

enum DeliveryStatus {
  navigateToRestaurant,
  arrivedAtRestaurant,
  orderPickedUp,
  navigateToCustomer,
  arrivedAtCustomer,
  delivered
}

class DeliveryStatusControls extends StatelessWidget {
  final DeliveryStatus currentStatus;
  final Function(DeliveryStatus) onStatusChange;

  const DeliveryStatusControls({
    super.key,
    required this.currentStatus,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100.w,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            offset: const Offset(0, -2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            'Delivery Status',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          _buildStatusButton(
            status: DeliveryStatus.navigateToRestaurant,
            title: 'Navigate to Restaurant',
            icon: 'navigation',
            isActive: currentStatus == DeliveryStatus.navigateToRestaurant,
            isCompleted:
                _isStatusCompleted(DeliveryStatus.navigateToRestaurant),
          ),
          SizedBox(height: 1.h),
          _buildStatusButton(
            status: DeliveryStatus.arrivedAtRestaurant,
            title: 'Arrived at Restaurant',
            icon: 'location_on',
            isActive: currentStatus == DeliveryStatus.arrivedAtRestaurant,
            isCompleted: _isStatusCompleted(DeliveryStatus.arrivedAtRestaurant),
          ),
          SizedBox(height: 1.h),
          _buildStatusButton(
            status: DeliveryStatus.orderPickedUp,
            title: 'Order Picked Up',
            icon: 'shopping_bag',
            isActive: currentStatus == DeliveryStatus.orderPickedUp,
            isCompleted: _isStatusCompleted(DeliveryStatus.orderPickedUp),
          ),
          SizedBox(height: 1.h),
          _buildStatusButton(
            status: DeliveryStatus.navigateToCustomer,
            title: 'Navigate to Customer',
            icon: 'directions',
            isActive: currentStatus == DeliveryStatus.navigateToCustomer,
            isCompleted: _isStatusCompleted(DeliveryStatus.navigateToCustomer),
          ),
          SizedBox(height: 1.h),
          _buildStatusButton(
            status: DeliveryStatus.arrivedAtCustomer,
            title: 'Arrived at Customer',
            icon: 'home',
            isActive: currentStatus == DeliveryStatus.arrivedAtCustomer,
            isCompleted: _isStatusCompleted(DeliveryStatus.arrivedAtCustomer),
          ),
          SizedBox(height: 1.h),
          _buildStatusButton(
            status: DeliveryStatus.delivered,
            title: 'Delivered',
            icon: 'check_circle',
            isActive: currentStatus == DeliveryStatus.delivered,
            isCompleted: _isStatusCompleted(DeliveryStatus.delivered),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildStatusButton({
    required DeliveryStatus status,
    required String title,
    required String icon,
    required bool isActive,
    required bool isCompleted,
  }) {
    Color backgroundColor;
    Color textColor;
    Color iconColor;

    if (isCompleted) {
      backgroundColor =
          AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1);
      textColor = AppTheme.lightTheme.colorScheme.primary;
      iconColor = AppTheme.lightTheme.colorScheme.primary;
    } else if (isActive) {
      backgroundColor = AppTheme.lightTheme.colorScheme.primary;
      textColor = AppTheme.lightTheme.colorScheme.onPrimary;
      iconColor = AppTheme.lightTheme.colorScheme.onPrimary;
    } else {
      backgroundColor = AppTheme.lightTheme.colorScheme.surface;
      textColor =
          AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.6);
      iconColor =
          AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.6);
    }

    return GestureDetector(
      onTap: () => onStatusChange(status),
      child: Container(
        width: 100.w,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive || isCompleted
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: icon,
              color: iconColor,
              size: 24,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                title,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  fontWeight: isActive || isCompleted
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isCompleted)
              CustomIconWidget(
                iconName: 'check',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  bool _isStatusCompleted(DeliveryStatus status) {
    final statusOrder = [
      DeliveryStatus.navigateToRestaurant,
      DeliveryStatus.arrivedAtRestaurant,
      DeliveryStatus.orderPickedUp,
      DeliveryStatus.navigateToCustomer,
      DeliveryStatus.arrivedAtCustomer,
      DeliveryStatus.delivered,
    ];

    final currentIndex = statusOrder.indexOf(currentStatus);
    final checkIndex = statusOrder.indexOf(status);

    return checkIndex < currentIndex;
  }
}
