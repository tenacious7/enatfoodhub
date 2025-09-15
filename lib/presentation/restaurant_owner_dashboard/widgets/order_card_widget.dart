import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/custom_icon_widget.dart';

class OrderCardWidget extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onTap;

  const OrderCardWidget({
    super.key,
    required this.order,
    this.onAccept,
    this.onReject,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final String status = (order["status"] as String?) ?? "pending";
    final bool isPending = status == "pending";
    final bool isAccepted = status == "accepted";
    final bool isPreparing = status == "preparing";
    final bool isReady = status == "ready";

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Card(
        elevation: isPending ? 4.0 : 2.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isPending
              ? BorderSide(color: colorScheme.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderHeader(context, colorScheme),
                SizedBox(height: 2.h),
                _buildOrderItems(context),
                SizedBox(height: 2.h),
                _buildOrderDetails(context, colorScheme),
                if ((order["specialInstructions"] as String?)?.isNotEmpty ==
                    true) ...[
                  SizedBox(height: 1.h),
                  _buildSpecialInstructions(context, colorScheme),
                ],
                SizedBox(height: 2.h),
                _buildOrderActions(context, colorScheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderHeader(BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);
    final String customerName =
        (order["customerName"] as String?) ?? "Unknown Customer";
    final String orderId = (order["orderId"] as String?) ?? "#0000";
    final String timeAgo = (order["timeAgo"] as String?) ?? "Just now";
    final String status = (order["status"] as String?) ?? "pending";

    return Row(
      children: [
        Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: 'person',
            color: colorScheme.primary,
            size: 6.w,
          ),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customerName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 0.5.h),
              Text(
                "$orderId • $timeAgo",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        _buildStatusBadge(context, colorScheme, status),
      ],
    );
  }

  Widget _buildStatusBadge(BuildContext context, ColorScheme colorScheme, String status) {
    final theme = Theme.of(context);
    Color badgeColor;
    String statusText;

    switch (status) {
      case "pending":
        badgeColor = colorScheme.error;
        statusText = "New";
        break;
      case "accepted":
        badgeColor = colorScheme.primary;
        statusText = "Accepted";
        break;
      case "preparing":
        badgeColor = AppTheme.warningLight;
        statusText = "Preparing";
        break;
      case "ready":
        badgeColor = AppTheme.successLight;
        statusText = "Ready";
        break;
      default:
        badgeColor = colorScheme.outline;
        statusText = "Unknown";
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor, width: 1),
      ),
      child: Text(
        statusText,
        style: theme.textTheme.labelSmall?.copyWith(
          color: badgeColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildOrderItems(BuildContext context) {
    final List<dynamic> items = (order["items"] as List<dynamic>?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...items.take(3).map((item) {
          final Map<String, dynamic> itemMap = item as Map<String, dynamic>;
          final String itemName =
              (itemMap["name"] as String?) ?? "Unknown Item";
          final int quantity = (itemMap["quantity"] as int?) ?? 1;
          final double price = ((itemMap["price"] as num?) ?? 0.0).toDouble();

          return Padding(
            padding: EdgeInsets.only(bottom: 0.5.h),
            child: Row(
              children: [
                Container(
                  width: 6.w,
                  height: 6.w,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      quantity.toString(),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    itemName,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  "\$${price.toStringAsFixed(2)}",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          );
        }).toList(),
        if (items.length > 3)
          Text(
            "+${items.length - 3} more items",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
          ),
      ],
    );
  }

  Widget _buildOrderDetails(BuildContext context, ColorScheme colorScheme) {
    final double totalAmount =
        ((order["totalAmount"] as num?) ?? 0.0).toDouble();
    final String estimatedTime =
        (order["estimatedTime"] as String?) ?? "20-25 min";
    final String deliveryAddress =
        (order["deliveryAddress"] as String?) ?? "No address provided";

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Amount",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                "\$${totalAmount.toStringAsFixed(2)}",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'access_time',
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                size: 4.w,
              ),
              SizedBox(width: 2.w),
              Text(
                "Est. Time: $estimatedTime",
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomIconWidget(
                iconName: 'location_on',
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                size: 4.w,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  deliveryAddress,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialInstructions(BuildContext context, ColorScheme colorScheme) {
    final String instructions = (order["specialInstructions"] as String?) ?? "";

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.warningLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.warningLight.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'info',
                color: AppTheme.warningLight,
                size: 4.w,
              ),
              SizedBox(width: 2.w),
              Text(
                "Special Instructions",
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.warningLight,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            instructions,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.warningLight,
                ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderActions(BuildContext context, ColorScheme colorScheme) {
    final String status = (order["status"] as String?) ?? "pending";

    if (status == "pending") {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onReject,
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                side: BorderSide(color: colorScheme.error),
                padding: EdgeInsets.symmetric(vertical: 2.h),
              ),
              child: Text(
                "Reject",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: onAccept,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(vertical: 2.h),
              ),
              child: Text(
                "Accept Order",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 2.h),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            _getStatusMessage(status),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      );
    }
  }

  String _getStatusMessage(String status) {
    switch (status) {
      case "accepted":
        return "Order Accepted - Start Preparing";
      case "preparing":
        return "Currently Preparing";
      case "ready":
        return "Ready for Pickup";
      case "completed":
        return "Order Completed";
      default:
        return "Processing Order";
    }
  }
}