import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RiderInfoWidget extends StatelessWidget {
  final Map<String, dynamic> riderData;
  final VoidCallback? onCallPressed;
  final VoidCallback? onMessagePressed;

  const RiderInfoWidget({
    super.key,
    required this.riderData,
    this.onCallPressed,
    this.onMessagePressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            'Your Delivery Rider',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              _buildRiderAvatar(context),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildRiderInfo(context),
              ),
              _buildActionButtons(context),
            ],
          ),
          SizedBox(height: 3.h),
          _buildVehicleInfo(context),
        ],
      ),
    );
  }

  Widget _buildRiderAvatar(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 15.w,
      height: 15.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: CustomImageWidget(
          imageUrl: (riderData["avatar"] as String?) ??
              "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face",
          width: 15.w,
          height: 15.w,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildRiderInfo(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (riderData["name"] as String?) ?? "Unknown Rider",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 0.5.h),
        Row(
          children: [
            CustomIconWidget(
              iconName: 'star',
              color: Colors.amber,
              size: 4.w,
            ),
            SizedBox(width: 1.w),
            Text(
              '${(riderData["rating"] as double?) ?? 4.8}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
            ),
            SizedBox(width: 2.w),
            Text(
              '(${(riderData["totalDeliveries"] as int?) ?? 150}+ deliveries)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Text(
          'ETA: ${(riderData["eta"] as String?) ?? "5-10 mins"}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        _buildActionButton(
          context,
          icon: 'phone',
          color: theme.colorScheme.primary,
          onTap: onCallPressed,
          tooltip: 'Call rider',
        ),
        SizedBox(width: 2.w),
        _buildActionButton(
          context,
          icon: 'chat_bubble_outline',
          color: theme.colorScheme.secondary,
          onTap: onMessagePressed,
          tooltip: 'Message rider',
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String icon,
    required Color color,
    required VoidCallback? onTap,
    required String tooltip,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 12.w,
        height: 12.w,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(2.w),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: icon,
            color: color,
            size: 5.w,
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleInfo(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: (riderData["vehicleType"] as String?) == 'bike'
                ? 'two_wheeler'
                : 'directions_car',
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            size: 5.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${(riderData["vehicleType"] as String?) ?? "Motorcycle"} • ${(riderData["vehicleNumber"] as String?) ?? "ABC-1234"}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  (riderData["vehicleColor"] as String?) ?? "Red Honda",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(1.w),
            ),
            child: Text(
              'ID: ${(riderData["riderId"] as String?) ?? "R001"}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
